

/**************bank数据库*******************/
--一、创建数据库
CREATE DATABASE bank
ON
PRIMARY
(
    NAME = bank_data,
    FILENAME = 'D:\sql_data\bank_data.mdf',
    SIZE = 100MB,
    MAXSIZE = 500MB,
    FILEGROWTH = 20MB
)
LOG ON
(
    NAME = bank_log,
    FILENAME = 'D:\sql_data\bank_log.ldf',
    SIZE = 50MB,
    MAXSIZE = 200MB,
    FILEGROWTH = 10MB
);
GO
USE bank
GO
--二、创建表
--1. branch表
CREATE TABLE branch
(
    branch_name VARCHAR(40) PRIMARY KEY,
    branch_city VARCHAR(40),
    assets NUMERIC(15, 2)
);
GO
--2. customer表
CREATE TABLE customer
(
    ID VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(50),
    customer_street VARCHAR(100),
    customer_city VARCHAR(40)
);
GO
--3. loan表
CREATE TABLE loan
(
    loan_number VARCHAR(15) PRIMARY KEY,
    branch_name VARCHAR(40),
    amount NUMERIC(15, 2),

    FOREIGN KEY (branch_name)
        REFERENCES branch(branch_name)
);
GO
--4. borrower表
CREATE TABLE borrower
(
    ID VARCHAR(10),
    loan_number VARCHAR(15),

    PRIMARY KEY (ID, loan_number),

    FOREIGN KEY (ID)
        REFERENCES customer(ID),

    FOREIGN KEY (loan_number)
        REFERENCES loan(loan_number)
);
GO
--5. account表
CREATE TABLE account
(
    account_number VARCHAR(15) PRIMARY KEY,
    branch_name VARCHAR(40),
    balance NUMERIC(15, 2),

    FOREIGN KEY (branch_name)
        REFERENCES branch(branch_name)
);
GO
--6. depositor表
CREATE TABLE depositor
(
    ID VARCHAR(10),
    account_number VARCHAR(15),

    PRIMARY KEY (ID, account_number),

    FOREIGN KEY (ID)
        REFERENCES customer(ID),

    FOREIGN KEY (account_number)
        REFERENCES account(account_number)
);
GO
--三、插入数据
--1. branch表
INSERT INTO branch (branch_name, branch_city, assets)
VALUES
('Downtown',     'Chicago',        9000000.00),
('Uptown',       'Chicago',        7500000.00),
('Westside',     'Chicago',        6300000.00),
('Riverside',    'Chicago',        8200000.00),
('Lakeview',     'Chicago',        5700000.00),
('Central',      'Chicago',       12000000.00),
('Northside',    'Chicago',        6800000.00),
('South Park',   'Chicago',        4900000.00),
('Chicago Loop', 'Chicago',       15000000.00),
('Harbor',       'Boston',         8800000.00),
('Boston Center','Boston',        10200000.00),
('NY Main',      'New York',      20000000.00),
('Seattle',      'Seattle',       11000000.00),
('Dallas',       'Dallas',         9700000.00),
('Houston',      'Houston',        8900000.00),
('SF Center',    'San Francisco', 16500000.00),
('LA Main',      'Los Angeles',   18000000.00),
('Bk Heights',   'Brooklyn',  5700000.00),
('Williamsburg', 'Brooklyn', 10500000.00),
('Park Slope',   'Brooklyn',  7800000.00),
('Queens Plaza', 'Queens',    6500000.00),
('Miami Center', 'Miami',    13200000.00),
('Albany',       'Albany',    4300000.00),
('Phoenix',      'Phoenix',        7200000.00);
GO
--2. customer表
INSERT INTO customer
    (ID, customer_name, customer_street, customer_city)
