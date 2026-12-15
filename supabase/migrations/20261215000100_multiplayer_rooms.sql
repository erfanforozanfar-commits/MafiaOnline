-- Mafia Online: authoritative multiplayer rooms, membership and chat.
create extension if not exists pgcrypto;

create table if not exists public.game_rooms (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 32),
  host_user_id uuid not null references auth.users(id) on delete cascade,
  invite_code text not null unique check (invite_code ~ '^[0-9]{6}$'),
  is_private boolean not null default false,
  max_players integer not null default 12 check (max_players between 4 and 16),
  scenario text not null default 'کلاسیک',
  phase text not null default 'lobby' check (phase in ('lobby','night','dayDiscussion','dayVoting','finished')),
  round_number integer not null default 0 check (round_number >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.game_room_players (
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 20),
  is_host boolean not null default false,
  is_ready boolean not null default false,
  is_alive boolean not null default true,
  joined_at timestamptz not null default now(),
  primary key (room_id, user_id)
);

create table if not exists public.game_room_chat (
  id bigint generated always as identity primary key,
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null,
  message text not null check (char_length(message) between 1 and 1000),
  created_at timestamptz not null default now()
);

-- Secret roles are deliberately isolated from the public player roster.
create table if not exists public.game_private_roles (
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('citizen','mafia','detective','doctor')),
  assigned_at timestamptz not null default now(),
  primary key (room_id, user_id)
);

create index if not exists game_rooms_public_idx on public.game_rooms(is_private, phase, created_at desc);
create index if not exists game_room_players_user_idx on public.game_room_players(user_id);
create index if not exists game_room_chat_room_idx on public.game_room_chat(room_id, created_at);

alter table public.game_rooms enable row level security;
alter table public.game_room_players enable row level security;
alter table public.game_room_chat enable row level security;
alter table public.game_private_roles enable row level security;

create or replace function public.is_game_room_member(p_room_id uuid)
returns boolean language sql stable security definer set search_path = public
as $func$
  select exists(select 1 from public.game_room_players p where p.room_id=p_room_id and p.user_id=auth.uid())
$func$;
revoke all on function public.is_game_room_member(uuid) from public;
grant execute on function public.is_game_room_member(uuid) to authenticated;

drop policy if exists "Public rooms visible to everyone" on public.game_rooms;
create policy "Public rooms visible to everyone" on public.game_rooms
for select to authenticated using (not is_private or public.is_game_room_member(id));

drop policy if exists "Room members can view roster" on public.game_room_players;
create policy "Room members can view roster" on public.game_room_players
for select to authenticated using (public.is_game_room_member(game_room_players.room_id));

drop policy if exists "Room members can read chat" on public.game_room_chat;
create policy "Room members can read chat" on public.game_room_chat
for select to authenticated using (public.is_game_room_member(game_room_chat.room_id));

drop policy if exists "Room members can read their own role" on public.game_private_roles;
create policy "Room members can read their own role" on public.game_private_roles
for select to authenticated using (user_id = auth.uid());

create or replace function public.create_game_room(
  p_title text, p_display_name text, p_is_private boolean default false,
  p_max_players integer default 12, p_scenario text default 'کلاسیک'
) returns uuid
language plpgsql security definer set search_path = public
as $$
declare v_room_id uuid; v_code text;
begin
  if auth.uid() is null then raise exception 'برای ساخت اتاق وارد حساب شو'; end if;
  if char_length(trim(p_title)) not between 1 and 32 then raise exception 'نام اتاق باید بین ۱ تا ۳۲ نویسه باشد'; end if;
  if char_length(trim(p_display_name)) not between 1 and 20 then raise exception 'نام بازیکن معتبر نیست'; end if;
  if p_max_players not between 4 and 16 then raise exception 'ظرفیت اتاق باید بین ۴ تا ۱۶ نفر باشد'; end if;
  loop
    v_code := lpad((floor(random() * 1000000))::int::text, 6, '0');
    exit when not exists (select 1 from public.game_rooms where invite_code = v_code);
  end loop;
  insert into public.game_rooms(title, host_user_id, invite_code, is_private, max_players, scenario)
  values(trim(p_title), auth.uid(), v_code, coalesce(p_is_private,false), p_max_players, coalesce(nullif(trim(p_scenario),''),'کلاسیک'))
  returning id into v_room_id;
  insert into public.game_room_players(room_id,user_id,display_name,is_host,is_ready)
  values(v_room_id,auth.uid(),trim(p_display_name),true,true);
  return v_room_id;
end $$;

