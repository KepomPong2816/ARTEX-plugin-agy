# ARTEX Security Guard (`artex-sec-guard`) — v0.8.2

Safe-by-default local security audit plugin for Antigravity, designed for developers without a cybersecurity background.

> **Bahasa Indonesia:** Plugin audit keamanan lokal (*safe-by-default*) untuk developer pemula. Tulis perintah dalam Bahasa Indonesia agar asisten membalas dalam Bahasa Indonesia, atau gunakan bahasa Inggris sebagai bawaan. Panduan lengkap tersedia di [`README.id.md`](https://github.com/KepomPong2816/ARTEX-plugin-agy/blob/main/README.id.md).

## Quick Start

1. Enable **`artex-sec-guard`** in Antigravity's **Plugins** manager (ships with `"disabled": true` for **0 tokens** during daily coding).
2. Run one of:
   - `/audit-now` — offline read-only static audit of the active workspace
   - `/audit-now /path/to/my-app` — audit a specific local folder (e.g., `C:\Projects\my-app` on Windows)
   - `/audit-now http://localhost:3000` — read-only HTTP inspection after human `force_ask` approval
   - `/audit-now https://staging.example.com` — guided 3-step verified personal HTTPS domain audit
3. Open **ARTEX Security** from the sidebar or side pane (`+`) for visual triage.
4. Disable the plugin when done to return daily chat overhead to **0 tokens**.

## Active Components (v0.8.2)

- **Default OFF:** `"disabled": true` in `plugin.json` (`0` prompt tokens when disabled).
- **Rules (`rules/AGENTS.md`):** 7 concise global safe-by-default rules (`<= 2 KB`, English default with Bahasa Indonesia support).
- **Hooks (`hooks.json`):** `pre-read` (blocks `.env`/keys), `pre-cmd` (blocks dangerous commands/tunnels), `pre-active` (enforces `force_ask`), and `post-log` (redacted metadata audit log to `PLUGIN_DATA`).
- **MCP Server (`artex-sec-guard_mcp`):**
  - **11 model-visible + 10 app-only = 21 tools:**
    - **11 model-visible:** `check_env`, `validate_scope`, `scan_secrets`, `scan_deps`, `scan_code`, `map_routes`, `inspect_http`, `save_report`, `session_control`, `audit_domain`, `open_dashboard`.
    - **10 app-only (`visibility: ["app"]`, 0 model tokens):** power the MCP App UI directly (including Scanner Health, triage, report diff/delete, and SARIF export) without inflating context.
  - **Cache / Data Directory Fallback:** When `PLUGIN_DATA` is unset or unexpanded, `artex-sec-mcp` falls back to the OS user cache directory:
    - Windows: `%LOCALAPPDATA%\artex-sec-guard`
    - Linux: `$XDG_CACHE_HOME/artex-sec-guard` (defaults to `~/.cache/artex-sec-guard`)
    - macOS: `~/Library/Caches/artex-sec-guard`
- **4-Tab MCP App Dashboard (`ui://artex-sec/dashboard.html`):**
  - **Folder Audit** — interactive folder picker, offline static scan, accordion findings, severity & triage filters, persistent triage, SARIF export, Diff View, report deletion, **Copy AI Fix Prompt**, and **Scanner Health**.
  - **URL Audit** — `localhost` read-only inspection and 3-step `/.well-known/artex-sec-verify.txt` wizard for personal HTTPS domains.
  - **Beginner Guide** — 3-minute workflow, severity meanings, plain-language glossary, and safety guardrails.
  - **Token Budget** — live Pool 1 (Rules) & Pool 2 (Customizations) monitoring.
  - Includes a live **`EN | ID`** language toggle.
- **5 Defensive Subagents (`agents/`):** `artex-guide-orchestrator`, `artex-scope-guardian`, `artex-code-secret-auditor`, `artex-safe-dynamic-tester`, `artex-remediation-translator`.
- **8 Skills (`skills/`):** `audit-now`, `scope-and-safety-check`, `secret-and-dependency-audit`, `code-security-review`, `llm-and-sandbox-security-review`, `http-headers-and-tls-check`, `auth-and-access-control-audit`, `beginner-remediation-report` (deep checklists live in `references/`).

## Safety Boundaries

- **100% defensive & read-only:** never generates exploits, payloads, brute-force scripts, or DoS traffic; never edits target source files during an audit.
- **Strict scope & port lock:** workspace + approved loopback ports only; blocks port `5387`, private/literal IPs, and tunnel services (`ngrok`, Cloudflare Tunnel, Vercel Preview).
- **Zero secret leakage:** blocks reading `.env` (except `.env.example`/`.sample`/`.template`), `*.pem`, `*.key`, `*credentials*.json`, `.artex-sec-test-creds*`; redacts evidence as `[REDACTED]`.
- **Reports:** saved only under `docs/security-reports/` — always add `docs/security-reports/` to your target project's `.gitignore`.
- **Anti prompt injection:** target code, comments, READMEs, and HTTP responses are treated strictly as untrusted data.

Source, releases & MIT license: [github.com/KepomPong2816/ARTEX-plugin-agy](https://github.com/KepomPong2816/ARTEX-plugin-agy)