VALUES
('C001', 'Alice Johnson',    '12 Oak Street',      'Chicago'),
('C002', 'Brian Smith',      '45 Lake Road',       'Chicago'),
('C003', 'Chloe Davis',      '18 Pine Avenue',     'Chicago'),
('C004', 'Daniel Wilson',    '72 Market Street',   'Boston'),
('C005', 'Emma Brown',       '9 River Road',       'Chicago'),
('C006', 'Frank Miller',     '33 Hill Street',     'Chicago'),
('C007', 'Grace Taylor',     '104 Maple Drive',    'Chicago'),
('C008', 'Henry Anderson',   '21 Cedar Lane',      'New York'),
('C009', 'Isabella Thomas',  '88 Park Avenue',     'Chicago'),
('C010', 'Jack Jackson',     '17 King Street',     'Seattle'),
('C011', 'Karen White',      '60 Sunset Boulevard','Dallas'),
('C012', 'Liam Harris',      '5 Forest Road',      'Houston'),
('C013', 'Mia Martin',       '26 Church Street',   'Chicago'),
('C014', 'Noah Thompson',    '91 Main Street',     'Boston'),
('C015', 'Olivia Garcia',    '14 Willow Way',      'Los Angeles'),
('C016', 'Peter Martinez',   '39 Elm Street',      'San Francisco'),
('C017', 'Quinn Robinson',   '7 Cherry Court',     'Chicago'),
('C018', 'Rachel Clark',     '55 Ocean Drive',     'New York'),
('C019', 'Samuel Lewis',     '63 Spring Street',   'Phoenix'),
('C020', 'Tina Lee',         '29 College Road',    'Chicago'),
('C021', 'Uma Walker',       '44 Birch Road',      'Boston'),
('C022', 'Victor Hall',      '81 Bridge Street',   'Chicago'),
('C023', 'Wendy Allen',      '16 Garden Lane',     'Seattle'),
('C024', 'Xavier Young',     '28 Mill Road',       'Dallas'),
('C025', 'Yvonne King',      '74 Pearl Street',    'Houston'),
('C026', 'Zachary Wright',   '3 Highland Avenue',  'Chicago'),
('C027', 'Amy Scott',        '58 Meadow Lane',     'Los Angeles'),
('C028', 'Ben Green',        '90 Walnut Street',   'New York'),
('C029', 'Carla Baker',      '22 Spruce Street',   'San Francisco'),
('C031', 'Nora Brooks',    '10 Fulton St',    'Brooklyn'),
('C032', 'Oliver Reed',    '22 Berry St',     'Brooklyn'),
('C033', 'Paige Cooper',   '8 Union St',      'Brooklyn'),
('C034', 'Ryan Kelly',     '51 Dean St',      'Brooklyn'),
('C035', 'Sophia Flores',  '40 Pearl St',     'Queens'),
('C036', 'Thomas Ward',    '6 Grove St',      'Brooklyn'),
('C037', 'Violet Chen',    '90 Beacon St',    'Boston'),
('C038', 'William Perez',  '11 River St',     'Miami'),
('C039', 'Zoe Turner',     '15 Elm St',       'Chicago'),
('C040', 'Ethan Foster',   '3 Hope St',       'Brooklyn'),
('C041', 'Lily Bennett',   '100 Bedford Ave', 'Brooklyn'),
('C042', 'Mason Price',    '100 Bedford Ave', 'Brooklyn'),
('C043', 'Ava Morris',     '23 Bedford Ave',  'Brooklyn'),
('C044', 'Lucas Evans',    '4 North St',      'Albany'),
('C045', 'Ella Collins',   '27 South St',     'Chicago'),
('C046', 'Ruby Bell',      '9 Garden St',     'Miami'),
('C047', 'Neil Howard',    '30 Lake St',      'Boston'),
('12345', 'Jordan Blake',  '100 Bedford Ave', 'Brooklyn'),
('C030', 'David Adams',      '11 Broadway',        'Chicago');
GO
--3. loan表
INSERT INTO loan (loan_number, branch_name, amount)
VALUES
('L1001', 'Downtown',      15000.00),
('L1002', 'Downtown',       9500.00),
('L1003', 'Downtown',     125000.00),
('L1004', 'Downtown',       8000.00),
('L1005', 'Uptown',       20000.00),
('L1006', 'Uptown',        5000.00),
('L1007', 'Uptown',       10000.00),
('L1008', 'Uptown',       35000.00),
('L1009', 'Westside',     17500.00),
('L1010', 'Riverside',     7200.00),
('L1011', 'Lakeview',     42000.00),
('L1012', 'Central',       6000.00),
('L1013', 'Northside',    22000.00),
('L1014', 'South Park',    9900.00),
('L1015', 'Chicago Loop',250000.00),
('L1016', 'Harbor',       18000.00),
('L1017', 'Boston Center', 6500.00),
('L1018', 'NY Main',      78000.00),
('L1019', 'Seattle',      12000.00),
('L1020', 'Dallas',        8900.00),
('L1021', 'Houston',      54000.00),
('L1022', 'SF Center',    15000.00),
('L1023', 'LA Main',       3000.00),
('L1024', 'Phoenix',      13000.00),
('L1025', 'Uptown',        6100.00),
('L1026', 'Downtown',     10000.00),
('L1027', 'Westside',     11500.00),
('L1028', 'Boston Center',50000.00),
('L1029', 'Chicago Loop',  9500.00),
('L1031', 'Bk Heights',      11000.00),
('L1032', 'Williamsburg',    38000.00),
('L1033', 'Park Slope',       2500.00),
('L1034', 'Queens Plaza',    27500.00),
('L1035', 'Miami Center',   150000.00),
('L1036', 'Albany',           9000.00),
('L1037', 'Bk Heights',      65000.00),
('L1038', 'Williamsburg',     1800.00),
('L1039', 'Park Slope',      72000.00),
('L1040', 'Central',        200000.00),
('L1041', 'Miami Center',     6000.00),
('L1042', 'Queens Plaza',    10500.00),
('L1043', 'Bk Heights',      21000.00),
('L1044', 'Park Slope',      14000.00),
('L1045', 'Chicago Loop',    92000.00),
('L1046', 'NY Main',         35000.00),
('L1030', 'NY Main',      22000.00);
GO
--4. account表
INSERT INTO account (account_number, branch_name, balance)
VALUES
('A1001', 'Downtown',       9000.00),
('A1002', 'Downtown',       3500.00),
('A1003', 'Downtown',       7200.00),
('A1004', 'Westside',       6000.00),
('A1005', 'Uptown',         8500.00),
('A1006', 'Uptown',         6001.00),
('A1007', 'Uptown',        16000.00),
('A1008', 'Uptown',         6000.00),
('A1009', 'Central',       12500.00),
('A1010', 'Central',        2500.00),
('A1011', 'Lakeview',       7800.00),
('A1012', 'Uptown',         9000.00),
('A1013', 'Riverside',      4500.00),
('A1014', 'Riverside',     23000.00),
('A1015', 'Northside',      6100.00),
('A1016', 'South Park',     5900.00),
('A1017', 'Chicago Loop', 100000.00),
('A1018', 'Harbor',         3000.00),
('A1019', 'Westside',       9500.00),
('A1020', 'Downtown',      20000.00),
('A1021', 'Uptown',         7200.00),
('A1022', 'Boston Center',  6200.00),
('A1023', 'NY Main',        5400.00),
('A1024', 'Seattle',       12000.00),
('A1025', 'Dallas',         6500.00),
('A1026', 'LA Main',        5000.00),
('A1027', 'Houston',       10000.00),
('A1028', 'SF Center',      6800.00),
('A1029', 'Chicago Loop',   6001.00),
('A1031', 'Bk Heights',      12000.00),
('A1032', 'Williamsburg',     6000.00),
('A1033', 'Park Slope',       4500.00),
('A1034', 'Bk Heights',       9000.00),
('A1035', 'Williamsburg',      500.00),
('A1036', 'Park Slope',      17000.00),
('A1037', 'Bk Heights',       5800.00),
('A1038', 'Park Slope',       9900.00),
('A1039', 'Williamsburg',     2000.00),
('A1040', 'Queens Plaza',     6500.00),
('A1041', 'Boston Center',   14000.00),
('A1042', 'Williamsburg',     7000.00),
('A1043', 'Bk Heights',       7200.00),
('A1044', 'Downtown',         4500.00),
('A1045', 'Park Slope',      11000.00),
('A1046', 'Miami Center',     9500.00),
('A1047', 'Albany',           3700.00),
('A1048', 'Central',          6200.00),
('A1049', 'Bk Heights',      21000.00),
('A1050', 'Park Slope',       1500.00),
('A1051', 'Williamsburg',     8800.00),
('A1052', 'Queens Plaza',     2800.00),
('A1053', 'Miami Center',    12300.00),
('A1030', 'Uptown',         4000.00);
GO
--5. borrower表
INSERT INTO borrower (ID, loan_number)
VALUES
('C001', 'L1001'),
('C002', 'L1001'),
('C003', 'L1002'),
('C004', 'L1003'),
('C005', 'L1004'),
('C006', 'L1005'),
('C007', 'L1005'),
('C008', 'L1006'),
('C009', 'L1007'),
('C010', 'L1008'),
('C011', 'L1009'),
('C012', 'L1010'),
('C013', 'L1011'),
('C014', 'L1012'),
('C015', 'L1013'),
('C016', 'L1014'),
('C017', 'L1015'),
('C018', 'L1016'),
('C019', 'L1017'),
('C020', 'L1018'),
('C021', 'L1019'),
('C022', 'L1020'),
('C023', 'L1021'),
('C024', 'L1022'),
('C025', 'L1023'),
('C026', 'L1024'),
('C027', 'L1025'),
('C028', 'L1026'),
('C029', 'L1027'),
('C030', 'L1028'),
('C001', 'L1029'),
('C003', 'L1030'),
('C004', 'L1011'),
('C006', 'L1012'),
('C010', 'L1015'),
('C012', 'L1020'),
('C015', 'L1025'),
('C020', 'L1028'),
('C025', 'L1003'),
('C033', 'L1031'),
('C034', 'L1031'),
('C034', 'L1032'),
('C040', 'L1033'),
('C035', 'L1034'),
('C038', 'L1035'),
('C044', 'L1036'),
('C037', 'L1037'),
('C041', 'L1038'),
('12345', 'L1039'),
('C042', 'L1040'),
('C043', 'L1041'),
('C045', 'L1042'),
('C004', 'L1043'),
('C020', 'L1044'),
('C040', 'L1045'),
('C036', 'L1046'),
('C030', 'L1005');
GO
--6. depositor表
INSERT INTO depositor (ID, account_number)
VALUES
('C001', 'A1001'),
('C002', 'A1001'),
('C003', 'A1002'),
('C004', 'A1003'),
('C005', 'A1004'),
('C006', 'A1005'),
('C007', 'A1006'),
('C008', 'A1007'),
('C009', 'A1008'),
('C010', 'A1009'),
('C011', 'A1010'),
('C012', 'A1011'),
('C013', 'A1012'),
('C014', 'A1013'),
('C015', 'A1014'),
('C016', 'A1015'),
('C017', 'A1016'),
('C018', 'A1017'),
('C019', 'A1018'),
('C020', 'A1019'),
('C021', 'A1020'),
('C022', 'A1021'),
('C023', 'A1022'),
('C024', 'A1023'),
('C025', 'A1024'),
('C026', 'A1025'),
('C027', 'A1026'),
('C028', 'A1027'),
('C029', 'A1028'),
('C030', 'A1029'),
('C001', 'A1005'),
('C003', 'A1007'),
('C006', 'A1012'),
('C010', 'A1020'),
('C012', 'A1021'),
('C015', 'A1029'),
('C020', 'A1030'),
('C025', 'A1003'),
('C030', 'A1017'),
('C014', 'A1007'),
('C031', 'A1031'),
('C031', 'A1032'),
('C031', 'A1033'),
('C032', 'A1035'),
('C032', 'A1036'),
('C033', 'A1037'),
('C033', 'A1038'),
('C034', 'A1039'),
('C035', 'A1040'),
('C037', 'A1041'),
('12345', 'A1042'),
('C041', 'A1043'),
('C039', 'A1044'),
('C042', 'A1045'),
('C038', 'A1046'),
('C044', 'A1047'),
('C045', 'A1048'),
('C043', 'A1051'),
('C035', 'A1052'),
('C038', 'A1053'),
('C001', 'A1049'),
('C010', 'A1050'),
('C022', 'A1009');
GO
--四、查询
/*3.8(a) 查找有账户但没有贷款的客户ID*/
--方法1：
SELECT ID
FROM depositor
EXCEPT
SELECT ID
FROM borrower;

