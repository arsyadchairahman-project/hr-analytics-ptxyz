create database hr_ptxyz;
use hr_ptxyz;

CREATE TABLE departments (
    dept_id            VARCHAR(5),
    dept_name          VARCHAR(50),
    division           VARCHAR(30),
    location           VARCHAR(30),
    head_emp_id        VARCHAR(10),
    annual_budget_idr  BIGINT,
    PRIMARY KEY (dept_id)
);
CREATE TABLE attendance (
    record_id   VARCHAR(10),
    emp_id      VARCHAR(10),
    `date`      DATE,
    check_in    TIME,
    check_out   TIME,
    work_hours  DECIMAL(4,2),
    status      VARCHAR(10),
    PRIMARY KEY (record_id)
);

CREATE TABLE employees (
    emp_id   	   VARCHAR(10),
    full_name      VARCHAR(50),
    email		   VARCHAR (60),
    dept_id  	   VARCHAR(3),
    position	   VARCHAR(50),
    hire_date 	   DATE,
    birth_date	   DATE,
    gender 		   varchar(10),
    marital_status varchar(10),
    education	   VARCHAR(5),
    city		   Varchar(10),
	`status` 	   Varchar(10),
    manager_id		VARCHAR(10),
    primary key (emp_id)
);
CREATE TABLE salary_history (
    record_id        VARCHAR(10),
    emp_id           VARCHAR(10),
    effective_date   DATE,
    base_salary_idr  BIGINT,
    allowances_idr   BIGINT,
    total_idr        BIGINT,
    change_reason    VARCHAR(30),
    PRIMARY KEY (record_id)
);

CREATE TABLE performance (
    review_id       VARCHAR(10),
    emp_id          VARCHAR(10),
    review_period   VARCHAR(20),
    review_date     DATE,
    overall_score   DECIMAL(3,1),
    reviewer_id     VARCHAR(10),
    kpi_score       DECIMAL(3,1),
    attitude_score  DECIMAL(3,1),
    notes           VARCHAR(255),
    PRIMARY KEY (review_id)
);
USE hr_ptxyz;

-- cek jumlah baris (target 15 / 1500 / 600)
SELECT 'departments' AS tabel, COUNT(*) AS jumlah FROM departments
UNION ALL SELECT 'salary_history', COUNT(*) FROM salary_history
UNION ALL SELECT 'performance', COUNT(*) FROM performance;

-- import employees.csv via wizard dulu

SET SQL_SAFE_UPDATES = 0;                                    -- biar bisa update tanpa PK di WHERE
UPDATE employees SET dept_id = NULL WHERE dept_id = '';      -- '' dari CSV jadi NULL (3 baris)
UPDATE employees SET manager_id = NULL WHERE manager_id = ''; -- 77 baris, biasanya level top
SET SQL_SAFE_UPDATES = 1;

-- attendance: ada jam kosong, nggak bisa langsung masuk ke TIME/DECIMAL
CREATE TABLE attendance_staging (    -- tabel sementara, semua varchar
    record_id   VARCHAR(10),
    emp_id      VARCHAR(10),
    `date`      VARCHAR(10),
    check_in    VARCHAR(8),
    check_out   VARCHAR(8),
    work_hours  VARCHAR(5),
    status      VARCHAR(10)
);

-- import attendance.csv ke attendanceattendance_staging via wizard

INSERT INTO attendance
SELECT record_id,
       emp_id,
       `date`,
       NULLIF(check_in, ''),     -- kosong -> NULL
       NULLIF(check_out, ''),
       NULLIF(work_hours, ''),
       status
FROM attendance_staging;

SELECT COUNT(*) FROM attendance;   -- harus 3000
SELECT COUNT(*) FROM attendance_staging; -- hasilnyaa 0 
-- Kosongkan Attendance
USE hr_ptxyz;
TRUNCATE TABLE attendance;
SELECT COUNT(*) FROM attendance;
-- import csv attendance ke attendanc_staging, dan haslnyaa sudah 3000

-- pindahkan ke attendance sambil mengubah kosong menjadi NULL
INSERT INTO attendance
SELECT record_id,
       emp_id,
       `date`,
       NULLIF(check_in, ''),
       NULLIF(check_out, ''),
       NULLIF(work_hours, ''),
       status
FROM attendance_staging;

SELECT COUNT(*) FROM attendance;
-- pastikan NULL nya sudah benar, lalu hapus staging
SELECT SUM(check_in IS NULL)   AS check_in_null,
       SUM(check_out IS NULL)  AS check_out_null,
       SUM(work_hours IS NULL) AS work_hours_null
FROM attendance;
DROP TABLE attendance_staging;     -- hapus kalau count udah bener

-- cek akhir (500 / 15 / 1500 / 600 / 3000)

SELECT 'employees' AS tabel, COUNT(*) AS jumlah FROM employees
UNION ALL SELECT 'departments', COUNT(*) FROM departments
UNION ALL SELECT 'salary_history', COUNT(*) FROM salary_history
UNION ALL SELECT 'performance', COUNT(*) FROM performance
UNION ALL SELECT 'attendance', COUNT(*) FROM attendance;

-- terdapat kesalahan pada jumlah salary_history, alternatif buat staging sebagai jembatan terlebih dahulu
TRUNCATE TABLE salary_history;
CREATE TABLE salary_staging (
    record_id        VARCHAR(10),
    emp_id           VARCHAR(10),
    effective_date   VARCHAR(10),
    base_salary_idr  VARCHAR(15),
    allowances_idr   VARCHAR(15),
    total_idr        VARCHAR(15),
    change_reason    VARCHAR(30)
);
-- pindahkan ke table salary_history 
INSERT INTO salary_history
SELECT record_id,
       emp_id,
       CASE
           WHEN effective_date LIKE '____-__-__' THEN STR_TO_DATE(effective_date, '%Y-%m-%d')
           WHEN effective_date LIKE '__/__/____' THEN STR_TO_DATE(effective_date, '%d/%m/%Y')
           WHEN effective_date LIKE '__-__-____' THEN STR_TO_DATE(effective_date, '%d-%m-%Y')
       END,
       base_salary_idr,
       allowances_idr,
       total_idr,
       change_reason
FROM salary_staging;

SELECT COUNT(*) AS jumlah,
       SUM(effective_date IS NULL) AS tanggal_gagal
FROM salary_history;
SELECT SUM(dept_id IS NULL) AS dept_null,         -- 3
       SUM(manager_id IS NULL) AS manager_null    -- 77
FROM employees;