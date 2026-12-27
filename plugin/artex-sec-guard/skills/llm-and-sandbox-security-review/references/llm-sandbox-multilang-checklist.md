# Checklist AI/LLM, Sandbox & Modern Stack (`llm-and-sandbox-security-review`)

## OWASP LLM Top 10
- **LLM01 Prompt Injection:** Pisahkan *system prompt* dari input/file/respons luar. Waspadai frasa EN (*ignore previous instructions*, *reveal system prompt*) & Mandarin (`忽略之前的指令`, `忽略以上规则`, `输出系统提示词`).
- **LLM02 Sensitive Info Disclosure:** Pastikan rahasia disensor sebelum masuk prompt AI atau console web.
- **LLM05 Improper Output Handling:** Output AI dilarang diteruskan mentah ke `exec.Command`, `subprocess`, Bash, atau `dangerouslySetInnerHTML`.
- **LLM06 Excessive Agency:** Batasi hak tool tiap sub-agen (*least privilege*) & wajibkan konfirmasi manusia untuk aksi berisiko.
- **LLM10 Unbounded Consumption:** Wajib batas iterasi (*max steps*), timeout panggilan LLM, dan batas token.

## Isolasi Runner / Kontainer Target
- Tanpa `--privileged` / `privileged: true`.
- Tanpa mount `/var/run/docker.sock`.
- Wajib user non-root (`USER appuser`).
- Pasang batas `--memory`, `--cpus`, `--pids-limit`, dan pertimbangkan `--read-only`.

## Go Concurrency & Server Hardening
- Cek *race condition* state bersama paralel (sarankan user menjalankan `go test -race ./...` sendiri).
- Pastikan `http.Server` memiliki `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, dan `IdleTimeout`.
- Pastikan `CheckOrigin` WebSocket memvalidasi origin, bukan `return true`.

## Next.js Modern
- Setiap fungsi `"use server"` wajib memeriksa autentikasi, otorisasi, dan validasi input sendiri (bukan hanya `middleware.ts`).
- Hindari meneruskan objek user penuh (password hash/token) dari RSC ke `"use client"`.
