# Checklist SAST Multi-Bahasa (`code-security-review`)

- **Go (`gosec` + built-in):** `exec.Command` dengan shell string (`sh -c` / `cmd /c`), SQL `fmt.Sprintf`, `InsecureSkipVerify: true`, hash usang (`md5`/`sha1`), `filepath.Join` tanpa cek batas root (`os.OpenRoot`/`filepath.Rel`).
- **Next.js / TypeScript / JS (built-in aman):** `dangerouslySetInnerHTML`, `.innerHTML =`, `eval()`, `new Function()`. Config ESLint repo target sengaja tidak dieksekusi demi mencegah eksekusi JS asing.
- **Python (`bandit` + built-in, `PYTHONUTF8=1`):** `subprocess(..., shell=True)`, `eval()`/`exec()`, `pickle.loads`, `yaml.load` tanpa `SafeLoader`.
- **Bash (`shellcheck` + built-in):** variabel tanpa tanda kutip (`$var`), `eval`, belum memasang `set -euo pipefail`.
- **Encoding Non-UTF-8 (`GBK`):** Jika muncul `ENCODING_NON_UTF8`, laporkan nama file contoh di keterbatasan tanpa menghentikan audit.
