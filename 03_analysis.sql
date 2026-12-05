USE hr_ptxyz;

-- view A: exit rate per departemen

use hr_ptxyz;
-- A: Departemen mana yang tingkat keluarnya paling tinggi?
-- dipecah terlebih dahulu agar lebih runut
-- A1 : jumlah karyawan per department
select d.dept_id, d.dept_name, count(e.emp_id) as jumlah_karyawan
from departments d 
join employees e on d.dept_id = e.dept_id
group by d.dept_id, d.dept_name
order by jumlah_karyawan desc; 
SELECT COUNT(*) FROM employees WHERE dept_id IS NOT NULL; -- terdapat 497 Karyawan

-- A2: berapa yang keluar (resigned + terminated) di tiap departemen?
Select d.dept_id, d.dept_name, count(e.emp_id) as total_keluar 
from departments d
join employees e on d.dept_id = e.dept_id
where e.status in ('resigned', 'terminated')
group by d.dept_id, d.dept_name
order by total_keluar desc;

SELECT COUNT(*) AS total_keluar
FROM employees
WHERE status IN ('resigned', 'terminated')
  AND dept_id IS NOT NULL;
-- hasil menunjukkan terdapat 90 orang yang keluar 

-- A3: exit rate per departemen = keluar / total karyawan
SELECT d.dept_id, d.dept_name, 
		count(e.emp_id) as jumlah_karyawan, 
        sum(case when e.status in ('resigned', 'terminated') then 1 else 0 end) as total_keluar,
        round(100 * sum(case when e.status in ('resigned', 'terminated') then 1 else 0 end) /
        count(e.emp_id),1) as exit_rate_pct
from departments d
join employees e on d.dept_id = e.dept_id
group by d.dept_id, d.dept_name
order by exit_rate_pct desc;
-- dari pertanyaan A dapat dijawab departmen dengan tingkat keluarnya paling tinggi adalah Design dengan exit rate nyaa adlah 26.7 atau 8/30

-- B: apakah karyawan yang keluar punya skor kinerja yang lebih rendah daripada yang bertahan?
-- lakukan dengan per langkah 
-- B1: berapa review yang valid (bukan sebelum masuk kerja & bukan menilai diri sendiri)?
-- cek dlu ada yang menilai diri sendiri kah? kalau ada jadinyaa tidak valid, dan baru lanjut hitung yang valid
select review_id, emp_id, reviewer_id
from performance
where emp_id = reviewer_id;
-- terdapat 3 data yang tidak valid, hitung yang valid
-- B1: berapa review yang valid (bukan sebelum masuk kerja & bukan menilai diri sendiri)?
select count(*) as review_valid
from performance p 
join employees e on p.emp_id = e.emp_id
where p.review_date > e.hire_date AND p.emp_id <> reviewer_id;

-- B2: ambil review terakhir tiap karyawan
-- B2a: coba ROW_NUMBER di satu karyawan dulu.
select emp_id, review_period, review_date, overall_score,
		row_number() over (partition by emp_id order by review_date desc) as urutan
from performance
where emp_id = 'EMP0475';

-- B2b: nomori review valid tiap karyawan, terbaru = 1
SELECT p.emp_id, p.review_date, p.overall_score,
       ROW_NUMBER() OVER (PARTITION BY p.emp_id ORDER BY p.review_date DESC) AS urutan
FROM performance p
JOIN employees e ON p.emp_id = e.emp_id
WHERE p.review_date >= e.hire_date      -- buang review sebelum tanggal masuk
  AND p.emp_id <> p.reviewer_id;        -- buang yang menilai diri sendiri
  
-- B2c: review valid terakhir tiap karyawan
SELECT *
FROM (
    SELECT p.emp_id, p.review_date, p.overall_score,
           ROW_NUMBER() OVER (PARTITION BY p.emp_id ORDER BY p.review_date DESC) AS urutan
    FROM performance p
    JOIN employees e ON p.emp_id = e.emp_id
    WHERE p.review_date >= e.hire_date
      AND p.emp_id <> p.reviewer_id
) t                      -- alias subquery, wajib
WHERE urutan = 1;        -- sisakan review terbaru saja

-- B3: skor terakhir, keluar vs bertahan
SELECT CASE WHEN status IN ('resigned','terminated') THEN 'keluar'
            ELSE 'bertahan' END AS kelompok,
       COUNT(*) AS jumlah_karyawan,
       ROUND(AVG(overall_score), 2) AS rata_skor
