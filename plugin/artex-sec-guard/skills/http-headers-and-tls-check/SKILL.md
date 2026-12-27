---
name: http-headers-and-tls-check
description: Inspect security headers, CORS, and cookies passively or live.
---

# `http-headers-and-tls-check`

Use this skill to inspect browser security headers, CORS rules, and cookie attributes. Reply in simple English by default, or Bahasa Indonesia when the user writes in Indonesian.
See full guide in [references/headers-cors-cookie-guide.md](./references/headers-cors-cookie-guide.md).

## Workflow
1. **Passive Mode (Always Run):** Inspect `next.config.*`, `middleware.ts`, and Go HTTP middleware (non-denylist files only).
2. **Safe Live Mode (Only when `localhost` is running & `force_ask` is approved):**
   - Call `artex_sec_inspect_http` (`GET`/`HEAD`/`OPTIONS`) on endpoints in the *Safe-Endpoint Allowlist*.
   - Check `Content-Security-Policy`, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, CORS (`OPTIONS` + `Origin`), and `Set-Cookie` attributes (`HttpOnly`, `SameSite`).
3. Move `Strict-Transport-Security` (HSTS) and `Secure` cookies into the **"Production HTTPS Readiness Checklist"**.
4. **Personal HTTPS Domain (Phase 5A):** Use `artex_sec_audit_domain` (`action: "challenge"` -> upload token to `/.well-known/artex-sec-verify.txt` -> `action: "audit"` after `force_ask`) to inspect TLS, `http://`->`https://` redirect, HSTS, CSP, `Secure` cookies, and production CORS (`<= 2 req/s`).

## Guardrails
- `GET`/`HEAD`/`OPTIONS` only, no auto-follow redirects, rate limit `<= 5 req/s`, proxy stripped automatically by MCP.
