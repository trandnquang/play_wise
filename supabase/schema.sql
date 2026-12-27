-- PlayWise Supabase Schema (2 bảng + RLS + Trigger tạo hồ sơ tự động)
-- Chạy toàn bộ script này trong Supabase Dashboard -> SQL Editor.

create extension if not exists pgcrypto;

-- 1. Bảng hồ sơ người dùng
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  currency_mode text not null default 'USD' check (currency_mode in ('USD', 'VND')),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Trigger tự động tạo dòng profiles khi người dùng đăng ký tài khoản mới
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  default_name text;
begin
  default_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'display_name'), ''),
    nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
    'Người chơi PlayWise'
  );

  insert into public.profiles (id, display_name, currency_mode)
  values (new.id, default_name, 'USD')
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2. Bảng danh sách game theo dõi mức giá mục tiêu
create table if not exists public.wishlist_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  game_id text not null,
  title text not null,
  thumb_url text not null default '',
  saved_price numeric(10, 2) not null,
  target_price numeric(10, 2) not null,
  note text,
  created_at timestamptz not null default now(),
  constraint wishlist_items_user_game_unique unique (user_id, game_id)
);

alter table public.wishlist_items enable row level security;

drop policy if exists "Users can view own wishlist" on public.wishlist_items;
create policy "Users can view own wishlist"
  on public.wishlist_items for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own wishlist" on public.wishlist_items;
create policy "Users can insert own wishlist"
  on public.wishlist_items for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own wishlist" on public.wishlist_items;
create policy "Users can update own wishlist"
  on public.wishlist_items for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own wishlist" on public.wishlist_items;
create policy "Users can delete own wishlist"
  on public.wishlist_items for delete
  using (auth.uid() = user_id);