FROM (
    SELECT p.emp_id, e.status, p.review_date, p.overall_score,      -- tambah e.status
           ROW_NUMBER() OVER (PARTITION BY p.emp_id ORDER BY p.review_date DESC) AS urutan
    FROM performance p
    JOIN employees e ON p.emp_id = e.emp_id
    WHERE p.review_date >= e.hire_date
      AND p.emp_id <> p.reviewer_id
) t
WHERE urutan = 1
GROUP BY kelompok;      -- kelompokkan per label CASE		

-- B3b: tambah % karyawan yang skornya < 3
SELECT CASE WHEN status IN ('resigned','terminated') THEN 'keluar'
            ELSE 'bertahan' END AS kelompok,
       COUNT(*) AS jumlah_karyawan,
       ROUND(AVG(overall_score), 2) AS rata_skor,
       ROUND(100 * SUM(CASE WHEN overall_score < 3 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_skor_rendah   -- baru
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
-- -- hasil B: keluar rata2 3.44 (30.6% skor < 3), bertahan 3.24 (45.6% skor < 3)
-- yang keluar bukan yang kinerjanya rendah

-- C: Apakah skor tertinggi diikuti kenaikan gaji lebih besar?
-- C1: hitung % kenaikan gaji pokok dibanding baris sebelumnya
SELECT record_id, emp_id, effective_date, change_reason, base_salary_idr,
       LAG(base_salary_idr) OVER (PARTITION BY emp_id ORDER BY effective_date, record_id) AS gaji_sebelumnya,
       ROUND(100 * (base_salary_idr - LAG(base_salary_idr) OVER (PARTITION BY emp_id ORDER BY effective_date, record_id))
             / LAG(base_salary_idr) OVER (PARTITION BY emp_id ORDER BY effective_date, record_id), 2) AS pct_naik
FROM salary_history
WHERE emp_id = 'EMP0001';	

-- C2 : pasangkan review dengan semua kenaikan dalam 1 tahun 
-- C2a : pasangkan review valid dengan kenaikan gaji dalam 1 tahun setelahnya 
select p.review_id, p.emp_id, p.review_date, p.overall_score, s.record_id, s.effective_date, s.change_reason, s.pct_naik
from performance p
join employees e on p.emp_id = e.emp_id 
join (
	select record_id, emp_id, effective_date, change_reason, round(100 * (base_salary_idr - lag(base_salary_idr) over(partition by emp_id order by effective_date, record_id))/
			lag(base_salary_idr) over (partition by emp_id order by effective_date, record_id),2) as pct_naik
	from salary_history) s on p.emp_id = s.emp_id
where p.review_date >= e.hire_date  -- kenaikan dari C1
	AND p.emp_id <> p.review_id -- review valid
    AND s.change_reason in ('annual_review', 'promotion')  -- kenaikan karena kinerja
    AND s.effective_date > p.review_date -- setelah review 
    AND s.effective_date <= date_add(p.review_date, interval 365 day) -- maks 1 tahun
    AND p.emp_id = 'EMP0078' ;-- tes 1 karyawan
    
    
-- C2b: 1 review = 1 kenaikan (yang pertama setelah review)
SELECT *
FROM (
    SELECT p.review_id, p.emp_id, p.review_date, p.overall_score,
           s.record_id, s.effective_date, s.change_reason, s.pct_naik,
           ROW_NUMBER() OVER (PARTITION BY p.review_id ORDER BY s.effective_date) AS urutan   -- baru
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
WHERE urutan = 1;      -- sisakan kenaikan pertama

-- C3: rata-rata % kenaikan gaji per kelompok skor
SELECT CASE WHEN overall_score < 3 THEN '1. skor < 3'
            WHEN overall_score < 4 THEN '2. skor 3-4'
            ELSE '3. skor >= 4' END AS kelompok_skor,
       COUNT(*) AS jumlah_review,
       ROUND(AVG(pct_naik), 2) AS rata_pct_naik
FROM (
    -- isi subquery sama persis dengan C2b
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
GROUP BY kelompok_skor
ORDER BY kelompok_skor;

-- Kelompok yang skornya paling tinggi (≥ 4) justru mendapat kenaikan gaji paling kecil, yaitu 6.57%. Kelompok skor < 3 malah dapat 8.11%. Jadi kinerja tinggi tidak diikuti kenaikan gaji yang lebih besar.

-- C3B = cek ada kenaikan negatif (gaji turun) di pasangan C2b
SELECT *
FROM (
    SELECT p.review_id, p.emp_id, p.review_date, p.overall_score,
           s.record_id, s.effective_date, s.change_reason, s.pct_naik,
           ROW_NUMBER() OVER (PARTITION BY p.review_id ORDER BY s.effective_date) AS urutan   -- baru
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
WHERE urutan = 1 and pct_naik <0;  
-- Ketemu. Review PRF0214 skornya 5.0, nilai tertinggi yang mungkin, tapi gajinya turun 20.29% lewat annual_review

-- keluarkan baris dari angka utama, tetapi tetap laporkan dua - dua nyaa dengan alasan 
-- Satu baris saja sudah menggeser rata-rata kelompok ≥ 4 cukup jauh, karena isinya cuma 21 review. 
-- Kalau dibiarkan, kesimpulan jadi bergantung pada satu angka yang kemungkinan besar salah.
SELECT CASE WHEN overall_score < 3 THEN '1. skor < 3'
            WHEN overall_score < 4 THEN '2. skor 3-4'
            ELSE '3. skor >= 4' END AS kelompok_skor,
       COUNT(*) AS jumlah_review,
       ROUND(AVG(pct_naik), 2) AS rata_pct_naik
FROM (
    -- isi subquery sama persis dengan C2b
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
WHERE urutan = 1 AND pct_naik >=0
GROUP BY kelompok_skor
ORDER BY kelompok_skor;

-- hasil C: skor<3 = 8.11%, 3-4 = 8.69%, >=4 = 6.57% (7.91% tanpa PRF0214, n=20)
-- skor tinggi tidak dapat kenaikan lebih besar. hanya 57 review yang bisa dipasangkan.

-- E1: gaji terakhir tiap karyawan
SELECT *
FROM (
    SELECT emp_id, effective_date, total_idr,
           ROW_NUMBER() OVER (PARTITION BY emp_id ORDER BY effective_date DESC, record_id DESC) AS urutan
    FROM salary_history
) t
WHERE urutan = 1;

-- E2: biaya gaji setahun per departemen (karyawan yang masih bekerja)
SELECT e.dept_id,
       COUNT(*) AS jumlah_karyawan,
       SUM(t.total_idr) * 12 AS biaya_gaji_setahun      -- gaji bulanan x 12
FROM (
    SELECT emp_id, effective_date, total_idr,
           ROW_NUMBER() OVER (PARTITION BY emp_id ORDER BY effective_date DESC, record_id DESC) AS urutan
    FROM salary_history
) t
JOIN employees e ON t.emp_id = e.emp_id
WHERE t.urutan = 1
  AND e.status IN ('active','on_leave')     -- masih digaji
  AND e.dept_id IS NOT NULL                 -- buang 3 new hire tanpa dept
GROUP BY e.dept_id
ORDER BY e.dept_id;

-- E3: biaya gaji setahun vs anggaran per departemen
SELECT d.dept_id, d.dept_name,
       COUNT(*) AS jumlah_karyawan,
       SUM(t.total_idr) * 12 AS biaya_gaji_setahun,
       d.annual_budget_idr,
       ROUND(100 * SUM(t.total_idr) * 12 / d.annual_budget_idr, 1) AS pct_anggaran   -- >100 = over budget
FROM (
    SELECT emp_id, effective_date, total_idr,
           ROW_NUMBER() OVER (PARTITION BY emp_id ORDER BY effective_date DESC, record_id DESC) AS urutan
    FROM salary_history
) t
JOIN employees e ON t.emp_id = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id
WHERE t.urutan = 1
  AND e.status IN ('active','on_leave')
GROUP BY d.dept_id, d.dept_name, d.annual_budget_idr
ORDER BY pct_anggaran DESC;

-- E3b: jatah anggaran per orang per bulan vs gaji rata-rata sebenarnya
SELECT d.dept_id, d.dept_name,
       COUNT(*) AS jumlah_karyawan,
       ROUND(d.annual_budget_idr / COUNT(*) / 12) AS anggaran_per_orang_bulan,   -- jatah anggaran per orang
       ROUND(AVG(t.total_idr)) AS rata_gaji_bulan                               -- gaji rata2 sebenarnya
FROM (
    SELECT emp_id, effective_date, total_idr,
           ROW_NUMBER() OVER (PARTITION BY emp_id ORDER BY effective_date DESC, record_id DESC) AS urutan
    FROM salary_history
) t
JOIN employees e ON t.emp_id = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id
WHERE t.urutan = 1
  AND e.status IN ('active','on_leave')
GROUP BY d.dept_id, d.dept_name, d.annual_budget_idr
ORDER BY anggaran_per_orang_bulan;

-- hasil E: 10 dari 15 dept biaya gajinya > anggaran (tertinggi D03 713.8%, total 133.4%)
-- tapi gaji antar dept mirip (17-29 jt), anggaran per orang beda 11x (2.8-31.8 jt)
-- kemungkinan annual_budget_idr bukan anggaran gaji -> perlu konfirmasi ke Finance





