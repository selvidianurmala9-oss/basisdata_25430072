-- =========================================================
-- Milestone Proyek 11: Subquery dan Operasi Himpunan
-- Proyek   : Toko Daring Serba Digital SDN
-- Nama     : Selvi Dia Nurmala
-- NIM      : 25430072
-- Kelas    : C
-- Database : toko_072
-- Berkas   : p11_subquery_25430072.sql
-- =========================================================
-- Catatan:
-- Nama tabel dan kolom disesuaikan dengan struktur proyek
-- pada Modul 10 (P10).
-- =========================================================

USE toko_072;

SET SESSION sql_mode =
CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');


-- ---------------------------------------------------------
-- PEMERIKSAAN AWAL
-- Memeriksa kolom yang memperbolehkan NULL dan struktur
-- pesanan. Hasilnya menentukan apakah jebakan NOT IN dapat
-- muncul pada proyek ini.
-- Hasil nyata: kolom nullable = pelanggan.no_hp_pelanggan,
-- pembayaran.tanggal_pembayaran, pengiriman.tanggal_pengiriman,
-- pengiriman.nomor_resi. pesanan.id_pelanggan = NOT NULL.
-- ---------------------------------------------------------

SELECT
    table_name,
    column_name,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'toko_072'
  AND is_nullable = 'YES'
ORDER BY table_name, ordinal_position;

DESCRIBE pesanan;


-- ---------------------------------------------------------
-- KUERI 1: SUBQUERY SKALAR
-- Produk dengan stok di atas rata-rata stok seluruh produk.
--
-- Hasil nyata: 2 produk, yaitu Flashdisk 64GB (60) dan
-- Mouse Wireless (50).
-- ---------------------------------------------------------

SELECT
    kode_produk,
    nama_produk,
    stok_produk
FROM produk
WHERE stok_produk > (
    SELECT AVG(stok_produk)
    FROM produk
)
ORDER BY stok_produk DESC;


-- ---------------------------------------------------------
-- KUERI 2: NOT EXISTS
-- Pelanggan yang belum pernah melakukan pesanan.
-- Hasil nyata: Empty set.
-- ---------------------------------------------------------

SELECT
    pl.id_pelanggan,
    pl.nama_pelanggan
FROM pelanggan pl
WHERE NOT EXISTS (
    SELECT 1
    FROM pesanan ps
    WHERE ps.id_pelanggan = pl.id_pelanggan
);


-- ---------------------------------------------------------
-- KUERI 3: DERIVED TABLE
-- Rata-rata nilai produk per pesanan.
-- Hasil nyata: 2.714.000.
-- ---------------------------------------------------------

SELECT
    ROUND(AVG(t.nilai), 0) AS rata_nilai_pesanan
FROM (
    SELECT
        dp.no_pesanan,
        SUM(
            dp.jumlah_produk *
            dp.harga_saat_transaksi
        ) AS nilai
    FROM detail_pesanan dp
    GROUP BY dp.no_pesanan
) AS t;


-- ---------------------------------------------------------
-- KUERI 4: INTERSECT
-- Pesanan yang sudah Lunas dan sudah Terkirim.
-- Hasil nyata: 5 pesanan.
-- ---------------------------------------------------------

SELECT no_pesanan
FROM pembayaran
WHERE status_pembayaran = 'Lunas'

INTERSECT

SELECT no_pesanan
FROM pengiriman
WHERE status_pengiriman = 'Terkirim';


-- ---------------------------------------------------------
-- KUERI 5: EXCEPT
-- Pesanan Lunas yang belum Terkirim.
-- Hasil nyata: 3 pesanan.
-- ---------------------------------------------------------

SELECT no_pesanan
FROM pembayaran
WHERE status_pembayaran = 'Lunas'

EXCEPT

SELECT no_pesanan
FROM pengiriman
WHERE status_pengiriman = 'Terkirim';


-- ---------------------------------------------------------
-- KUERI 6: VERSI SUBQUERY (NOT EXISTS) DARI KUERI 5
-- Hasil nyata: 3 pesanan.
-- ---------------------------------------------------------

SELECT DISTINCT
    pb.no_pesanan
