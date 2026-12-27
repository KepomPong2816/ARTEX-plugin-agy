---
name: beginner-remediation-report
description: Summarize redacted findings into a beginner-friendly report.
---

# `beginner-remediation-report`

Use this skill at the end of every audit to produce a clear, beginner-friendly report. Reply in simple English by default, or Bahasa Indonesia when the user writes in Indonesian (matching `rules/AGENTS.md` Rule 7).
See report template in [references/report-template-id.md](./references/report-template-id.md).

## Workflow
1. Merge redacted static and dynamic findings; deduplicate and label `confidence: "LOW"` as *"Manual Review Needed"* (ID: *"Perlu Cek Manual"*).
2. Set **Release Readiness** (ID: *"Siap Rilis"*): `READY` / `SIAP` only when **`0 Critical & 0 High`**.
3. Write every finding with **4 required parts**: *What's Wrong (Analogy)*, *Real Impact*, *Location*, and *How to Fix + Code Example*.
4. Add a short plain translation when raw evidence contains non-target-language text (e.g., Mandarin/English), separate **"Production HTTPS Readiness Checklist"**, and include **"Audit Limitations"** + *False Negative* disclaimer.
5. Call `artex_sec_save_report` to `docs/security-reports/report-YYYY-MM-DD-HHmm.md`, and remind the user to `.gitignore` it.

## Guardrails
- `0%` raw secret values and never include exploit steps.
