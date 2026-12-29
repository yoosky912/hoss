// ═══════════════════════════════════════════════════════════════════
// 리치썸파티(rich-sseom-party) — Supabase 연결 설정
//
// 1) Supabase 프로젝트 → Project Settings → API 에서 두 값을 복사해 아래에 붙여넣고
//    이 파일을 커밋한 뒤 Vercel에 다시 배포하면 연결 끝이에요.
// 2) config.js를 비워 두고 Vercel → Settings → Environment Variables에
//    SUPABASE_URL · SUPABASE_ANON_KEY 를 넣어도 똑같이 동작해요 (/api/env 가 전달).
// 3) 두 값이 둘 다 비어 있으면 앱이 "Supabase 연결만 하면 준비 끝!" 안내 화면을 띄워요.
//
// anon public key는 브라우저에 노출돼도 되는 공개 키예요 (service_role 키는 절대 넣지 마세요).
// ═══════════════════════════════════════════════════════════════════
window.RSP_CONFIG = {
  SUPABASE_URL: '',       // 예: "https://abcdefghijklmnop.supabase.co"
  SUPABASE_ANON_KEY: ''   // 예: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
};