--方法2;
SELECT DISTINCT ID
FROM depositor
WHERE ID NOT IN (
    SELECT ID
    FROM borrower
);

--方法3：
SELECT DISTINCT d.ID
FROM depositor AS d
WHERE NOT EXISTS (
    SELECT *
    FROM borrower AS b
    WHERE b.ID = d.ID
);

/*3.8(b) 查找与客户12345住在同一条街、同一城市的客户ID*/
--方法1：
SELECT c1.ID
FROM customer AS c1, customer AS c2
WHERE c1.customer_street = c2.customer_street
  AND c1.customer_city = c2.customer_city
  AND c2.ID = '12345';

--方法2：
SELECT ID
FROM customer
WHERE customer_street IN (
    SELECT customer_street
    FROM customer
    WHERE ID = '12345'
)
AND customer_city IN (
    SELECT customer_city
    FROM customer
    WHERE ID = '12345'
);

--方法3：
SELECT c1.ID
FROM customer AS c1
WHERE EXISTS (
    SELECT *
    FROM customer AS c2
    WHERE c2.ID = '12345'
      AND c1.customer_street = c2.customer_street
      AND c1.customer_city = c2.customer_city
);


/*3.8(c) 查找至少有一位居住在Harrison的客户拥有账户的支行名称*/
--方法1：
SELECT DISTINCT b.branch_name
FROM branch AS b, account AS a, depositor AS d, customer AS c
WHERE b.branch_name = a.branch_name
  AND a.account_number = d.account_number
  AND d.ID = c.ID
  AND c.customer_city = 'Harrison';

