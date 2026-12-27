# Aturan Scope & Keselamatan (`scope-and-safety-check`)

- **Workspace Kanonik:** Hanya folder proyek target aktif (terpisah dari repo plugin ARTEX). Symlink keluar, UNC (`\\server\share`), dan nama device Windows (`CON`, `NUL`) selalu ditolak oleh MCP.
- **Origin & Multi-Port:** Wajib format `http://localhost:<port>`, `http://127.0.0.1:<port>`, atau `http://[::1]:<port>`. Port wajib eksplisit.
- **Port Terlarang:** `22`, `135`, `139`, `445`, `2375`, `2376`, `3389`, `5387`, serta port aktif `ANTIGRAVITY_LS_ADDRESS`.
- **Eksklusi Default:** `node_modules`, `.git`, `vendor`, `.next`, `dist`, `.venv`, `__pycache__`.
- **Baris `.gitignore` Wajib untuk Repo Target:**
  ```gitignore
  docs/security-reports/
  .artex-sec-test-creds*
  ```
- **Jika `TOOL_MISSING`:** Audit tetap lanjut menggunakan fallback bawaan Go dan catat alat yang belum terpasang di bagian *"Catatan Keterbatasan Audit"*.