FROM pembayaran pb
WHERE pb.status_pembayaran = 'Lunas'
  AND NOT EXISTS (
      SELECT 1
      FROM pengiriman pg
      WHERE pg.no_pesanan = pb.no_pesanan
        AND pg.status_pengiriman = 'Terkirim'
  );


-- ---------------------------------------------------------
-- KUERI 7: VERSI JOIN DARI KUERI 5
-- Hasil nyata: 3 pesanan.
-- ---------------------------------------------------------

SELECT
    pb.no_pesanan
FROM pembayaran pb
INNER JOIN pengiriman pg
    ON pg.no_pesanan = pb.no_pesanan
WHERE pb.status_pembayaran = 'Lunas'
  AND pg.status_pengiriman <> 'Terkirim';


-- ---------------------------------------------------------
-- UJI JEBAKAN NOT IN PADA PELANGGAN
-- pesanan.id_pelanggan berstatus NOT NULL.
-- Hasil nyata: Empty set pada ketiga cara.
-- ---------------------------------------------------------

-- Cara 1: NOT IN.

SELECT
    id_pelanggan,
    nama_pelanggan
FROM pelanggan
WHERE id_pelanggan NOT IN (
    SELECT id_pelanggan
    FROM pesanan
);


-- Cara 2: NOT EXISTS.

SELECT
    pl.id_pelanggan,
    pl.nama_pelanggan
FROM pelanggan pl
WHERE NOT EXISTS (
    SELECT 1
    FROM pesanan ps
    WHERE ps.id_pelanggan = pl.id_pelanggan
);


-- Cara 3: NOT IN dengan membuang NULL.

SELECT
    id_pelanggan,
    nama_pelanggan
FROM pelanggan
WHERE id_pelanggan NOT IN (
    SELECT id_pelanggan
    FROM pesanan
    WHERE id_pelanggan IS NOT NULL
);


-- ---------------------------------------------------------
-- KASUS UJI JEBAKAN NOT IN DENGAN KOLOM NULLABLE
-- Kolom pengiriman.nomor_resi memperbolehkan NULL.
-- Hasil diagnostik:
-- Belum Dikirim = 2 (ada_resi 0).
-- Dalam Pengiriman = 3 (ada_resi 3).
-- Terkirim = 5 (ada_resi 5).
-- ---------------------------------------------------------

SELECT
    status_pengiriman,
    COUNT(*) AS jumlah,
    COUNT(nomor_resi) AS ada_resi
FROM pengiriman
GROUP BY status_pengiriman;


-- Cara 1: NOT IN.
-- Hasil nyata: Empty set karena subquery mengandung NULL.

SELECT
    pg.no_pesanan,
    pg.nomor_resi
FROM pengiriman pg
WHERE pg.status_pengiriman <> 'Belum Dikirim'
  AND pg.nomor_resi IS NOT NULL
  AND pg.nomor_resi NOT IN (
      SELECT nomor_resi
      FROM pengiriman
      WHERE status_pengiriman = 'Belum Dikirim'
  );


-- Cara 2: NOT EXISTS.
-- Hasil nyata: 8 baris.

SELECT
    pg.no_pesanan,
    pg.nomor_resi
FROM pengiriman pg
WHERE pg.status_pengiriman <> 'Belum Dikirim'
  AND pg.nomor_resi IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM pengiriman x
      WHERE x.status_pengiriman = 'Belum Dikirim'
        AND x.nomor_resi = pg.nomor_resi
  );


-- Cara 3: NOT IN dengan membuang NULL.
-- Hasil nyata: 8 baris, sama dengan Cara 2.

SELECT
    pg.no_pesanan,
    pg.nomor_resi
FROM pengiriman pg
WHERE pg.status_pengiriman <> 'Belum Dikirim'
  AND pg.nomor_resi IS NOT NULL
  AND pg.nomor_resi NOT IN (
      SELECT nomor_resi
      FROM pengiriman
      WHERE status_pengiriman = 'Belum Dikirim'
        AND nomor_resi IS NOT NULL
  );


-- =========================================================
-- AKHIR MILESTONE PROYEK 11
-- =========================================================