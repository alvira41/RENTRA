-- ============================================================
-- Simpan jam ambil dan jam kembali pada detail pesanan.
-- Jalankan di Supabase SQL Editor.
-- ============================================================

-- 1. Pastikan kolom tanggal menyimpan tanggal + jam.
alter table public.order_details
  alter column tanggal_pinjam type timestamp without time zone
    using tanggal_pinjam::timestamp without time zone,
  alter column tanggal_kembali type timestamp without time zone
    using tanggal_kembali::timestamp without time zone;

-- 2. Data lama yang terlanjur tersimpan sebagai tanggal saja (00:00)
--    diberi jam default 10:00 sesuai jam awal checkout.
update public.order_details
set tanggal_pinjam = date_trunc('day', tanggal_pinjam) + interval '10 hours'
where tanggal_pinjam = date_trunc('day', tanggal_pinjam);

update public.order_details
set tanggal_kembali = date_trunc('day', tanggal_kembali) + interval '10 hours'
where tanggal_kembali = date_trunc('day', tanggal_kembali);

-- 3. Verifikasi.
select id_order_details, tanggal_pinjam, tanggal_kembali
from public.order_details
order by id_order_details desc
limit 20;
