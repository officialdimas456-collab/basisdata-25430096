-- ============================================================================
-- MODUL 10: MENGHUBUNGKAN TABEL DENGAN JOIN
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

-- D.1 INNER JOIN: Barang terlaris bulan Oktober (KI-02)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- D.2 JOIN tiga tabel: Anggota dengan belanja terbesar (KI-04)
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p ON p.id_anggota = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- D.3 LEFT JOIN: Barang yang belum pernah terjual
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- D.4 Membuktikan perkalian Kartesius
SELECT COUNT(*) AS baris_kartesius
FROM penjualan, detail_penjualan;

SELECT COUNT(*) AS baris_dengan_join
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 10 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Kueri 1 [KI-xx] (JOIN 3 tabel): [Tuliskan tujuan kueri]
-- Jalur ERD: [entitas_1] -> [entitas_2] -> [entitas_3]
SELECT [kolom_1], [kolom_2], COUNT(*) AS jumlah_data
FROM [tabel_1] t1
JOIN [tabel_2] t2 ON t2.[fk_1] = t1.[pk_1]
JOIN [tabel_3] t3 ON t3.[fk_2] = t2.[pk_2]
GROUP BY [kolom_1], [kolom_2];

-- Kueri 2 [KI-xx] (LEFT JOIN tanpa pasangan): [Tuliskan tujuan kueri]
-- Jalur ERD: [entitas_induk] -> [entitas_anak]
SELECT t1.[kode_atau_id], t1.[nama_atau_label], COUNT(t2.[fk]) AS jumlah_pasangan
FROM [tabel_induk] t1
LEFT JOIN [tabel_anak] t2 ON t2.[fk] = t1.[pk]
GROUP BY t1.[pk], t1.[kode_atau_id], t1.[nama_atau_label]
HAVING COUNT(t2.[fk]) = 0;

-- Kueri 3 [KI-xx] (JOIN + agregasi): [Tuliskan tujuan kueri]
-- Jalur ERD: [entitas_a] -> [entitas_b]
SELECT t1.[kolom_kelompok], SUM(t2.[kolom_angka]) AS total_nilai
FROM [tabel_a] t1
JOIN [tabel_b] t2 ON t2.[fk] = t1.[pk]
GROUP BY t1.[pk], t1.[kolom_kelompok];

-- Kueri 4 [KI-xx] (Self JOIN atau JOIN lintas tabel): [Tuliskan tujuan kueri]
-- Jalur ERD: [entitas_x] -> [entitas_x] (atau [entitas_x] -> [entitas_y])
-- [Lengkapi sesuai skema proyek akademik]

-- Kueri 5 [KI-xx] (JOIN lintas tabel ke-5): [Tuliskan tujuan kueri]
-- Jalur ERD: [entitas_m] -> [entitas_n]
-- [Lengkapi sesuai skema proyek akademik]
```[cite: 106, 107]

---

### 2. Mentahan `laporan/p10_laporan_25430096.md`

```markdown
# Laporan Praktikum Basis Data
Pertemuan 10

**Nama:** Muhammad Fikri Misbahudin  
**NIM:** 25430096  
**Kelas:** D  
**Tanggal:** [tanggal pelaksanaan]  

## 1. Tujuan Praktikum
[tulis ulang tujuan praktikum modul 10 dengan bahasa sendiri, maksimal 5 baris][cite: 25, 104]

## 2. Ringkasan Dasar Teori
[ringkasan pemahaman sendiri atas JOIN berdasarkan relasi ERD, INNER JOIN, LEFT JOIN, self join, dan perkalian Kartesius, maksimal setengah halaman][cite: 25, 104, 106]

## 3. Hasil Langkah Percobaan
![Bukti hasil INNER JOIN dan LEFT JOIN](img/[nama_berkas_gambar_join].png)
[keterangan singkat hasil kueri KI-02 barang terlaris, KI-04 anggota belanja terbesar, LEFT JOIN barang tanpa pasangan, serta pembuktian perkalian Kartesius pada data Kopma][cite: 25, 106, 107, 108]

## 4. Jawaban Titik Analisis

### Titik Analisis 1 (Roti Cokelat Terlaris & Stok Menipis)
[tuliskan informasi yang perlu disampaikan ke petugas gudang dan usulan kueri gabungan antara penjualan/detail_penjualan dan barang][cite: 25, 107]

### Titik Analisis 2 (COUNT(d.id_barang) vs COUNT(*) pada LEFT JOIN)
[jelaskan mengapa Wafer Cokelat bernilai 1 dan hilang dari hasil saat memakai COUNT(*), kaitkan dengan perilaku COUNT terhadap NULL di Modul 9][cite: 25, 107]

### Titik Analisis 3 (Mendeteksi Perkalian Kartesius)
[sebutkan cara cepat mendeteksi perkalian Kartesius sebelum menjalankan agregasi tanpa menghitung manual][cite: 25, 107]

## 5. Hasil Latihan dan Modifikasi
[tuliskan hasil Latihan E.1 nota Oktober beserta kasir dan anggota dengan label "Umum" untuk pembeli umum, serta Latihan E.2 pembuktian AB-04 harga Pulpen Gel 0.5 sebelum dan sesudah 15 Oktober][cite: 25, 107]

## 6. Tugas Mandiri: Milestone Proyek 10
* **Berkas:** `p10_join_25430096.sql`[cite: 25, 107, 108]
* **Perbedaan hasil antarjenis JOIN pada data proyek:** [bandingkan hasil INNER JOIN dan LEFT JOIN pada data proyek `akad_096`, termasuk baris tanpa pasangan dan jalur ERD tiap kueri][cite: 25, 107, 108]

## 7. Pembahasan dan Kendala
[kendala atau galat yang ditemui saat menyusun kueri JOIN—seperti ambiguitas kolom, syarat tabel kanan pada LEFT JOIN, atau hasil agregasi berlebih—cara membacanya, dan cara mengatasinya][cite: 25, 107, 108]

## 8. Kesimpulan
[2 sampai 4 kalimat kesimpulan dengan bahasa sendiri][cite: 25]

## 9. Pernyataan Penggunaan AI
[alat yang dipakai, untuk apa, dan bagian mana; tulis "tidak menggunakan" bila tidak memakai][cite: 25, 26]

## 10. Bukti Git
* **Tautan repositori:** [tautan repositori basisdata-25430096][cite: 16, 25, 26]
* **Hash commit:** [hash commit pertemuan 10 dengan pesan p10:][cite: 16, 25, 26]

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
- [ ] Berkas wajib: p10_join_<NIM>.sql berisi kueri relasional
- [ ] Bukti tangkapan layar: Hasil INNER dan LEFT JOIN, termasuk kasus data tanpa pasangan
- [ ] Analisis wajib: Perbedaan hasil antarjenis JOIN pada data proyek[cite: 25, 26, 108]