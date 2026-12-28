// Proxy /sb/* ke Supabase. Key hanya ada di server.
export async function onRequest({ request, env }) {
  if (!env.SUPABASE_URL || !env.SUPABASE_ANON_KEY)
    return Response.json({ message: 'env Supabase belum diisi' }, { status: 500 });
  const url = new URL(request.url);
  const path = url.pathname.replace(/^\/sb/, '');
  if (!/^\/(auth|rest|storage)\/v1\//.test(path)) return new Response('Not found', { status: 404 });

  const headers = new Headers(request.headers);
  headers.delete('host');
  headers.delete('cookie');
  headers.set('apikey', env.SUPABASE_ANON_KEY);
  // tanpa sesi login, supabase-js mengirim key palsu: buang
  if (headers.get('authorization') === 'Bearer proxy') headers.delete('authorization');

  return fetch(env.SUPABASE_URL.replace(/\/$/, '') + path + url.search, {
    method: request.method, headers, body: request.body, redirect: 'manual',
  });
}
