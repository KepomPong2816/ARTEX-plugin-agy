---
name: auth-and-access-control-audit
description: Audit auth gates (401/403), CSRF, WebSocket origin, and dummy IDOR.
---

# `auth-and-access-control-audit`

Use this skill when the app has login flows, operator dashboards, or private APIs. Reply in simple English by default, or Bahasa Indonesia when the user writes in Indonesian.
See dummy credential & safe IDOR guide in [references/auth-idor-dummy-creds.md](./references/auth-idor-dummy-creds.md).

## Workflow
1. **Code Review (Passive):** Check JWT/session validation in Go, auth checks on Next.js Server Actions/APIs, CSRF protection, and `Origin` validation on WebSocket/SSE.
2. **Unauthenticated Check (Safe Active, requires `force_ask`):** Request private endpoints from the *Safe-Endpoint Allowlist* (`GET` only) without credentials — expect **`401`/`403`**, never `200`.
3. **2 Dummy Accounts (Optional, Read-Only):** Only when the user prepares `.artex-sec-test-creds.env` locally, use `profile: "dummy_a"` / `"dummy_b"` in `artex_sec_inspect_http` to confirm account B gets `403`/`404` when reading 1 dummy record owned by account A.

## Guardrails
- Never ask the user to paste passwords, API keys, or JWTs in chat.
- No brute-force checks or non-`GET` methods.
