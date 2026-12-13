-- ============================================================================
-- RozgarConnect Production Supabase Schema, Security & Real-Time Setup
-- Run this complete script in your Supabase Dashboard -> SQL Editor.
-- ============================================================================

create extension if not exists pgcrypto;

-- 1. Public Profiles (Safe directory fields only — NO emails, NO CNIC numbers)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'worker' check (role in ('worker', 'household')),
  full_name text not null check (char_length(full_name) between 2 and 100),
  initials text not null default 'RC',
  language text not null default 'en' check (language in ('en', 'ur', 'ps')),
  profession text default 'Mason (راج مستری)',
  experience_years int not null default 0 check (experience_years >= 0 and experience_years <= 60),
  voice_bio text default '',
  city text not null default 'Peshawar',
  area text not null default 'Hayatabad',
  phone text default '',
  rating numeric(2,1) not null default 5.0 check (rating >= 1.0 and rating <= 5.0),
  jobs_completed int not null default 0 check (jobs_completed >= 0),
  is_available boolean not null default true,
  is_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Private Identity Table (Strictly accessible ONLY by the owning user)
create table if not exists public.user_private_details (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  cnic_masked text,
  cnic_hash text unique,
  cnic_front_path text,
  cnic_back_path text,
  verification_status text not null default 'unverified'
    check (verification_status in ('unverified', 'pending', 'verified', 'rejected')),
  updated_at timestamptz not null default now()
);

