-- PlayWise — Supabase PostgreSQL Schema & Row Level Security (RLS)
-- Chạy toàn bộ file này 1 lần trong Supabase Dashboard -> SQL Editor

-- 1. Bảng profiles (1-1 với auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Người dùng PlayWise',
  currency_mode text not null default 'USD' check (currency_mode in ('USD', 'VND')),
  updated_at timestamptz not null default now()
);

-- 2. Bảng wishlist_items (1-N với auth.users)
create table if not exists public.wishlist_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  game_id text not null,
  title text not null,
  thumb_url text not null default '',
  saved_price numeric(10, 2) not null check (saved_price >= 0),
  target_price numeric(10, 2) not null check (target_price >= 0),
  note text,
  created_at timestamptz not null default now(),
  constraint wishlist_items_user_game_unique unique (user_id, game_id)
);

-- Index hỗ trợ truy vấn danh sách theo dõi của từng user nhanh hơn
create index if not exists idx_wishlist_items_user_id
  on public.wishlist_items(user_id, created_at desc);

-- 3. Bật Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.wishlist_items enable row level security;

-- Policy cho profiles: chỉ chủ tài khoản được xem/thêm/sửa hồ sơ của mình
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

-- Policy cho wishlist_items: chỉ chủ tài khoản được CRUD wishlist của mình
drop policy if exists "Users can manage own wishlist" on public.wishlist_items;
create policy "Users can manage own wishlist"
  on public.wishlist_items for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 4. Trigger tự động tạo dòng trong public.profiles khi người dùng đăng ký mới
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
