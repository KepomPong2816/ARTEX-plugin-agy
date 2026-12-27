**English** | [Bahasa Indonesia](./README.id.md)

# ARTEX Security Guard (`artex-sec-guard`)

A **safe-by-default**, beginner-friendly security audit assistant for your **own personal projects** (`Go`, `Next.js / Node.js`, `Python`, `Bash`, and AI/LLM workflows). Works both as a **Google Antigravity plugin** with an interactive MCP App dashboard and as a **standalone cross-platform executable (`artex-sec`)** for Windows, Linux, and macOS.

> **Core Safety Principle:** 100% defensive and read-only (*non-destructive*). Never creates exploit scripts, never reads `.env` or private keys directly, automatically redacts matched evidence to `[REDACTED]`, and blocks tunnel domains (`ngrok`, Cloudflare Tunnel, Vercel Preview), private/metadata IPs, and sensitive port `5387`.

---

## Key Features (`v0.8.2`)

1. **`/audit-now` Slash Command (Antigravity Plugin)**
   - Trigger an immediate pre-release check right in chat:
     - `/audit-now` — offline static audit of the active workspace
     - `/audit-now C:\Projects\my-app` (or `/path/to/my-app`) — audit a specific local folder
     - `/audit-now http://localhost:3000` — read-only HTTP inspection after human `force_ask` approval
     - `/audit-now https://staging.example.com` — guided 3-step verified personal HTTPS domain audit
   - Automatically matches your language (**English default**, or **Bahasa Indonesia** if you prompt in Indonesian).
2. **Antigravity Plugin & 4-Tab MCP App Dashboard (`artex-sec-guard`)**
   - Ships with **`"disabled": true`** (**0 tokens** during normal coding — toggle ON only when auditing).
   - **Live `EN | ID` language toggle** directly inside the dashboard UI.
   - **4 interactive tabs** in Antigravity's side pane or sidebar:
     - **Folder Audit** — interactive local folder picker, fast offline static audit (skips `node_modules`/`.next`), **Scanner Health** status panel, compact accordion findings (**Expand / Collapse**, `Expand All` / `Collapse All`), **severity & triage filters**, persistent triage, **SARIF export**, **Diff View** (compare reports), **Delete Report**, **Clear Results**, and **Copy AI Fix Prompt** / **Send to AI Chat**.
     - **URL Audit** — `http://localhost:<port>` read-only checks and a 3-step `/.well-known/artex-sec-verify.txt` ownership verification wizard for personal HTTPS domains (with **Copy AI Fix Prompt**, **Clear Results**, and **Reset Token**).
     - **Beginner Guide** — 3-minute quick workflow, severity explanations, plain-language glossary, and safe-by-default rules.
     - **Token Budget** — live monitoring for Pool 1 (`rules/AGENTS.md`) and Pool 2 (`11` model-visible + `10` app-only `0`-token = `21` total tools, `8` skills, `5` subagents).
3. **Standalone App (`artex-sec`) — WebUI & CLI (Windows, Linux, macOS)**
   - Local offline web dashboard (`127.0.0.1` with session token, strict anti-CSRF checks, and **Light / Dark theme toggle**) plus **SARIF export**, **Diff View**, **Delete Report**, and **Triage Filter**.
   - CLI subcommands: `ui`, `audit`, `check-env`, `domain-challenge`, `domain-audit`, `sandbox-scan`, `version`.
   - Bilingual output via `--lang en|id` (English default).
   - No AI API key required to view reports and remediation guidance.
4. **Zero External Go Dependencies**
   - Built with **100% pure Go stdlib** (`Go 1.27.5+`) and zero third-party Go dependencies.

---

## Quick Install from GitHub Releases

