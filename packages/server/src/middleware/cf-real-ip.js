// Resolve the real client IP when this app is deployed behind
// Cloudflare. Cloudflare always sets `CF-Connecting-IP` to the
// originating client; if present, rewrite `X-Forwarded-For` with
// that value so koa's `ctx.ip` (via `proxy: true`) resolves to the
// real client instead of a Cloudflare edge address.
//
// NOTE: this trusts `CF-Connecting-IP` unconditionally. That is safe
// only if the origin (37.221.193.95 / comments.meettea.com) is
// reachable exclusively through Cloudflare. If the origin is also
// reachable directly, an attacker can spoof this header — lock the
// origin down at the firewall or add a Cloudflare-IP-range check.

module.exports = () => async (ctx, next) => {
  const cfIp = ctx.request.get('cf-connecting-ip');

  if (cfIp) {
    ctx.req.headers['x-forwarded-for'] = cfIp;
  }

  await next();
};
