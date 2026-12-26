# Incident runbook: web service outage

1. **Open the case.** Confirm the case ID and record the operator in docs/case-notes.md.
2. **Collect before changing anything.** `bash scripts/run.sh collect -e phase=incident`
3. **Verify integrity.** `bash scripts/run.sh verify`
4. **Triage.** Check service state, unexpected users, listening ports and failed logins on the portal.
5. **Remediate only the confirmed issue.** `bash scripts/run.sh remediate`
6. **Recollect.** `bash scripts/run.sh collect -e phase=post-remediation`
7. **Compare and close.** Compare before and after, verify again and save the sanitized summary.

**Drill:** `bash scripts/run.sh simulate` stops Nginx on app1 only.

**Do not** delete or edit preserved bundles, collect credentials, capture packets or run exploitation tools.