Download prebuilt **`artex-sec`** binaries and **`artex-sec-guard`** plugin archives directly from **[Releases](https://github.com/KepomPong2816/ARTEX-plugin-agy/releases)** — no Go or Node.js installation required.

| Platform | Standalone Binary | Plugin Archive |
| :--- | :--- | :--- |
| **Windows (x64)** | `artex-sec-windows-amd64.exe` | `artex-sec-guard-plugin-windows-amd64.zip` *(bundles `install.ps1`)* |
| **Linux (x64)** | `artex-sec-linux-amd64` | `artex-sec-guard-plugin-linux-amd64.tar.gz` *(bundles `install.sh`)* |
| **macOS (Apple Silicon)** | `artex-sec-darwin-arm64` | `artex-sec-guard-plugin-darwin-arm64.tar.gz` *(bundles `install.sh`)* |
| **macOS (Intel)** | `artex-sec-darwin-amd64` | `artex-sec-guard-plugin-darwin-amd64.tar.gz` *(bundles `install.sh`)* |

*(All release assets are verified by `SHA256SUMS.txt` using flat lowercase filenames.)*

### Windows (PowerShell)
```powershell
# 1. Verify SHA-256 checksum
Get-FileHash -Algorithm SHA256 .\artex-sec-windows-amd64.exe, .\artex-sec-guard-plugin-windows-amd64.zip
# Compare against SHA256SUMS.txt

# 2. Run standalone mode
.\artex-sec-windows-amd64.exe audit --dir "C:\Projects\my-app" --lang en --save-report --chat-summary

# 3. Install the Antigravity plugin (install.ps1 expands ${PLUGIN_ROOT} and validates budget)
Expand-Archive -Path .\artex-sec-guard-plugin-windows-amd64.zip -DestinationPath .\artex-plugin -Force
powershell -NoProfile -ExecutionPolicy Bypass -File .\artex-plugin\install.ps1
```

### Linux & macOS (bash)
```bash
# 1. Verify SHA-256 checksums
grep -E 'artex-sec-(linux-amd64|darwin-arm64|darwin-amd64)' SHA256SUMS.txt | (sha256sum -c - || shasum -a 256 -c -)

# 2. Run standalone mode (replace binary name for your OS/arch)
chmod +x ./artex-sec-linux-amd64
./artex-sec-linux-amd64 audit --dir "/path/to/my-app" --lang en --save-report --chat-summary

# 3. Install the Antigravity plugin (install.sh rewrites mcp_config.json & hooks.json for Unix)
mkdir -p ./artex-plugin
tar -xzf ./artex-sec-guard-plugin-linux-amd64.tar.gz -C ./artex-plugin
bash ./artex-plugin/install.sh
```

In Antigravity, open **Plugins** -> enable **`artex-sec-guard`** -> click **Restart** on `artex-sec-guard_mcp` -> run `/audit-now` or open **"ARTEX Security"** from the left sidebar / side pane `+` menu.

---

## Optional Open-Source Scanners

Built-in Go static rules work **100% offline** with zero external tools. Install these optional scanners for deeper coverage and check their status in the dashboard's **Scanner Health** panel:

| Tool | Purpose | Windows | Linux / macOS |
| :--- | :--- | :--- | :--- |
| **`gitleaks`** | Detect leaked secrets in files & Git history | `winget install Gitleaks.Gitleaks` | `brew install gitleaks` |
| **`osv-scanner`** | Cross-language CVE checks (Go, npm, Python) | `winget install Google.OSVScanner` | `brew install osv-scanner` |
| **`govulncheck`** | Reachable Go vulnerability checks | `go install golang.org/x/vuln/cmd/govulncheck@v1.11.0` | `go install golang.org/x/vuln/cmd/govulncheck@v1.11.0` |
| **`gosec`** | Go static security analysis | `go install github.com/securego/gosec/v2/cmd/gosec@latest` | `go install github.com/securego/gosec/v2/cmd/gosec@latest` |
| **`bandit`** | Python static security analysis | `python -m pip install --user bandit` | `python3 -m pip install --user bandit` |
| **`shellcheck`** | Bash (`.sh`) script linting & safety | `winget install koalaman.shellcheck` | `brew install shellcheck` / `apt install shellcheck` |

Verify detected scanners:
```bash
# Windows: .\artex-sec-windows-amd64.exe check-env
# Linux/macOS (replace binary name for your OS/arch):
./artex-sec-linux-amd64 check-env
```

---

## Quick CLI Usage

*(Replace `./artex-sec-linux-amd64` with `.\artex-sec-windows-amd64.exe` on Windows, `./artex-sec-darwin-arm64` on Apple Silicon, or `./artex-sec-darwin-amd64` on Intel macOS.)*

```bash
# Offline folder audit + save redacted Markdown report (English default)
./artex-sec-linux-amd64 audit --dir "/path/to/my-app" --lang en --save-report --chat-summary

# Same audit in Bahasa Indonesia
./artex-sec-linux-amd64 audit --dir "/path/to/my-app" --lang id --save-report --chat-summary

# Personal HTTPS domain audit (requires /.well-known/artex-sec-verify.txt proof)
./artex-sec-linux-amd64 domain-challenge --domain staging.example.com
./artex-sec-linux-amd64 domain-audit --domain staging.example.com --paths "/login,/up" --confirm-owner --confirm-file --confirm-readonly

# Optional Docker sandbox (falls back gracefully if Docker is not installed)
./artex-sec-linux-amd64 sandbox-scan --tool semgrep --dir "/path/to/my-app"
```

> **Important:** Always add `docs/security-reports/` to your target project's `.gitignore` before committing.

---

## Security Guardrails

- **Local-First & Multi-Port Locked:** Audits only your active workspace and approved `localhost` / `127.0.0.1` / `::1` ports (port `5387` is blocked). Personal HTTPS domains require verified ownership via `/.well-known/artex-sec-verify.txt`.
- **Tunnel & Private IP Block:** Automatically rejects `ngrok`, Cloudflare Tunnel, Vercel Preview, and private/metadata/literal IP addresses.
- **Zero Exploitation:** No exploit generation, no real attack payloads, no brute-force, and no DoS testing.
- **Human Approval Required:** Displays a *Safe-Endpoint Allowlist* and requires `force_ask` confirmation before read-only HTTP checks.
- **Zero Secret Leakage:** Blocks reading `.env` (except `.env.example`/`.sample`/`.template`), `*.pem`, `*.key`, `*credentials*.json`, and `.artex-sec-test-creds*`; never asks you to paste passwords, API keys, or JWTs into chat.
- **Anti Indirect Prompt Injection:** Treats all code, comments (including Mandarin/English), READMEs, and HTTP responses strictly as untrusted data.
- **Read-Only Target Code:** Never modifies target application source files during an audit without a separate user instruction and approval.

---

## Troubleshooting

- **Where are plugin audit logs & cache stored?** When `PLUGIN_DATA` is unset or unexpanded, `artex-sec-mcp` falls back to:
  - Windows: `%LOCALAPPDATA%\artex-sec-guard`
  - Linux: `$XDG_CACHE_HOME/artex-sec-guard` (defaults to `~/.cache/artex-sec-guard`)
  - macOS: `~/Library/Caches/artex-sec-guard`
- **MCP server fails to start:** Ensure `mcp_config.json` and `hooks.json` in `~/.gemini/config/plugins/artex-sec-guard/` contain absolute paths instead of `${PLUGIN_ROOT}` (running `install.ps1` / `scripts\install-global.ps1` or `install.sh` / `scripts/install-global.sh` handles this automatically).
- **Access denied when updating `artex-sec-mcp.exe` (Windows):** Windows locks running executables. `install.ps1` (also `scripts\install-global.ps1`) automatically rotates the old binary to `artex-sec-mcp.exe.old.<timestamp>-<PID>` and cleans up unlocked `.old.*` files opportunistically.
- **Optional scanners show as missing:** Check **Scanner Health** in the dashboard or run `artex-sec check-env`. Built-in Go static checks still work offline without them.
- **Domain or localhost check is blocked:** Confirm you are not using a tunnel URL (`ngrok`, `trycloudflare`, `vercel.app`), literal/private IP, or port `5387`. For HTTPS domains, verify `/.well-known/artex-sec-verify.txt` serves the exact challenge token.
- **Token budget warning after editing plugin files:** Run `artex-sec-mcp check-budget --plugin-dir ./plugin/artex-sec-guard --format text` to inspect Pool 1 & Pool 2 usage.

---

## Public Repository Contents

This public repository ships the **Antigravity plugin distribution files, installer scripts, documentation, and license**. Prebuilt `artex-sec` and `artex-sec-mcp` binaries are published on **[Releases](https://github.com/KepomPong2816/ARTEX-plugin-agy/releases)**.

```text
├── plugin/artex-sec-guard/      # Antigravity plugin package (assets, rules, hooks, agents, skills)
├── scripts/install-global.ps1   # Windows global plugin installer (also bundled as install.ps1)
├── scripts/install-global.sh    # Linux/macOS global plugin installer (also bundled as install.sh)
├── README.md                    # English documentation
├── README.id.md                 # Bahasa Indonesia documentation
└── LICENSE                      # MIT License
```

---

## License

Released under the [MIT License](./LICENSE) — Copyright (c) 2026 KepomPong2816.
