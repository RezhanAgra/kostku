-- KostKu v1: skema inti untuk Supabase. Satu akun = satu pemilik kost.
-- Setiap tabel punya owner_id; foreign key gabungan (id, owner_id) membuat data
-- satu pemilik tidak mungkin menunjuk ke data pemilik lain.

create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  name        text not null default '',
  created_at  timestamptz not null default now()
);

create table public.properties (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name        text not null check (length(trim(name)) between 1 and 150),
  type        text not null default 'kost' check (type in ('kost','kontrakan')),
  address     text not null check (length(trim(address)) > 0),
  due_day     smallint not null default 1 check (due_day between 1 and 28),
  created_at  timestamptz not null default now(),
  unique (id, owner_id)
);

create table public.rooms (
  id              uuid primary key default gen_random_uuid(),
  owner_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  property_id     uuid not null,
  name            text not null check (length(trim(name)) between 1 and 50),
  floor           smallint,
  price_monthly   numeric(12,2) not null check (price_monthly >= 0),
  deposit_amount  numeric(12,2) not null default 0 check (deposit_amount >= 0),
  status          text not null default 'available'
                  check (status in ('available','occupied','maintenance')),
  created_at      timestamptz not null default now(),
  unique (property_id, name),
  unique (id, owner_id),
  foreign key (property_id, owner_id) references public.properties(id, owner_id) on delete cascade
);

create table public.tenants (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  full_name   text not null check (length(trim(full_name)) between 1 and 120),
  phone       text not null check (length(trim(phone)) between 5 and 20),
  notes       text,
  created_at  timestamptz not null default now(),
  unique (id, owner_id)
);

create table public.contracts (
  id              uuid primary key default gen_random_uuid(),
  owner_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  room_id         uuid not null,
  tenant_id       uuid not null,
  start_date      date not null,
  end_date        date not null,
  rent_price      numeric(12,2) not null check (rent_price >= 0),
  deposit_amount  numeric(12,2) not null default 0 check (deposit_amount >= 0),
  status          text not null default 'active' check (status in ('active','ended')),
  created_at      timestamptz not null default now(),
  check (end_date > start_date),
  unique (id, owner_id),
  foreign key (room_id, owner_id) references public.rooms(id, owner_id),
  foreign key (tenant_id, owner_id) references public.tenants(id, owner_id)
);
create unique index uq_contracts_one_active_per_room
  on public.contracts(room_id) where status = 'active';

create table public.invoices (
  id              uuid primary key default gen_random_uuid(),
  owner_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  contract_id     uuid not null,
  invoice_number  text not null,
  period_start    date not null,
  due_date        date not null,
  total_amount    numeric(12,2) not null check (total_amount >= 0),
  paid_amount     numeric(12,2) not null default 0,
  status          text not null default 'unpaid'
                  check (status in ('unpaid','partial','paid','void')),
  created_at      timestamptz not null default now(),
  unique (owner_id, invoice_number),
  unique (contract_id, period_start),
  unique (id, owner_id),
  foreign key (contract_id, owner_id) references public.contracts(id, owner_id)
);

create table public.payments (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  invoice_id  uuid not null,
  amount      numeric(12,2) not null check (amount > 0),
  method      text not null default 'transfer' check (method in ('cash','transfer','ewallet')),
  paid_at     date not null,
  created_at  timestamptz not null default now(),
  foreign key (invoice_id, owner_id) references public.invoices(id, owner_id) on delete cascade
);

create index on public.properties(owner_id);
create index on public.rooms(property_id);
create index on public.tenants(owner_id);
create index on public.contracts(tenant_id);
create index on public.invoices(owner_id, due_date);
create index on public.payments(invoice_id);

-- ---------- Profil otomatis saat daftar ----------
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, name)
  values (new.id, coalesce(new.raw_user_meta_data->>'name', ''));
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- Status kamar mengikuti kontrak ----------
create function public.check_contract_room() returns trigger
language plpgsql set search_path = '' as $$
begin
  if exists (select 1 from public.rooms where id = new.room_id and status = 'maintenance') then
    raise exception 'Kamar sedang dalam perbaikan.';
  end if;
  return new;
end $$;
create trigger trg_contracts_check before insert on public.contracts
  for each row execute function public.check_contract_room();

create function public.sync_room_status() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'INSERT' and new.status = 'active' then
    update public.rooms set status = 'occupied' where id = new.room_id;
  elsif tg_op = 'UPDATE' and old.status = 'active' and new.status <> 'active' then
    update public.rooms set status = 'available' where id = new.room_id and status = 'occupied';
  end if;
  return new;
end $$;
create trigger trg_contracts_sync_room after insert or update of status on public.contracts
  for each row execute function public.sync_room_status();

