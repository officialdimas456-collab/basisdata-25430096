-- ============================================================================
-- MODUL 12: TAMPILAN (VIEW) DAN INDEKS
-- Nama  : Muhammad Fikri Misbahudin
-- NPM   : 25430096
-- Kelas : D
-- ============================================================================

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN (KOPMA - kopma_096)
-- ----------------------------------------------------------------------------
-- USE kopma_096;

-- D.1 Membuat VIEW laporan bulanan (KI-01)
CREATE OR REPLACE VIEW v_ringkasan_bulanan_096 AS
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m');

-- Memanggil VIEW layaknya tabel
SELECT * FROM v_ringkasan_bulanan_096 ORDER BY bulan;

-- D.2 Membuat VIEW ringkasan stok dengan status menipis
CREATE OR REPLACE VIEW v_stok_barang_096 AS
SELECT kode_barang, nama_barang, stok_barang, harga_jual_barang,
       CASE
           WHEN stok_barang < 15 THEN 'Menipis'
           WHEN stok_barang < 40 THEN 'Sedang'
           ELSE 'Aman'
       END AS status_stok
FROM barang;

SELECT * FROM v_stok_barang_096 WHERE status_stok = 'Menipis';

-- D.3 Menguji keterbatasan pembaruan pada VIEW bertipe agregat
-- UPDATE v_ringkasan_bulanan_096 SET omzet = 0 WHERE bulan = '2026-09';

-- D.4 Mengukur rencana eksekusi sebelum dan sesudah membuat indeks
EXPLAIN
SELECT id_penjualan, tgl_penjualan, id_anggota
FROM penjualan
WHERE tgl_penjualan >= '2026-10-01' AND tgl_penjualan < '2026-11-01';

CREATE INDEX idx_penjualan_tgl_096 ON penjualan(tgl_penjualan);

EXPLAIN
SELECT id_penjualan, tgl_penjualan, id_anggota
FROM penjualan
WHERE tgl_penjualan >= '2026-10-01' AND tgl_penjualan < '2026-11-01';

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS MANDIRI - MILESTONE PROYEK 12 (AKADEMIK - akad_096)
-- ----------------------------------------------------------------------------
-- USE akad_096;

-- VIEW 1 [KI-xx]: [Tuliskan tujuan tampilan proyek akademik]
CREATE OR REPLACE VIEW v_[nama_view_1]_096 AS
SELECT [kolom_1], [kolom_2], COUNT(*) AS jumlah_data
FROM [tabel_1] t1
JOIN [tabel_2] t2 ON t2.[fk] = t1.[pk]
GROUP BY [kolom_1], [kolom_2];

-- VIEW 2 [KI-xx]: [Tuliskan tujuan tampilan kedua proyek akademik]
CREATE OR REPLACE VIEW v_[nama_view_2]_096 AS
SELECT [kolom_a], [kolom_b],
       CASE
           WHEN [kondisi_1] THEN '[label_1]'
           WHEN [kondisi_2] THEN '[label_2]'
           ELSE '[label_3]'
       END AS status_ringkasan
FROM [tabel_utama];

-- Indeks 1: [Tuliskan kolom dan alasan pembuatan indeks berdasarkan kueri sering dipakai]
CREATE INDEX idx_[tabel_1]_[kolom_filter]_096 ON [tabel_1]([kolom_filter]);

-- Indeks 2: [Tuliskan kolom dan alasan pembuatan indeks kedua]
CREATE INDEX idx_[tabel_2]_[kolom_join_atau_cari]_096 ON [tabel_2]([kolom_join_atau_cari]);

-- Uji EXPLAIN sebelum dan sesudah indeks pada kueri proyek
EXPLAIN SELECT [kolom_pilihan] FROM [tabel_1] WHERE [kolom_filter] = '[nilai_uji]';