create or replace function public.join_game_room(p_invite_code text, p_display_name text)
returns uuid language plpgsql security definer set search_path = public
as $$
declare v_room public.game_rooms%rowtype;
begin
  if auth.uid() is null then raise exception 'برای ورود به اتاق وارد حساب شو'; end if;
  if char_length(trim(p_display_name)) not between 1 and 20 then raise exception 'نام بازیکن معتبر نیست'; end if;
  select * into v_room from public.game_rooms where invite_code = trim(p_invite_code) for update;
  if not found or (v_room.is_private and not exists(select 1 from public.game_room_players p where p.room_id=v_room.id and p.user_id=auth.uid())) then
    raise exception 'اتاق پیدا نشد یا کد دعوت معتبر نیست';
  end if;
  if v_room.phase <> 'lobby' then raise exception 'بازی این اتاق شروع شده است'; end if;
  if not exists(select 1 from public.game_room_players p where p.room_id=v_room.id and p.user_id=auth.uid())
     and (select count(*) from public.game_room_players p where p.room_id=v_room.id) >= v_room.max_players then
    raise exception 'ظرفیت اتاق تکمیل است';
  end if;
  insert into public.game_room_players(room_id,user_id,display_name)
  values(v_room.id,auth.uid(),trim(p_display_name))
  on conflict(room_id,user_id) do update set display_name=excluded.display_name;
  return v_room.id;
end $$;

create or replace function public.set_game_room_ready(p_room_id uuid, p_ready boolean)
returns void language plpgsql security definer set search_path = public
as $$
begin
  update public.game_room_players set is_ready=p_ready
  where room_id=p_room_id and user_id=auth.uid();
  if not found then raise exception 'عضویت در این اتاق پیدا نشد'; end if;
end $$;

create or replace function public.start_game_room(p_room_id uuid)
returns void language plpgsql security definer set search_path = public
as $body$
declare v_room public.game_rooms%rowtype;
begin
  select * into v_room from public.game_rooms where id=p_room_id for update;
  if not found or v_room.host_user_id <> auth.uid() then raise exception 'فقط میزبان می‌تواند بازی را شروع کند'; end if;
  if (select count(*) from public.game_room_players where room_id=p_room_id) < 4 then raise exception 'برای شروع حداقل ۴ بازیکن لازم است'; end if;
  if exists(select 1 from public.game_room_players where room_id=p_room_id and not is_ready) then raise exception 'همه بازیکنان باید آماده باشند'; end if;
  update public.game_rooms set phase='night', round_number=1, updated_at=now() where id=p_room_id and phase='lobby';
  if not found then raise exception 'بازی قبلاً شروع شده است'; end if;
  insert into public.game_private_roles(room_id,user_id,role)
  with roster as (
    select user_id, row_number() over(order by random()) as rn, count(*) over() as total
    from public.game_room_players where room_id=p_room_id
  )
  select p_room_id, user_id,
    case
      when rn <= greatest(1, floor(total::numeric / 4)::integer) then 'mafia'
      when rn = greatest(1, floor(total::numeric / 4)::integer) + 1 then 'detective'
      when total >= 6 and rn = greatest(1, floor(total::numeric / 4)::integer) + 2 then 'doctor'
      else 'citizen'
    end
  from roster;
end $body$;
create or replace function public.advance_game_phase(p_room_id uuid, p_phase text)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if p_phase not in ('night','dayDiscussion','dayVoting','finished') then raise exception 'مرحله نامعتبر است'; end if;
  update public.game_rooms set phase=p_phase, round_number=case when p_phase='night' then round_number+1 else round_number end, updated_at=now()
  where id=p_room_id and host_user_id=auth.uid() and phase <> 'lobby';
  if not found then raise exception 'فقط میزبان بازی فعال می‌تواند مرحله را تغییر دهد'; end if;
end $$;

create or replace function public.send_game_room_message(p_room_id uuid, p_message text)
returns bigint language plpgsql security definer set search_path = public
as $$
declare v_name text; v_id bigint;
begin
  select display_name into v_name from public.game_room_players where room_id=p_room_id and user_id=auth.uid();
  if v_name is null then raise exception 'برای ارسال پیام باید عضو اتاق باشی'; end if;
  insert into public.game_room_chat(room_id,user_id,display_name,message)
  values(p_room_id,auth.uid(),v_name,trim(p_message)) returning id into v_id;
  return v_id;
end $$;

revoke all on function public.create_game_room(text,text,boolean,integer,text) from public;
revoke all on function public.join_game_room(text,text) from public;
revoke all on function public.set_game_room_ready(uuid,boolean) from public;
revoke all on function public.start_game_room(uuid) from public;
revoke all on function public.advance_game_phase(uuid,text) from public;
revoke all on function public.send_game_room_message(uuid,text) from public;
grant execute on function public.create_game_room(text,text,boolean,integer,text) to authenticated;
grant execute on function public.join_game_room(text,text) to authenticated;
grant execute on function public.set_game_room_ready(uuid,boolean) to authenticated;
grant execute on function public.start_game_room(uuid) to authenticated;
grant execute on function public.advance_game_phase(uuid,text) to authenticated;
grant execute on function public.send_game_room_message(uuid,text) to authenticated;

grant select on public.game_rooms, public.game_room_players, public.game_room_chat, public.game_private_roles to authenticated;
grant usage, select on sequence public.game_room_chat_id_seq to authenticated;

do $$
begin
  alter publication supabase_realtime add table public.game_rooms;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.game_room_players;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.game_room_chat;
exception when duplicate_object then null;
end $$;
