# Detection and containment runbook: _<vulnerability class>_

> Written as if this vulnerability was found in **production**. Structure: NIST CSF 2.0 (Detect → Respond → Recover).

## 1. Summary
- **Vulnerability class:**
- **Affected component(s):**
- **Data at risk (personal / special-category):**
- **Severity (likelihood × impact):**

## 2. Roles (RASCI)
| Task | Responsible | Accountable | Support | Consulted | Informed |
|------|-------------|-------------|---------|-----------|----------|
| Triage | | | | | |
| Containment | | | | | |
| DPO / legal notice | | | | | |

## 3. Detect
- Log signatures / indicators of compromise:
- Alert rules (WAF, app logs, monitoring):
- How to confirm it's a true positive:

## 4. Contain
- Immediate steps (block a route, WAF virtual patch, revoke tokens, rotate keys):
- Preserve evidence (logs, SHA-256 fingerprints):

## 5. Eradicate and recover
- Deploy the patch (link the PR):
- Verify the exploit now fails:
- Restore services; rotate secrets; crypto-shred if needed:

## 6. Notify
- GDPR Art. 33: supervisory authority within **72 hours**
- Art. 34: data subjects, if the risk is high
- Egypt PDPL 151/2020 obligations

## 7. Lessons learned
- Root cause:
- Re-score the risk after the fix:
- Decision record entry and re-score triggers:
