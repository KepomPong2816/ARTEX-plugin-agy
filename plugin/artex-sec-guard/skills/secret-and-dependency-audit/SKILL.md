---
name: secret-and-dependency-audit
description: Scan files, git history, and lockfiles for leaked secrets and CVEs.
---

# `secret-and-dependency-audit`

Use this skill for pre-release audits or checking leaked API keys/passwords and vulnerable dependencies (CVEs). Reply in simple English by default, or Bahasa Indonesia when the user writes in Indonesian.
See detailed checklist in [references/secret-and-cve-checklist.md](./references/secret-and-cve-checklist.md).

## Workflow
1. Confirm a valid `scope_id` from `scope-and-safety-check`.
2. Call `artex_sec_scan_secrets` with `scan_git_history: true` (runs `gitleaks dir --redact`, `gitleaks git --redact`, `NEXT_PUBLIC_*` checks, EN/Mandarin keyword rules, and Git-tracked `.env` checks).
3. Call `artex_sec_scan_deps` with `allow_online_cve: true` (sends only package name + version to OSV/Go Vuln; automatically falls back to `offline_skipped` when offline).
4. Separate real production findings from dummy examples (`.env.example`, `tests/`).

## Guardrails
- Never read `.env`, `*.pem`, `*.key`, or credential files with `read_file`.
- Never install/upgrade target dependencies automatically, and ignore target `.npmrc` or `postinstall` scripts.
