[English](./README.md) | **Bahasa Indonesia**

# ARTEX Security Guard (`artex-sec-guard`)

Asisten audit keamanan aplikasi **safe-by-default** dan ramah pemula khusus untuk menguji **project pribadi Anda sendiri** (`Go`, `Next.js / Node.js`, `Python`, `Bash`, dan alur AI/LLM). Tersedia sebagai **plugin Google Antigravity** dengan dashboard interaktif MCP App dan sebagai **aplikasi mandiri lintas-OS (`artex-sec`)** untuk Windows, Linux, dan macOS.

> **Prinsip Keamanan Utama:** 100% defensif & baca-saja (*non-destructive*). Tidak pernah membuat skrip eksploit, tidak pernah membaca langsung `.env` atau private key, otomatis menyensor bukti menjadi `[REDACTED]`, serta memblokir domain tunnel (`ngrok`, Cloudflare Tunnel, Vercel Preview), IP privat/metadata, dan port sensitif `5387`.

---

## Fitur Utama (`v0.8.2`)

1. **Slash Command `/audit-now` (Plugin Antigravity)**
   - Jalankan pemeriksaan pra-rilis langsung dari chat:
     - `/audit-now` — audit statis offline untuk workspace aktif
     - `/audit-now C:\Projects\my-app` (atau `/path/to/my-app`) — audit folder lokal tertentu
     - `/audit-now http://localhost:3000` — inspeksi HTTP baca-saja setelah konfirmasi manusia `force_ask`
     - `/audit-now https://staging.example.com` — audit domain HTTPS pribadi dengan panduan verifikasi kepemilikan 3 langkah
   - Bahasa balasan otomatis menyesuaikan (**Inggris default**, atau **Bahasa Indonesia** jika Anda menulis dalam Bahasa Indonesia).
2. **Plugin Antigravity & Dashboard MCP App 4 Tab (`artex-sec-guard`)**
   - Bawaan **`"disabled": true`** (**0 token** saat coding harian — aktifkan hanya saat ingin mengaudit).
   - **Tombol bahasa `EN | ID` langsung** di dalam tampilan dashboard.
   - **4 tab interaktif** di side pane kanan atau sidebar kiri Antigravity:
     - **Audit Folder** — *Folder Picker* lokal interaktif, audit statis offline cepat (melewati `node_modules`/`.next`), panel **Kesehatan Scanner (Scanner Health)**, tampilan padat *accordion* (**Expand / Collapse**, `Buka Semua` / `Tutup Semua`), **filter severity & triase**, triase tersimpan, **ekspor SARIF**, **Diff View** (bandingkan laporan), **Hapus Laporan**, **`Bersihkan Hasil`**, dan tombol **`Salin Prompt AI`** / **`Kirim ke Chat AI`**.
     - **Audit URL** — inspeksi baca-saja `http://localhost:<port>` serta wizard 3 langkah verifikasi `/.well-known/artex-sec-verify.txt` untuk domain HTTPS pribadi (termasuk **`Salin Prompt AI`**, **`Bersihkan Hasil`**, dan **`Reset Token`**).
     - **Panduan Pemula** — alur cepat 3 menit, arti tingkat bahaya, kamus istilah keamanan, dan pagar *safe-by-default*.
     - **Anggaran Token** — pemantauan langsung Pool 1 (`rules/AGENTS.md`) & Pool 2 (`11` tool model-visible + `10` tool app-only `0` token = `21` tool total, `8` skills, `5` subagents).
3. **Aplikasi Mandiri (`artex-sec`) — WebUI & CLI (Windows, Linux, macOS)**
   - Dashboard web lokal offline (`127.0.0.1` dengan token sesi, anti-CSRF ketat, dan **tema Terang / Gelap**) serta **ekspor SARIF**, **Diff View**, **Hapus Laporan**, dan **Filter Triase**.
   - Subperintah CLI: `ui`, `audit`, `check-env`, `domain-challenge`, `domain-audit`, `sandbox-scan`, `version`.
   - Output dwibahasa lewat flag `--lang en|id` (Inggris sebagai bawaan).
   - Tidak membutuhkan API key AI untuk membaca laporan dan panduan perbaikan.
4. **Tanpa Dependensi Eksternal Go**
   - `mcp/go.mod` memakai **100% Go stdlib** (`Go 1.27.5+`).

---

## Cara 1 — Instalasi Cepat dari GitHub Releases (Direkomendasikan)

