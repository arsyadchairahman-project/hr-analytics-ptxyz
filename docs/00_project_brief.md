# HR Analytics PT XYZ: Turnover, Kinerja, dan Biaya Gaji

## Konteks

Kepala HR PT XYZ melihat banyak karyawan keluar dalam beberapa tahun terakhir dan khawatir biaya gaji makin berat. Ia meminta gambaran kondisi SDM berdasarkan data karyawan, kinerja, dan gaji untuk bahan rapat direksi. Ada dua hal yang ingin ia ketahui: di mana masalahnya paling besar, dan apakah sistem kinerja dan kenaikan gaji sudah berjalan adil.

## Tujuan

1. Menemukan departemen dengan tingkat karyawan keluar tertinggi.
2. Melihat apakah karyawan yang keluar memang berkinerja lebih rendah.
3. Menguji apakah kinerja tinggi diikuti kenaikan gaji yang lebih besar.
4. Membandingkan biaya gaji tiap departemen dengan anggaran tahunannya.

## Pertanyaan bisnis

| # | Pertanyaan | Ukuran yang dipakai | Tabel |
|---|---|---|---|
| A | Departemen mana yang tingkat keluarnya paling tinggi? | Exit rate = (resigned + terminated) / jumlah karyawan departemen | employees, departments |
| B | Apakah karyawan yang keluar punya skor kinerja lebih rendah dari yang bertahan? | Rata-rata `overall_score` terakhir: keluar vs aktif | employees, performance |
| C | Apakah kinerja tinggi diikuti kenaikan gaji lebih besar? | Rata-rata % kenaikan gaji pokok per kelompok skor (< 3, 3–4, ≥ 4) | performance, salary_history |
| E | Bagaimana total gaji tiap departemen dibanding anggaran tahunannya? | Gaji terakhir karyawan aktif dan cuti (`total_idr`) × 12, dibanding `annual_budget_idr` | employees, salary_history, departments |

## Data

Sumber: dataset HR sintetis dari NgulikData (dipakai dengan izin pembuatnya). Data ini fiktif dan tidak mewakili perusahaan sungguhan.

| Tabel | Isi | Baris |
|---|---|---|
| employees | Profil karyawan, departemen, status, atasan | 500 |
| departments | Departemen, divisi, kepala, anggaran tahunan | 15 |
| salary_history | Riwayat gaji pokok, tunjangan, alasan perubahan | 1.500 |
| performance | Penilaian kinerja per periode (2022–2024) | 600 |
| attendance | Absensi harian Okt–Des 2024 | 3.000 |

## Batasan

- **Tidak ada tanggal keluar.** Exit rate hanya bisa dihitung secara kumulatif, bukan per tahun.
- **Anggaran departemen** diasumsikan hanya untuk gaji. Kalau anggaran juga mencakup biaya lain, perbandingan di pertanyaan E perlu dibaca hati-hati.
- **Biaya gaji tahunan** dihitung dari gaji bulanan × 12, tanpa THR, bonus, dan BPJS.
- **Data kinerja** tidak tersedia untuk semua karyawan dan semua periode.

## Output

1. Script SQL: setup, cek kualitas data, analisis (GitHub).
2. Visualisasi di Power BI.
3. Deck presentasi: data, tujuan, temuan, kesimpulan, rekomendasi.
4. Halaman ringkasan di website portfolio.
