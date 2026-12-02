-- ============================================================
-- Tarif denda per jam yang diatur admin pada setiap mobil.
-- Jalankan di Supabase SQL Editor.
-- ============================================================

-- 1. Kolom tarif denda per jam di katalog admin.
alter table public.katalog
  add column if not exists denda_per_jam numeric not null default 0;

-- 2. Isi tarif awal dari harga sewa / 24 untuk mobil yang belum diatur.
update public.katalog
set denda_per_jam = price / 24.0
where coalesce(denda_per_jam, 0) <= 0
  and coalesce(price, 0) > 0;

-- 3. Verifikasi.
select id_mobil, nama_mobil, price, denda_per_jam
from public.katalog
order by id_mobil desc
limit 20;
