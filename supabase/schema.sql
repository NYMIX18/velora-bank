create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null,
  account_number text not null unique
    default ('VL' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12))),
  balance numeric(14, 2) not null default 248650.00
    check (balance >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  category text not null check (category in ('Transfer')),
  description text not null,
  counterparty text not null,
  amount numeric(14, 2) not null check (amount <> 0),
  note text,
  created_at timestamptz not null default now()
);

create index if not exists transactions_user_created_idx
  on public.transactions (user_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.transactions enable row level security;

revoke all on public.profiles from anon, authenticated;
revoke all on public.transactions from anon, authenticated;
grant select on public.profiles to authenticated;
grant select on public.transactions to authenticated;

drop policy if exists "Users can read their own profile" on public.profiles;
create policy "Users can read their own profile"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

drop policy if exists "Users can read their own transactions" on public.transactions;
create policy "Users can read their own transactions"
  on public.transactions for select
  to authenticated
  using ((select auth.uid()) = user_id);

create or replace function public.create_velora_profile()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), 'Velora Member')
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_velora on auth.users;
create trigger on_auth_user_created_velora
  after insert on auth.users
  for each row execute procedure public.create_velora_profile();

create or replace function public.transfer_funds(
  p_recipient_account text,
  p_amount numeric,
  p_note text default null
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_sender_id uuid := auth.uid();
  v_recipient_id uuid;
  v_sender_name text;
  v_recipient_name text;
  v_sender_balance numeric(14, 2);
  v_transaction_id uuid;
begin
  if v_sender_id is null then
    raise exception 'Authentication required';
  end if;
  if p_amount is null or p_amount <= 0 or p_amount <> round(p_amount, 2) then
    raise exception 'Amount must be greater than zero and have at most two decimals';
  end if;

  select id, full_name
    into v_recipient_id, v_recipient_name
    from public.profiles
    where account_number = upper(trim(p_recipient_account));

  if v_recipient_id is null then
    raise exception 'Velora account not found';
  end if;
  if v_recipient_id = v_sender_id then
    raise exception 'You cannot transfer to your own account';
  end if;

  perform id
    from public.profiles
    where id in (v_sender_id, v_recipient_id)
    order by id
    for update;

  select full_name
    into v_sender_name
    from public.profiles
    where id = v_sender_id;

  update public.profiles
    set balance = balance - p_amount
    where id = v_sender_id
      and balance >= p_amount
    returning balance into v_sender_balance;

  if not found then
    raise exception 'Insufficient balance';
  end if;

  update public.profiles
    set balance = balance + p_amount
    where id = v_recipient_id;

  insert into public.transactions (
    user_id, category, description, counterparty, amount, note
  )
  values (
    v_sender_id,
    'Transfer',
    'Transfer to ' || v_recipient_name,
    v_recipient_name,
    -p_amount,
    nullif(trim(p_note), '')
  )
  returning id into v_transaction_id;

  insert into public.transactions (
    user_id, category, description, counterparty, amount, note
  )
  values (
    v_recipient_id,
    'Transfer',
    'Transfer from ' || v_sender_name,
    v_sender_name,
    p_amount,
    nullif(trim(p_note), '')
  );

  return v_transaction_id;
end;
$$;

revoke all on function public.transfer_funds(text, numeric, text) from public;
grant execute on function public.transfer_funds(text, numeric, text) to authenticated;
