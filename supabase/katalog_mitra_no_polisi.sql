-- ============================================================
-- Migrasi: Nomor polisi pada katalog mitra
-- Jalankan di Supabase SQL Editor.
-- ============================================================

alter table public.katalog_mitra
  add column if not exists no_polisi_mitra text;

-- Cek hasil
select id_mobil_mitra, nama_mobil_mitra, no_polisi_mitra
from public.katalog_mitra
order by id_mobil_mitra desc;
