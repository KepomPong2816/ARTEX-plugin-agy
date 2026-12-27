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
   - `mcp/go.mod` uses **100% Go stdlib** (`Go 1.27.5+`).

---

## Option 1 — Quick Install from GitHub Releases (Recommended)

Best for users who want to run **`artex-sec`** or install the **Antigravity plugin** without installing Go or Node.js.

Open **[Releases](https://github.com/KepomPong2816/ARTEX-plugin-agy/releases)** and download the assets for your OS:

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

## Option 2 — Build & Install from Source

### Prerequisites
- **Git** (`2.42+` recommended — this repository uses **`sha256`** object format)
- **Go `1.27.5+`**
- **Node.js `22+`** *(optional — only needed if you edit UI code under `mcp-app/src/`)*

### Windows (PowerShell)
```powershell
git clone https://github.com/KepomPong2816/ARTEX-plugin-agy.git
Set-Location ARTEX-plugin-agy

# (Optional) Rebuild the single-file MCP App UI bundle
Set-Location mcp-app
npm ci
npm run typecheck
npm run build
Set-Location ..

# Run go vet + go test and build dist\artex-sec.exe
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build-exe.ps1

# Build the MCP server and verify token budget
Set-Location mcp
go build -trimpath -ldflags="-s -w" -o ..\plugin\artex-sec-guard\bin\artex-sec-mcp.exe .\cmd\artex-sec-mcp
..\plugin\artex-sec-guard\bin\artex-sec-mcp.exe check-budget --plugin-dir ..\plugin\artex-sec-guard --format text
Set-Location ..

# Install to Antigravity's global plugins folder (auto-resolves ${PLUGIN_ROOT})
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\install-global.ps1
```

### Linux & macOS (bash)
```bash
git clone https://github.com/KepomPong2816/ARTEX-plugin-agy.git
cd ARTEX-plugin-agy

# (Optional) Rebuild the single-file MCP App UI bundle
(cd mcp-app && npm ci && npm run typecheck && npm run build)

# Run go vet + go test, build dist/artex-sec & plugin/artex-sec-guard/bin/artex-sec-mcp, and run check-budget
bash scripts/build.sh

# Install to $HOME/.gemini/config/plugins/artex-sec-guard (rewrites paths for Unix)
bash scripts/install-global.sh
```

After installation, open **Plugins** -> enable **`artex-sec-guard`** -> click **Restart** on `artex-sec-guard_mcp`.

---

## Optional Open-Source Scanners

Built-in Go static rules work **100% offline** with zero external tools. Install these optional scanners for deeper coverage and check their status in the dashboard's **Scanner Health** panel:

| Tool | Purpose | Windows | Linux / macOS |
| :--- | :--- | :--- | :--- |
| **`gitleaks`** | Detect leaked secrets in files & Git history | `winget install Gitleaks.Gitleaks` | `brew install gitleaks` |
| **`osv-scanner`** | Cross-language CVE checks (Go, npm, Python) | `winget install Google.OSVScanner` | `brew install osv-scanner` |
| **`govulncheck`** | Reachable Go vulnerability checks | `go install golang.org/x/vuln/cmd/govulncheck@v1.1.4` | `go install golang.org/x/vuln/cmd/govulncheck@v1.1.4` |
| **`gosec`** | Go static security analysis | `go install github.com/securego/gosec/v2/cmd/gosec@latest` | `go install github.com/securego/gosec/v2/cmd/gosec@latest` |
| **`bandit`** | Python static security analysis | `python -m pip install --user bandit` | `python3 -m pip install --user bandit` |
| **`shellcheck`** | Bash (`.sh`) script linting & safety | `winget install koalaman.shellcheck` | `brew install shellcheck` / `apt install shellcheck` |

Verify detected scanners:
```bash
# Windows: .\dist\artex-sec.exe check-env
./dist/artex-sec check-env
```

---

## Quick CLI Usage

```bash
# Offline folder audit + save redacted Markdown report (English default)
./dist/artex-sec audit --dir "/path/to/my-app" --lang en --save-report --chat-summary

# Same audit in Bahasa Indonesia
./dist/artex-sec audit --dir "/path/to/my-app" --lang id --save-report --chat-summary

# Personal HTTPS domain audit (requires /.well-known/artex-sec-verify.txt proof)
./dist/artex-sec domain-challenge --domain staging.example.com
./dist/artex-sec domain-audit --domain staging.example.com --paths "/login,/up" --confirm-owner --confirm-file --confirm-readonly

# Optional Docker sandbox (falls back gracefully if Docker is not installed)
./dist/artex-sec sandbox-scan --tool semgrep --dir "/path/to/my-app"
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
- **MCP server fails to start:** Ensure `mcp_config.json` and `hooks.json` in `~/.gemini/config/plugins/artex-sec-guard/` contain absolute paths instead of `${PLUGIN_ROOT}` (running `install-global.ps1` / `install-global.sh` handles this automatically).
- **Access denied when updating `artex-sec-mcp.exe` (Windows):** Windows locks running executables. `scripts\install-global.ps1` automatically rotates the old binary to `artex-sec-mcp.exe.old.<timestamp>-<PID>` and cleans up unlocked `.old.*` files opportunistically.
- **Optional scanners show as missing:** Check **Scanner Health** in the dashboard or run `artex-sec check-env`. Built-in Go static checks still work offline without them.
- **Domain or localhost check is blocked:** Confirm you are not using a tunnel URL (`ngrok`, `trycloudflare`, `vercel.app`), literal/private IP, or port `5387`. For HTTPS domains, verify `/.well-known/artex-sec-verify.txt` serves the exact challenge token.
- **Token budget warning after editing plugin files:** Run `artex-sec-mcp check-budget --plugin-dir ./plugin/artex-sec-guard --format text` to inspect Pool 1 & Pool 2 usage.

---

## Repository Structure & Workflows

```text
├── .github/actions/         # Reusable SHA-256 checkout composite action
├── .github/workflows/       # CI (ci.yml) & multi-OS tag releases v* (release.yml)
├── docs/phase-1/            # Historical architecture, PRD, guardrails & specs (01–16)
├── mcp/                     # Pure Go stdlib engine (artex-sec-mcp & artex-sec)
├── mcp-app/                 # MCP App UI (@modelcontextprotocol/ext-apps + esbuild)
├── plugin/artex-sec-guard/  # Antigravity plugin package (assets, rules, hooks, agents, skills)
├── scripts/                 # build-exe.ps1, install-global.ps1, build.sh, install-global.sh, verify-phase4.ps1
└── LICENSE                  # MIT License
```

- **[`.github/workflows/ci.yml`](.github/workflows/ci.yml):** Node `22` UI typecheck/build + diff check + anti-XSS validation, cross-OS Go matrix (`ubuntu-latest`/`macos-latest` with `-race`, `windows-latest` with NTFS junction + `build-exe.ps1 -SkipTests` + `check-budget` + version parity), and pinned `govulncheck@v1.1.4`.
- **[`.github/workflows/release.yml`](.github/workflows/release.yml):** Tag-vs-version parity check and multi-OS release packaging (`windows/amd64`, `linux/amd64`, `darwin/arm64`, `darwin/amd64`) with flat lowercase LF UTF-8 `SHA256SUMS.txt`. Tags containing `-` (e.g., `v0.8.2-beta.1`) publish automatically as pre-releases.

See the Phase 1 specification archive in [`docs/phase-1/README.md`](docs/phase-1/README.md).

---

## License

Released under the [MIT License](./LICENSE) — Copyright (c) 2026 KepomPong2816.
