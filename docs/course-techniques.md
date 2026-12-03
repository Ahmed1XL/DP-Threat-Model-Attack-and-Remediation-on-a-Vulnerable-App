# Course techniques for remediation

The full list with sources is in [course-techniques.pdf](course-techniques.pdf). This is the short version.

**Rule:** every fix uses **at least one or two** of these techniques. Outside fixes are allowed on top, e.g. parameterized queries, output encoding, CSP or a WAF rule.

## 1. Cryptography
- AES-256 encryption at rest (Node: `crypto` AES-256-GCM)
- Digital signatures (RSA/ECC), e.g. for signing JWTs
- TLS / ECDHE / forward secrecy / CA certificate checks; E2EE; Diffie-Hellman
- Envelope encryption; key stays home (no secrets in code or repo); key rotation; controlled key release

## 2. Hashing and pseudonymization
- Salted hashing instead of MD5 (Node: `crypto.scrypt`)
- HMAC / keyed tokens (IDs, coupons, reset tokens)
- Tokenization; purpose-scoped tokens; blind index; data masking
- Pseudonymization vs. anonymization (GDPR Art. 4(5), Recital 26)

## 3. Anonymization
- Direct identifiers vs. quasi-identifiers vs. sensitive attributes
- k-anonymity (generalization, suppression, discernibility metric)
- l-diversity (distinct, entropy, recursive), naive confidence
- t-closeness (EMD), choosing t, δ-presence, measured linkability
- Metadata / QI suppression (e.g. EXIF/GPS)

## 4. Privacy-enhancing technologies
- Differential privacy; MPC; PSI and private join-and-compute; homomorphic encryption
- Decoy queries, OHTTP relay, aggregate-only release

## 5. Data lifecycle and principles
- Data minimisation, purpose limitation, consent, transparency, accountability, retention periods
- Crypto-shredding (per-user keys), tombstones, cache invalidation
- Exposure scan, SHA-256 fingerprints, erasure receipts
- Safe logging (log a token and an error code only); pseudonymous audit log; data classification

## 6. Governance, risk and compliance
- Access control, least privilege, MFA for admins; RASCI; policy → standard → SOP → evidence
- Risk = likelihood × impact; (Exposure × Sensitivity) ÷ Safeguard; evidence rubric
- Risk treatment (reduce/avoid/transfer/accept), compensating controls (e.g. WAF)
- Decision record and re-score triggers; data inventory; PIA/DPIA
- Monitoring, leakage alerts, incident response, GDPR 72-hour breach notice
- NIST CSF 2.0, ISO 27001/27701, NIST Privacy Framework, SOC 2, GDPR, Egypt PDPL 151/2020

## 7. Foundations
- CIA triad, Parkerian hexad, Solove's harms, contextual integrity
- **Defense in depth**

## Examples of combining them
| Vulnerability | Outside fix (root cause) | Course techniques (2+) |
|---------------|--------------------------|------------------------|
| SQL injection | Parameterized queries / WAF | Salted hashing, encryption at rest, least privilege, safe logging, defense in depth |
| XSS | Output encoding, sanitization, CSP | Data minimisation, token signing + rotation, MFA, monitoring, defense in depth |
| GDPR Data Erasure | – | Crypto-shredding, tombstones, cache invalidation |
| Leaked Access Logs | Restrict the `/support/logs` route | Safe logging, pseudonymous audit log, access control |
| Forged / unsigned JWT | Reject `alg: none` | Digital signatures, key stays home, key rotation |
