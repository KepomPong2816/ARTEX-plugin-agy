# Template Laporan Ramah Pemula (`beginner-remediation-report`)

```markdown
# Laporan Audit Keamanan — `<nama-project>`

- **Waktu Audit:** `<ISO-8601>`
- **Status Rilis:** **SIAP RILIS (0 Kritis & 0 Tinggi)** / **BELUM SIAP RILIS**
- **Ringkasan Temuan:** CRITICAL `X` | HIGH `Y` | MEDIUM `Z` | LOW `W` | INFO `V`

> **Disclaimer (False Negative):** Audit otomatis tidak menjamin aplikasi 100% bebas celah. Tetap tinjau manual alur bisnis sensitif.

## 1. Daftar Temuan & Cara Memperbaikinya
### 1. [HIGH] Judul Temuan *(Perlu Cek Manual jika confidence LOW)*
- **Apa Masalahnya (Analogi):** ...
- **Dampak Nyata:** ...
- **Lokasi:** `path/file.go:42`
- **Bukti (Tersensor):** `...` *(terjemahan singkat bila Mandarin/Inggris)*
- **Cara Perbaikinya:** ...

## 2. Checklist Persiapan HTTPS Production
- [ ] Pasang `Strict-Transport-Security` (HSTS) saat rilis HTTPS.
- [ ] Aktifkan atribut cookie `Secure`.

## 3. Catatan Keterbatasan Audit
- Tool yang belum terpasang / CVE offline / file non-UTF-8.
```
