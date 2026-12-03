# Threat model: OWASP Juice Shop v20.5.0

## 1. System overview
- **Frontend:** Angular single-page app
- **Backend:** Node.js / Express REST API (`/rest/*`, `/api/*`)
- **Data stores:** SQLite (Sequelize) for users, products and baskets; MarsDB for reviews and orders
- **Files:** `/ftp`, uploads, logs
- **Auth:** JWT (RS256), security questions, optional 2FA

## 2. Assets (data inventory)
| Asset | Data type (personal / special-category) | Where stored | CIA impact |
|-------|------------------------------------------|--------------|------------|
| User accounts (email, password hash) | Personal | SQLite `Users` | |
| Cards / addresses | Personal (financial) | SQLite | |
| Orders, reviews | Personal | MarsDB | |
| Logs | May contain personal data | `logs/` | |

## 3. Trust boundaries and data flows
_Diagram: browser → Express API → SQLite / MarsDB / file system._

## 4. Threats (STRIDE + privacy harms)
| ID | Threat | Entry point | Related challenge | Likelihood (1–5) | Impact (1–5) | Risk |
|----|--------|-------------|-------------------|------------------|--------------|------|
| T1 | | | | | | |

## 5. Scan findings
Summarise `scans/zap/` and `scans/nmap/` here, and link the raw files.

## 6. Risk treatment
For each threat: reduce / avoid / transfer / accept, the patch, the course technique, and the residual risk after the patch.
