-- DY KIM STUDIOS: Supabase foundation
-- Run this in Supabase Dashboard > SQL Editor after creating the project.
-- Then sign up with your owner email and promote that profile using the final query.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  role text not null default 'member' check (role in ('owner','contributor','member')),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.resources (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  category text not null default 'Other',
  file_path text not null,
  file_name text not null,
  mime_type text,
  version text,
  status text not null default 'pending' check (status in ('pending','published','rejected','archived')),
  uploaded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid references public.resources(id) on delete cascade,
  author_id uuid references public.profiles(id) on delete set null,
  author_name text not null,
  body text not null check (char_length(body) between 1 and 2000),
  status text not null default 'visible' check (status in ('visible','hidden')),
  created_at timestamptz not null default now()
);

create table if not exists public.ratings (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid not null references public.resources(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  rating int not null check (rating between 1 and 5),
  created_at timestamptz not null default now(),
  unique(resource_id, user_id)
);

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  is_published boolean not null default false,
  is_pinned boolean not null default false,
  publish_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.featured_videos (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  youtube_url text not null,
  channel text not null check (channel in ('documentaries','animations')),
  description text not null default '',
  is_featured boolean not null default false,
  created_at timestamptz not null default now()
);

create or replace function public.is_owner()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'owner' and approved = true
  );
$$;

create or replace function public.is_approved_contributor()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('owner','contributor') and approved = true
  );
$$;

alter table public.profiles enable row level security;
alter table public.resources enable row level security;
alter table public.comments enable row level security;
alter table public.ratings enable row level security;
alter table public.announcements enable row level security;
alter table public.featured_videos enable row level security;

create policy "Profiles visible to signed-in users" on public.profiles
for select to authenticated using (true);
create policy "Users create own member profile" on public.profiles
for insert to authenticated with check (id = auth.uid() and role = 'member' and approved = false);
create policy "Users update own display name" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid() and role = 'member' and approved = false);
create policy "Owner manages profiles" on public.profiles
for all to authenticated using (public.is_owner()) with check (public.is_owner());

create policy "Published resources are public" on public.resources
for select to anon, authenticated using (status = 'published' or public.is_owner() or uploaded_by = auth.uid());
create policy "Approved contributors submit resources" on public.resources
for insert to authenticated with check (public.is_approved_contributor() and uploaded_by = auth.uid() and status = 'pending');
create policy "Owner manages resources" on public.resources
for all to authenticated using (public.is_owner()) with check (public.is_owner());

create policy "Visible comments are public" on public.comments
for select to anon, authenticated using (status = 'visible' or public.is_owner());
create policy "Signed-in users add comments" on public.comments
for insert to authenticated with check (author_id = auth.uid() and status = 'visible');
create policy "Owner moderates comments" on public.comments
for all to authenticated using (public.is_owner()) with check (public.is_owner());

create policy "Ratings are public" on public.ratings
for select to anon, authenticated using (true);
create policy "Users rate once per resource" on public.ratings
for insert to authenticated with check (user_id = auth.uid());
create policy "Users update own rating" on public.ratings
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Owner manages ratings" on public.ratings
for all to authenticated using (public.is_owner()) with check (public.is_owner());

create policy "Published announcements are public" on public.announcements
for select to anon, authenticated using (is_published = true or public.is_owner());
create policy "Owner manages announcements" on public.announcements
for all to authenticated using (public.is_owner()) with check (public.is_owner());

create policy "Featured videos are public" on public.featured_videos
for select to anon, authenticated using (is_featured = true or public.is_owner());
create policy "Owner manages featured videos" on public.featured_videos
for all to authenticated using (public.is_owner()) with check (public.is_owner());

-- Create a Storage bucket for public downloads.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'public-resources',
  'public-resources',
  true,
  52428800,
  array[
    'application/pdf','text/plain','text/markdown','application/zip',
    'audio/mpeg','audio/wav','video/mp4','application/octet-stream'
  ]
)
on conflict (id) do nothing;

create policy "Anyone can download published resource files"
on storage.objects for select to anon, authenticated
using (
  bucket_id = 'public-resources'
  and exists (
    select 1 from public.resources r
    where r.file_path = storage.objects.name and r.status = 'published'
  )
);

create policy "Approved contributors can upload resource files"
on storage.objects for insert to authenticated
with check (bucket_id = 'public-resources' and public.is_approved_contributor());

create policy "Owner manages resource files"
on storage.objects for all to authenticated
using (bucket_id = 'public-resources' and public.is_owner())
with check (bucket_id = 'public-resources' and public.is_owner());

-- After you sign up with your own email, replace YOUR-EMAIL with that exact email
-- and run this once to grant your account owner access.
-- update public.profiles p
-- set role = 'owner', approved = true
-- from auth.users u
-- where p.id = u.id and u.email = 'YOUR-EMAIL';