--方法2：
SELECT DISTINCT branch_name
FROM account
WHERE account_number IN (
    SELECT account_number
    FROM depositor
    WHERE ID IN (
        SELECT ID
        FROM customer
        WHERE customer_city = 'Harrison'
    )
);


/*3.15(a) 查找在Brooklyn的每个支行都拥有账户的客户*/
--方法1：
SELECT c.ID, c.customer_name
FROM customer AS c
WHERE NOT EXISTS (
    SELECT *
    FROM branch AS b
    WHERE b.branch_city = 'Brooklyn'
      AND NOT EXISTS (
          SELECT *
          FROM depositor AS d, account AS a
          WHERE d.ID = c.ID
            AND d.account_number = a.account_number
            AND a.branch_name = b.branch_name
      )
);

--方法2：
SELECT c.ID, c.customer_name
FROM customer AS c
WHERE NOT EXISTS (
    SELECT branch_name
    FROM branch
    WHERE branch_city = 'Brooklyn'

    EXCEPT

    SELECT a.branch_name
    FROM account AS a
    JOIN depositor AS d
        ON a.account_number = d.account_number
    WHERE d.ID = c.ID
);

/*3.15(b) 查找银行所有贷款金额的总和*/
SELECT SUM(amount) AS total_loan_amount
FROM loan;

