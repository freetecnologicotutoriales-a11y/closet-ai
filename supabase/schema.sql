-- Tabla de prendas de ropa
create table if not exists clothing (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  category text not null check (category in ('top', 'bottom', 'shoes', 'outerwear', 'accessory', 'dress')),
  color text,
  brand text,
  tags text[] default '{}',
  image_url text not null,
  created_at timestamptz default now()
);

-- Tabla de outfits
create table if not exists outfits (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  clothing_ids uuid[] not null,
  notes text,
  created_at timestamptz default now()
);

-- Seguridad: cada usuario solo ve sus datos (Row Level Security)
alter table clothing enable row level security;
alter table outfits enable row level security;

create policy "Users see own clothing" on clothing
  for all using (auth.uid() = user_id);

create policy "Users see own outfits" on outfits
  for all using (auth.uid() = user_id);

-- Storage bucket para imagenes
insert into storage.buckets (id, name, public) values ('clothing-images', 'clothing-images', true)
  on conflict do nothing;

create policy "Users upload own images" on storage.objects
  for insert with check (bucket_id = 'clothing-images' and auth.uid()::text = (storage.foldername(name))[1]);

create policy "Public read images" on storage.objects
  for select using (bucket_id = 'clothing-images');
