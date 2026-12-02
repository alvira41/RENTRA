-- ============================================================
-- FIX: Jam pada Status Rental Pelanggan tidak lagi tampil 00:00
-- Jalankan di Supabase SQL Editor.
--
-- Penyebab: kolom tanggal_pinjam / tanggal_kembali masih bertipe
-- "date", sehingga jam dari aplikasi dibuang dan tersimpan 00:00.
-- Solusi: ubah ke "timestamp without time zone" agar jam ikut tersimpan.
-- ============================================================

-- 0. Cek tipe kolom saat ini.
--    Jika data_type = "date" -> jam memang pasti hilang menjadi 00:00.
select column_name, data_type
from information_schema.columns
where table_schema = 'public'
  and table_name = 'order_details'
  and column_name in ('tanggal_pinjam', 'tanggal_kembali');

-- 1. Ubah kolom date -> timestamp tanpa zona waktu.
alter table public.order_details
  alter column tanggal_pinjam type timestamp without time zone
    using tanggal_pinjam::timestamp without time zone,
  alter column tanggal_kembali type timestamp without time zone
    using tanggal_kembali::timestamp without time zone;

-- 2. Perbaiki data lama yang terlanjur tersimpan 00:00
--    (hasil konversi dari kolom date). Diberi jam default 10:00
--    sesuai jam awal checkout di aplikasi.
--    Catatan: migrasi sekali jalan. Order baru tidak akan tersentuh
--    karena sudah menyimpan jam sesuai pilihan pelanggan.
update public.order_details
set tanggal_pinjam = date_trunc('day', tanggal_pinjam) + interval '10 hours'
where tanggal_pinjam::time = time '00:00:00';

update public.order_details
set tanggal_kembali = date_trunc('day', tanggal_kembali) + interval '10 hours'
where tanggal_kembali::time = time '00:00:00';

-- 3. Verifikasi: pastikan jam sudah bukan 00:00.
select id_order_details, tanggal_pinjam, tanggal_kembali
from public.order_details
order by id_order_details desc
limit 20;