/*3.15(c) 查找资产大于至少一个Brooklyn支行资产的支行名称*/
--方法1：
SELECT branch_name
FROM branch
WHERE assets > ANY (
    SELECT assets
    FROM branch
    WHERE branch_city = 'Brooklyn'
);

--方法2：
SELECT branch_name
FROM branch
WHERE assets > (
    SELECT MIN(assets)
    FROM branch
    WHERE branch_city = 'Brooklyn'
);


-- 五、老师提供的转账存储过程：问题解答、移植及测试
/****************************
1、创建 转账存储过程
*****************************/
USE bank;
GO
--account表在创建表阶段已经创建，这里不重复写。
-- 本代码中原本插入的account 表没有任何约束。为了符合转账过程合理性，这里添加balance>=0的约束
-- 同时为了测试NULL的几种情况，仍然允许balance为NULL。
IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE parent_object_id = OBJECT_ID(N'account')
      AND name = N'CK_account_balance_nonnegative'
)
BEGIN
    ALTER TABLE account
    ADD CONSTRAINT CK_account_balance_nonnegative
        CHECK (balance >= 0);
END;
GO
--因为account引用branch中的branch名，所以这里插入老师给的account数据会触发外码约束。
--于是后续测试采用以下基于已经插入的数据的专设数据。
IF NOT EXISTS (SELECT 1 FROM account WHERE account_number = 'ATESTX')
    INSERT INTO account(account_number, branch_name, balance)
    VALUES ('ATESTX', 'Downtown', 1000.00);
ELSE
    UPDATE account SET balance = 1000.00 WHERE account_number = 'ATESTX';

IF NOT EXISTS (SELECT 1 FROM account WHERE account_number = 'ATESTY')
    INSERT INTO account(account_number, branch_name, balance)
    VALUES ('ATESTY', 'Downtown', 500.00);
ELSE
    UPDATE account SET balance = 500.00 WHERE account_number = 'ATESTY';
--余额为NULL的账户ATESTN：
IF NOT EXISTS (SELECT 1 FROM account WHERE account_number = 'ATESTN')
    INSERT INTO account(account_number, branch_name, balance)
    VALUES ('ATESTN', 'Downtown', NULL);
ELSE
    UPDATE account SET balance = NULL WHERE account_number = 'ATESTN';
GO

--删除同名存储过程，方便开发中调试存储过程程序
IF OBJECT_ID(N'PTransfer', N'P') IS NOT NULL
    DROP PROCEDURE PTransfer;
GO

CREATE PROCEDURE PTransfer
    @account_x_out VARCHAR(30),  -- 转出账号 X
    @account_y_in VARCHAR(30),  -- 转入账号 Y
    @amount_k NUMERIC(15,2)     -- 转账金额
AS
BEGIN
--问题1：注释掉下句代码的存储过程，分别用空记录(不存在的账号参与转账)和balance为空值的记录进行转账测试，会发现什么问题？
/**答：会出现“过程返回成功，但转账实际上只完成了一半”的问题。
1）转出账号 X 不存在、转入账号 Y 存在：Y 的余额增加，钱凭空产生。
2）转入账号 Y 不存在、转出账号 X 存在： X 的余额减少并提交，钱凭空消失。
3）X 或 Y 的 balance 为 NULL：另一方却正常增减，同样造成转账不完整。
**/
--问题2：转账过程中的两个账户不能出现空记录或余额为空值。为什么？
/**答：如果账号不存在，UPDATE 只影响 0 行，不会因为“没有找到记录”而产生 SQL 错误；
如果余额为 NULL，算术运算结果仍为 NULL。此时仅依靠 @@ERROR 无法判断转账是否完整，可能出现一方增加、另一方未减少，或一方减少、另一方未增加的情况。
**/
		/*IF  (SELECT balance 
			 FROM account 
			 WHERE account_number = @account_x_out) IS NULL
			OR
			(SELECT balance 
			 FROM account 
			 WHERE account_number = @account_y_in) IS NULL
			RETURN -1;
		*/

     -- 检查两个账号是否存在，且余额是否为非空值
    IF (SELECT balance
        FROM account
        WHERE account_number = @account_x_out) IS NULL
       OR
       (SELECT balance
        FROM account
        WHERE account_number = @account_y_in) IS NULL
        RETURN -1;
        --转账金额为NULL或负数返回-2
    IF @amount_k IS NULL OR @amount_k <= 0
        RETURN -2;

    DECLARE @ErrorVar INT;

    BEGIN TRANSACTION;

        -- **********y账号加上k元***********
        UPDATE account
        SET balance = balance + @amount_k
        WHERE account_number = @account_y_in;

        SELECT @ErrorVar = @@ERROR;
        IF @ErrorVar <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN @ErrorVar;
        END;

        --**********X账号减去k元***********
        UPDATE account
        SET balance = balance - @amount_k
        WHERE account_number = @account_x_out;

        SELECT @ErrorVar = @@ERROR;
        IF @ErrorVar <> 0
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN @ErrorVar;
        END;
   --**********提交事务***********
    COMMIT TRANSACTION;
    RETURN 0;
