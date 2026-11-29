-- =========================================================
-- Modul 11: Subquery dan Operasi Himpunan
-- Nama     : Selvi Dia Nurmala
-- NIM      : 25430072
-- Kelas    : C
-- Database : kopma_072
-- Berkas   : p11_subquery_kopma_25430072.sql
-- =========================================================
-- Catatan:
-- Pengujian menggunakan database kopma_072.
-- Data penjualan terdiri dari 3 nota dan 7 detail penjualan.
-- Terdapat 3 anggota dan 4 barang.
-- Data pembelian uji ditambahkan menggunakan faktur
-- P11-UJI-072-01.
-- Barang yang dibeli: Pulpen Gel 0.5, Air Mineral 600,
-- dan Roti Cokelat, masing-masing sebanyak 20 buah
-- dengan harga satuan Rp3.000.
-- Data pembelian tersebut merupakan data uji tambahan.
-- Hasil dapat berbeda dari contoh modul karena jumlah data
-- yang digunakan berbeda.
-- =========================================================


USE kopma_072;

SET SESSION sql_mode =
CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');


-- ---------------------------------------------------------
-- PEMERIKSAAN AWAL
-- Hasil nyata:
-- MariaDB 10.4.32
-- anggota_total = 3
-- nota_tanpa_anggota = 1
-- baris_detail_pembelian = 3
-- ---------------------------------------------------------

SELECT VERSION();

SELECT COUNT(*) AS anggota_total
FROM anggota;

SELECT COUNT(*) AS nota_tanpa_anggota
FROM penjualan
WHERE id_anggota IS NULL;

SELECT COUNT(*) AS baris_detail_pembelian
FROM detail_pembelian;


-- ---------------------------------------------------------
-- D.1: SUBQUERY SKALAR
-- Mencari barang dengan harga di atas rata-rata.
-- Hasil nyata:
-- Buku Tulis 58 = Rp6.500
-- Roti Cokelat = Rp5.000
-- ---------------------------------------------------------

SELECT
    kode_barang,
    nama_barang,
    harga_jual_barang
FROM barang
WHERE harga_jual_barang > (
    SELECT AVG(harga_jual_barang)
    FROM barang
)
ORDER BY harga_jual_barang DESC;


-- ---------------------------------------------------------
-- D.2: NOT IN DAN NOT EXISTS
-- Mencari anggota yang belum pernah berbelanja.
-- ---------------------------------------------------------

-- Cara 1: NOT IN
-- Hasil nyata: Empty set.
-- Penyebab: subquery mengandung NULL.

SELECT
    no_anggota,
    nama_anggota
FROM anggota
WHERE id_anggota NOT IN (
    SELECT id_anggota
    FROM penjualan
);


-- Cara 2: NOT EXISTS
-- Hasil nyata: A-0003 Citra (nonaktif).

SELECT
    a.no_anggota,
    a.nama_anggota,
    a.status_anggota
FROM anggota a
WHERE NOT EXISTS (
    SELECT 1
    FROM penjualan p
    WHERE p.id_anggota = a.id_anggota
);


-- Titik Analisis 1:
-- Perbaikan NOT IN dengan menghilangkan NULL.
-- Hasil nyata: A-0003 Citra.
-- Hasil sama dengan NOT EXISTS.

SELECT
    no_anggota,
    nama_anggota
FROM anggota
WHERE id_anggota NOT IN (
    SELECT id_anggota
    FROM penjualan
    WHERE id_anggota IS NOT NULL
);


-- ---------------------------------------------------------
-- D.3: DERIVED TABLE
-- Menghitung rata-rata total penjualan per nota.
-- Hasil nyata: Rp21.833.
-- Perhitungan: Rp65.500 / 3 nota.
-- ---------------------------------------------------------

SELECT
    ROUND(AVG(t.total), 0) AS rata_nota
FROM (
    SELECT
        d.id_penjualan,
        SUM(
            d.qty_detail_penjualan *
            d.harga_satuan_detail_penjualan
        ) AS total
    FROM detail_penjualan d
    GROUP BY d.id_penjualan
) AS t;


-- Titik Analisis 2:
-- Menghitung rata-rata nilai per baris detail penjualan.
-- Hasil nyata: Rp9.357.
-- Perhitungan: Rp65.500 / 7 baris detail.
-- ---------------------------------------------------------

SELECT
    ROUND(
        AVG(
            d.qty_detail_penjualan *
            d.harga_satuan_detail_penjualan
        ), 0
    ) AS rata_per_item
FROM detail_penjualan d;


-- ---------------------------------------------------------
-- D.4: OPERASI HIMPUNAN
-- INTERSECT: barang yang dibeli dan terjual.
-- EXCEPT: barang yang dibeli tetapi belum terjual.
--
-- Hasil nyata:
-- INTERSECT: id_barang 1, 3, dan 4.
-- EXCEPT: Empty set.
-- Data pembelian berasal dari faktur uji.
-- ---------------------------------------------------------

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


-- Titik Analisis 3:
-- Alternatif EXCEPT menggunakan LEFT JOIN.
-- Hasil nyata: Empty set.

SELECT DISTINCT
    b.id_barang,
    b.nama_barang
FROM detail_pembelian dpb
INNER JOIN barang b
    ON b.id_barang = dpb.id_barang
LEFT JOIN detail_penjualan dpj
    ON dpj.id_barang = dpb.id_barang
WHERE dpj.id_barang IS NULL;


-- ---------------------------------------------------------
-- E.1: INTERSECT DENGAN IN DAN EXISTS
-- Membandingkan IN dan EXISTS dengan INTERSECT.
--
-- Hasil nyata:
-- IN: id_barang 1, 3, dan 4.
-- EXISTS: id_barang 1, 3, dan 4.
-- Hasil keduanya sama dengan INTERSECT.
-- ---------------------------------------------------------

-- Menggunakan IN.

SELECT DISTINCT id_barang
FROM detail_pembelian
WHERE id_barang IN (
    SELECT id_barang
    FROM detail_penjualan
);


-- Menggunakan EXISTS.

SELECT DISTINCT dpb.id_barang
FROM detail_pembelian dpb
WHERE EXISTS (
    SELECT 1
    FROM detail_penjualan dpj
    WHERE dpj.id_barang = dpb.id_barang
);


-- ---------------------------------------------------------
-- E.2: UNION ALL
-- Menggabungkan kontak anggota dan pemasok.
--
-- Hasil nyata:
-- 5 baris, terdiri dari 3 anggota dan 2 pemasok.
-- Data diurutkan berdasarkan nama.
-- ---------------------------------------------------------

SELECT
    nama_anggota AS nama,
    no_hp_anggota AS kontak,
    'Anggota' AS jenis
FROM anggota

UNION ALL

SELECT
    nama_pemasok,
    telepon_pemasok,
    'Pemasok'
FROM pemasok

ORDER BY nama;


-- =========================================================
-- AKHIR MODUL 11
-- =========================================================