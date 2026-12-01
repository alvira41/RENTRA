-- ============================================================
-- Nomor polisi unik (tidak boleh dobel)
-- Jalankan di Supabase SQL Editor.
-- ============================================================

-- 1. Cek duplikat yang sudah ada. Hasil HARUS kosong sebelum index dibuat.
select lower(btrim(no_polisi)) as nopol, count(*) as jumlah
from public.katalog
where no_polisi is not null and btrim(no_polisi) <> ''
group by 1
having count(*) > 1;

select lower(btrim(no_polisi_mitra)) as nopol, count(*) as jumlah
from public.katalog_mitra
where no_polisi_mitra is not null and btrim(no_polisi_mitra) <> ''
group by 1
having count(*) > 1;

-- 2. Index unik katalog admin (tidak peduli huruf besar/kecil).
create unique index if not exists katalog_no_polisi_key
  on public.katalog (lower(btrim(no_polisi)))
  where no_polisi is not null and btrim(no_polisi) <> '';

-- 3. Index unik katalog mitra.
create unique index if not exists katalog_mitra_no_polisi_key
  on public.katalog_mitra (lower(btrim(no_polisi_mitra)))
  where no_polisi_mitra is not null and btrim(no_polisi_mitra) <> '';

-- 4. Verifikasi index.
select indexname
from pg_indexes
where indexname in ('katalog_no_polisi_key', 'katalog_mitra_no_polisi_key');