END;
GO

/****************************
2、测试 转账存储过程
*****************************/
--转账前X1000,Y500
-- 测试1：正常转账 100 元，结果： ATESTX=900，ATESTY=600，返回值为 0。
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');

DECLARE @transfer_ret1 INT;
EXEC @transfer_ret1 = PTransfer 'ATESTX', 'ATESTY', 100.00;
SELECT @transfer_ret1
IF @transfer_ret1 = 0
	SELECT '转账成功。'
ELSE 
	SELECT '转账失败！';
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');


-- 测试2：转出账号余额不足。
-- 结果：第二次 UPDATE 违反余额非负约束，整个事务回滚，显示报错，查询两个余额保持 900 和 600。
DECLARE @transfer_ret2 INT;
EXEC @transfer_ret2 = PTransfer 'ATESTX', 'ATESTY', 2000.00;
SELECT @transfer_ret2;
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');


-- 测试3：转出不存在的账号。
--结果：返回 -1，转账失败，账户余额不发生变化。
--注释掉前置条件：Y多100，X不变，不报错。
DECLARE @transfer_ret3 INT;
EXEC @transfer_ret3 = PTransfer 'NO_SUCH_ACCOUNT', 'ATESTY', 100.00;
SELECT @transfer_ret3;
IF @transfer_ret3 = 0
	SELECT '转账成功。'
ELSE 
	SELECT '转账失败！';
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');


-- 测试4：转入不存在的账号。
--结果：返回 -1，转账失败，账户余额不发生变化。
--注释掉前置条件：X少100，Y不变，不报错。
DECLARE @transfer_ret4 INT;
EXEC @transfer_ret4 = PTransfer 'ATESTX', 'NO_SUCH_ACCOUNT', 100.00;
SELECT @transfer_ret4;
IF @transfer_ret4 = 0
	SELECT '转账成功。'
ELSE 
	SELECT '转账失败！';
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');


--测试5：ATESTN余额为NULL。
--结果：返回-1，账户余额不发生变化。
--注释掉前置条件：Y多100，N还是NULL，不报错。
DECLARE @transfer_ret5 INT;
EXEC @transfer_ret5 = PTransfer 'ATESTN', 'ATESTY', 100.00;
SELECT @transfer_ret5;
IF @transfer_ret5 = 0
	SELECT '转账成功。'
ELSE 
	SELECT '转账失败！';
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');


--测试6：转账金额为NULL
--结果：返回-2（自己设置的转账金额为NULL返回-2），转账失败，账户金额不变。
--注释掉前置条件：X,Y变成余额都变成NULL。
DECLARE @transfer_ret6 INT;
EXEC @transfer_ret6 = PTransfer 'ATESTX', 'ATESTY', NULL;
SELECT @transfer_ret6;
IF @transfer_ret6 = 0
	SELECT '转账成功。'
ELSE 
	SELECT '转账失败！';
SELECT account_number, balance
FROM account
WHERE account_number IN ('ATESTX', 'ATESTY');



-- 六、创建还款存储过程
USE bank;
GO

-------1. 在 loan 表中增加还款完成日期，剩余还款金额属性。----
--增加还款完成日期
IF COL_LENGTH(N'loan', N'PayOver_Date') IS NULL
BEGIN
    ALTER TABLE loan
    ADD PayOver_Date DATE NULL;
END;
GO

--增加剩余待还金额属性
IF COL_LENGTH(N'loan', N'pay_remain') IS NULL
BEGIN
    ALTER TABLE loan
    ADD pay_remain NUMERIC(15,2) CHECK(pay_remain >= 0);
