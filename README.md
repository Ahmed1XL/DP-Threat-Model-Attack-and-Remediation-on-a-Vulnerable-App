# Data Privacy: Threat Model, Attack and Remediation on a Vulnerable App

**Course:** CSCN26H Data Privacy, Project Option 2
**Target:** [OWASP Juice Shop v20.5.0](https://github.com/juice-shop/juice-shop/tree/v20.5.0) (Node 24, TypeScript, Express, Angular, SQLite/Sequelize, MarsDB)

## Goal

1. Run Juice Shop in Docker, built from this repo's source.
2. Scan it with **OWASP ZAP**, and keep the raw output.
3. Exploit and patch at least **3 × 3★, 3 × 4★ and 3 × 5★** challenges.
4. Each fix uses **at least one or two techniques from the course** (see [docs/course-techniques.md](docs/course-techniques.md)). Outside fixes, such as parameterized queries or a WAF rule, may be added.
5. Take **one finding end to end**: exploit with proof, patch, then show the same exploit failing (live demo).
6. Write a **detection and containment runbook** for that vulnerability class.

## Repository layout

| Path | What it holds |
|------|---------------|
| `/` (root) | Juice Shop v20.5.0 source. Patches are made **here**. The original README is [JUICE-SHOP-README.md](JUICE-SHOP-README.md). |
| `docker-compose.project.yml` | Vulnerable app (port 3000), patched app (port 3001), ZAP |
| `docs/` | Threat model, challenge tracker, course techniques, runbook |
| `scans/zap/` | Raw ZAP reports (commit them as they are) |
| `evidence/<challenge>/` | Screenshots, request/response logs, recordings: before and after the patch |
| `waf/` | WAF rules (if used) |

## Quick start (one command)

Requires Git and Docker Desktop. Run these in the VS Code terminal, in the project folder.

| Task | Git Bash | PowerShell |
|------|----------|------------|
| **First time**: download Juice Shop, build, start both apps | `./dp.sh setup` | `.\dp.ps1 setup` |
| Start both apps | `./dp.sh start` | `.\dp.ps1 start` |
| Rebuild the patched app after code changes | `./dp.sh rebuild` | `.\dp.ps1 rebuild` |
| ZAP scan of the original app (3000); the first scan downloads ZAP (~1-2 GB) | `./dp.sh scan original login-sqli-before` | `.\dp.ps1 scan original login-sqli-before` |
| ZAP scan of your patched app (3001) | `./dp.sh scan patched login-sqli-after` | `.\dp.ps1 scan patched login-sqli-after` |
| What is running | `./dp.sh status` | `.\dp.ps1 status` |
| Patched app logs | `./dp.sh logs` | `.\dp.ps1 logs` |
| Stop everything | `./dp.sh stop` | `.\dp.ps1 stop` |

- Original (vulnerable): http://localhost:3000
- Patched (your branch): http://localhost:3001
- `setup` checks Docker (and starts it if needed), frees ports 3000/3001 (it asks first), downloads and builds Juice Shop, and opens both apps in the browser. ZAP is not downloaded until you run your first scan.
- If PowerShell blocks the script, run this once: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

## Team workflow

**Step-by-step guide: [docs/WORKFLOW.md](docs/WORKFLOW.md)** (setup → ZAP before → fix → verify → ZAP after → push → PR).

Rules ([CONTRIBUTING.md](CONTRIBUTING.md)):

- `main` is **protected**: nobody pushes to it directly. Every change goes through a pull request approved by the repo owner.
- Create **your own branch** from `main` (e.g. `yourname/sqli-login`).
- Claim your challenges in [docs/challenges.md](docs/challenges.md) first, so two people don't patch the same file.
- One commit per challenge, with the course technique(s) named in the commit message.

## Tags

- `vulnerable-baseline`: untouched Juice Shop v20.5.0 + project scaffolding.
- `patched`: added after all fixes are merged.

## License

Juice Shop is MIT-licensed (see [LICENSE](LICENSE)). Project docs belong to the team.
