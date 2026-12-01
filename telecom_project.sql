--  TELECOM MANAGEMENT SYSTEM  |  SQL PROJECT (MySQL 8.0)
-- ============================================================
SELECT VERSION() AS mysql_version, USER() AS logged_in_user;

-- ============================================================
DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;
SHOW DATABASES;

-- ============================================================
CREATE TABLE plans (
    plan_id        INT PRIMARY KEY AUTO_INCREMENT,
    plan_name      VARCHAR(50)  NOT NULL UNIQUE,
    price          DECIMAL(8,2) NOT NULL CHECK (price > 0),
    data_limit_gb  DECIMAL(5,2) NOT NULL,
    rate_per_gb    DECIMAL(6,2) NOT NULL DEFAULT 20.00
);

CREATE TABLE cities (
    city_id    INT PRIMARY KEY AUTO_INCREMENT,
    city_name  VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE customers (
    customer_id  INT PRIMARY KEY AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    phone        CHAR(10)     NOT NULL UNIQUE,
    email        VARCHAR(100),
    city_id      INT,
    plan_id      INT NOT NULL,
    join_date    DATE NOT NULL,
    status       ENUM('Active','Inactive') DEFAULT 'Active',
    referred_by  INT NULL,
    FOREIGN KEY (city_id)     REFERENCES cities(city_id),
    FOREIGN KEY (plan_id)     REFERENCES plans(plan_id),
    FOREIGN KEY (referred_by) REFERENCES customers(customer_id)
);

CREATE TABLE usage_log (
    usage_id     INT PRIMARY KEY AUTO_INCREMENT,
    customer_id  INT NOT NULL,
    usage_date   DATE NOT NULL,
    data_gb      DECIMAL(5,2) DEFAULT 0,
    calls_min    INT DEFAULT 0,
    sms          INT DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

SHOW TABLES;
DESCRIBE customers;

-- ============================================================
INSERT INTO plans (plan_name, price, data_limit_gb, rate_per_gb) VALUES
    ('Basic',    199, 1.5, 20),
    ('Standard', 299, 2.5, 18),
    ('Premium',  399, 3.0, 15),
    ('Student',   99, 1.0, 25);

INSERT INTO cities (city_name) VALUES
    ('Hyderabad'), ('Ongole'), ('Vijayawada'), ('Chennai');

-- referred_by is NULL for the first customers (no referrer)
INSERT INTO customers (name, phone, email, city_id, plan_id, join_date, referred_by) VALUES
    ('Ravi',   '9999900000', 'ravi@mail.com',   1, 1, '2025-01-15', NULL),
    ('Sneha',  '8888800000', 'sneha@mail.com',  1, 3, '2025-03-10', NULL),
    ('Kiran',  '7777700000', NULL,              2, 2, '2025-06-21', 1),
    ('Anita',  '6666600000', 'anita@mail.com',  3, 1, '2025-09-05', 2),
    ('Rahul',  '9876543210', NULL,              1, 3, '2026-01-12', 1),
    ('Meena',  '9123456780', 'meena@mail.com',  4, 2, '2026-04-18', 2),
    ('Arjun',  '9012345678', 'arjun@mail.com',  2, 1, '2026-08-02', 3),
    ('Divya',  '9988776655', NULL,              3, 3, '2026-09-14', NULL);

INSERT INTO usage_log (customer_id, usage_date, data_gb, calls_min, sms) VALUES
    (1, '2026-10-05', 2.50,  30, 10),
    (1, '2026-10-20', 1.20,  45,  5),
    (2, '2026-10-06', 1.00, 120, 40),
    (2, '2026-10-22', 2.20,  80, 25),
    (3, '2026-10-08', 1.80,  60, 15),
    (4, '2026-10-10', 0.90,  20,  8),
    (5, '2026-10-12', 3.40, 150, 60),
    (6, '2026-10-15', 2.10,  95, 30),
    (7, '2026-10-18', 1.60,  40, 12),
    (3, '2026-10-25', 2.90,  75, 20),
    (7, '2026-10-28', 0.70,  10,  3),
    (5, '2026-10-30', 1.10,  55, 18);

-- UPDATE (always filter by the primary key so Workbench safe mode allows it)
UPDATE plans     SET price = 449        WHERE plan_id = 3;
UPDATE customers SET status = 'Inactive' WHERE customer_id = 8;
UPDATE customers SET email = 'kiran@mail.com' WHERE customer_id = 3;

SELECT * FROM plans;
SELECT * FROM customers;

-- ============================================================
ALTER TABLE customers ADD COLUMN alt_phone CHAR(10);                 -- add column
ALTER TABLE customers MODIFY COLUMN alt_phone VARCHAR(15);           -- change data type
ALTER TABLE customers RENAME COLUMN alt_phone TO alternate_phone;    -- rename column
ALTER TABLE usage_log ADD CONSTRAINT chk_data CHECK (data_gb >= 0);  -- add constraint
ALTER TABLE customers DROP COLUMN alternate_phone;                   -- drop column
DESCRIBE customers;

-- DELETE removes rows, TRUNCATE empties a table, DROP removes the table

DELETE FROM usage_log WHERE usage_id = 12;

CREATE TABLE temp_demo (id INT, note VARCHAR(20));
INSERT INTO temp_demo VALUES (1, 'a'), (2, 'b');
TRUNCATE TABLE temp_demo;
DROP TABLE temp_demo;

-- ============================================================
SELECT * FROM customers;                                   -- all columns
SELECT name, phone FROM customers;                         -- chosen columns
SELECT name AS customer_name, join_date AS joined FROM customers;   -- aliases
SELECT DISTINCT plan_id FROM customers;                    -- unique values
SELECT name, join_date FROM customers ORDER BY join_date DESC;      -- sorting
SELECT name, phone FROM customers ORDER BY name LIMIT 3;   -- first 3 only

-- ============================================================
-- Arithmetic operators
SELECT plan_name, price, price * 12 AS yearly_price, price + 50 AS with_tax_estimate FROM plans;

-- Comparison operators
SELECT * FROM plans WHERE price >= 299;
SELECT * FROM plans WHERE plan_name <> 'Basic';

-- Logical operators: AND, OR, NOT
SELECT name, plan_id, city_id FROM customers WHERE plan_id = 1 AND city_id = 2;
SELECT name, plan_id FROM customers WHERE plan_id = 1 OR plan_id = 3;
SELECT name, status FROM customers WHERE NOT status = 'Inactive';

-- BETWEEN, IN, LIKE
SELECT * FROM usage_log WHERE data_gb BETWEEN 1 AND 2.5;
SELECT name, city_id FROM customers WHERE city_id IN (1, 3);
SELECT name FROM customers WHERE name LIKE 'A%';           -- starts with A
SELECT name FROM customers WHERE name LIKE '%a';           -- ends with a

-- NULL handling
SELECT name FROM customers WHERE email IS NULL;
SELECT name FROM customers WHERE email IS NOT NULL;
SELECT name, IFNULL(email, 'not provided') AS email_shown FROM customers;
SELECT name, COALESCE(email, alt_contact, 'no contact') AS contact
FROM (SELECT name, email, NULL AS alt_contact FROM customers) AS t;

-- ============================================================
-- Numeric functions
SELECT plan_name,
       price,
       ROUND(price / 30, 2)  AS per_day,
       CEIL(price / 30)      AS per_day_ceil,
       FLOOR(price / 30)     AS per_day_floor,
       MOD(price, 100)       AS remainder,
       ABS(-5)               AS abs_demo,
       POWER(2, 3)           AS power_demo,
       SQRT(16)              AS sqrt_demo
FROM plans;

-- String functions
SELECT name,
       UPPER(name)                      AS upper_name,
       LOWER(name)                      AS lower_name,
       LENGTH(name)                     AS name_length,
       CONCAT(name, ' - ', phone)       AS name_phone,
       LEFT(phone, 5)                   AS first_5,
       RIGHT(phone, 4)                  AS last_4,
       SUBSTRING(phone, 3, 4)           AS middle_part,
       REPLACE(phone, '0', 'X')         AS masked,
       TRIM('   spaces   ')             AS trimmed
FROM customers;

-- ============================================================
-- Date and time functions
SELECT NOW() AS now_time, CURDATE() AS today, CURTIME() AS time_now;
SELECT name, join_date,
       YEAR(join_date)                          AS join_year,
       MONTHNAME(join_date)                     AS join_month,
       DATE_FORMAT(join_date, '%d-%b-%Y')       AS formatted_date,
       DATEDIFF(CURDATE(), join_date)           AS days_with_us,
       TIMESTAMPDIFF(MONTH, join_date, CURDATE()) AS months_with_us,
       DATE_ADD(join_date, INTERVAL 1 YEAR)     AS renewal_date
FROM customers;

-- Aggregate functions with GROUP BY and HAVING
SELECT COUNT(*) AS total_customers FROM customers;
SELECT SUM(data_gb) AS total_data, AVG(data_gb) AS avg_data,
       MIN(data_gb) AS min_data, MAX(data_gb) AS max_data FROM usage_log;
SELECT plan_id, COUNT(*) AS customers_in_plan FROM customers GROUP BY plan_id;
SELECT customer_id, SUM(data_gb) AS total_data
FROM usage_log GROUP BY customer_id HAVING SUM(data_gb) > 3;

-- System functions
SELECT DATABASE() AS current_db, USER() AS current_user_name, VERSION() AS version_no;

-- ============================================================
CREATE TABLE flat_demo (
    customer_name VARCHAR(50),
    phones        VARCHAR(50),     -- "99999,88888" breaks 1NF (not atomic)
    plan_name     VARCHAR(50),
    plan_price    DECIMAL(8,2),    -- depends on plan, not on customer
    city_name     VARCHAR(50)
);
INSERT INTO flat_demo VALUES
    ('Ravi',  '9999900000,9999911111', 'Basic', 199, 'Hyderabad'),
    ('Anita', '6666600000',            'Basic', 199, 'Vijayawada');
SELECT * FROM flat_demo;   -- 'Basic' and 199 are repeated

-- 1NF : every column holds a single value (one phone per column/row).
-- 2NF : no column depends on only part of the key.
--       plan details move out to the plans table.
-- 3NF : no column depends on a non-key column.
--       city details move out to the cities table.
-- Result = our final design: plans, cities, customers, usage_log.
DROP TABLE flat_demo;

-- ============================================================
-- UNION (removes duplicates) and UNION ALL (keeps duplicates)
SELECT name FROM customers WHERE city_id = 1
UNION
SELECT name FROM customers WHERE plan_id = 3;

SELECT name FROM customers WHERE city_id = 1
UNION ALL
SELECT name FROM customers WHERE plan_id = 3;

SELECT name AS item, 'Customer' AS type FROM customers
UNION
SELECT plan_name, 'Plan' FROM plans;

-- INNER JOIN: only matching rows
SELECT c.name, c.phone, p.plan_name, p.price, ct.city_name
FROM customers c
INNER JOIN plans  p  ON c.plan_id = p.plan_id
INNER JOIN cities ct ON c.city_id = ct.city_id;

-- LEFT JOIN: all customers, even those with no usage (Divya)
SELECT c.name, u.usage_date, u.data_gb
FROM customers c
LEFT JOIN usage_log u ON c.customer_id = u.customer_id;

-- RIGHT JOIN: all plans, even those with no customers (Student)
SELECT p.plan_name, c.name
FROM customers c
RIGHT JOIN plans p ON c.plan_id = p.plan_id;

-- CROSS JOIN: every plan with every city
SELECT p.plan_name, ct.city_name
FROM plans p
CROSS JOIN cities ct;

-- SELF JOIN: who referred whom
SELECT c.name AS customer, r.name AS referred_by
FROM customers c
LEFT JOIN customers r ON c.referred_by = r.customer_id;

-- FINAL REPORT: monthly bill per customer
SELECT c.name, p.plan_name, p.price,
       IFNULL(SUM(u.data_gb), 0) AS total_data_gb,
       GREATEST(IFNULL(SUM(u.data_gb), 0) - p.data_limit_gb, 0) * p.rate_per_gb AS extra_charge,
       p.price + GREATEST(IFNULL(SUM(u.data_gb), 0) - p.data_limit_gb, 0) * p.rate_per_gb AS total_bill
FROM customers c
JOIN plans p ON c.plan_id = p.plan_id
LEFT JOIN usage_log u ON c.customer_id = u.customer_id
GROUP BY c.customer_id, c.name, p.plan_name, p.price, p.data_limit_gb, p.rate_per_gb
ORDER BY total_bill DESC;

-- ================== END OF PROJECT ==================