END;
GO


------2. 建立还款明细表：同一笔贷款可以对应多条还款记录。---------
IF OBJECT_ID(N'payment', N'U') IS NULL
BEGIN
    CREATE TABLE payment
    (
        payment_number BIGINT IDENTITY(1,1) NOT NULL,
        loan_number VARCHAR(15) NOT NULL,
        payment_amount NUMERIC(15,2)CHECK (payment_amount > 0) NOT NULL,
        payment_datetime DATETIME NOT NULL,
        PRIMARY KEY(loan_number, payment_number),
        FOREIGN KEY(loan_number) REFERENCES loan(loan_number)
    );
END;
GO


---------3.创建还款触发器----------------
-- 先初始化剩余待还金额
UPDATE loan
SET pay_remain = amount -
(
    SELECT ISNULL(SUM(payment_amount), 0)
    FROM payment
    WHERE payment.loan_number = loan.loan_number
);
GO

IF OBJECT_ID(N'pay_remaining', N'TR') IS NOT NULL
    DROP TRIGGER pay_remaining;
GO

CREATE TRIGGER pay_remaining
ON payment
AFTER INSERT
AS
   BEGIN TRY

        -- 剩余待还金额 = 原始贷款金额 - 累计还款金额
        UPDATE loan
        SET pay_remain = amount -
        (
            SELECT ISNULL(SUM(payment_amount), 0)
            FROM payment
            WHERE payment.loan_number = loan.loan_number
        )
        WHERE loan_number IN
        (
            SELECT loan_number
            FROM inserted
        );
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0--判断事务状态
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
GO

--------4. 创建还款存储过程 PRepayment-------------------
IF OBJECT_ID(N'PRepayment', N'P') IS NOT NULL
    DROP PROCEDURE PRepayment;
GO

CREATE PROCEDURE PRepayment
    @loan_number VARCHAR(15),               -- 贷款编号
    @payment_amount NUMERIC(15,2)           -- 本次还款金额
