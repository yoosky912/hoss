# 리치썸파티 — 현장 웹앱 (Supabase 실시간 동기화)

2026. 12. 31. 연말 카운트다운 솔로파티 **리치썸파티** 현장에서 참가자 30여 명이 각자 폰으로 동시에 접속해 쓰는 웹앱이에요.
모든 기기가 **Supabase** 한 곳을 보고, **Realtime + 15초 폴링**으로 서로 맞춰져요. (Vite·빌드 없이 정적 파일 그대로 배포)

## 파일 구성

| 파일 | 역할 |
|---|---|
| `index.html` | 앱 전체 (UI + Supabase 어댑터). Vercel에 그대로 정적 배포 |
| `config.js` | `SUPABASE_URL` · `SUPABASE_ANON_KEY` 를 넣는 곳 |
| `schema.sql` | Supabase SQL Editor에 한 번 붙여넣는 테이블·정책·시드 |
| `api/env.js` | (선택) Vercel 환경변수로 키를 관리할 때 값을 전달하는 함수 |

## 기능 (2026-12-29 최종본 기준)

- **입장**: 4자리 회차 코드(`1231`) → 신규 입장(닉네임·4자리 비밀번호·성별·`나의 장점`) / 로그인
  - `🤫 나이·직업은 비밀!` — 나이·직업은 2부에서 공개
- **참가자**: 성별 필터, 명단 실시간 갱신
- **익명 쪽지**: `누구에게`(필수) + 내용 → **호스트 리치에게만** 전달 · 추천 멘트 5개 원탭 입력
- **귓속말**: PPT 20개 미션 중 랜덤 뽑기 → 가리기/보기 → 미션 완료 (완료 횟수 기록)
- **호감 투표**: 1지망·2지망 제출·수정 → 결과는 호스트 콘솔에서만 집계(쌍방 매칭)
- **내 정보**: 내 프로필·로그아웃 (PARTY INFO 없음)
- **운영자 콘솔** (PIN **0912**): 참가자 현황 · 쪽지 열람 · 투표/쌍방 매칭 · 회차 관리(추가·입장 마감·데이터 비우기)

기본 시드(가짜 샘플 참가자·쪽지)는 **없어요**. `schema.sql`이 깨끗한 `1231` 회차 하나만 만들어요.

## 배포 3단계

### 1) Supabase

1. https://supabase.com/dashboard → **New project** (리전은 가까운 곳, 예: Northeast Asia)
2. **SQL Editor → New query** 에 `schema.sql` 전체를 붙여넣고 **Run**
   - 테이블 5개(`rounds`, `participants`, `notes`, `votes`, `whispers`) + 깨끗한 `1231` 회차 생성
3. **Project Settings → API** 에서
   - `Project URL` → `SUPABASE_URL`
   - `anon public` key → `SUPABASE_ANON_KEY`

### 2) config.js

`config.js`를 열어 두 값을 넣어요.

```js
window.RSP_CONFIG = {
  SUPABASE_URL: 'https://xxxxxxxxxxxx.supabase.co',
  SUPABASE_ANON_KEY: 'eyJhbGciOi...'
};
```

> 또는 `config.js`는 비워 두고 **Vercel → Settings → Environment Variables** 에 `SUPABASE_URL`, `SUPABASE_ANON_KEY` 를 넣어도 돼요. (`api/env.js` 가 브라우저에 전달)
> 값이 비어 있으면 앱이 "Supabase 연결만 하면 준비 끝!" 안내 화면을 보여줘요.

### 3) Vercel

1. https://vercel.com/new → **Import Git Repository** → `yoosky912/rich-sseom-party`
2. Framework Preset: **Other** · Build Command 없음 · Output Directory: 루트(`./`)
3. Deploy → 나오는 주소(`https://rich-sseom-party.vercel.app`)를 참가자에게 QR로 공유

## 운영 메모

- **운영자 콘솔**: 첫 화면 `운영자 콘솔` → PIN `0912`
- **리허설 정리**: 콘솔 → `회차` 탭 → `회차 데이터 비우기` (그 회차의 참가자·쪽지·투표·귓속말만 삭제)
- **회차 운영**: 콘솔 → `회차` 탭에서 다음 파티 코드(예: `0107`) 추가·입장 마감 가능
- **로그인 유지**: 참가자 세션은 그 폰 브라우저의 `localStorage`에만 남아요 (서버 계정 없음)
- **보안 범위**: anon public key로 테이블이 열려 있는 현장용 앱이에요. 참가자 4자리 비밀번호와 PIN 0912는 화면 잠금용이며, 링크를 아는 사람은 데이터에 접근할 수 있어요. 파티가 끝나면 콘솔에서 회차를 마감하고, 필요하면 데이터를 비우거나 Supabase 프로젝트를 잠그면 돼요.
- **service_role 키는 절대 `config.js`·Vercel 공개 변수에 넣지 마세요.**

## 로컬 확인

`index.html`을 브라우저로 열면 `config.js`를 먼저 채워야 동작해요. (CORS·CDN 때문에 로컬 서버 권장)

```bash
python3 -m http.server 8000
# http://localhost:8000
```
