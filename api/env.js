// Vercel 환경변수(SUPABASE_URL · SUPABASE_ANON_KEY)를 브라우저에 전달하는 작은 함수.
// config.js를 비워 두고 Vercel → Settings → Environment Variables 로 관리할 때만 쓰여요.
// (anon public key는 공개 키라 브라우저에 내려도 안전해요. service_role 키는 넣지 마세요.)
module.exports = function (req, res) {
  res.setHeader('Cache-Control', 'no-store');
  res.status(200).json({
    SUPABASE_URL: process.env.SUPABASE_URL || '',
    SUPABASE_ANON_KEY: process.env.SUPABASE_ANON_KEY || ''
  });
};
