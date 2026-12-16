-- Mafia Online commerce, gifts, random matchmaking and winner rewards.
-- This migration is prepared in the repository only; it is not applied to Supabase.
create extension if not exists pgcrypto;
create extension if not exists pg_cron;

create table if not exists public.coin_wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance bigint not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.coin_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  amount bigint not null,
  transaction_type text not null check (transaction_type in
    ('payment','store_purchase','gift_sent','gift_received','gift_refund','random_reward','admin_adjustment')),
  reference_id uuid,
  description text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists coin_transactions_user_date_idx
  on public.coin_transactions(user_id, created_at desc);

create table if not exists public.store_catalog (
  id text primary key,
  name text not null,
  description text not null default '',
  rarity text not null check (rarity in ('rare','epic','legendary')),
  category text not null check (category in ('popular','newest','rare','epic','legendary')),
  price bigint not null check (price > 0),
  asset_type text not null check (asset_type in ('avatar','frame','badge','theme')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.store_catalog(id,name,description,rarity,category,price,asset_type) values
 ('avatar_rare_01','آواتار سایه','آواتار کمیاب ویژه پروفایل','rare','popular',5500,'avatar'),
 ('frame_rare_01','قاب نقره‌ای','قاب کمیاب بازیکن','rare','popular',5500,'frame'),
 ('badge_rare_01','نشان کارآگاه','نشان افتخاری کمیاب','rare','rare',5500,'badge'),
 ('avatar_epic_01','آواتار شب','آواتار حماسی','epic','newest',10800,'avatar'),
 ('frame_epic_01','قاب بنفش','قاب حماسی پروفایل','epic','epic',10800,'frame'),
 ('theme_epic_01','تم شهر خاموش','تم حماسی برنامه','epic','popular',10800,'theme'),
 ('avatar_legendary_01','فرمانروای شب','آواتار افسانه‌ای','legendary','newest',289000,'avatar'),
 ('frame_legendary_01','قاب افسانه‌ای','قاب طلایی ویژه','legendary','legendary',289000,'frame')
on conflict(id) do update set
 name=excluded.name, description=excluded.description, rarity=excluded.rarity,
 category=excluded.category, price=excluded.price, asset_type=excluded.asset_type;

create table if not exists public.player_inventory (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_id text not null references public.store_catalog(id),
  acquired_from text not null check (acquired_from in ('purchase','gift','reward','level_reward')),
  source_id uuid,
  acquired_at timestamptz not null default now(),
  unique(user_id,item_id)
);

create table if not exists public.store_gifts (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  item_id text not null references public.store_catalog(id),
  price_paid bigint not null check (price_paid > 0),
  status text not null default 'pending' check (status in ('pending','accepted','declined','expired')),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '7 days'),
  responded_at timestamptz,
  check (sender_id <> recipient_id)
);
create index if not exists store_gifts_recipient_status_idx
  on public.store_gifts(recipient_id,status,expires_at);

create table if not exists public.payment_receipts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  provider_reference text not null unique,
  package_coins bigint not null check (package_coins > 0),
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null,
  status text not null check (status in ('verified','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.random_match_queue (
  user_id uuid primary key references auth.users(id) on delete cascade,
  scenario text not null,
  voice_enabled boolean not null default true,
  status text not null default 'waiting' check (status in ('waiting','matched','cancelled')),
  match_id uuid,
  queued_at timestamptz not null default now()
);
create index if not exists random_match_queue_waiting_idx
  on public.random_match_queue(scenario,queued_at) where status='waiting';

-- Written only by the trusted match-result backend after a random match ends.
create table if not exists public.random_match_winners (
  match_id uuid not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  is_random boolean not null default true,
  is_winner boolean not null default false,
  primary key(match_id,user_id)
);

create table if not exists public.random_reward_config (
  id text primary key,
  reward_type text not null check (reward_type in ('coins','avatar','frame')),
  coin_amount bigint,
  inventory_item_id text references public.store_catalog(id),
  weight integer not null default 0 check (weight >= 0),
  is_active boolean not null default false,
  check (
    (reward_type='coins' and coin_amount > 0 and inventory_item_id is null) or
    (reward_type in ('avatar','frame') and coin_amount is null and inventory_item_id is not null)
  )
);
-- Reward odds are intentionally not invented; admin must configure weights before activation.

create table if not exists public.random_reward_claims (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  match_id uuid not null,
  reward_id text not null references public.random_reward_config(id),
  reward_date date not null default (timezone('utc',now()))::date,
  created_at timestamptz not null default now(),
  unique(user_id,match_id)
);
create index if not exists random_reward_claims_daily_idx
  on public.random_reward_claims(user_id,reward_date);

alter table public.coin_wallets enable row level security;
alter table public.coin_transactions enable row level security;
alter table public.store_catalog enable row level security;
alter table public.player_inventory enable row level security;
alter table public.store_gifts enable row level security;
alter table public.payment_receipts enable row level security;
alter table public.random_match_queue enable row level security;
alter table public.random_match_winners enable row level security;
alter table public.random_reward_config enable row level security;
alter table public.random_reward_claims enable row level security;

drop policy if exists "Read own coin wallet" on public.coin_wallets;
create policy "Read own coin wallet" on public.coin_wallets for select to authenticated using(user_id=auth.uid());
drop policy if exists "Read own coin transactions" on public.coin_transactions;
create policy "Read own coin transactions" on public.coin_transactions for select to authenticated using(user_id=auth.uid());
drop policy if exists "Read active store catalog" on public.store_catalog;
create policy "Read active store catalog" on public.store_catalog for select to authenticated using(is_active);
drop policy if exists "Read own inventory" on public.player_inventory;
create policy "Read own inventory" on public.player_inventory for select to authenticated using(user_id=auth.uid());
drop policy if exists "Read received or sent gifts" on public.store_gifts;
create policy "Read received or sent gifts" on public.store_gifts for select to authenticated using(sender_id=auth.uid() or recipient_id=auth.uid());
drop policy if exists "Read own payment receipts" on public.payment_receipts;
create policy "Read own payment receipts" on public.payment_receipts for select to authenticated using(user_id=auth.uid());
drop policy if exists "Read own random queue row" on public.random_match_queue;
create policy "Read own random queue row" on public.random_match_queue for select to authenticated using(user_id=auth.uid());
drop policy if exists "Read own random reward claims" on public.random_reward_claims;
create policy "Read own random reward claims" on public.random_reward_claims for select to authenticated using(user_id=auth.uid());

create or replace function public.ensure_coin_wallet(p_user uuid)
returns void language sql security definer set search_path=''
as $$
 insert into public.coin_wallets(user_id) values(p_user) on conflict(user_id) do nothing;
$$;

create or replace function public.purchase_store_item(p_item_id text)
returns uuid language plpgsql security definer set search_path=''
as $$
declare v_price bigint; v_tx uuid; v_user uuid:=auth.uid();
begin
 if v_user is null then raise exception 'Authentication required'; end if;
 select price into v_price from public.store_catalog where id=p_item_id and is_active for share;
 if v_price is null then raise exception 'Store item unavailable'; end if;
 perform public.ensure_coin_wallet(v_user);
 update public.coin_wallets set balance=balance-v_price,updated_at=now()
 where user_id=v_user and balance>=v_price;
 if not found then raise exception 'Insufficient coins'; end if;
 insert into public.player_inventory(user_id,item_id,acquired_from)
 values(v_user,p_item_id,'purchase');
 insert into public.coin_transactions(user_id,amount,transaction_type,description)
 values(v_user,-v_price,'store_purchase','خرید آیتم فروشگاه') returning id into v_tx;
 return v_tx;
exception when unique_violation then
 raise exception 'این آیتم قبلاً در مالکیت شماست و خرید مجدد آن مجاز نیست';
end $$;

create or replace function public.send_store_gift(p_item_id text,p_recipient_username text)
returns uuid language plpgsql security definer set search_path=''
as $$
declare v_user uuid:=auth.uid(); v_recipient uuid; v_price bigint; v_gift uuid;
begin
 if v_user is null then raise exception 'Authentication required'; end if;
 select id into v_recipient from public.profiles
 where lower(username)=lower(trim(p_recipient_username)) limit 1;
 if v_recipient is null then raise exception 'Recipient not found'; end if;
 if v_recipient=v_user then raise exception 'Cannot gift yourself'; end if;
 select price into v_price from public.store_catalog where id=p_item_id and is_active;
 if v_price is null then raise exception 'Store item unavailable'; end if;
 if exists(select 1 from public.player_inventory where user_id=v_recipient and item_id=p_item_id) then
  raise exception 'Recipient already owns this item';
 end if;
 perform public.ensure_coin_wallet(v_user);
 update public.coin_wallets set balance=balance-v_price,updated_at=now()
 where user_id=v_user and balance>=v_price;
 if not found then raise exception 'Insufficient coins'; end if;
 insert into public.store_gifts(sender_id,recipient_id,item_id,price_paid)
 values(v_user,v_recipient,p_item_id,v_price) returning id into v_gift;
 insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
 values(v_user,-v_price,'gift_sent',v_gift,'ارسال هدیه');
 return v_gift;
end $$;

create or replace function public.respond_to_store_gift(p_gift_id uuid,p_accept boolean)
returns text language plpgsql security definer set search_path=''
as $
declare v_gift public.store_gifts%rowtype;
begin
 select * into v_gift from public.store_gifts where id=p_gift_id for update;
 if not found or v_gift.recipient_id<>auth.uid() then raise exception 'Gift not found'; end if;
 if v_gift.status<>'pending' then raise exception 'Gift already processed'; end if;
 if now()>v_gift.expires_at then
  update public.store_gifts set status='expired',responded_at=now() where id=p_gift_id;
  perform public.ensure_coin_wallet(v_gift.sender_id);
  update public.coin_wallets set balance=balance+v_gift.price_paid,updated_at=now() where user_id=v_gift.sender_id;
  insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
  values(v_gift.sender_id,v_gift.price_paid,'gift_refund',p_gift_id,'بازگشت وجه هدیه منقضی‌شده');
  return 'expired_refunded';
 end if;
 if p_accept and exists(select 1 from public.player_inventory where user_id=v_gift.recipient_id and item_id=v_gift.item_id) then
  update public.store_gifts set status='declined',responded_at=now() where id=p_gift_id;
  perform public.ensure_coin_wallet(v_gift.sender_id);
  update public.coin_wallets set balance=balance+v_gift.price_paid,updated_at=now() where user_id=v_gift.sender_id;
  insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
  values(v_gift.sender_id,v_gift.price_paid,'gift_refund',p_gift_id,'بازگشت وجه؛ گیرنده از قبل آیتم را داشت');
  return 'declined_refunded';
 end if;
 if p_accept then
  insert into public.player_inventory(user_id,item_id,acquired_from,source_id)
  values(v_gift.recipient_id,v_gift.item_id,'gift',p_gift_id);
  update public.store_gifts set status='accepted',responded_at=now() where id=p_gift_id;
  insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
  values(v_gift.recipient_id,0,'gift_received',p_gift_id,'دریافت آیتم هدیه');
 else
  update public.store_gifts set status='declined',responded_at=now() where id=p_gift_id;
  perform public.ensure_coin_wallet(v_gift.sender_id);
  update public.coin_wallets set balance=balance+v_gift.price_paid,updated_at=now() where user_id=v_gift.sender_id;
  insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
  values(v_gift.sender_id,v_gift.price_paid,'gift_refund',p_gift_id,'بازگشت وجه هدیه ردشده');
 end if;
 if p_accept then return 'accepted'; else return 'declined'; end if;
end $;

create or replace function public.expire_store_gifts()
returns integer language plpgsql security definer set search_path=''
as $$
declare v_gift record; v_count integer:=0;
begin
 for v_gift in select * from public.store_gifts where status='pending' and expires_at<=now() for update loop
  update public.store_gifts set status='expired',responded_at=now() where id=v_gift.id;
  perform public.ensure_coin_wallet(v_gift.sender_id);
  update public.coin_wallets set balance=balance+v_gift.price_paid,updated_at=now() where user_id=v_gift.sender_id;
  insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
  values(v_gift.sender_id,v_gift.price_paid,'gift_refund',v_gift.id,'بازگشت وجه هدیه منقضی‌شده');
  v_count:=v_count+1;
 end loop;
 return v_count;
end $$;

-- Only the trusted payment provider webhook/service role may call this function.
create or replace function public.credit_verified_coin_payment(
 p_user_id uuid,p_provider_reference text,p_coins bigint,p_amount_minor bigint,p_currency text
) returns uuid language plpgsql security definer set search_path=''
as $$
declare v_receipt uuid;
begin
 if coalesce(auth.role(),'')<>'service_role' then raise exception 'Forbidden'; end if;
 insert into public.payment_receipts(user_id,provider_reference,package_coins,amount_minor,currency,status)
 values(p_user_id,p_provider_reference,p_coins,p_amount_minor,p_currency,'verified')
 returning id into v_receipt;
 perform public.ensure_coin_wallet(p_user_id);
 update public.coin_wallets set balance=balance+p_coins,updated_at=now() where user_id=p_user_id;
 insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
 values(p_user_id,p_coins,'payment',v_receipt,'شارژ کیف پول پس از تأیید پرداخت');
 return v_receipt;
end $$;

create or replace function public.join_random_matchmaking(p_scenario text,p_voice_enabled boolean default true)
returns void language plpgsql security definer set search_path=''
as $$
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if p_scenario not in ('جوکر','کلاسیک') then raise exception 'Invalid scenario'; end if;
 insert into public.random_match_queue(user_id,scenario,voice_enabled,status,match_id,queued_at)
 values(auth.uid(),p_scenario,coalesce(p_voice_enabled,true),'waiting',null,now())
 on conflict(user_id) do update set scenario=excluded.scenario,voice_enabled=excluded.voice_enabled,status='waiting',match_id=null,queued_at=now();
end $$;

create or replace function public.cancel_random_matchmaking()
returns void language sql security definer set search_path=''
as $$
 update public.random_match_queue set status='cancelled' where user_id=auth.uid() and status='waiting';
$$;

create or replace function public.claim_random_game_reward()
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_user uuid:=auth.uid(); v_match uuid; v_reward public.random_reward_config%rowtype;
 v_total integer; v_pick integer; v_claim uuid; v_today date:=(timezone('utc',now()))::date;
begin
 if v_user is null then raise exception 'Authentication required'; end if;
 perform pg_advisory_xact_lock(hashtext(v_user::text));
 select count(*) into v_total from public.random_reward_claims where user_id=v_user and reward_date=v_today;
 if v_total>=3 then raise exception 'Daily reward limit reached'; end if;
 select match_id into v_match from public.random_match_winners
 where user_id=v_user and is_random and is_winner
 and not exists(select 1 from public.random_reward_claims c where c.user_id=v_user and c.match_id=random_match_winners.match_id)
 order by match_id limit 1 for update;
 if v_match is null then raise exception 'No eligible random-match win'; end if;
 select coalesce(sum(weight),0) into v_total from public.random_reward_config where is_active and weight>0;
 if v_total<=0 then raise exception 'Rewards are not configured'; end if;
 v_pick:=floor(random()*v_total)::integer+1;
 select * into v_reward from (
  select r.*,sum(r.weight) over(order by r.id) as running_total
  from public.random_reward_config r where r.is_active and r.weight>0
 ) q where running_total>=v_pick order by running_total limit 1;
 insert into public.random_reward_claims(user_id,match_id,reward_id,reward_date)
 values(v_user,v_match,v_reward.id,v_today) returning id into v_claim;
 if v_reward.reward_type='coins' then
  perform public.ensure_coin_wallet(v_user);
  update public.coin_wallets set balance=balance+v_reward.coin_amount,updated_at=now() where user_id=v_user;
  insert into public.coin_transactions(user_id,amount,transaction_type,reference_id,description)
  values(v_user,v_reward.coin_amount,'random_reward',v_claim,'جایزه بازی تصادفی');
 else
  insert into public.player_inventory(user_id,item_id,acquired_from,source_id)
  values(v_user,v_reward.inventory_item_id,'reward',v_claim)
  on conflict(user_id,item_id) do nothing;
 end if;
 return jsonb_build_object('claim_id',v_claim,'reward_type',v_reward.reward_type,'coin_amount',v_reward.coin_amount,'item_id',v_reward.inventory_item_id);
end $$;

revoke all on function public.ensure_coin_wallet(uuid) from public;
revoke all on function public.purchase_store_item(text) from public;
revoke all on function public.send_store_gift(text,text) from public;
revoke all on function public.respond_to_store_gift(uuid,boolean) from public;
revoke all on function public.expire_store_gifts() from public;
revoke all on function public.credit_verified_coin_payment(uuid,text,bigint,bigint,text) from public;
revoke all on function public.join_random_matchmaking(text,boolean) from public;
revoke all on function public.cancel_random_matchmaking() from public;
revoke all on function public.claim_random_game_reward() from public;
grant execute on function public.purchase_store_item(text) to authenticated;
grant execute on function public.send_store_gift(text,text) to authenticated;
grant execute on function public.respond_to_store_gift(uuid,boolean) to authenticated;
grant execute on function public.join_random_matchmaking(text,boolean) to authenticated;
grant execute on function public.cancel_random_matchmaking() to authenticated;
grant execute on function public.claim_random_game_reward() to authenticated;
grant execute on function public.credit_verified_coin_payment(uuid,text,bigint,bigint,text) to service_role;
grant execute on function public.expire_store_gifts() to service_role;
grant select on public.coin_wallets,public.coin_transactions,public.store_catalog,public.player_inventory,public.store_gifts,public.payment_receipts,public.random_match_queue,public.random_reward_claims to authenticated;


insert into public.coin_wallets(user_id)
select id from auth.users on conflict(user_id) do nothing;

-- Create an empty wallet automatically for every newly registered account.
create or replace function public.create_coin_wallet_for_new_user()
returns trigger language plpgsql security definer set search_path=''
as $$
begin
 insert into public.coin_wallets(user_id) values(new.id) on conflict(user_id) do nothing;
 return new;
end $$;
drop trigger if exists on_auth_user_created_coin_wallet on auth.users;
create trigger on_auth_user_created_coin_wallet
after insert on auth.users
for each row execute function public.create_coin_wallet_for_new_user();

-- Refund pending gifts automatically when pg_cron is enabled in the project.
do $$
begin
 if exists(select 1 from pg_extension where extname='pg_cron') then
  execute $schedule$
   select cron.schedule(
    'mafia-expire-store-gifts',
    '*/15 * * * *',
    'select public.expire_store_gifts();'
   )
  $schedule$;
 end if;
end $$;


-- Random matchmaking worker output. Queue processing is server-only.
create table if not exists public.random_match_sessions (
 id uuid primary key default gen_random_uuid(),
 scenario text not null,
 status text not null default 'ready' check(status in ('ready','started','finished','cancelled')),
 created_at timestamptz not null default now()
);
create table if not exists public.random_match_session_players (
 session_id uuid not null references public.random_match_sessions(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 voice_enabled boolean not null default true,
 joined_at timestamptz not null default now(),
 primary key(session_id,user_id)
);
do $$
begin
 if not exists(select 1 from pg_constraint where conname='random_match_queue_match_fk') then
  alter table public.random_match_queue add constraint random_match_queue_match_fk
   foreign key(match_id) references public.random_match_sessions(id) on delete set null;
 end if;
end $$;
alter table public.random_match_sessions enable row level security;
alter table public.random_match_session_players enable row level security;
create or replace function public.is_random_match_session_member(p_session_id uuid)
returns boolean language sql stable security definer set search_path=''
as $
 select exists(
  select 1 from public.random_match_session_players p
  where p.session_id=p_session_id and p.user_id=auth.uid()
 );
$;
revoke all on function public.is_random_match_session_member(uuid) from public;
grant execute on function public.is_random_match_session_member(uuid) to authenticated;

drop policy if exists "Players can view own random sessions" on public.random_match_sessions;
create policy "Players can view own random sessions" on public.random_match_sessions
 for select to authenticated using(public.is_random_match_session_member(id));
drop policy if exists "Players can view own random session roster" on public.random_match_session_players;
create policy "Players can view own random session roster" on public.random_match_session_players
 for select to authenticated using(user_id=auth.uid() or public.is_random_match_session_member(session_id));

create or replace function public.process_random_match_queue(p_limit integer default 16)
returns integer language plpgsql security definer set search_path=''
as $$
declare v_group record; v_session uuid; v_user uuid; v_count integer:=0;
begin
 for v_group in
  select scenario,array_agg(user_id order by queued_at) as user_ids,
         array_agg(voice_enabled order by queued_at) as voice_flags
  from (
   select user_id,scenario,voice_enabled,queued_at
   from public.random_match_queue
   where status='waiting'
   order by queued_at
   for update skip locked
   limit greatest(4,least(coalesce(p_limit,16),16))
  ) q
  group by scenario
  having count(*)>=4
 loop
  insert into public.random_match_sessions(scenario) values(v_group.scenario) returning id into v_session;
  for v_user in select unnest(v_group.user_ids) loop
   insert into public.random_match_session_players(session_id,user_id,voice_enabled)
   select v_session,v_user,q.voice_enabled
   from public.random_match_queue q where q.user_id=v_user;
   update public.random_match_queue set status='matched',match_id=v_session where user_id=v_user;
   v_count:=v_count+1;
  end loop;
 end loop;
 return v_count;
end $$;
revoke all on function public.process_random_match_queue(integer) from public;
grant execute on function public.process_random_match_queue(integer) to service_role;
grant select on public.random_match_sessions,public.random_match_session_players to authenticated;

-- When pg_cron is available, process queues frequently and refund expired gifts.
do $$
begin
 if exists(select 1 from pg_extension where extname='pg_cron') then
  execute $schedule$
   select cron.schedule(
    'mafia-process-random-queue',
    '* * * * *',
    'select public.process_random_match_queue(16);'
   )
  $schedule$;
 end if;
end $$;
