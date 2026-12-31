-- Run in Supabase SQL Editor. Create your admin account first, then disable public signups.
create table if not exists public.portfolio_projects (
 id bigint generated always as identity primary key,
 title text not null,
 category text not null check (category in ('web','video','design','writing','ideas')),
 description text not null,
 url text,
 media text[] not null default '{}',
 published boolean not null default false,
 owner uuid not null default auth.uid() references auth.users(id),
 created_at timestamptz not null default now()
);
alter table public.portfolio_projects enable row level security;
create policy "Public can read published" on public.portfolio_projects for select to anon, authenticated using (published or owner=auth.uid());
create policy "Owner can insert" on public.portfolio_projects for insert to authenticated with check (owner=auth.uid());
create policy "Owner can update" on public.portfolio_projects for update to authenticated using (owner=auth.uid()) with check (owner=auth.uid());
create policy "Owner can delete" on public.portfolio_projects for delete to authenticated using (owner=auth.uid());
insert into storage.buckets (id,name,public,file_size_limit) values ('portfolio-media','portfolio-media',true,52428800) on conflict(id) do nothing;
create policy "Public can view media" on storage.objects for select to anon,authenticated using (bucket_id='portfolio-media');
create policy "Authenticated can upload media" on storage.objects for insert to authenticated with check (bucket_id='portfolio-media');