Cocok untuk pengguna yang ingin langsung memakai **`artex-sec`** atau plugin **Antigravity** tanpa menginstal Go atau Node.js.

Buka halaman **[Releases](https://github.com/KepomPong2816/ARTEX-plugin-agy/releases)** dan unduh file sesuai OS Anda:

| Platform | Binary Mandiri | Arsip Plugin |
| :--- | :--- | :--- |
| **Windows (x64)** | `artex-sec-windows-amd64.exe` | `artex-sec-guard-plugin-windows-amd64.zip` *(berisi `install.ps1`)* |
| **Linux (x64)** | `artex-sec-linux-amd64` | `artex-sec-guard-plugin-linux-amd64.tar.gz` *(berisi `install.sh`)* |
| **macOS (Apple Silicon)** | `artex-sec-darwin-arm64` | `artex-sec-guard-plugin-darwin-arm64.tar.gz` *(berisi `install.sh`)* |
| **macOS (Intel)** | `artex-sec-darwin-amd64` | `artex-sec-guard-plugin-darwin-amd64.tar.gz` *(berisi `install.sh`)* |

*(Semua aset rilis dapat diverifikasi dengan `SHA256SUMS.txt` berformat nama file datar huruf kecil.)*

### Windows (PowerShell)
```powershell
# 1. Verifikasi hash SHA-256
Get-FileHash -Algorithm SHA256 .\artex-sec-windows-amd64.exe, .\artex-sec-guard-plugin-windows-amd64.zip
# Cocokkan hasilnya dengan isi file SHA256SUMS.txt

# 2. Jalankan mode mandiri
.\artex-sec-windows-amd64.exe audit --dir "C:\Projects\my-app" --lang id --save-report --chat-summary

# 3. Pasang plugin Antigravity (install.ps1 otomatis resolve ${PLUGIN_ROOT} & validasi budget)
Expand-Archive -Path .\artex-sec-guard-plugin-windows-amd64.zip -DestinationPath .\artex-plugin -Force
powershell -NoProfile -ExecutionPolicy Bypass -File .\artex-plugin\install.ps1
```

### Linux & macOS (bash)
```bash
# 1. Verifikasi hash SHA-256
grep -E 'artex-sec-(linux-amd64|darwin-arm64|darwin-amd64)' SHA256SUMS.txt | (sha256sum -c - || shasum -a 256 -c -)

# 2. Jalankan mode mandiri (sesuaikan nama binary dengan OS/arsitektur Anda)
chmod +x ./artex-sec-linux-amd64
./artex-sec-linux-amd64 audit --dir "/path/to/my-app" --lang id --save-report --chat-summary

# 3. Pasang plugin Antigravity (install.sh menyesuaikan mcp_config.json & hooks.json untuk Unix)
mkdir -p ./artex-plugin
tar -xzf ./artex-sec-guard-plugin-linux-amd64.tar.gz -C ./artex-plugin
bash ./artex-plugin/install.sh
```

Di Antigravity, buka tab **Plugins** -> aktifkan **`artex-sec-guard`** -> klik **Restart** pada server `artex-sec-guard_mcp` -> jalankan `/audit-now` atau buka panel **"ARTEX Security"** dari sidebar kiri / menu `+` di side pane kanan.

---

## Cara 2 — Build & Pasang dari Source Code

### Prasyarat
- **Git** (`2.42+` disarankan — repositori ini memakai format hash **`sha256`**)
- **Go `1.27.5+`**
- **Node.js `22+`** *(opsional — hanya diperlukan jika Anda mengubah kode UI di `mcp-app/src/`)*

### Windows (PowerShell)
```powershell
git clone https://github.com/KepomPong2816/ARTEX-plugin-agy.git
Set-Location ARTEX-plugin-agy

# (Opsional) Build ulang bundle UI tunggal MCP App
Set-Location mcp-app
npm ci
npm run typecheck
npm run build
Set-Location ..

# Jalankan go vet + go test dan bangun dist\artex-sec.exe
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build-exe.ps1

# Bangun server MCP & cek anggaran token
Set-Location mcp
go build -trimpath -ldflags="-s -w" -o ..\plugin\artex-sec-guard\bin\artex-sec-mcp.exe .\cmd\artex-sec-mcp
..\plugin\artex-sec-guard\bin\artex-sec-mcp.exe check-budget --plugin-dir ..\plugin\artex-sec-guard --format text
Set-Location ..

# Pasang otomatis ke plugin global Antigravity (otomatis resolve ${PLUGIN_ROOT})
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\install-global.ps1
```

### Linux & macOS (bash)
```bash
git clone https://github.com/KepomPong2816/ARTEX-plugin-agy.git
cd ARTEX-plugin-agy

# (Opsional) Build ulang bundle UI tunggal MCP App
(cd mcp-app && npm ci && npm run typecheck && npm run build)

# Jalankan go vet + go test, bangun dist/artex-sec & plugin/artex-sec-guard/bin/artex-sec-mcp, serta cek budget
bash scripts/build.sh

# Pasang ke $HOME/.gemini/config/plugins/artex-sec-guard (menyesuaikan path Unix)
bash scripts/install-global.sh
```

Setelah selesai, buka tab **Plugins** -> aktifkan **`artex-sec-guard`** -> klik **Restart** pada server `artex-sec-guard_mcp`.

---

## Scanner Open-Source Opsional

Tanpa scanner eksternal pun, **aturan statis bawaan Go sudah langsung berjalan offline**. Untuk deteksi lebih lengkap, pasang scanner opsional berikut lalu cek statusnya di panel **Scanner Health** dashboard:

| Tool | Fungsi | Windows | Linux / macOS |
| :--- | :--- | :--- | :--- |
| **`gitleaks`** | Cek kunci rahasia di file & riwayat Git | `winget install Gitleaks.Gitleaks` | `brew install gitleaks` |
| **`osv-scanner`** | Cek CVE lintas-bahasa (Go, npm, Python) | `winget install Google.OSVScanner` | `brew install osv-scanner` |
| **`govulncheck`** | Cek CVE akurat khusus Go | `go install golang.org/x/vuln/cmd/govulncheck@v1.1.4` | `go install golang.org/x/vuln/cmd/govulncheck@v1.1.4` |
| **`gosec`** | Audit kode statis Go | `go install github.com/securego/gosec/v2/cmd/gosec@latest` | `go install github.com/securego/gosec/v2/cmd/gosec@latest` |
| **`bandit`** | Audit kode statis Python | `python -m pip install --user bandit` | `python3 -m pip install --user bandit` |
| **`shellcheck`** | Audit script Bash (`.sh`) | `winget install koalaman.shellcheck` | `brew install shellcheck` / `apt install shellcheck` |

Cek scanner yang sudah terdeteksi:
```bash
# Windows: .\dist\artex-sec.exe check-env
./dist/artex-sec check-env
```

---

## Penggunaan Cepat (CLI)

```bash
# Audit folder offline + simpan laporan Markdown tersensor (Bahasa Indonesia)
./dist/artex-sec audit --dir "/path/to/my-app" --lang id --save-report --chat-summary

# Audit yang sama dalam Bahasa Inggris (default)
./dist/artex-sec audit --dir "/path/to/my-app" --lang en --save-report --chat-summary

# Audit HTTPS domain pribadi (wajib bukti kepemilikan /.well-known/artex-sec-verify.txt)
./dist/artex-sec domain-challenge --domain staging.example.com
./dist/artex-sec domain-audit --domain staging.example.com --paths "/login,/up" --confirm-owner --confirm-file --confirm-readonly

# Sandbox Docker opsional (otomatis fallback rapi bila Docker belum terpasang)
./dist/artex-sec sandbox-scan --tool semgrep --dir "/path/to/my-app"
```

> **Penting:** Selalu masukkan `docs/security-reports/` ke file `.gitignore` project target Anda sebelum commit.

---

## Pagar Pengaman (*Security Guardrails*)

- **Local-First & Multi-Port Terkunci:** Hanya mengaudit workspace aktif dan port `localhost` / `127.0.0.1` / `::1` yang disetujui (port `5387` diblokir). Domain HTTPS pribadi wajib verifikasi kepemilikan lewat `/.well-known/artex-sec-verify.txt`.
- **Blokir Tunnel & IP Privat:** Otomatis menolak `ngrok`, Cloudflare Tunnel, Vercel Preview, serta IP privat/metadata/literal.
- **Nol Eksploitasi:** Tidak ada pembuatan skrip eksploit, payload serangan nyata, *brute-force*, maupun uji beban (*DoS*).
- **Wajib Persetujuan Manusia:** Menampilkan *Safe-Endpoint Allowlist* dan meminta konfirmasi `force_ask` sebelum inspeksi HTTP baca-saja.
- **Zero Secret Leakage:** Memblokir pembacaan `.env` (kecuali `.env.example`/`.sample`/`.template`), `*.pem`, `*.key`, `*credentials*.json`, dan `.artex-sec-test-creds*`; tidak pernah meminta password, API key, atau JWT di chat.
- **Anti Indirect Prompt Injection:** Menganggap seluruh kode, komentar (termasuk Mandarin/Inggris), README, dan respons HTTP target sebagai **data tak tepercaya**.
- **Mode Read-Only Kode Target:** Tidak pernah mengubah file kode sumber aplikasi target selama audit tanpa perintah terpisah dan persetujuan pengguna.

---

## Pemecahan Masalah (*Troubleshooting*)

- **Di mana log audit & cache plugin disimpan?** Bila `PLUGIN_DATA` tidak disetel atau belum diekspansi, `artex-sec-mcp` otomatis menggunakan fallback:
  - Windows: `%LOCALAPPDATA%\artex-sec-guard`
  - Linux: `$XDG_CACHE_HOME/artex-sec-guard` (default `~/.cache/artex-sec-guard`)
  - macOS: `~/Library/Caches/artex-sec-guard`
- **Server MCP gagal jalan:** Pastikan `mcp_config.json` dan `hooks.json` di `~/.gemini/config/plugins/artex-sec-guard/` memakai path absolut, bukan `${PLUGIN_ROOT}` (`install-global.ps1` / `install-global.sh` melakukannya secara otomatis).
- **Akses ditolak saat memperbarui `artex-sec-mcp.exe` (Windows):** Windows mengunci `.exe` yang sedang aktif. `scripts\install-global.ps1` otomatis memindahkan file lama ke `artex-sec-mcp.exe.old.<timestamp>-<PID>` dan membersihkan file `.old.*` yang sudah tidak terkunci secara berkala.
- **Scanner opsional belum terdeteksi:** Periksa panel **Scanner Health** di dashboard atau jalankan `artex-sec check-env`. Aturan statis bawaan Go tetap berjalan offline tanpa tool eksternal.
- **Pemeriksaan URL/domain diblokir:** Pastikan bukan URL tunnel (`ngrok`, `trycloudflare`, `vercel.app`), IP privat/literal, atau port `5387`. Untuk domain HTTPS, pastikan `/.well-known/artex-sec-verify.txt` menyajikan token challenge yang persis sama.
- **Peringatan anggaran token setelah mengedit file plugin:** Jalankan `artex-sec-mcp check-budget --plugin-dir ./plugin/artex-sec-guard --format text` untuk melihat pemakaian Pool 1 & Pool 2.

---

## Struktur Repositori & Workflows

```text
├── .github/actions/         # Reusable SHA-256 checkout composite action
├── .github/workflows/       # CI (ci.yml) & rilis multi-OS tag v* (release.yml)
├── docs/phase-1/            # Arsip dokumentasi arsitektur, PRD, guardrails & spesifikasi (01–16)
├── mcp/                     # Mesin Go stdlib (artex-sec-mcp & artex-sec)
├── mcp-app/                 # UI MCP App (@modelcontextprotocol/ext-apps + esbuild)
├── plugin/artex-sec-guard/  # Paket plugin Antigravity (assets, rules, hooks, agents, skills)
├── scripts/                 # build-exe.ps1, install-global.ps1, build.sh, install-global.sh, verify-phase4.ps1
└── LICENSE                  # Lisensi MIT
```

- **[`.github/workflows/ci.yml`](.github/workflows/ci.yml):** Validasi UI Node `22` (typecheck/build + diff check + anti-XSS), matriks Go lintas-OS (`ubuntu-latest`/`macos-latest` dengan `-race`, `windows-latest` dengan NTFS junction + `build-exe.ps1 -SkipTests` + `check-budget` + paritas versi), serta `govulncheck@v1.1.4`.
- **[`.github/workflows/release.yml`](.github/workflows/release.yml):** Pemeriksaan paritas tag-vs-versi serta pengemasan rilis multi-OS (`windows/amd64`, `linux/amd64`, `darwin/arm64`, `darwin/amd64`) dengan `SHA256SUMS.txt` berformat nama datar huruf kecil LF UTF-8. Tag yang mengandung `-` (mis. `v0.8.2-beta.1`) otomatis diterbitkan sebagai *pre-release*.

Lihat arsip indeks dokumentasi Fase 1 di [`docs/phase-1/README.md`](docs/phase-1/README.md).

---

## Lisensi

Dirilis di bawah [Lisensi MIT](./LICENSE) — Hak Cipta (c) 2026 KepomPong2816.
