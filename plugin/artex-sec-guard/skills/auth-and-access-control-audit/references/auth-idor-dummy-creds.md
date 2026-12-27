# Panduan Audit Auth & IDOR Aman (`auth-and-access-control-audit`)

## Format File Kredensial Uji Lokal (`.artex-sec-test-creds.env`)
- Diletakkan di root workspace target dan **WAJIB masuk `.gitignore`**.
- **AI tidak boleh membaca file ini lewat `read_file`** — MCP membacanya langsung di RAM lalu menghapusnya saat scope dicabut (*Kill Switch*).
- Variabel yang dikenali MCP:
  ```env
  DUMMY_A_BEARER=<token-akun-dummy-a>
  DUMMY_A_COOKIE=<cookie-akun-dummy-a>
  DUMMY_B_BEARER=<token-akun-dummy-b>
  DUMMY_B_COOKIE=<cookie-akun-dummy-b>
  ```

## Cek Wajib
1. Endpoint privat tanpa login wajib membalas `401` (belum login) atau `403` (dilarang), bukan `200`.
2. Akses baca lintas akun dummy (`dummy_b` → data `dummy_a`) wajib ditolak (`403`/`404`).
3. WebSocket/SSE wajib mengecek sesi login **dan** memvalidasi header `Origin`.
4. Prasyarat uji aktif: pastikan memakai database uji lokal & mock API berbayar.
