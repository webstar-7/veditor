-- Video Studio library cloud (project nyansatek-misc, uhjqhclfjqjbnaqqeutt). Applied 2026-12-15.
create table if not exists public.vd_allowed (email text primary key);
alter table public.vd_allowed enable row level security;
insert into public.vd_allowed(email) select email from public.pp_allowed on conflict do nothing;
create or replace function public.vd_ok() returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.vd_allowed a where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email','')));
$$;
create table if not exists public.vd_videos (
  id text primary key, made_at timestamptz not null default now(), name text not null default '',
  dur numeric, w int, h int, size bigint, mime text, path text, thumb text, created_at timestamptz not null default now());
alter table public.vd_videos enable row level security;
create policy vd_videos_all on public.vd_videos for all to authenticated using (public.vd_ok()) with check (public.vd_ok());
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('video-library','video-library',false,52428800,array['video/mp4','video/webm']) on conflict (id) do nothing;
create policy vd_obj_all on storage.objects for all to authenticated
  using (bucket_id = 'video-library' and public.vd_ok()) with check (bucket_id = 'video-library' and public.vd_ok());