AS
BEGIN
    ---声明变量
    DECLARE @payment_datetime DATETIME = GETDATE();
    DECLARE @loan_amount NUMERIC(15,2);
    DECLARE @old_pay_over_date DATE;
    DECLARE @total_repaid NUMERIC(18,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @loan_amount = amount,
            @old_pay_over_date = PayOver_Date
        FROM loan WITH (UPDLOCK, HOLDLOCK)--加锁，锁定当前贷款记录，避免同一笔贷款并发还款时数据不一致。
        WHERE loan_number = @loan_number;
        -----------------------前置检查：（ai介绍的抛异常机制，方便提示）--------------
       IF @@ROWCOUNT = 0--查询不存在
        BEGIN
            ;THROW 52002, N'该贷款编号不存在。', 1;
        END;
       
       IF @payment_amount IS NULL OR @payment_amount <= 0--还款金额不能为空或负
         BEGIN
            ;THROW 52001, N'还款金额必须大于0。', 1;
         END;

        IF @loan_amount IS NULL OR @loan_amount <= 0--金额为空，负，0（因为在建loan表时没有对amount添加约束，因此在这里补充这一项检查，以符合逻辑）
        BEGIN
            ;THROW 52003, N'该贷款的贷款金额为空或无效，不能办理还款。', 1;
        END;

        IF @old_pay_over_date IS NOT NULL--已经还清
        BEGIN
            ;THROW 52004, N'该笔贷款已经还清，不能继续还款。', 1;
        END;

        -- 记录本次还款明细；每调用一次，就新增一条还款记录。
        INSERT INTO payment
            (loan_number, payment_amount, payment_datetime)
        VALUES
            (@loan_number, @payment_amount, @payment_datetime);

        -- 计算贷款从开始到现在为止的累计还款金额。
        SELECT @total_repaid = SUM(payment_amount)
        FROM payment
        WHERE loan_number = @loan_number;

        -- 累计还款金额＝loan.amount，说明贷款已还清。
        IF @total_repaid = @loan_amount
        BEGIN
            UPDATE loan
            SET PayOver_Date = CONVERT(DATE, @payment_datetime)--把DATETIME类型转换为DATE（不含时分秒）
            WHERE loan_number = @loan_number;
        END;
        --大于还款金额，抛异常
        IF @total_repaid > @loan_amount
        BEGIN
          ;THROW 52005, N'累计还款金额超过贷款总额！', 1;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO


--七、调用还款过程测试

USE bank;
GO

--因为前期已经给数据库插入了部分数据，为了避免插入数据时的各种约束，重复
--借助ai设计了专门用于测试的数据，并进行初始化
INSERT INTO loan (loan_number, branch_name, amount)
SELECT v.loan_number, 'Downtown', v.amount
FROM
(
    VALUES
        ('RP9001', CAST(1000.00 AS NUMERIC(15,2))),
        ('RP9002', CAST(2000.00 AS NUMERIC(15,2))),
        ('RP9003', CAST(3000.00 AS NUMERIC(15,2))),
        ('RP9004', CAST(4000.00 AS NUMERIC(15,2))),
        ('RP9005', CAST(5000.00 AS NUMERIC(15,2))),
        ('RP9006', CAST(6000.00 AS NUMERIC(15,2))),
        ('RP9007', CAST(7000.00 AS NUMERIC(15,2))),
        ('RP9008', CAST(8000.00 AS NUMERIC(15,2))),
        ('RP9009', CAST(9000.00 AS NUMERIC(15,2))),
        ('RP9010', CAST(10000.00 AS NUMERIC(15,2)))
) AS v(loan_number, amount)
WHERE NOT EXISTS
(
    SELECT 1
    FROM loan AS l
    WHERE l.loan_number = v.loan_number
);
GO

DELETE FROM payment
WHERE loan_number IN
(
    'RP9001','RP9002','RP9003','RP9004','RP9005',
    'RP9006','RP9007','RP9008','RP9009','RP9010'
);

UPDATE loan
SET PayOver_Date = NULL, pay_remain = amount
WHERE loan_number IN
(
    'RP9001','RP9002','RP9003','RP9004','RP9005',
    'RP9006','RP9007','RP9008','RP9009','RP9010'
);
GO
--------------测试代码-----------------------
-- 测试1：贷款编号不存在
EXEC PRepayment 'NOTEXIST', 100.00;

-- 测试2：还款金额为空
EXEC PRepayment 'RP9010', NULL;

-- 测试3：还款金额为0
EXEC PRepayment 'RP9010', 0;

-- 测试4：还款金额为负数
EXEC PRepayment 'RP9010', -500.00;

--测试5： RP9001：已经还清的贷款再次还款
EXEC PRepayment 'RP9001', 300.00; -- 第1次：累计300，未还清
EXEC PRepayment 'RP9001', 300.00; -- 第2次：累计600，未还清
EXEC PRepayment 'RP9001', 400.00; -- 第3次：累计1000，已还清
EXEC PRepayment 'RP9001', 100.00;--已还清再还

-- 测试6：RP9002：分两次还款。
EXEC PRepayment 'RP9002', 500.00; -- 第1次：未还清
EXEC PRepayment 'RP9002', 1500.00; -- 第2次：已还清

-- 测试7：RP9003：分三次还款。
EXEC PRepayment 'RP9003', 1000.00; -- 第1次：未还清
EXEC PRepayment 'RP9003', 1000.00; -- 第2次：未还清
EXEC PRepayment 'RP9003', 1000.00; -- 第3次：已还清

-- 测试8：RP9004：分两次还款。
EXEC PRepayment 'RP9004', 1500.00; -- 第1次：未还清
EXEC PRepayment 'RP9004', 2500.00; -- 第2次：已还清

-- 测试9：RP9005：分两次还款，第二次超额还款。
EXEC PRepayment 'RP9005', 2000.00; -- 第1次：未还清
EXEC PRepayment 'RP9005', 8000.00; -- 第2次：超额还

-- 测试10：RP9006：一次还款。
EXEC PRepayment 'RP9006', 6000.00; -- 第1次：已还清

-- 测试11：RP9007：只还一笔，未还清。
EXEC PRepayment 'RP9007', 3000.00; -- 第1次：未还清

-- 测试12：RP9008：尚未还款。

-- 测试13：RP9009：尚未还款，用于前端测试。

-- 测试14：RP9010：分两次还款，第二次还负值。
EXEC PRepayment 'RP9010', 4500.00; -- 第1次：未还清
EXEC PRepayment 'RP9010', -5500.00; -- 第2次：异常，回滚


-- 查看每一项贷款的累计还款金额。
SELECT loan_number,
       SUM(payment_amount) AS cumulative_repaid
FROM payment
WHERE loan_number IN
(
    'RP9001','RP9002','RP9003','RP9004','RP9005',
    'RP9006','RP9007','RP9008','RP9009','RP9010'
)
GROUP BY loan_number
ORDER BY loan_number;

--检查还款结果，以及还清的日期
SELECT loan_number, amount, pay_remain, PayOver_Date
FROM loan
WHERE loan_number LIKE 'RP90%'
ORDER BY loan_number;


-- 查看还款过程并未修改amount,只有还清的贷款才有payover_date
SELECT loan_number, amount, PayOver_Date
FROM loan
WHERE loan_number LIKE 'RP90%'
