-- ============================================================================
-- MODUL 9: FUNGSI AGREGAT DAN GROUP BY
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- Aktifkan mode ketat pengelompokan untuk sesi ini
SET SESSION sql_mode = CONCAT(@@sql_mode, ', ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Cek data lanjutan (75 nota, Sep - Okt 2026)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- D.3 KI-01: Omzet harian minggu pertama September dengan WITH ROLLUP
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3 KI-01: Omzet bulanan dengan WITH ROLLUP
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- D.4 Penyaringan kelompok dengan HAVING (kasir > 20 nota)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 9 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Laporan 1 [KI-xx]: [Tuliskan kebutuhan informasi proyek]
-- [Ganti nama tabel/kolom sesuai skema proyek akademik Anda]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_data,
       MIN([kolom_angka]) AS nilai_min,
       MAX([kolom_angka]) AS nilai_max,
       AVG([kolom_angka]) AS nilai_rata2
FROM [tabel_utama]
GROUP BY [kolom_kelompok];

-- Laporan 2 [KI-xx]: [Laporan dengan HAVING]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_transaksi
FROM [tabel_utama]
GROUP BY [kolom_kelompok]
HAVING COUNT(*) >= 1;

-- Laporan 3 [KI-xx]: [Laporan ringkasan bertingkat dengan WITH ROLLUP]
SELECT [kolom_periode],
       COUNT(*) AS total_baris,
       SUM([kolom_nilai]) AS total_nilai
FROM [tabel_utama]
GROUP BY [kolom_periode] WITH ROLLUP;

-- Laporan 4 [KI-xx]: [Laporan agregasi proyek ke-4]
-- [Lengkapi sesuai KI proyek]

-- Laporan 5 [KI-xx]: [Laporan agregasi proyek ke-5]
-- [Lengkapi sesuai KI proyek]
```[cite: 16, 19, 99, 100, 101]

---

### 2. Mentahan `laporan/p09_laporan_25430096.md`

```markdown
# Laporan Praktikum Basis Data
Pertemuan 09

**Nama:** Muhammad Fikri Misbahudin  
**NIM:** 25430096  
**Kelas:** D  
**Tanggal:** [tanggal pelaksanaan]  

## 1. Tujuan Praktikum
[tulis ulang tujuan praktikum modul 9 dengan bahasa sendiri, maksimal 5 baris][cite: 25, 99]

## 2. Ringkasan Dasar Teori
[ringkasan pemahaman sendiri atas fungsi agregat, GROUP BY, HAVING, WITH ROLLUP, dan ONLY_FULL_GROUP_BY, maksimal setengah halaman][cite: 25, 99, 100]

## 3. Hasil Langkah Percobaan
![Bukti hasil laporan ringkasan](img/[nama_berkas_gambar_ringkasan].png)
[keterangan singkat hasil kueri total nota, KI-01 harian dan bulanan, serta penyaringan HAVING pada data Kopma][cite: 25, 100, 101, 102]

## 4. Jawaban Titik Analisis

### Titik Analisis 1 (ERROR 1055 & ONLY_FULL_GROUP_BY)
[jelaskan mengapa galat 1055 muncul saat kolom non-agregat tidak ditulis di GROUP BY dan mengapa menuliskan semua kolom non-agregat di GROUP BY lebih aman][cite: 25, 100]

### Titik Analisis 2 (COUNT(DISTINCT p.id_penjualan) vs COUNT(*))
[jelaskan selisih hasil keduanya pada data September berdasarkan relasi satu nota ke banyak detail][cite: 25, 101]

### Titik Analisis 3 (WHERE vs HAVING untuk rata-rata belanja anggota)
[jelaskan dengan urutan evaluasi logis mengapa syarat "anggota saja" diletakkan di WHERE atau HAVING, lalu sertakan kuerinya][cite: 25, 101]

## 5. Hasil Latihan dan Modifikasi
[tuliskan hasil Latihan E.1 diskon 5% anggota aktif dan kembalian > Rp4.000, serta Latihan E.2 omzet per kategori per bulan dengan WITH ROLLUP dan makna baris NULL][cite: 25, 101]

## 6. Tugas Mandiri: Milestone Proyek 09
* **Berkas:** `p09_agregasi_25430096.sql`[cite: 25, 101, 102]
* **Kaitan setiap laporan dengan KI:** [petakan minimal 5 laporan ringkasan proyek `akad_096` ke kode KI masing-masing, sertakan bukti penggunaan HAVING, WITH ROLLUP, dan mode ONLY_FULL_GROUP_BY][cite: 25, 101, 102]
* **Penjelasan pemakaian HAVING:** [jelaskan kondisi penyaringan kelompok pada laporan proyek][cite: 25, 101, 102]

## 7. Pembahasan dan Kendala
[kendala atau galat yang ditemui saat menjalankan kueri agregasi, cara membacanya, dan cara mengatasinya][cite: 25, 101, 102]

## 8. Kesimpulan
[2 sampai 4 kalimat kesimpulan dengan bahasa sendiri][cite: 25]

## 9. Pernyataan Penggunaan AI
[alat yang dipakai, untuk apa, dan bagian mana; tulis "tidak menggunakan" bila tidak memakai][cite: 25, 26]

## 10. Bukti Git
* **Tautan repositori:** [tautan repositori basisdata-25430096][cite: 16, 25, 26]
* **Hash commit:** [hash commit pertemuan 09 dengan pesan p09:][cite: 16, 25, 26]

## Checklist
- [ ] Identitas
- [ ] Tujuan
- [ ] Ringkasan teori
- [ ] Langkah percobaan (D)
- [ ] Titik Analisis
- [ ] Latihan (E)
- [ ] Tugas Mandiri (F)
- [ ] Pembahasan dan kendala
- [ ] Kesimpulan
- [ ] Pernyataan Penggunaan AI
- [ ] Bukti Git
- [ ] Keaslian
- [ ] Berkas wajib: p09_agregasi_<NIM>.sql berisi kueri laporan ringkasan
- [ ] Bukti tangkapan layar: Hasil laporan ringkasan (misalnya omzet per hari/bulan)
- [ ] Analisis wajib: Kaitan setiap laporan dengan KI; penjelasan pemakaian HAVING[cite: 25, 26, 102]-- ============================================================================
-- MODUL 9: FUNGSI AGREGAT DAN GROUP BY
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- Aktifkan mode ketat pengelompokan untuk sesi ini
SET SESSION sql_mode = CONCAT(@@sql_mode, ', ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Cek data lanjutan (75 nota, Sep - Okt 2026)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- D.3 KI-01: Omzet harian minggu pertama September dengan WITH ROLLUP
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3 KI-01: Omzet bulanan dengan WITH ROLLUP
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- D.4 Penyaringan kelompok dengan HAVING (kasir > 20 nota)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 9 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Laporan 1 [KI-xx]: [Tuliskan kebutuhan informasi proyek]
-- [Ganti nama tabel/kolom sesuai skema proyek akademik Anda]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_data,
       MIN([kolom_angka]) AS nilai_min,
       MAX([kolom_angka]) AS nilai_max,
       AVG([kolom_angka]) AS nilai_rata2
FROM [tabel_utama]
GROUP BY [kolom_kelompok];

-- Laporan 2 [KI-xx]: [Laporan dengan HAVING]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_transaksi
FROM [tabel_utama]
GROUP BY [kolom_kelompok]
HAVING COUNT(*) >= 1;

-- Laporan 3 [KI-xx]: [Laporan ringkasan bertingkat dengan WITH ROLLUP]
SELECT [kolom_periode],
       COUNT(*) AS total_baris,
       SUM([kolom_nilai]) AS total_nilai
FROM [tabel_utama]
GROUP BY [kolom_periode] WITH ROLLUP;

-- Laporan 4 [KI-xx]: [Laporan agregasi proyek ke-4]
-- [Lengkapi sesuai KI proyek]

-- Laporan 5 [KI-xx]: [Laporan agregasi proyek ke-5]
-- [Lengkapi sesuai KI proyek]
```[cite: 16, 19, 99, 100, 101]

---

### 2. Mentahan `laporan/p09_laporan_25430096.md`

```markdown
# Laporan Praktikum Basis Data
Pertemuan 09

**Nama:** Muhammad Fikri Misbahudin  
**NIM:** 25430096  
**Kelas:** D  
**Tanggal:** [tanggal pelaksanaan]  

## 1. Tujuan Praktikum
[tulis ulang tujuan praktikum modul 9 dengan bahasa sendiri, maksimal 5 baris][cite: 25, 99]

## 2. Ringkasan Dasar Teori
[ringkasan pemahaman sendiri atas fungsi agregat, GROUP BY, HAVING, WITH ROLLUP, dan ONLY_FULL_GROUP_BY, maksimal setengah halaman][cite: 25, 99, 100]

## 3. Hasil Langkah Percobaan
![Bukti hasil laporan ringkasan](img/[nama_berkas_gambar_ringkasan].png)
[keterangan singkat hasil kueri total nota, KI-01 harian dan bulanan, serta penyaringan HAVING pada data Kopma][cite: 25, 100, 101, 102]

## 4. Jawaban Titik Analisis

### Titik Analisis 1 (ERROR 1055 & ONLY_FULL_GROUP_BY)
[jelaskan mengapa galat 1055 muncul saat kolom non-agregat tidak ditulis di GROUP BY dan mengapa menuliskan semua kolom non-agregat di GROUP BY lebih aman][cite: 25, 100]

### Titik Analisis 2 (COUNT(DISTINCT p.id_penjualan) vs COUNT(*))
[jelaskan selisih hasil keduanya pada data September berdasarkan relasi satu nota ke banyak detail][cite: 25, 101]

### Titik Analisis 3 (WHERE vs HAVING untuk rata-rata belanja anggota)
[jelaskan dengan urutan evaluasi logis mengapa syarat "anggota saja" diletakkan di WHERE atau HAVING, lalu sertakan kuerinya][cite: 25, 101]

## 5. Hasil Latihan dan Modifikasi
[tuliskan hasil Latihan E.1 diskon 5% anggota aktif dan kembalian > Rp4.000, serta Latihan E.2 omzet per kategori per bulan dengan WITH ROLLUP dan makna baris NULL][cite: 25, 101]

## 6. Tugas Mandiri: Milestone Proyek 09
* **Berkas:** `p09_agregasi_25430096.sql`[cite: 25, 101, 102]
* **Kaitan setiap laporan dengan KI:** [petakan minimal 5 laporan ringkasan proyek `akad_096` ke kode KI masing-masing, sertakan bukti penggunaan HAVING, WITH ROLLUP, dan mode ONLY_FULL_GROUP_BY][cite: 25, 101, 102]
* **Penjelasan pemakaian HAVING:** [jelaskan kondisi penyaringan kelompok pada laporan proyek][cite: 25, 101, 102]

## 7. Pembahasan dan Kendala
[kendala atau galat yang ditemui saat menjalankan kueri agregasi, cara membacanya, dan cara mengatasinya][cite: 25, 101, 102]

## 8. Kesimpulan
[2 sampai 4 kalimat kesimpulan dengan bahasa sendiri][cite: 25]

## 9. Pernyataan Penggunaan AI
[alat yang dipakai, untuk apa, dan bagian mana; tulis "tidak menggunakan" bila tidak memakai][cite: 25, 26]

## 10. Bukti Git
* **Tautan repositori:** [tautan repositori basisdata-25430096][cite: 16, 25, 26]
* **Hash commit:** [hash commit pertemuan 09 dengan pesan p09:][cite: 16, 25, 26]

## Checklist
- [ ] Identitas
- [ ] Tujuan
- [ ] Ringkasan teori
- [ ] Langkah percobaan (D)
- [ ] Titik Analisis
- [ ] Latihan (E)
- [ ] Tugas Mandiri (F)
- [ ] Pembahasan dan kendala
- [ ] Kesimpulan
- [ ] Pernyataan Penggunaan AI
- [ ] Bukti Git
- [ ] Keaslian
- [ ] Berkas wajib: p09_agregasi_<NIM>.sql berisi kueri laporan ringkasan
- [ ] Bukti tangkapan layar: Hasil laporan ringkasan (misalnya omzet per hari/bulan)
- [ ] Analisis wajib: Kaitan setiap laporan dengan KI; penjelasan pemakaian HAVING[cite: 25, 26, 102]-- ============================================================================
-- MODUL 9: FUNGSI AGREGAT DAN GROUP BY
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- Aktifkan mode ketat pengelompokan untuk sesi ini
SET SESSION sql_mode = CONCAT(@@sql_mode, ', ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Cek data lanjutan (75 nota, Sep - Okt 2026)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- D.3 KI-01: Omzet harian minggu pertama September dengan WITH ROLLUP
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3 KI-01: Omzet bulanan dengan WITH ROLLUP
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- D.4 Penyaringan kelompok dengan HAVING (kasir > 20 nota)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 9 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Laporan 1 [KI-xx]: [Tuliskan kebutuhan informasi proyek]
-- [Ganti nama tabel/kolom sesuai skema proyek akademik Anda]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_data,
       MIN([kolom_angka]) AS nilai_min,
       MAX([kolom_angka]) AS nilai_max,
       AVG([kolom_angka]) AS nilai_rata2
FROM [tabel_utama]
GROUP BY [kolom_kelompok];

-- Laporan 2 [KI-xx]: [Laporan dengan HAVING]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_transaksi
FROM [tabel_utama]
GROUP BY [kolom_kelompok]
HAVING COUNT(*) >= 1;

-- Laporan 3 [KI-xx]: [Laporan ringkasan bertingkat dengan WITH ROLLUP]
SELECT [kolom_periode],
       COUNT(*) AS total_baris,
       SUM([kolom_nilai]) AS total_nilai
FROM [tabel_utama]
GROUP BY [kolom_periode] WITH ROLLUP;

-- Laporan 4 [KI-xx]: [Laporan agregasi proyek ke-4]
-- [Lengkapi sesuai KI proyek]

-- Laporan 5 [KI-xx]: [Laporan agregasi proyek ke-5]
-- [Lengkapi sesuai KI proyek]
```[cite: 16, 19, 99, 100, 101]

---

### 2. Mentahan `laporan/p09_laporan_25430096.md`

```markdown
# Laporan Praktikum Basis Data
Pertemuan 09

**Nama:** Muhammad Fikri Misbahudin  
**NIM:** 25430096  
**Kelas:** D  
**Tanggal:** [tanggal pelaksanaan]  

## 1. Tujuan Praktikum
[tulis ulang tujuan praktikum modul 9 dengan bahasa sendiri, maksimal 5 baris][cite: 25, 99]

## 2. Ringkasan Dasar Teori
[ringkasan pemahaman sendiri atas fungsi agregat, GROUP BY, HAVING, WITH ROLLUP, dan ONLY_FULL_GROUP_BY, maksimal setengah halaman][cite: 25, 99, 100]

## 3. Hasil Langkah Percobaan
![Bukti hasil laporan ringkasan](img/[nama_berkas_gambar_ringkasan].png)
[keterangan singkat hasil kueri total nota, KI-01 harian dan bulanan, serta penyaringan HAVING pada data Kopma][cite: 25, 100, 101, 102]

## 4. Jawaban Titik Analisis

### Titik Analisis 1 (ERROR 1055 & ONLY_FULL_GROUP_BY)
[jelaskan mengapa galat 1055 muncul saat kolom non-agregat tidak ditulis di GROUP BY dan mengapa menuliskan semua kolom non-agregat di GROUP BY lebih aman][cite: 25, 100]

### Titik Analisis 2 (COUNT(DISTINCT p.id_penjualan) vs COUNT(*))
[jelaskan selisih hasil keduanya pada data September berdasarkan relasi satu nota ke banyak detail][cite: 25, 101]

### Titik Analisis 3 (WHERE vs HAVING untuk rata-rata belanja anggota)
[jelaskan dengan urutan evaluasi logis mengapa syarat "anggota saja" diletakkan di WHERE atau HAVING, lalu sertakan kuerinya][cite: 25, 101]

## 5. Hasil Latihan dan Modifikasi
[tuliskan hasil Latihan E.1 diskon 5% anggota aktif dan kembalian > Rp4.000, serta Latihan E.2 omzet per kategori per bulan dengan WITH ROLLUP dan makna baris NULL][cite: 25, 101]

## 6. Tugas Mandiri: Milestone Proyek 09
* **Berkas:** `p09_agregasi_25430096.sql`[cite: 25, 101, 102]
* **Kaitan setiap laporan dengan KI:** [petakan minimal 5 laporan ringkasan proyek `akad_096` ke kode KI masing-masing, sertakan bukti penggunaan HAVING, WITH ROLLUP, dan mode ONLY_FULL_GROUP_BY][cite: 25, 101, 102]
* **Penjelasan pemakaian HAVING:** [jelaskan kondisi penyaringan kelompok pada laporan proyek][cite: 25, 101, 102]

## 7. Pembahasan dan Kendala
[kendala atau galat yang ditemui saat menjalankan kueri agregasi, cara membacanya, dan cara mengatasinya][cite: 25, 101, 102]

## 8. Kesimpulan
[2 sampai 4 kalimat kesimpulan dengan bahasa sendiri][cite: 25]

## 9. Pernyataan Penggunaan AI
[alat yang dipakai, untuk apa, dan bagian mana; tulis "tidak menggunakan" bila tidak memakai][cite: 25, 26]

## 10. Bukti Git
* **Tautan repositori:** [tautan repositori basisdata-25430096][cite: 16, 25, 26]
* **Hash commit:** [hash commit pertemuan 09 dengan pesan p09:][cite: 16, 25, 26]

## Checklist
- [ ] Identitas
- [ ] Tujuan
- [ ] Ringkasan teori
- [ ] Langkah percobaan (D)
- [ ] Titik Analisis
- [ ] Latihan (E)
- [ ] Tugas Mandiri (F)
- [ ] Pembahasan dan kendala
- [ ] Kesimpulan
- [ ] Pernyataan Penggunaan AI
- [ ] Bukti Git
- [ ] Keaslian
- [ ] Berkas wajib: p09_agregasi_<NIM>.sql berisi kueri laporan ringkasan
- [ ] Bukti tangkapan layar: Hasil laporan ringkasan (misalnya omzet per hari/bulan)
- [ ] Analisis wajib: Kaitan setiap laporan dengan KI; penjelasan pemakaian HAVING[cite: 25, 26, 102]-- ============================================================================
-- MODUL 9: FUNGSI AGREGAT DAN GROUP BY
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- Aktifkan mode ketat pengelompokan untuk sesi ini
SET SESSION sql_mode = CONCAT(@@sql_mode, ', ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Cek data lanjutan (75 nota, Sep - Okt 2026)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- D.3 KI-01: Omzet harian minggu pertama September dengan WITH ROLLUP
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3 KI-01: Omzet bulanan dengan WITH ROLLUP
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- D.4 Penyaringan kelompok dengan HAVING (kasir > 20 nota)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 9 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Laporan 1 [KI-xx]: [Tuliskan kebutuhan informasi proyek]
-- [Ganti nama tabel/kolom sesuai skema proyek akademik Anda]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_data,
       MIN([kolom_angka]) AS nilai_min,
       MAX([kolom_angka]) AS nilai_max,
       AVG([kolom_angka]) AS nilai_rata2
FROM [tabel_utama]
GROUP BY [kolom_kelompok];

-- Laporan 2 [KI-xx]: [Laporan dengan HAVING]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_transaksi
FROM [tabel_utama]
GROUP BY [kolom_kelompok]
HAVING COUNT(*) >= 1;

-- Laporan 3 [KI-xx]: [Laporan ringkasan bertingkat dengan WITH ROLLUP]
SELECT [kolom_periode],
       COUNT(*) AS total_baris,
       SUM([kolom_nilai]) AS total_nilai
FROM [tabel_utama]
GROUP BY [kolom_periode] WITH ROLLUP;

-- Laporan 4 [KI-xx]: [Laporan agregasi proyek ke-4]
-- [Lengkapi sesuai KI proyek]

-- Laporan 5 [KI-xx]: [Laporan agregasi proyek ke-5]
-- [Lengkapi sesuai KI proyek]
```[cite: 16, 19, 99, 100, 101]

---

### 2. Mentahan `laporan/p09_laporan_25430096.md`

```markdown
# Laporan Praktikum Basis Data
Pertemuan 09

**Nama:** Muhammad Fikri Misbahudin  
**NIM:** 25430096  
**Kelas:** D  
**Tanggal:** [tanggal pelaksanaan]  

## 1. Tujuan Praktikum
[tulis ulang tujuan praktikum modul 9 dengan bahasa sendiri, maksimal 5 baris][cite: 25, 99]

## 2. Ringkasan Dasar Teori
[ringkasan pemahaman sendiri atas fungsi agregat, GROUP BY, HAVING, WITH ROLLUP, dan ONLY_FULL_GROUP_BY, maksimal setengah halaman][cite: 25, 99, 100]

## 3. Hasil Langkah Percobaan
![Bukti hasil laporan ringkasan](img/[nama_berkas_gambar_ringkasan].png)
[keterangan singkat hasil kueri total nota, KI-01 harian dan bulanan, serta penyaringan HAVING pada data Kopma][cite: 25, 100, 101, 102]

## 4. Jawaban Titik Analisis

### Titik Analisis 1 (ERROR 1055 & ONLY_FULL_GROUP_BY)
[jelaskan mengapa galat 1055 muncul saat kolom non-agregat tidak ditulis di GROUP BY dan mengapa menuliskan semua kolom non-agregat di GROUP BY lebih aman][cite: 25, 100]

### Titik Analisis 2 (COUNT(DISTINCT p.id_penjualan) vs COUNT(*))
[jelaskan selisih hasil keduanya pada data September berdasarkan relasi satu nota ke banyak detail][cite: 25, 101]

### Titik Analisis 3 (WHERE vs HAVING untuk rata-rata belanja anggota)
[jelaskan dengan urutan evaluasi logis mengapa syarat "anggota saja" diletakkan di WHERE atau HAVING, lalu sertakan kuerinya][cite: 25, 101]

## 5. Hasil Latihan dan Modifikasi
[tuliskan hasil Latihan E.1 diskon 5% anggota aktif dan kembalian > Rp4.000, serta Latihan E.2 omzet per kategori per bulan dengan WITH ROLLUP dan makna baris NULL][cite: 25, 101]

## 6. Tugas Mandiri: Milestone Proyek 09
* **Berkas:** `p09_agregasi_25430096.sql`[cite: 25, 101, 102]
* **Kaitan setiap laporan dengan KI:** [petakan minimal 5 laporan ringkasan proyek `akad_096` ke kode KI masing-masing, sertakan bukti penggunaan HAVING, WITH ROLLUP, dan mode ONLY_FULL_GROUP_BY][cite: 25, 101, 102]
* **Penjelasan pemakaian HAVING:** [jelaskan kondisi penyaringan kelompok pada laporan proyek][cite: 25, 101, 102]

## 7. Pembahasan dan Kendala
[kendala atau galat yang ditemui saat menjalankan kueri agregasi, cara membacanya, dan cara mengatasinya][cite: 25, 101, 102]

## 8. Kesimpulan
[2 sampai 4 kalimat kesimpulan dengan bahasa sendiri][cite: 25]

## 9. Pernyataan Penggunaan AI
[alat yang dipakai, untuk apa, dan bagian mana; tulis "tidak menggunakan" bila tidak memakai][cite: 25, 26]

## 10. Bukti Git
* **Tautan repositori:** [tautan repositori basisdata-25430096][cite: 16, 25, 26]
* **Hash commit:** [hash commit pertemuan 09 dengan pesan p09:][cite: 16, 25, 26]

## Checklist
- [ ] Identitas
- [ ] Tujuan
- [ ] Ringkasan teori
- [ ] Langkah percobaan (D)
- [ ] Titik Analisis
- [ ] Latihan (E)
- [ ] Tugas Mandiri (F)
- [ ] Pembahasan dan kendala
- [ ] Kesimpulan
- [ ] Pernyataan Penggunaan AI
- [ ] Bukti Git
- [ ] Keaslian
- [ ] Berkas wajib: p09_agregasi_<NIM>.sql berisi kueri laporan ringkasan
- [ ] Bukti tangkapan layar: Hasil laporan ringkasan (misalnya omzet per hari/bulan)
- [ ] Analisis wajib: Kaitan setiap laporan dengan KI; penjelasan pemakaian HAVING[cite: 25, 26, 102]-- ============================================================================
-- MODUL 9: FUNGSI AGREGAT DAN GROUP BY
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- Aktifkan mode ketat pengelompokan untuk sesi ini
SET SESSION sql_mode = CONCAT(@@sql_mode, ', ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Cek data lanjutan (75 nota, Sep - Okt 2026)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- D.3 KI-01: Omzet harian minggu pertama September dengan WITH ROLLUP
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3 KI-01: Omzet bulanan dengan WITH ROLLUP
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- D.4 Penyaringan kelompok dengan HAVING (kasir > 20 nota)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 9 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Laporan 1 [KI-xx]: [Tuliskan kebutuhan informasi proyek]
-- [Ganti nama tabel/kolom sesuai skema proyek akademik Anda]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_data,
       MIN([kolom_angka]) AS nilai_min,
       MAX([kolom_angka]) AS nilai_max,
       AVG([kolom_angka]) AS nilai_rata2
FROM [tabel_utama]
GROUP BY [kolom_kelompok];

-- Laporan 2 [KI-xx]: [Laporan dengan HAVING]
SELECT [kolom_kelompok],
       COUNT(*) AS jumlah_transaksi
FROM [tabel_utama]
GROUP BY [kolom_kelompok]
HAVING COUNT(*) >= 1;

-- Laporan 3 [KI-xx]: [Laporan ringkasan bertingkat dengan WITH ROLLUP]
SELECT [kolom_periode],
       COUNT(*) AS total_baris,
       SUM([kolom_nilai]) AS total_nilai
FROM [tabel_utama]
GROUP BY [kolom_periode] WITH ROLLUP;

-- Laporan 4 [KI-xx]: [Laporan agregasi proyek ke-4]
-- [Lengkapi sesuai KI proyek]

-- Laporan 5 [KI-xx]: [Laporan agregasi proyek ke-5]
-- [Lengkapi sesuai KI proyek]
```[cite: 16, 19, 99, 100, 101]

---

### 2. Mentahan `laporan/p09_laporan_25430096.md`

```markdown
# Laporan Praktikum Basis Data
Pertemuan 09

**Nama:** Muhammad Fikri Misbahudin  
**NIM:** 25430096  
**Kelas:** D  
**Tanggal:** [tanggal pelaksanaan]  

## 1. Tujuan Praktikum
[tulis ulang tujuan praktikum modul 9 dengan bahasa sendiri, maksimal 5 baris][cite: 25, 99]

## 2. Ringkasan Dasar Teori
[ringkasan pemahaman sendiri atas fungsi agregat, GROUP BY, HAVING, WITH ROLLUP, dan ONLY_FULL_GROUP_BY, maksimal setengah halaman][cite: 25, 99, 100]

## 3. Hasil Langkah Percobaan
![Bukti hasil laporan ringkasan](img/[nama_berkas_gambar_ringkasan].png)
[keterangan singkat hasil kueri total nota, KI-01 harian dan bulanan, serta penyaringan HAVING pada data Kopma][cite: 25, 100, 101, 102]

## 4. Jawaban Titik Analisis

### Titik Analisis 1 (ERROR 1055 & ONLY_FULL_GROUP_BY)
[jelaskan mengapa galat 1055 muncul saat kolom non-agregat tidak ditulis di GROUP BY dan mengapa menuliskan semua kolom non-agregat di GROUP BY lebih aman][cite: 25, 100]

### Titik Analisis 2 (COUNT(DISTINCT p.id_penjualan) vs COUNT(*))
[jelaskan selisih hasil keduanya pada data September berdasarkan relasi satu nota ke banyak detail][cite: 25, 101]

### Titik Analisis 3 (WHERE vs HAVING untuk rata-rata belanja anggota)
[jelaskan dengan urutan evaluasi logis mengapa syarat "anggota saja" diletakkan di WHERE atau HAVING, lalu sertakan kuerinya][cite: 25, 101]

## 5. Hasil Latihan dan Modifikasi
[tuliskan hasil Latihan E.1 diskon 5% anggota aktif dan kembalian > Rp4.000, serta Latihan E.2 omzet per kategori per bulan dengan WITH ROLLUP dan makna baris NULL][cite: 25, 101]

## 6. Tugas Mandiri: Milestone Proyek 09
* **Berkas:** `p09_agregasi_25430096.sql`[cite: 25, 101, 102]
* **Kaitan setiap laporan dengan KI:** [petakan minimal 5 laporan ringkasan proyek `akad_096` ke kode KI masing-masing, sertakan bukti penggunaan HAVING, WITH ROLLUP, dan mode ONLY_FULL_GROUP_BY][cite: 25, 101, 102]
* **Penjelasan pemakaian HAVING:** [jelaskan kondisi penyaringan kelompok pada laporan proyek][cite: 25, 101, 102]

## 7. Pembahasan dan Kendala
[kendala atau galat yang ditemui saat menjalankan kueri agregasi, cara membacanya, dan cara mengatasinya][cite: 25, 101, 102]

## 8. Kesimpulan
[2 sampai 4 kalimat kesimpulan dengan bahasa sendiri][cite: 25]

## 9. Pernyataan Penggunaan AI
[alat yang dipakai, untuk apa, dan bagian mana; tulis "tidak menggunakan" bila tidak memakai][cite: 25, 26]

## 10. Bukti Git
* **Tautan repositori:** [tautan repositori basisdata-25430096][cite: 16, 25, 26]
* **Hash commit:** [hash commit pertemuan 09 dengan pesan p09:][cite: 16, 25, 26]

## Checklist
- [ ] Identitas
- [ ] Tujuan
- [ ] Ringkasan teori
- [ ] Langkah percobaan (D)
- [ ] Titik Analisis
- [ ] Latihan (E)
- [ ] Tugas Mandiri (F)
- [ ] Pembahasan dan kendala
- [ ] Kesimpulan
- [ ] Pernyataan Penggunaan AI
- [ ] Bukti Git
- [ ] Keaslian
- [ ] Berkas wajib: p09_agregasi_<NIM>.sql berisi kueri laporan ringkasan
- [ ] Bukti tangkapan layar: Hasil laporan ringkasan (misalnya omzet per hari/bulan)
- [ ] Analisis wajib: Kaitan setiap laporan dengan KI; penjelasan pemakaian HAVING[cite: 25, 26, 102]