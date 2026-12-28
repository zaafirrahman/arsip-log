-- arsip.log: jalankan sekali di Supabase > SQL Editor
create table public.log_notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,               -- '2026-12-28' untuk harian, bebas untuk catatan lain
  body text not null default '',    -- markdown
  photos text[] not null default '{}' check (cardinality(photos) <= 5),
  updated_at timestamptz not null default now(),
  unique (user_id, name)
);
alter table public.log_notes enable row level security;
create policy log_notes_own on public.log_notes for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update, delete on public.log_notes to authenticated;

insert into storage.buckets (id, name, public) values ('log-photos', 'log-photos', false);
create policy log_photos_own on storage.objects for all to authenticated
  using (bucket_id = 'log-photos' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'log-photos' and (storage.foldername(name))[1] = auth.uid()::text);
