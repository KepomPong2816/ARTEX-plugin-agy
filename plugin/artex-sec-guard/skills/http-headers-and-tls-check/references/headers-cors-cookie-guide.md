# Panduan Header, CORS & Cookie (`http-headers-and-tls-check`)

## Header Penting di `localhost` Maupun Production
- `Content-Security-Policy` (CSP): membatasi sumber skrip/resource agar mengurangi dampak XSS.
- `X-Content-Type-Options: nosniff`: mencegah browser menebak tipe file secara keliru.
- `X-Frame-Options: DENY` (atau `SAMEORIGIN`): mencegah halaman dibungkus frame situs lain (*clickjacking*).
- `Referrer-Policy: strict-origin-when-cross-origin`.

## CORS & Cookie
- Waspadai `Access-Control-Allow-Origin: *` bersamaan dengan `Access-Control-Allow-Credentials: true`, atau pantulan dinamis `Origin` asing tanpa allowlist.
- Cookie sesi wajib memakai `HttpOnly` dan `SameSite=Lax` atau `Strict`. (Nilai cookie selalu disensor `[REDACTED]` oleh MCP.)
- Cookie anti-CSRF pola *double-submit* (mis. `XSRF-TOKEN` di Laravel/Inertia, `csrftoken` di Django) sengaja tidak memakai `HttpOnly` agar dapat dibaca JS frontend resmi, tetapi tetap wajib memakai `SameSite` dan `Secure` di HTTPS produksi.

## Dipisah ke Checklist HTTPS Production (Bukan Bug Kritis Lokal!)
- `Strict-Transport-Security` (HSTS).
- Atribut cookie `Secure`.

## Audit Domain HTTPS Pribadi (Fase 5A — `artex_sec_audit_domain`)
1. Buat token acak 256-bit (`action: "challenge"`, TTL 30 menit).
2. Pasang token di `https://<domain>/.well-known/artex-sec-verify.txt` (HTTP `200 OK`, tanpa redirect).
3. Jalankan `action: "audit"` setelah menyetujui `force_ask` + 3 prasyarat (baca-saja, anti-SSRF DNS pinning, maks `2 req/s`, maks `20 req/sesi`, tolak tunnel & IP privat).
4. Hapus kembali file verifikasi setelah audit selesai.