-- 3. Jobs Table
create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.profiles(id) on delete cascade,
  worker_id uuid references public.profiles(id) on delete set null,
  title text not null check (char_length(title) between 3 and 140),
  profession text not null check (char_length(profession) between 2 and 60),
  work_category text not null default 'Home Work',
  description text not null check (char_length(description) between 5 and 2000),
  voice_description_url text,
  space_photo_url text,
  contact_phone text default '',
  daily_wage_pkr int not null check (daily_wage_pkr >= 500 and daily_wage_pkr <= 50000),
  location_address text not null check (char_length(location_address) between 3 and 240),
  area text not null default 'Hayatabad Phase 3, Peshawar',
  distance_km numeric(4,1) not null default 1.2,
  work_date text not null default 'Today, 8:00 AM',
  duration_label text not null default 'Full Day (8 Hours)',
  status text not null default 'open' check (status in ('open', 'in_progress', 'completed', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Safe idempotent column migrations for existing deployments
alter table public.profiles add column if not exists phone text default '';
alter table public.jobs add column if not exists work_category text not null default 'Home Work';
alter table public.jobs add column if not exists space_photo_url text;
alter table public.jobs add column if not exists contact_phone text default '';

-- 4. Real-Time Multilingual Messages Table
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  job_id uuid references public.jobs(id) on delete set null,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  original_text text not null check (char_length(original_text) between 1 and 2000),
  translated_text text,
  source_lang text not null default 'ps' check (source_lang in ('en', 'ur', 'ps')),
  target_lang text not null default 'ur' check (target_lang in ('en', 'ur', 'ps')),
  audio_url text,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- 5. Live Worker GPS Tracking Table
create table if not exists public.worker_locations (
  worker_id uuid primary key references public.profiles(id) on delete cascade,
  job_id uuid references public.jobs(id) on delete set null,
  latitude double precision not null,
  longitude double precision not null,
  eta_minutes int not null default 8 check (eta_minutes >= 0 and eta_minutes <= 300),
  distance_km numeric(4,1) not null default 1.4 check (distance_km >= 0),
  updated_at timestamptz not null default now()
);

-- 6. Notifications Table
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- Triggers & Security Definer Functions
-- ============================================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists trg_jobs_updated_at on public.jobs;
create trigger trg_jobs_updated_at
  before update on public.jobs
  for each row execute function public.set_updated_at();

-- Prevent client-side privilege escalation on protected profile fields
create or replace function public.protect_profile_sensitive_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if current_setting('app.bypass_profile_guard', true) = 'true' then
    return new;
  end if;

  if auth.uid() is not null then
    if new.role is distinct from old.role then
      raise exception 'Role cannot be changed directly.';
    end if;
    if new.is_verified is distinct from old.is_verified then
      raise exception 'Verification status is managed through CNIC verification.';
    end if;
    if new.rating is distinct from old.rating or new.jobs_completed is distinct from old.jobs_completed then
      raise exception 'Reputation metrics cannot be edited manually.';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_protect_profiles on public.profiles;
create trigger trg_protect_profiles
  before update on public.profiles
  for each row execute function public.protect_profile_sensitive_columns();

-- Auto-create profile + private identity record on user sign-up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_name text;
  v_role text;
  v_lang text;
  v_initials text;
begin
  v_name := coalesce(nullif(trim(new.raw_user_meta_data->>'full_name'), ''), split_part(coalesce(new.email, 'User'), '@', 1));
  v_role := case when (new.raw_user_meta_data->>'role') = 'household' then 'household' else 'worker' end;
  v_lang := case when (new.raw_user_meta_data->>'language') in ('en', 'ur', 'ps') then (new.raw_user_meta_data->>'language') else 'en' end;
  v_initials := upper(
    coalesce(substring(split_part(v_name, ' ', 1) from 1 for 1), 'R') ||
    coalesce(nullif(substring(split_part(v_name, ' ', 2) from 1 for 1), ''), substring(v_name from 2 for 1), 'C')
  );

  insert into public.profiles (id, role, full_name, initials, language)
  values (new.id, v_role, v_name, v_initials, v_lang)
  on conflict (id) do nothing;

  insert into public.user_private_details (id, email)
  values (new.id, coalesce(new.email, ''))
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Atomic CNIC submission RPC (stores masked CNIC & SHA-256 hash securely)
create or replace function public.submit_cnic_verification(
  p_cnic_masked text,
  p_cnic_hash text,
  p_front_path text default null,
  p_back_path text default null
)
returns public.user_private_details
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.user_private_details;
begin
  if v_uid is null then
    raise exception 'Authentication required.';
  end if;

  if p_cnic_masked !~ '^\d{5}-\*{7}-\d{1}$' then
    raise exception 'Invalid masked CNIC format.';
  end if;

  if p_cnic_hash !~ '^[a-f0-9]{64}$' then
    raise exception 'Invalid CNIC integrity hash.';
  end if;

  perform set_config('app.bypass_profile_guard', 'true', true);

  insert into public.user_private_details (id, email, cnic_masked, cnic_hash, cnic_front_path, cnic_back_path, verification_status)
  values (
    v_uid,
    coalesce((select email from auth.users where id = v_uid), ''),
    p_cnic_masked,
    p_cnic_hash,
    p_front_path,
    p_back_path,
    'verified'
  )
  on conflict (id) do update set
    cnic_masked = excluded.cnic_masked,
    cnic_hash = excluded.cnic_hash,
    cnic_front_path = coalesce(excluded.cnic_front_path, public.user_private_details.cnic_front_path),
    cnic_back_path = coalesce(excluded.cnic_back_path, public.user_private_details.cnic_back_path),
    verification_status = 'verified',
    updated_at = now()
  returning * into v_row;

  update public.profiles
  set is_verified = true, updated_at = now()
  where id = v_uid;

  return v_row;
end;
$$;

-- Atomic Job Acceptance RPC (prevents race conditions / double-booking)
create or replace function public.accept_job(p_job_id uuid)
returns public.jobs
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_job public.jobs;
begin
  if v_uid is null then
    raise exception 'Authentication required.';
  end if;

  select role into v_role from public.profiles where id = v_uid;
  if v_role is distinct from 'worker' then
    raise exception 'Only registered workers can accept job offers.';
  end if;

  update public.jobs
  set worker_id = v_uid,
      status = 'in_progress',
      updated_at = now()
  where id = p_job_id
    and status = 'open'
    and household_id <> v_uid
  returning * into v_job;

  if v_job.id is null then
    raise exception 'This job is no longer available.';
  end if;

  insert into public.notifications (user_id, title, body)
  values (
    v_job.household_id,
    'Worker Accepted Your Job',
    'A verified worker accepted "' || v_job.title || '" and is on the way.'
  );

  return v_job;
end;
$$;

-- Atomic Job Completion RPC (only owning household can complete & rate)
create or replace function public.complete_job(p_job_id uuid, p_rating numeric default 5.0)
returns public.jobs
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_job public.jobs;
  v_clean_rating numeric;
begin
  if v_uid is null then
    raise exception 'Authentication required.';
  end if;

  v_clean_rating := greatest(1.0, least(5.0, coalesce(p_rating, 5.0)));

  perform set_config('app.bypass_profile_guard', 'true', true);

  update public.jobs
  set status = 'completed',
      updated_at = now()
  where id = p_job_id
    and household_id = v_uid
    and status = 'in_progress'
  returning * into v_job;

  if v_job.id is null then
    raise exception 'Only the hiring household can complete an in-progress job.';
  end if;

  if v_job.worker_id is not null then
    update public.profiles
    set jobs_completed = jobs_completed + 1,
        rating = round(((rating * jobs_completed + v_clean_rating) / (jobs_completed + 1))::numeric, 1),
        updated_at = now()
    where id = v_job.worker_id;

    insert into public.notifications (user_id, title, body)
    values (
      v_job.worker_id,
      'Job Completed & Rated',
      'Your job "' || v_job.title || '" was marked completed (' || v_clean_rating || '★).'
    );
  end if;

  return v_job;
end;
$$;

-- ============================================================================
-- Row-Level Security (RLS) Policies
-- ============================================================================

alter table public.profiles enable row level security;
alter table public.user_private_details enable row level security;
alter table public.jobs enable row level security;
alter table public.messages enable row level security;
alter table public.worker_locations enable row level security;
alter table public.notifications enable row level security;

-- Profiles: authenticated users can view worker/household public cards; only owner updates
drop policy if exists "Profiles readable by authenticated users" on public.profiles;
create policy "Profiles readable by authenticated users"
  on public.profiles for select
  to authenticated
  using (true);

drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile"
  on public.profiles for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Private Identity: strictly owner-only
drop policy if exists "Private details owner select" on public.user_private_details;
create policy "Private details owner select"
  on public.user_private_details for select
  to authenticated
  using (auth.uid() = id);

drop policy if exists "Private details owner insert" on public.user_private_details;
create policy "Private details owner insert"
  on public.user_private_details for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Private details owner update" on public.user_private_details;
create policy "Private details owner update"
  on public.user_private_details for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Jobs: open jobs visible to authenticated users; active/closed visible to participants
drop policy if exists "Jobs readable if open or participant" on public.jobs;
create policy "Jobs readable if open or participant"
  on public.jobs for select
  to authenticated
  using (
    status = 'open'
    or household_id = auth.uid()
    or worker_id = auth.uid()
  );

drop policy if exists "Households can create jobs" on public.jobs;
create policy "Households can create jobs"
  on public.jobs for insert
  to authenticated
  with check (
    household_id = auth.uid()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'household'
    )
  );

drop policy if exists "Households update own jobs" on public.jobs;
create policy "Households update own jobs"
  on public.jobs for update
  to authenticated
  using (household_id = auth.uid())
  with check (household_id = auth.uid());

-- Messages: strictly sender or receiver
drop policy if exists "Messages visible to participants" on public.messages;
create policy "Messages visible to participants"
  on public.messages for select
  to authenticated
  using (sender_id = auth.uid() or receiver_id = auth.uid());

drop policy if exists "Authenticated user sends own messages" on public.messages;
create policy "Authenticated user sends own messages"
  on public.messages for insert
  to authenticated
  with check (sender_id = auth.uid() and sender_id <> receiver_id);

drop policy if exists "Receiver marks messages read" on public.messages;
create policy "Receiver marks messages read"
  on public.messages for update
  to authenticated
  using (receiver_id = auth.uid())
  with check (receiver_id = auth.uid());

-- Worker Live Locations: only worker updates; only worker or hiring household with active job reads
drop policy if exists "Worker location visible to worker or active employer" on public.worker_locations;
create policy "Worker location visible to worker or active employer"
  on public.worker_locations for select
  to authenticated
  using (
    worker_id = auth.uid()
    or exists (
      select 1 from public.jobs j
      where j.worker_id = worker_locations.worker_id
        and j.household_id = auth.uid()
        and j.status = 'in_progress'
    )
  );

drop policy if exists "Worker upserts own location" on public.worker_locations;
create policy "Worker upserts own location"
  on public.worker_locations for insert
  to authenticated
  with check (worker_id = auth.uid());

drop policy if exists "Worker updates own location" on public.worker_locations;
create policy "Worker updates own location"
  on public.worker_locations for update
  to authenticated
  using (worker_id = auth.uid())
  with check (worker_id = auth.uid());

-- Notifications: strictly owner
drop policy if exists "Notifications owner select" on public.notifications;
create policy "Notifications owner select"
  on public.notifications for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "Notifications owner update" on public.notifications;
create policy "Notifications owner update"
  on public.notifications for update
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- ============================================================================
-- Private Storage Buckets for CNIC Documents & Voice Notes
-- ============================================================================

insert into storage.buckets (id, name, public)
values ('cnic-documents', 'cnic-documents', false)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('voice-notes', 'voice-notes', false)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('job-photos', 'job-photos', true)
on conflict (id) do nothing;

drop policy if exists "Owner uploads CNIC documents" on storage.objects;
create policy "Owner uploads CNIC documents"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'cnic-documents'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Owner reads own CNIC documents" on storage.objects;
create policy "Owner reads own CNIC documents"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'cnic-documents'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Authenticated users upload own voice notes" on storage.objects;
create policy "Authenticated users upload own voice notes"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'voice-notes'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Authenticated users read voice notes" on storage.objects;
create policy "Authenticated users read voice notes"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'voice-notes');

drop policy if exists "Authenticated users upload own job photos" on storage.objects;
create policy "Authenticated users upload own job photos"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'job-photos'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Anyone reads job photos" on storage.objects;
create policy "Anyone reads job photos"
  on storage.objects for select
  to authenticated, anon
  using (bucket_id = 'job-photos');

-- ============================================================================
-- Enable Supabase Realtime
-- ============================================================================

do $$
begin
  alter publication supabase_realtime add table public.jobs;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.worker_locations;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.notifications;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.profiles;
exception when duplicate_object then null;
end $$;

notify pgrst, 'reload schema';
