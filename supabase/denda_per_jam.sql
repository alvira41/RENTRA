-- ============================================================
-- Denda dihitung per jam
-- Jalankan di Supabase SQL Editor.
-- ============================================================

-- 1. Simpan tanggal + jam pada detail sewa (timestamp tanpa zona waktu).
alter table public.order_details
  alter column tanggal_pinjam type timestamp without time zone
    using tanggal_pinjam::timestamp without time zone,
  alter column tanggal_kembali type timestamp without time zone
    using tanggal_kembali::timestamp without time zone;

-- 2. Simpan tanggal + jam pada denda.
alter table public.denda
  alter column tanggal_kembali_seharusnya type timestamp without time zone
    using tanggal_kembali_seharusnya::timestamp without time zone,
  alter column tanggal_kembali_aktual type timestamp without time zone
    using tanggal_kembali_aktual::timestamp without time zone;

-- 3. Kolom perhitungan per jam.
alter table public.denda
  add column if not exists denda_per_jam numeric,
  add column if not exists keterlambatan_jam integer;

-- 4. Isi data lama (dari hitungan per hari) agar tetap tampil.
update public.denda
set denda_per_jam = coalesce(denda_per_jam, denda_per_hari / 24.0),
    keterlambatan_jam = coalesce(keterlambatan_jam, keterlambatan_hari * 24)
where denda_per_jam is null or keterlambatan_jam is null;

-- 5. Hapus denda bernilai 0 (pengembalian tepat waktu / data lama).
delete from public.denda
where coalesce(total_denda, 0) <= 0;

-- 6. Verifikasi.
select id_denda, keterlambatan_jam, denda_per_jam, total_denda
from public.denda
order by id_denda desc
limit 20;
