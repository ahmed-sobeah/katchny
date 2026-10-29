-- Run in Supabase Dashboard > SQL Editor.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  first_name text not null default '',
  last_name text not null default '',
  email text not null default '',
  role text not null default 'client' check (role in ('client', 'coach', 'admin')),
  gender text check (gender in ('male', 'female')),
  age int check (age between 13 and 100),
  fitness_level text check (fitness_level in ('beginner', 'intermediate', 'advanced')),
  photo_url text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Users read own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users update own profile"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Users may only change these columns (role stays server-controlled).
revoke update on public.profiles from authenticated;
grant update (first_name, last_name, gender, age, fitness_level, photo_url)
  on public.profiles to authenticated;

-- Create the profile row automatically when someone signs up.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email, first_name, last_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'first_name', ''),
    coalesce(new.raw_user_meta_data ->> 'last_name', '')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
