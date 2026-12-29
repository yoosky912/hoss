-- ═══════════════════════════════════════════════════════════════════
-- 리치썸파티 (rich-sseom-party) — Supabase 스키마
--
-- 사용법
--   1. Supabase 대시보드 → SQL Editor → New query
--   2. 이 파일 전체를 붙여넣고 Run 한 번!
--   3. 테이블 5개(rounds · participants · notes · votes · whispers)와
--      깨끗한 1231 회차 하나가 바로 만들어져요. (샘플 참가자·쪽지 없음)
--
-- 여러 번 실행해도 안전해요 (IF NOT EXISTS / ON CONFLICT / DROP POLICY IF EXISTS).
-- ═══════════════════════════════════════════════════════════════════

-- 1) 회차 ─────────────────────────────────────────────────────────────
create table if not exists public.rounds (
  code       text primary key check (code ~ '^[0-9]{4}$'),
  title      text        not null default '',
  active     boolean     not null default true,
  created_at timestamptz not null default now()
);

-- 2) 참가자 ───────────────────────────────────────────────────────────
create table if not exists public.participants (
  id         text primary key,
  round_code text        not null references public.rounds(code) on delete cascade,
  nick       text        not null,
  pw         text        not null default '',
  gender     text        not null check (gender in ('M', 'F')),
  bio        text        not null default '',
  joined_at  timestamptz not null default now()
);
create index if not exists participants_round_idx on public.participants (round_code);
-- 같은 회차 안에서 닉네임은 대소문자 구분 없이 유일
create unique index if not exists participants_round_nick_uidx
  on public.participants (round_code, lower(nick));

-- 3) 익명 쪽지 (호스트에게만 전달) ────────────────────────────────────
create table if not exists public.notes (
  id         text primary key,
  round_code text        not null references public.rounds(code) on delete cascade,
  from_id    text        not null,
  to_id      text        not null default 'host',
  to_name    text        not null default '',
  content    text        not null,
  at         timestamptz not null default now()
);
create index if not exists notes_round_idx on public.notes (round_code, at desc);

-- 4) 호감 투표 (참가자 1명당 1행 · 1지망/2지망) ──────────────────────
create table if not exists public.votes (
  round_code    text        not null references public.rounds(code) on delete cascade,
  voter_id      text        not null,
  first_choice  text        not null,
  second_choice text,
  at            timestamptz not null default now(),
  primary key (round_code, voter_id)
);

-- 5) 귓속말 미션 (참가자 1명당 1행) ───────────────────────────────────
create table if not exists public.whispers (
  round_code text        not null references public.rounds(code) on delete cascade,
  pid        text        not null,
  mission    integer     not null default 0,
  drawn_at   timestamptz not null default now(),
  done       boolean     not null default false,
  done_at    timestamptz,
  done_count integer     not null default 0,
  done_ids   jsonb       not null default '[]'::jsonb,
  primary key (round_code, pid)
);

-- 6) 접근 권한 ────────────────────────────────────────────────────────
-- 이 앱은 별도 로그인 없이 anon public key로 접속해요.
-- (참가자 4자리 비밀번호와 운영자 PIN 0912는 화면 잠금용이에요.)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on
  public.rounds, public.participants, public.notes, public.votes, public.whispers
  to anon, authenticated;

alter table public.rounds       enable row level security;
alter table public.participants enable row level security;
alter table public.notes        enable row level security;
alter table public.votes        enable row level security;
alter table public.whispers     enable row level security;

drop policy if exists "rsp_all_rounds" on public.rounds;
create policy "rsp_all_rounds" on public.rounds
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "rsp_all_participants" on public.participants;
create policy "rsp_all_participants" on public.participants
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "rsp_all_notes" on public.notes;
create policy "rsp_all_notes" on public.notes
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "rsp_all_votes" on public.votes;
create policy "rsp_all_votes" on public.votes
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "rsp_all_whispers" on public.whispers;
create policy "rsp_all_whispers" on public.whispers
  for all to anon, authenticated using (true) with check (true);

-- 7) Realtime — 여러 기기가 즉시 맞춰지도록 5개 테이블을 publication에 추가
--    (실패해도 앱은 15초 폴링으로 동작해요)
do $$
declare
  t text;
begin
  foreach t in array array['rounds', 'participants', 'notes', 'votes', 'whispers']
  loop
    if not exists (
      select 1
      from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
exception
  when undefined_object then
    null;  -- supabase_realtime publication이 없는 환경이면 건너뜀
end $$;

-- 8) 2026.12.31 현장 회차 — 깨끗한 1231 하나만 시드 (샘플 참가자·쪽지 없음)
insert into public.rounds (code, title, active)
values ('1231', '2026 연말 카운트다운 파티', true)
on conflict (code) do nothing;

-- PostgREST 스키마 캐시 새로고침
notify pgrst, 'reload schema';
