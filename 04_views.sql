USE hr_ptxyz;

-- view A: exit rate per departemen
CREATE VIEW v_a_exit_rate AS 
SELECT d.dept_id, d.dept_name, 
		count(e.emp_id) as jumlah_karyawan, 
        sum(case when e.status in ('resigned', 'terminated') then 1 else 0 end) as total_keluar,
        round(100 * sum(case when e.status in ('resigned', 'terminated') then 1 else 0 end) /
        count(e.emp_id),1) as exit_rate_pct
from departments d
join employees e on d.dept_id = e.dept_id
group by d.dept_id, d.dept_name;

SELECT * FROM v_a_exit_rate;     -- cek view A

-- view B: skor terakhir, keluar vs bertahan
CREATE VIEW v_b_skor AS
SELECT CASE WHEN status IN ('resigned','terminated') THEN 'keluar'
            ELSE 'bertahan' END AS kelompok,
       COUNT(*) AS jumlah_karyawan,
       ROUND(AVG(overall_score), 2) AS rata_skor,
       ROUND(100 * SUM(CASE WHEN overall_score < 3 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_skor_rendah
FROM (
    SELECT p.emp_id, e.status, p.review_date, p.overall_score,
           ROW_NUMBER() OVER (PARTITION BY p.emp_id ORDER BY p.review_date DESC) AS urutan
    FROM performance p
    JOIN employees e ON p.emp_id = e.emp_id
    WHERE p.review_date >= e.hire_date
      AND p.emp_id <> p.reviewer_id
) t
WHERE urutan = 1
GROUP BY kelompok;
SELECT * FROM v_b_skor;

-- view C: kenaikan gaji per kelompok skor (tanpa outlier PRF0214)
CREATE VIEW v_c_kenaikan AS
SELECT CASE WHEN overall_score < 3 THEN '1. skor < 3'
            WHEN overall_score < 4 THEN '2. skor 3-4'
            ELSE '3. skor >= 4' END AS kelompok_skor,
       COUNT(*) AS jumlah_review,
       ROUND(AVG(pct_naik), 2) AS rata_pct_naik
FROM (
    SELECT p.review_id, p.emp_id, p.review_date, p.overall_score,
           s.record_id, s.effective_date, s.change_reason, s.pct_naik,
           ROW_NUMBER() OVER (PARTITION BY p.review_id ORDER BY s.effective_date) AS urutan
    FROM performance p
    JOIN employees e ON p.emp_id = e.emp_id
    JOIN (
        SELECT record_id, emp_id, effective_date, change_reason,
               ROUND(100 * (base_salary_idr - LAG(base_salary_idr) OVER (PARTITION BY emp_id ORDER BY effective_date, record_id))
                     / LAG(base_salary_idr) OVER (PARTITION BY emp_id ORDER BY effective_date, record_id), 2) AS pct_naik
        FROM salary_history
    ) s ON p.emp_id = s.emp_id
    WHERE p.review_date >= e.hire_date
      AND p.emp_id <> p.reviewer_id
      AND s.change_reason IN ('annual_review','promotion')
      AND s.effective_date > p.review_date
      AND s.effective_date <= DATE_ADD(p.review_date, INTERVAL 365 DAY)
) t
WHERE urutan = 1
  AND pct_naik >= 0
GROUP BY kelompok_skor;
SELECT * FROM v_c_kenaikan;     -- cek view C

-- view E: biaya gaji vs anggaran per dept
CREATE VIEW v_e_anggaran AS
SELECT d.dept_id, d.dept_name,
       COUNT(*) AS jumlah_karyawan,
       SUM(t.total_idr) * 12 AS biaya_gaji_setahun,
       d.annual_budget_idr,
       ROUND(100 * SUM(t.total_idr) * 12 / d.annual_budget_idr, 1) AS pct_anggaran,    -- dari E3
       ROUND(d.annual_budget_idr / COUNT(*) / 12) AS anggaran_per_orang_bulan,         -- dari E3b
       ROUND(AVG(t.total_idr)) AS rata_gaji_bulan                                     -- dari E3b
FROM (
    SELECT emp_id, effective_date, total_idr,
           ROW_NUMBER() OVER (PARTITION BY emp_id ORDER BY effective_date DESC, record_id DESC) AS urutan
    FROM salary_history
) t
JOIN employees e ON t.emp_id = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id
WHERE t.urutan = 1
  AND e.status IN ('active','on_leave')
GROUP BY d.dept_id, d.dept_name, d.annual_budget_idr;
SELECT * FROM v_e_anggaran;     -- cek view E