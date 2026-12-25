-- Jalankan SQL ini di Supabase Dashboard -> SQL Editor

-- 1. Buat tabel products
create table if not exists public.products (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  price integer not null,
  category text not null check (category in ('kaos', 'celana', 'hoodie', 'topi')),
  tag text default '',
  image_url text not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. Aktifkan Row Level Security (RLS)
alter table public.products enable row level security;

-- Semua pengunjung bisa melihat produk
create policy "Public can read products"
  on public.products for select
  using (true);

-- Hanya admin yang sudah login yang bisa tambah, ubah, hapus produk
create policy "Authenticated users can insert products"
  on public.products for insert
  to authenticated
  with check (true);

create policy "Authenticated users can update products"
  on public.products for update
  to authenticated
  using (true);

create policy "Authenticated users can delete products"
  on public.products for delete
  to authenticated
  using (true);

-- 3. Buat Storage Bucket untuk upload foto produk
insert into storage.buckets (id, name, public)
values ('products', 'products', true)
on conflict (id) do nothing;

create policy "Public can view product images"
  on storage.objects for select
  using (bucket_id = 'products');

create policy "Authenticated users can upload product images"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'products');
