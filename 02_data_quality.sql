USE hr_ptxyz;

-- cek 1: apakah semua karyawan punya departemen?
select emp_id, full_name, position, status, dept_id 
from employees 
where dept_id is null;
-- hasil menunjukkan terdapat 3 karyawan dengan posisition new hire, tetapi belum ditempatkan

-- cek 2a : apakah ada review kinerja sebelum karyawan mulai bekerja?
select p.review_id, p.emp_id, p.review_date, e.hire_date
from performance p
JOIN employees e on p.emp_id = e.emp_id
where p.review_date < e.hire_date;
-- Cek berapa baris

SELECT COUNT(*) AS review_sebelum_masuk
FROM performance p
JOIN employees e ON p.emp_id = e.emp_id
WHERE p.review_date < e.hire_date;

SELECT p.review_id, p.emp_id, e.hire_date, p.review_date,
       DATEDIFF(e.hire_date, p.review_date) AS selisih_hari
FROM performance p
JOIN employees e ON p.emp_id = e.emp_id
WHERE p.review_date < e.hire_date
ORDER BY selisih_hari DESC;

-- cek 2b: adakah karyawan yang menilai dirinnya sendiri?
select review_id, emp_id, reviewer_id, overall_score
from performance 
where emp_id = reviewer_id;

-- hasil: 3 review dinilai oleh karyawan itu sendiri -> tidak objektif.
-- dikecualikan dari analisis B dan C.

-- cek 3a: apakah setiap karyawan hanya punya satu catatan gaji awal (initial)
-- digunakan untuk membandingkan gaji sekarang dengan gaji awal 

select emp_id, count(*) as jumlah_initial
from salary_history
where change_reason = 'initial'
group by emp_id
having count(*) > 1;

-- hasil: 8 karyawan punya 2 catatan initial yang isinya identik
-- (cuma record_id beda, SAL1493-SAL1500) -> duplikat murni.
-- dibuang saat analisis C dan E.

-- cek 3b: apakah ada gaji pokok yang turun dibanding catatan sebelumnya?
-- dipakai untuk: C (kenaikan gaji), E (gaji terakhir)

select * from 
(select emp_id, effective_date, base_salary_idr, lag(base_salary_idr) over (partition by emp_id order by effective_date) as gaji_sebelumnya
from salary_history) t
where base_salary_idr < gaji_sebelumnya;

-- hasil: 12 gaji pokok turun. 3 correction & 2 market_adjustment masih wajar,
-- tapi 5 annual_review & 2 promotion janggal (promosi kok gaji turun).
-- tidak diubah, cuma di-flag. perlu konfirmasi ke payroll.

-- cek 4: apakah umur karyawan saat mulai kerja masuk akal (>= 18)?
select emp_id, full_name, birth_date, hire_date, timestampdiff(YEAR, birth_date, hire_date) as umur_saat_masuk
from employees
where timestampdiff(YEAR, birth_date, hire_date) < 18
order by umur_saat_masuk;

-- hasil: 16 karyawan umurnya 15-17 tahun waktu masuk (lahir 1998-2000, masuk 2015-2018).
-- kemungkinan salah input birth_date/hire_date. tidak dipakai di A/B/C/E, cukup di-flag.

