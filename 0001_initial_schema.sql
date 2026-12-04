
-- EpicStream initial shared backend schema.
-- Apply in a new Supabase project using the SQL Editor.
create extension if not exists pgcrypto;

create type public.library_visibility as enum ('private','shared');
create type public.library_role as enum ('owner','admin','moderator','member','guest');
create type public.media_kind as enum ('movie','series','episode','video','documentary');
create type public.source_kind as enum ('provider','addon','upload','external','licensed');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.media (
  id uuid primary key default gen_random_uuid(),
  external_id text,
  metadata_provider text,
  title text not null,
  kind public.media_kind not null,
  synopsis text,
  poster_url text,
  backdrop_url text,
  release_year integer,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique(metadata_provider, external_id)
);

create table public.libraries (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text,
  visibility public.library_visibility not null default 'private',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.library_members (
  library_id uuid not null references public.libraries(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.library_role not null default 'member',
  invited_by uuid references auth.users(id),
  accepted_at timestamptz,
  created_at timestamptz not null default now(),
  primary key(library_id,user_id)
);

create table public.library_items (
  id uuid primary key default gen_random_uuid(),
  library_id uuid not null references public.libraries(id) on delete cascade,
  media_id uuid references public.media(id) on delete set null,
  title_override text,
  source_kind public.source_kind,
  source_reference text,
  added_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.watch_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  media_id uuid not null references public.media(id) on delete cascade,
  position_seconds numeric(12,2) not null default 0 check(position_seconds >= 0),
  duration_seconds numeric(12,2) check(duration_seconds is null or duration_seconds >= 0),
  completed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key(user_id,media_id)
);

create table public.watchlists (
  user_id uuid not null references auth.users(id) on delete cascade,
  media_id uuid not null references public.media(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id,media_id)
);

create table public.uploads (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  library_id uuid references public.libraries(id) on delete set null,
  original_filename text not null,
  mime_type text not null,
  byte_size bigint not null check(byte_size > 0),
  storage_key text not null unique,
  stream_asset_id text,
  processing_status text not null default 'pending'
    check(processing_status in ('pending','uploading','processing','ready','failed','removed')),
  created_at timestamptz not null default now()
);

create table public.providers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  provider_type text not null,
  enabled boolean not null default false,
  configuration jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.addons (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  manifest_url text not null,
  enabled boolean not null default false,
  review_status text not null default 'pending'
    check(review_status in ('pending','approved','rejected','disabled')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.external_sources (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  media_id uuid references public.media(id) on delete cascade,
  label text not null,
  source_url text not null,
  source_format text,
  approved boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  resource_type text not null,
  resource_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Membership helper. SECURITY DEFINER avoids recursive RLS evaluation on library_members.
create or replace function public.has_library_access(target_library uuid)
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.libraries l
    where l.id = target_library and l.owner_id = auth.uid()
  ) or exists (
    select 1 from public.library_members lm
    where lm.library_id = target_library
      and lm.user_id = auth.uid()
      and lm.accepted_at is not null
  );
$$;

create or replace function public.can_manage_library(target_library uuid)
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.libraries l
    where l.id = target_library and l.owner_id = auth.uid()
  ) or exists (
    select 1 from public.library_members lm
    where lm.library_id = target_library
      and lm.user_id = auth.uid()
      and lm.accepted_at is not null
      and lm.role in ('admin','moderator')
  );
$$;

alter table public.profiles enable row level security;
alter table public.media enable row level security;
alter table public.libraries enable row level security;
alter table public.library_members enable row level security;
alter table public.library_items enable row level security;
alter table public.watch_progress enable row level security;
alter table public.watchlists enable row level security;
alter table public.uploads enable row level security;
alter table public.providers enable row level security;
alter table public.addons enable row level security;
alter table public.external_sources enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles visible to self" on public.profiles
for select to authenticated using (id = auth.uid());
create policy "profiles update self" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy "profiles insert self" on public.profiles
for insert to authenticated with check (id = auth.uid());

-- Catalogue records are readable to signed-in users. Only trusted backend/admin jobs should write them.
create policy "authenticated read catalogue" on public.media
for select to authenticated using (true);

create policy "library owner or member can view" on public.libraries
for select to authenticated using (owner_id = auth.uid() or public.has_library_access(id));
create policy "user creates own library" on public.libraries
for insert to authenticated with check (owner_id = auth.uid());
create policy "owner manages library" on public.libraries
for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "owner deletes library" on public.libraries
for delete to authenticated using (owner_id = auth.uid());

create policy "members visible to library members" on public.library_members
for select to authenticated using (user_id = auth.uid() or public.has_library_access(library_id));
create policy "owner adds members" on public.library_members
for insert to authenticated with check (
  exists(select 1 from public.libraries l where l.id = library_id and l.owner_id = auth.uid())
);
create policy "owner removes members" on public.library_members
for delete to authenticated using (
  exists(select 1 from public.libraries l where l.id = library_id and l.owner_id = auth.uid())
);

create policy "items visible with library access" on public.library_items
for select to authenticated using (public.has_library_access(library_id));
create policy "members add items" on public.library_items
for insert to authenticated with check (
  added_by = auth.uid() and public.has_library_access(library_id)
);
create policy "managers update items" on public.library_items
for update to authenticated using (public.can_manage_library(library_id))
with check (public.can_manage_library(library_id));
create policy "managers delete items" on public.library_items
for delete to authenticated using (public.can_manage_library(library_id));

create policy "users manage own progress" on public.watch_progress
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "users manage own watchlist" on public.watchlists
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "owners view uploads" on public.uploads
for select to authenticated using (
  owner_id = auth.uid() or (library_id is not null and public.has_library_access(library_id))
);
create policy "owners create uploads" on public.uploads
for insert to authenticated with check (owner_id = auth.uid());
create policy "owners update uploads" on public.uploads
for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "owners delete uploads" on public.uploads
for delete to authenticated using (owner_id = auth.uid());

-- Provider/add-on configuration is not exposed to ordinary users by default.
-- Public catalogue endpoints should be implemented in a trusted server API.
create policy "users view own external sources" on public.external_sources
for select to authenticated using (owner_id = auth.uid());
create policy "users create own external sources" on public.external_sources
for insert to authenticated with check (owner_id = auth.uid());
create policy "users update own external sources" on public.external_sources
for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "users delete own external sources" on public.external_sources
for delete to authenticated using (owner_id = auth.uid());

-- No client policies on audit_logs, providers, or addons: privileged server-side access only.

-- Automatically create a profile after signup.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, display_name)
  values(new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email,'@',1)));
  return new;
end;
$$;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
