# -*- coding: utf-8 -*-
"""数据库上机选做题：Tkinter + SQL Server 银行业务客户端。"""
import tkinter as tk
from tkinter import ttk, messagebox
from decimal import Decimal, InvalidOperation
import queue
import threading
import re

try:
    import pyodbc
except ImportError:
    pyodbc = None

# 禁用连接池，close() 后不保留可复用的数据库连接。
if pyodbc is not None:
    pyodbc.pooling = False

BG = '#F4F6FA'
NAVY = '#17243B'
BLUE = '#315FDD'
TEXT = '#19263A'
MUTED = '#65748B'
LINE = '#E2E7F0'
FONT = 'Microsoft YaHei UI'


def money(value):
    if value is None:
        return 'NULL'
    return f'{value:,.2f}'


def checked_amount(text):
    try:
        amount = Decimal(text.strip())
        if (not amount.is_finite() or amount <= 0 or
                amount > Decimal('9999999999999.99') or
                amount != amount.quantize(Decimal('0.01'))):
            raise ValueError
        return amount.quantize(Decimal('0.01'))
    except (InvalidOperation, ValueError):
        raise ValueError('请输入大于0且最多保留两位小数的有效金额。')


def checked_id(text, label):
    text = text.strip()
    if not text or len(text) > 15 or not text.isascii():
        raise ValueError(f'{label}不能为空，且须为不超过15个ASCII字符的编号。')
    return text


def odbc_value(value):
    # ODBC 连接串值使用花括号包围，转义右花括号。
    return '{' + str(value).replace('}', '}}') + '}'


def connect_db(config):
    if pyodbc is None:
        raise RuntimeError('未安装 pyodbc，请先运行 python -m pip install pyodbc。')
    installed = pyodbc.drivers()
    driver = next((d for d in ('ODBC Driver 18 for SQL Server',
                               'ODBC Driver 17 for SQL Server') if d in installed), None)
    if driver is None:
        raise RuntimeError('没有找到 SQL Server ODBC Driver 18 或 17，请先安装驱动。')
    parts = [f'DRIVER={odbc_value(driver)}',
             f'SERVER={odbc_value(config["server"])}',
             'DATABASE=bank', 'Encrypt=yes',
             'TrustServerCertificate=' + ('yes' if config['trust'] else 'no')]
    if config['auth'] == 'Windows 身份验证':
        parts.append('Trusted_Connection=yes')
    else:
        parts.extend([f'UID={odbc_value(config["user"])}',
                      f'PWD={odbc_value(config["password"])}'])
    # 存储过程内部控制 BEGIN/COMMIT/ROLLBACK，客户端不另开事务。
    return pyodbc.connect(';'.join(parts) + ';', autocommit=True, timeout=5)


def drain(cursor, target=None):
    """消费所有结果集（包括行数消息），获取指定列名的返回码。"""
    result = None
    while True:
        if cursor.description:
            names = [c[0].lower() for c in cursor.description]
            rows = cursor.fetchall()
            if target and target.lower() in names and rows:
                result = rows[0][names.index(target.lower())]
        if not cursor.nextset():
            return result


def error_text(exc, operation):
    raw = str(exc)
    messages = {52001:'还款金额必须大于0。', 52002:'贷款编号不存在。',
                52003:'原始贷款金额无效。', 52004:'该贷款已还清，不能继续还款。',
                52005:'累计还款金额超过贷款总额。', 52006:'本次还款时间早于上一次。',
                52007:'还款时间不能晚于当前时间。'}
    for code, msg in messages.items():
        if re.search(r'\b' + str(code) + r'\b', raw):
            return msg, raw
    if re.search(r'\b547\b', raw):
        return ('数据库约束检查失败，请检查余额、金额或相关数据。' if operation == 'transfer'
                else '数据库约束检查失败，可能是超额还款。'), raw
    return '操作未能确认成功，请查看数据库错误。若连接中断，请先核对记录再重试。', raw


