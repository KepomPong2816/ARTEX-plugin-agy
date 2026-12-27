---
name: scope-and-safety-check
description: Validate workspace scope, localhost ports, and local scanners first.
---

# `scope-and-safety-check`

Run this skill first at the start of every audit or whenever the target folder, port, or domain changes. Reply in simple English by default, or Bahasa Indonesia when the user writes in Indonesian.
See detailed rules in [references/scope-rules.md](./references/scope-rules.md).

## Workflow
1. Call `artex_sec_check_env` to inspect `gitleaks`, `osv-scanner`, `govulncheck`, `gosec`, `bandit`, `shellcheck`, `PYTHONUTF8`, `LongPathsEnabled`, and CVE reachability.
2. Call `artex_sec_validate_scope` with `workspace_path`, `mode` (`passive` / `safe_active`), `target_origins[]` (`localhost`/`127.0.0.1`/`::1` + explicit port), and `safe_endpoints[]`.
3. For personal HTTPS domains, allow only via `artex_sec_audit_domain` after `/.well-known/artex-sec-verify.txt` ownership proof and explicit `force_ask` confirmation.
4. Check `gitignore_checks` and warn if `docs/security-reports/` or `.artex-sec-test-creds*` is missing from `.gitignore`.
5. Report `scope_id`, `detected_stacks`, `MISSING` tools, and the *Safe-Endpoint Allowlist* to the user.

## Guardrails
- Reject unverified public domains, tunnels (`ngrok`, Cloudflare Tunnel, Vercel Preview), private/LAN/literal IPs, and blocked ports (`5387`, `22`, `135`, `139`, `445`, `2375`, `2376`, `3389`).
