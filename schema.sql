-- TARIKA database schema for Supabase
create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text default '',
  price numeric(10,2) not null default 0,
  category text not null default 'ของขวัญ',
  image_url text default '',
  affiliate_url text default '',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  excerpt text default '',
  content text default '',
  category text not null default 'ของขวัญ',
  cover_image text default '',
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.products enable row level security;
alter table public.articles enable row level security;

-- Visitors can only read active products and published articles.
drop policy if exists "Public read active products" on public.products;
create policy "Public read active products" on public.products for select using (active = true);
drop policy if exists "Authenticated manage products" on public.products;
drop policy if exists "Only TARIKA admin manages products" on public.products;
create policy "Only TARIKA admin manages products" on public.products
for all to authenticated
using (lower(coalesce(auth.jwt() ->> 'email', '')) = 'tarika.trktrk@gmail.com')
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'tarika.trktrk@gmail.com');

drop policy if exists "Public read published articles" on public.articles;
create policy "Public read published articles" on public.articles for select using (published = true);
drop policy if exists "Authenticated manage articles" on public.articles;
drop policy if exists "Only TARIKA admin manages articles" on public.articles;
create policy "Only TARIKA admin manages articles" on public.articles
for all to authenticated
using (lower(coalesce(auth.jwt() ->> 'email', '')) = 'tarika.trktrk@gmail.com')
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'tarika.trktrk@gmail.com');

-- Seed the 10 products from the original TARIKA page. Run once on a new project.
insert into public.products (name,description,price,category,affiliate_url) values
('TYESO กระบอกน้ำเก็บอุณหภูมิ','พกพาสะดวก ใช้ได้ทั้งที่ทำงานและออกกำลังกาย',220,'ของขวัญ','https://s.shopee.co.th/8VBRqe4ENe'),
('หินหอมระเหย','วางโต๊ะหรือหัวเตียง ให้กลิ่นหอมเบาๆ',150,'ของใช้','https://s.shopee.co.th/9KkYrFn3Vh'),
('เทียนหอม','กลิ่นหอมผ่อนคลาย ของขวัญที่ให้ได้ทุกคน',299,'ของขวัญ','https://s.shopee.co.th/1gL7jG0YBr'),
('ลูกกลิ้งบริหารหน้าท้อง','อุปกรณ์ออกกำลังกายที่บ้าน เก็บง่าย',299,'ไลฟ์สไตล์','https://s.shopee.co.th/4LLsuEwLyW'),
('กล้องจิ๋วพวงกุญแจ','ตัวเล็กน่ารัก ห้อยกระเป๋าได้',375,'ของขวัญ','https://s.shopee.co.th/qm0jvPLIf'),
('กล้องดิจิตอล','ถ่ายรูปเก็บความทรงจำ สไตล์วินเทจ',230,'ของขวัญ','https://s.shopee.co.th/60U6tVBYn5'),
('เซ็ตของขวัญ','จัดชุดพร้อมให้ ไม่ต้องห่อเอง',239,'ของขวัญ','https://s.shopee.co.th/1qeXvyTcZ4'),
('ชุดแก้วกาแฟ','เหมาะกับคนรักกาแฟและชา',159,'ของใช้','https://s.shopee.co.th/30qVKA22PR'),
('เซ็ตยาหม่อง','พกพาสะดวก กลิ่นสมุนไพรคุ้นเคย',299,'ของใช้','https://s.shopee.co.th/8poIGwqJY7'),
('เซตถ้วยเซรามิก','ลายเรียบสวย ใช้ได้ทุกวัน',299,'ของใช้','https://s.shopee.co.th/6VQNUj2o26');

insert into public.articles (title,excerpt,content,category,published) values
('10 ของขวัญจับฉลาก งบไม่เกิน 300 บาท','รวมไอเดียของขวัญปีใหม่ที่ให้ได้ทั้งหญิงและชาย เลือกชิ้นที่ถูกใจได้เลย','กำลังมองหาของขวัญจับฉลากที่ราคาไม่เกิน 300 บาทอยู่หรือเปล่า? ลองเลือกของใช้ในชีวิตประจำวัน เช่น กระบอกน้ำ เทียนหอม แก้วกาแฟ หรือเซ็ตของขวัญ\n\nก่อนสั่งซื้ออย่าลืมตรวจสอบราคา รายละเอียดสินค้า และค่าจัดส่งที่หน้าร้านอีกครั้ง','ของขวัญ',true);

-- Link products to articles so each article can show an ordered product list.
create table if not exists public.article_products (
  article_id uuid not null references public.articles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  primary key (article_id, product_id)
);
alter table public.article_products enable row level security;
drop policy if exists "Public read article product links" on public.article_products;
create policy "Public read article product links" on public.article_products for select using (
  exists (select 1 from public.articles a where a.id = article_id and a.published = true)
  and exists (select 1 from public.products p where p.id = product_id and p.active = true)
);
drop policy if exists "Authenticated manage article product links" on public.article_products;
drop policy if exists "Only TARIKA admin manages article product links" on public.article_products;
create policy "Only TARIKA admin manages article product links" on public.article_products
for all to authenticated
using (lower(coalesce(auth.jwt() ->> 'email', '')) = 'tarika.trktrk@gmail.com')
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'tarika.trktrk@gmail.com');