def business(config, operation, args):
    """仅在用户确认操作后调用；无论成功或失败均关闭连接。"""
    conn = None
    cursor = None
    stage = '连接数据库'
    confirmed = False
    try:
        conn = connect_db(config)
        cursor = conn.cursor()
        conn.timeout = 15
        stage = '执行存储过程'
        if operation == 'transfer':
            source, target, amount = args
            cursor.execute('''SET NOCOUNT ON;
                SET XACT_ABORT OFF;
                DECLARE @rc INT;
                EXEC @rc = PTransfer ?, ?, ?;
                SELECT @rc AS client_return_code;''', source, target, amount)
            rc = drain(cursor, 'client_return_code')
            if rc is None:
                return False, '未收到转账返回码，请先核对账户余额。', [], ''
            if rc != 0:
                msg = {-1:'账户不存在或余额为NULL。', -2:'转账金额无效。',
                       547:'余额或其他数据库约束检查失败。'}.get(rc, '转账存储过程返回错误。')
                return False, f'转账失败：{msg}（返回码 {rc}）', [], ''
            confirmed = True
            stage = '查询账户余额'
            cursor.execute('SELECT account_number, balance FROM account WHERE account_number IN (?, ?)', source, target)
            balances = {str(row[0]).strip().casefold(): row[1] for row in cursor.fetchall()}
            if source.casefold() not in balances or target.casefold() not in balances:
                raise RuntimeError('未查询到转账双方的完整账户记录。')
            rows = [('转出账号', source), ('转出账户余额（元）', money(balances[source.casefold()])),
                    ('转入账号', target), ('转入账户余额（元）', money(balances[target.casefold()])),
                    ('本次转账金额（元）', money(amount)), ('存储过程返回码', str(rc))]
            return True, '转账成功', rows, ''
        loan, amount = args
        cursor.execute('''SET NOCOUNT ON;
            DECLARE @rc INT;
            EXEC @rc = PRepayment ?, ?;
            SELECT @rc AS client_return_code;''', loan, amount)
        rc = drain(cursor, 'client_return_code')
        if rc is None:
            return False, '未收到还款返回码，请先核对还款记录。', [], ''
        if rc != 0:
            return False, f'还款失败（返回码 {rc}）', [], ''
        confirmed = True
        stage = '查询还款结果'
        cursor.execute('''SELECT l.amount, l.pay_remain, l.PayOver_Date,
            (SELECT ISNULL(SUM(p.payment_amount), 0) FROM payment p
             WHERE p.loan_number = l.loan_number)
            FROM loan l WHERE l.loan_number = ?''', loan)
        row = cursor.fetchone()
        if row is None:
            raise RuntimeError('未查询到该贷款。')
        original, remaining, over_date, total = row
        cursor.execute('''SELECT TOP 1 payment_number, payment_datetime
            FROM payment WHERE loan_number = ? ORDER BY payment_number DESC''', loan)
        last = cursor.fetchone()
        rows = [('贷款编号', loan), ('贷款总额（元）', money(original)),
                ('本次还款金额（元）', money(amount)), ('累计还款（元）', money(total)),
                ('剩余待还（元）', money(remaining)),
                ('还款状态', '待核对' if remaining is None else ('已还清' if remaining == 0 else '未还清')),
                ('还清日期', str(over_date) if over_date else '—'),
                ('最近还款时间', str(last[1]) if last else '—'), ('存储过程返回码', str(rc))]
        return True, '还款成功', rows, ''
    except Exception as exc:
        if confirmed:
            return True, f'业务已提交，但{stage}失败。请勿重复操作。', [], str(exc)
        if stage == '连接数据库':
            return False, '数据库连接失败，请检查服务器名称、身份验证及驱动。', [], str(exc)
        msg, raw = error_text(exc, operation)
        return False, msg, [], raw
    finally:
        if cursor is not None:
            try:
                cursor.close()
            except Exception:
                pass
        if conn is not None:
            conn.close()


class BankingApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title('银行业务管理系统')
        self.geometry('1100x700')
        self.minsize(940, 620)
        self.configure(bg=BG)
        self.config_db = {'server':'localhost', 'auth':'Windows 身份验证',
                          'user':'', 'password':'', 'trust':True}
        self.busy = False
        self.events = queue.Queue()
        self.controls = []
        self.forms = {}
        self.style_setup()
        self.build_ui()
        self.protocol('WM_DELETE_WINDOW', self.on_close)
        self.after(100, self.poll)

    def style_setup(self):
        s = ttk.Style(self)
        s.theme_use('clam')
        s.configure('.', font=(FONT, 10), foreground=TEXT)
        s.configure('TFrame', background=BG)
        s.configure('TLabel', background=BG, foreground=TEXT)
        s.configure('TEntry', padding=(12, 11), fieldbackground='white',
                    bordercolor=LINE, lightcolor=LINE, darkcolor=LINE, relief='flat')
        s.map('TEntry', bordercolor=[('focus', BLUE)], lightcolor=[('focus', BLUE)],
              darkcolor=[('focus', BLUE)], fieldbackground=[('disabled', '#F1F3F7')])
        s.configure('TButton', padding=(14, 9), borderwidth=1, background='white',
                    bordercolor=LINE, lightcolor=LINE, darkcolor=LINE, relief='flat')
        s.map('TButton', background=[('active', '#EFF3FA'), ('disabled', '#F1F3F7')])
        s.configure('Primary.TButton', background=BLUE, foreground='white',
                    bordercolor=BLUE, lightcolor=BLUE, darkcolor=BLUE, font=(FONT, 10, 'bold'))
        s.map('Primary.TButton', background=[('disabled','#A9B9E1'), ('active','#244EC4')],
              foreground=[('disabled','white'), ('active','white')])
        s.configure('Treeview', rowheight=32, font=(FONT, 10), background='white',
                    fieldbackground='white', foreground=TEXT, borderwidth=0, relief='flat')
        s.configure('Treeview.Heading', font=(FONT, 9, 'bold'), background='#F5F7FB',
                    foreground=MUTED, relief='flat', padding=(10, 7))
        s.map('Treeview', background=[('selected','#E4ECFF')], foreground=[('selected', TEXT)])

    def label(self, parent, text, size=10, color=TEXT, bg='white', bold=False, **kw):
        return tk.Label(parent, text=text, bg=bg, fg=color,
                        font=(FONT, size, 'bold' if bold else 'normal'), **kw)

    def build_ui(self):
        shell = tk.Frame(self, bg=BG)
        shell.pack(fill='both', expand=True)
        sidebar = tk.Frame(shell, bg=NAVY, width=214)
        sidebar.pack(side='left', fill='y')
        sidebar.pack_propagate(False)
        brand = tk.Frame(sidebar, bg=NAVY)
        brand.pack(fill='x', padx=21, pady=(29, 34))
        self.label(brand, 'B', 20, 'white', BLUE, True, width=2, pady=4).pack(side='left')
        names = tk.Frame(brand, bg=NAVY)
        names.pack(side='left', padx=10)
        self.label(names, '银行业务', 14, 'white', NAVY, True).pack(anchor='w')
        self.label(names, 'BANKING DESK', 8, '#A7B6CF', NAVY).pack(anchor='w')
        self.label(sidebar, '业务办理', 9, '#92A4BF', NAVY).pack(anchor='w', padx=24, pady=(0,10))
        self.nav = {}
        for key, caption in [('transfer','账户转账'), ('repay','贷款还款')]:
            btn = tk.Button(sidebar, text=caption, font=(FONT,11,'bold'), anchor='w',
                            padx=20, pady=13, bd=0, relief='flat', cursor='hand2',
                            bg=NAVY, fg='#C3CFE0', activebackground='#293D60', activeforeground='white',
                            command=lambda k=key:self.switch(k))
            btn.pack(fill='x', padx=12, pady=3)
            self.nav[key]=btn
        bottom = tk.Frame(sidebar,bg=NAVY)
        bottom.pack(side='bottom',fill='x',padx=20,pady=24)
        self.label(bottom,'数据库课程实验',10,'#D3DCEB',NAVY,True).pack(anchor='w')
        self.label(bottom,'SQL Server  /  bank',9,'#92A4BF',NAVY).pack(anchor='w',pady=(5,0))
        right = tk.Frame(shell,bg=BG)
        right.pack(side='left',fill='both',expand=True)
        header = tk.Frame(right,bg='white',highlightbackground=LINE,highlightthickness=1)
        header.pack(fill='x')
        self.label(header,'业务工作台',13,TEXT,'white',True).pack(side='left',padx=26,pady=17)
        self.settings_btn=ttk.Button(header,text='数据库设置',command=self.settings)
        self.settings_btn.pack(side='right',padx=23,pady=10)
        self.controls.append(self.settings_btn)
        self.content=tk.Frame(right,bg=BG)
        self.content.pack(fill='both',expand=True,padx=24,pady=(20,16))
        self.pages={}
        self.make_page('transfer','账户转账','将资金从一个账户转入另一个账户。',
                       [('source','转出账号','例如 ATESTX'),('target','转入账号','例如 ATESTY'),('amount','转账金额（元）','例如 100.00')])
        self.make_page('repay','贷款还款','支持一次或多次还款，自动记录还款时间。',
                       [('loan','贷款编号','例如 RP9007'),('amount','还款金额（元）','例如 300.00')])
        footer=tk.Frame(right,bg='white',highlightbackground=LINE,highlightthickness=1)
        footer.pack(fill='x',side='bottom')
        self.status=tk.StringVar(value='数据库已断开  ·  等待业务操作')
        self.status_dot=self.label(footer,'●',10,'#8592A5','white')
        self.status_dot.pack(side='left',padx=(24,6),pady=10)
        tk.Label(footer,textvariable=self.status,bg='white',fg=MUTED,font=(FONT,9)).pack(side='left')
        self.label(footer,'按需连接 / 操作后断开',9,MUTED,'white').pack(side='right',padx=24)
        self.switch('transfer')

    def switch(self,key):
        for k,page in self.pages.items():
            page.pack_forget()
            self.nav[k].configure(bg='#2D4268' if k==key else NAVY,fg='white' if k==key else '#C3CFE0')
        self.pages[key].pack(fill='both',expand=True)

    def make_page(self,key,title,hint,fields):
        page=tk.Frame(self.content,bg=BG)
        self.pages[key]=page
        self.label(page,title,24,TEXT,BG,True).pack(anchor='w')
        self.label(page,hint,10,MUTED,BG).pack(anchor='w',pady=(4,19))
        body=tk.Frame(page,bg=BG)
        body.pack(fill='both',expand=True)
        body.columnconfigure(0,weight=4,uniform='cards')
        body.columnconfigure(1,weight=5,uniform='cards')
        body.rowconfigure(0,weight=1)
        form=tk.Frame(body,bg='white',highlightbackground=LINE,highlightthickness=1,padx=21,pady=20)
        form.grid(row=0,column=0,sticky='nsew',padx=(0,8))
        self.label(form,'填写业务信息',14,TEXT,'white',True).pack(anchor='w')
        self.label(form,'带 * 的项目为必填项',9,MUTED).pack(anchor='w',pady=(4,17))
        variables={}
        for name,label,example in fields:
            self.label(form,label+' *',10,TEXT,'white',True).pack(anchor='w')
            var=tk.StringVar()
            entry=ttk.Entry(form,textvariable=var)
            entry.pack(fill='x',pady=(5,2))
            self.label(form,example,9,MUTED).pack(anchor='w',pady=(0,12))
            variables[name]=var
            self.controls.append(entry)
            entry.bind('<Return>',lambda e,k=key:self.submit(k))
        confirm=ttk.Button(form,text='确认转账' if key=='transfer' else '确认还款',style='Primary.TButton',command=lambda:self.submit(key))
        confirm.pack(fill='x',pady=(8,7))
        clear=ttk.Button(form,text='清空输入',command=lambda:self.clear(key))
        clear.pack(fill='x')
        self.controls.extend([confirm,clear])
        if key=='repay':
            self.label(form,'还款时间由系统自动记录。',9,MUTED,wraplength=245,justify='left').pack(anchor='w',pady=(14,0))
        results=tk.Frame(body,bg='white',highlightbackground=LINE,highlightthickness=1,padx=18,pady=20)
        results.grid(row=0,column=1,sticky='nsew',padx=(8,0))
        self.label(results,'办理结果',14,TEXT,'white',True).pack(anchor='w')
        self.label(results,'本次业务的数据库返回信息',9,MUTED).pack(anchor='w',pady=(4,14))
        result=tk.Label(results,text='等待操作',bg='#F3F6FC',fg=MUTED,font=(FONT,11,'bold'),anchor='w',justify='left',wraplength=320,padx=12,pady=12)
        result.pack(fill='x',pady=(0,14))
        table_frame=tk.Frame(results,bg='white')
        table_frame.pack(fill='both',expand=True)
        tree=ttk.Treeview(table_frame,columns=('item','value'),show='headings',height=8)
        tree.heading('item',text='项目',anchor='w')
        tree.heading('value',text='结果',anchor='w')
        tree.column('item',width=144,minwidth=110,anchor='w')
        tree.column('value',width=150,minwidth=90,anchor='w')
        scroll=ttk.Scrollbar(table_frame,orient='vertical',command=tree.yview)
        tree.configure(yscrollcommand=scroll.set)
        scroll.pack(side='right',fill='y')
        tree.pack(side='left',fill='both',expand=True)
        self.forms[key]=(variables,result,tree)
        self.label(results,'操作完成后，数据库连接将自动关闭。',9,MUTED).pack(anchor='w',pady=(10,0))

    def clear(self, key):
        variables, result, tree = self.forms[key]
        for var in variables.values():
            var.set('')
        result.configure(text='等待操作', fg=MUTED, bg='#F3F6FC')
        tree.delete(*tree.get_children())

    def settings(self):
        win = tk.Toplevel(self)
        win.title('数据库连接设置')
        win.transient(self)
        win.grab_set()
        win.resizable(False, False)
        frame = ttk.Frame(win, padding=20)
        frame.pack(fill='both')
        vals = {k:tk.StringVar(value=self.config_db[k]) for k in ('server','auth','user','password')}
        trust = tk.BooleanVar(value=self.config_db['trust'])
        ttk.Label(frame, text='服务器名称（与 SSMS 登录界面一致）').grid(row=0,column=0,columnspan=2,sticky='w')
        ttk.Entry(frame,textvariable=vals['server'],width=42).grid(row=1,column=0,columnspan=2,sticky='ew',pady=(3,10))
        ttk.Label(frame,text='数据库').grid(row=2,column=0,sticky='w')
        ttk.Label(frame,text='bank').grid(row=2,column=1,sticky='w')
        ttk.Label(frame,text='身份验证').grid(row=3,column=0,sticky='w',pady=6)
        combo = ttk.Combobox(frame,textvariable=vals['auth'],values=('Windows 身份验证','SQL Server 身份验证'),state='readonly',width=24)
        combo.grid(row=3,column=1,sticky='ew')
        ttk.Label(frame,text='用户名').grid(row=4,column=0,sticky='w')
        user = ttk.Entry(frame,textvariable=vals['user']); user.grid(row=4,column=1,sticky='ew',pady=4)
        ttk.Label(frame,text='密码').grid(row=5,column=0,sticky='w')
        password = ttk.Entry(frame,textvariable=vals['password'],show='*'); password.grid(row=5,column=1,sticky='ew',pady=4)
        def auth_changed(*_):
            state = 'disabled' if vals['auth'].get() == 'Windows 身份验证' else 'normal'
            user.configure(state=state); password.configure(state=state)
        combo.bind('<<ComboboxSelected>>',auth_changed); auth_changed()
        ttk.Checkbutton(frame,text='信任服务器证书（仅本地课程实验）',variable=trust).grid(row=6,column=0,columnspan=2,sticky='w',pady=7)
        ttk.Label(frame,text='保存设置不会连接数据库；密码仅保存在程序内存。',foreground=MUTED,wraplength=360).grid(row=7,column=0,columnspan=2,sticky='w')
        def save():
            cfg = {k:v.get() for k,v in vals.items()}
            cfg['server'] = cfg['server'].strip()
            if not cfg['server'] or (cfg['auth'] == 'SQL Server 身份验证' and not cfg['user'].strip()):
                messagebox.showwarning('输入提示','请填写服务器名称及所需登录信息。',parent=win); return
            cfg['trust'] = trust.get()
            if cfg['auth'] == 'Windows 身份验证':
                cfg['user'] = cfg['password'] = ''
            self.config_db = cfg
            win.destroy()
        ttk.Button(frame,text='取消',command=win.destroy).grid(row=8,column=0,sticky='e',pady=(12,0),padx=5)
        ttk.Button(frame,text='保存设置',style='Primary.TButton',command=save).grid(row=8,column=1,sticky='e',pady=(12,0))

    def submit(self, key):
        if self.busy:
            return
        v, result, tree = self.forms[key]
        try:
            amount = checked_amount(v['amount'].get())
            if key == 'transfer':
                a = checked_id(v['source'].get(),'转出账号')
                b = checked_id(v['target'].get(),'转入账号')
                if a.casefold() == b.casefold():
                    raise ValueError('转出账号和转入账号不能相同。')
                args = (a,b,amount)
                prompt = f'转出账号：{a}\n转入账号：{b}\n转账金额：{money(amount)} 元\n\n确认执行本次转账吗？'
            else:
                a = checked_id(v['loan'].get(),'贷款编号')
                args = (a,amount)
                prompt = f'贷款编号：{a}\n还款金额：{money(amount)} 元\n\n确认执行本次还款吗？'
        except ValueError as exc:
            messagebox.showwarning('输入提示',str(exc),parent=self)
            return
        if not messagebox.askyesno('业务确认',prompt,parent=self):
            return
        tree.delete(*tree.get_children())
        result.configure(text='正在执行，请勿重复操作…',fg=BLUE,bg='#EDF2FF')
        self.busy = True
        for control in self.controls:
            control.configure(state='disabled')
        self.status.set('数据库连接中  ·  正在办理业务…')
        self.status_dot.configure(fg=BLUE)
        config = dict(self.config_db)
        def worker():
            try:
                data = business(config,key,args)
            except Exception as exc:
                data = (False,'连接关闭或执行状态异常，请核对数据库后再重试。',[],str(exc))
            self.events.put((key,data))
        threading.Thread(target=worker,daemon=True).start()

    def poll(self):
        try:
            key, (ok, msg, rows, detail) = self.events.get_nowait()
        except queue.Empty:
            self.after(100,self.poll)
            return
        self.busy = False
        for control in self.controls:
            control.configure(state='normal')
        self.status.set('数据库已断开  ·  等待业务操作')
        self.status_dot.configure(fg='#8592A5')
        _, result, tree = self.forms[key]
        result.configure(text=msg,fg='#187346' if ok and not detail else '#a44d10' if ok else '#b3261e',
                         bg='#EAF7EF' if ok and not detail else '#FFF4E6' if ok else '#FFF0EF')
        for i, row in enumerate(rows):
            tree.insert('', 'end', values=row, tags=('even' if i%2==0 else 'odd',))
        tree.tag_configure('even',background='#f1f5f9')
        tree.tag_configure('odd',background='white')
        if detail:
            tree.insert('', 'end', values=('数据库详细信息',detail))
        if ok and not detail:
            messagebox.showinfo('操作成功',msg,parent=self)
        elif ok:
            messagebox.showwarning('结果提示',msg+'\n\n'+detail,parent=self)
        else:
            messagebox.showerror('操作失败',msg+ ('\n\n'+detail if detail else ''),parent=self)
        self.after(100,self.poll)

    def on_close(self):
        if self.busy:
            messagebox.showinfo('操作提示','当前业务尚未结束，请在连接关闭后退出。',parent=self)
        else:
            self.destroy()


if __name__ == '__main__':
    BankingApp().mainloop()
