# Analisis Turnover Karyawan PT XYZ Berdasarkan Kinerja dan Kenaikan Gaji

Analisis data HR untuk menjawab empat pertanyaan kepala HR: di mana karyawan paling banyak keluar, apakah yang keluar berkinerja rendah, apakah kinerja tinggi diikuti kenaikan gaji, dan apakah biaya gaji sesuai anggaran.

**Tools:** MySQL (data cleaning dan analisis), Power BI (dashboard), Python/matplotlib (grafik README), PowerPoint (deck).

![Empat grafik utama](images/dashboard.png)

Grafik di atas digambar ulang dengan Python (`scripts/charts.py`) dari hasil query yang sama. Versi Power BI ada di [`powerbi/`](powerbi/images/dashboard.png).

**[Buka versi interaktif ↗](https://arsyadchairahman-project.github.io/#hr)**: pilih pertanyaan, lalu arahkan kursor atau ketuk batang untuk melihat angkanya.

## Temuan utama

| | Pertanyaan | Temuan |
|---|---|---|
| A | Departemen mana yang exit rate-nya tertinggi? | Design, Frontend, dan Product: 24–27%, sedangkan rata-rata perusahaan 18,1% |
| B | Apakah yang keluar berkinerja lebih rendah? | Tidak. Hanya 30,6% yang keluar berskor di bawah 3, dibanding 45,6% yang bertahan |
| C | Apakah skor tinggi diikuti kenaikan gaji lebih besar? | Tidak. Skor ≥ 4 naik 7,9%, skor < 3 naik 8,1% |
| E | Apakah biaya gaji sesuai anggaran? | Angka anggaran tidak konsisten: anggaran per orang beda 11×, padahal gaji hanya beda 1,7× |

Penjelasan lengkap, rekomendasi, dan batasan analisis ada di [deck presentasi](deck/hr_analytics_ptxyz_deck.pdf).

## Kualitas data

Ada delapan masalah yang ditangani sebelum analisis. Beberapa di antaranya:
- 601 baris gaji dengan format tanggal campur. Baris-baris ini sempat hilang saat import, lalu diseragamkan.
- 72 review kinerja tidak valid: bertanggal sebelum tanggal masuk, atau karyawan menilai dirinya sendiri.
- 3 karyawan tanpa departemen.
- 1 kenaikan gaji negatif yang ekstrem (outlier).

## Isi repo

| Folder | Isi |
|---|---|
| `01_setup.sql` … `04_views.sql` | Query MySQL: import, cek kualitas data, analisis A–E, dan VIEW untuk Power BI |
| `images/`, `scripts/` | Grafik README dan script Python pembuatnya |
| `deck/` | Deck presentasi (`.pptx` dan `.pdf`) |
| `powerbi/` | File dashboard Power BI (`.pbix`) dan gambar grafik |
| `docs/` | Brief proyek: konteks, pertanyaan bisnis, data, dan batasan |

## Data

Dataset HR sintetis dari NgulikData, dipakai dengan izin pembuatnya. Data ini fiktif dan tidak mewakili perusahaan sungguhan. Ada lima tabel: employees (500), departments (15), salary_history (1.500), performance (600), dan attendance (3.000).