-- ---------- Pembayaran ----------
create function public.check_payment() returns trigger
language plpgsql set search_path = '' as $$
declare inv public.invoices;
begin
  -- "for update" mencegah dua pembayaran bersamaan melebihi total tagihan.
  select * into inv from public.invoices where id = new.invoice_id for update;
  if inv.status = 'void' then
    raise exception 'Tagihan sudah dibatalkan.';
  end if;
  if new.amount > inv.total_amount - inv.paid_amount then
    raise exception 'Jumlah melebihi sisa tagihan.';
  end if;
  return new;
end $$;
create trigger trg_payments_check before insert on public.payments
  for each row execute function public.check_payment();

create function public.apply_payment() returns trigger
language plpgsql set search_path = '' as $$
declare
  v_invoice uuid := coalesce(new.invoice_id, old.invoice_id);
  v_paid numeric(12,2);
begin
  select coalesce(sum(amount), 0) into v_paid from public.payments where invoice_id = v_invoice;
  update public.invoices set
    paid_amount = v_paid,
    status = case
      when v_paid >= total_amount then 'paid'
      when v_paid > 0 then 'partial'
      else 'unpaid'
    end
  where id = v_invoice and status <> 'void';
  return null;
end $$;
create trigger trg_payments_apply after insert or delete on public.payments
  for each row execute function public.apply_payment();

-- ---------- Buat tagihan bulanan untuk semua kontrak aktif ----------
create function public.generate_invoices(p_month date) returns integer
language plpgsql set search_path = '' as $$
declare
  v_start date := date_trunc('month', p_month)::date;
  v_end   date := (date_trunc('month', p_month) + interval '1 month - 1 day')::date;
  v_seq   integer;
  v_count integer := 0;
  c       record;
begin
  perform pg_advisory_xact_lock(hashtext('invoice:' || auth.uid()::text));
  select coalesce(max(split_part(invoice_number, '-', 3)::integer), 0) into v_seq
    from public.invoices
    where owner_id = auth.uid() and period_start = v_start;

  for c in
    select k.id, k.rent_price, k.start_date, p.due_day
    from public.contracts k
    join public.rooms r on r.id = k.room_id
    join public.properties p on p.id = r.property_id
    where k.owner_id = auth.uid() and k.status = 'active'
      and k.start_date <= v_end and k.end_date >= v_start
      and not exists (select 1 from public.invoices i
                      where i.contract_id = k.id and i.period_start = v_start)
    order by p.name, r.name
  loop
    v_seq := v_seq + 1;
    insert into public.invoices
      (contract_id, invoice_number, period_start, due_date, total_amount, status)
    values (
      c.id,
      'INV-' || to_char(v_start, 'YYYYMM') || '-' || lpad(v_seq::text, 4, '0'),
      v_start,
      greatest(v_start + (c.due_day - 1), c.start_date),
      c.rent_price,
      case when c.rent_price = 0 then 'paid' else 'unpaid' end
    );
    v_count := v_count + 1;
  end loop;
  return v_count;
end $$;

-- ---------- Ringkasan beranda ----------
create function public.dashboard_summary(p_today date) returns json
language sql stable set search_path = '' as $$
  select json_build_object(
    'total_rooms',    (select count(*) from public.rooms),
    'occupied_rooms', (select count(*) from public.rooms where status = 'occupied'),
    'empty_rooms',    (select count(*) from public.rooms where status = 'available'),
    'income_month',   (select coalesce(sum(amount), 0) from public.payments
                       where paid_at >= date_trunc('month', p_today)
                         and paid_at < date_trunc('month', p_today) + interval '1 month'),
    'overdue_amount', (select coalesce(sum(total_amount - paid_amount), 0) from public.invoices
                       where status in ('unpaid','partial') and due_date < p_today)
  )
$$;

-- ---------- Hapus akun beserta seluruh datanya (wajib untuk App Store & Play Store) ----------
create function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Belum login.';
  end if;
  delete from public.payments  where owner_id = v_uid;
  delete from public.invoices  where owner_id = v_uid;
  delete from public.contracts where owner_id = v_uid;
  delete from auth.users where id = v_uid;  -- sisanya terhapus lewat cascade
end $$;

-- ---------- Keamanan ----------
do $$
declare t text;
begin
  foreach t in array array['properties','rooms','tenants','contracts','invoices','payments'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy owner_all on public.%I for all to authenticated
      using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()))', t);
  end loop;
end $$;

alter table public.profiles enable row level security;
create policy own_profile on public.profiles for all to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

revoke all on all tables in schema public from anon;
grant select, insert, update, delete on all tables in schema public to authenticated;
revoke execute on all functions in schema public from public, anon;
grant execute on function
  public.generate_invoices(date), public.dashboard_summary(date), public.delete_my_account()
  to authenticated;
