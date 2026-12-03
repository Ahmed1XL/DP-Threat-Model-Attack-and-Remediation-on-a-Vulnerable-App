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

## Quick start

Requires Docker Desktop.

```powershell
# vulnerable (official image) on http://localhost:3000, patched (built from this repo) on http://localhost:3001
docker compose -f docker-compose.project.yml up -d --build

# ZAP scan (set the target and report name first; see docs/WORKFLOW.md)
$env:ZAP_TARGET = "juice-shop-vulnerable"; $env:ZAP_NAME = "baseline"
docker compose -f docker-compose.project.yml --profile scan run --rm zap

# stop everything
docker compose -f docker-compose.project.yml down
```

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
