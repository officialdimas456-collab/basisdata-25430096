-- ============================================================================
-- MODUL 11: SUBQUERY DAN OPERASI HIMPUNAN
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Subquery skalar: Barang dengan harga jual di atas rata-rata semua barang
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC;

-- D.2 Perbandingan NOT IN dan NOT EXISTS (anggota tanpa riwayat belanja)
-- Cara 1: NOT IN (hasil 0 baris jika subquery mengandung NULL)
SELECT no_anggota, nama_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- Cara 2: NOT EXISTS (mengembalikan A-0459 dan A-0466)
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
WHERE NOT EXISTS (
    SELECT 1
    FROM penjualan p
    WHERE p.id_anggota = a.id_anggota
);

-- D.3 Tabel turunan: Rata-rata total per nota
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (
    SELECT d.id_penjualan,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
    FROM detail_penjualan d
    GROUP BY d.id_penjualan
) AS t;

-- D.4 Operasi himpunan: INTERSECT dan EXCEPT pada id_barang
SELECT id_barang
FROM detail_pembelian
INTERSECT
SELECT id_barang
FROM detail_penjualan;

SELECT id_barang
FROM detail_pembelian
EXCEPT
SELECT id_barang
FROM detail_penjualan;

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 11 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- Kueri 1 [Subquery skalar]: [Tuliskan pertanyaan bisnis proyek akademik]
SELECT [kolom_1], [kolom_angka]
FROM [tabel_utama]
WHERE [kolom_angka] > (SELECT AVG([kolom_angka]) FROM [tabel_utama]);

-- Kueri 2 [EXISTS / NOT EXISTS]: [Tuliskan pertanyaan bisnis proyek akademik]
SELECT t1.[kolom_1], t1.[kolom_2]
FROM [tabel_induk] t1
WHERE NOT EXISTS (
    SELECT 1
    FROM [tabel_relasi] t2
    WHERE t2.[fk] = t1.[pk]
);

-- Kueri 3 [Tabel turunan di FROM]: [Tuliskan pertanyaan bisnis proyek akademik]
SELECT AVG(sub.[nilai_agregat]) AS rata_rata_kelompok
FROM (
    SELECT [fk_kelompok], SUM([kolom_angka]) AS nilai_agregat
    FROM [tabel_detail]
    GROUP BY [fk_kelompok]
) AS sub;

-- Kueri 4 [Operasi himpunan 1 - UNION / UNION ALL / INTERSECT / EXCEPT]:
-- [Tuliskan tujuan operasi himpunan pada proyek akademik]
SELECT [kolom_setara] FROM [tabel_kiri]
INTERSECT
SELECT [kolom_setara] FROM [tabel_kanan];

-- Kueri 5 [Operasi himpunan 2 - UNION / UNION ALL / INTERSECT / EXCEPT]:
-- [Tuliskan tujuan operasi himpunan kedua pada proyek akademik]
SELECT [kolom_setara] FROM [tabel_kiri]
EXCEPT
SELECT [kolom_setara] FROM [tabel_kanan];

-- Uji jebakan NOT IN pada data proyek (sertakan kasus kolom NULL atau jelaskan keamanannya)
SELECT [kolom_1]
FROM [tabel_induk]
WHERE [pk] NOT IN (SELECT [fk_boleh_null] FROM [tabel_relasi]);