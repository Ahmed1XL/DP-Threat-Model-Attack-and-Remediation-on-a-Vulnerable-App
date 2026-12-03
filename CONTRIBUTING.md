# How we work

> Full step-by-step guide: [docs/WORKFLOW.md](docs/WORKFLOW.md). This page is the short version.

## 1. Get the code

```powershell
git clone https://github.com/Ahmed1XL/DP-Threat-Model-Attack-and-Remediation-on-a-Vulnerable-App.git
cd DP-Threat-Model-Attack-and-Remediation-on-a-Vulnerable-App
```

You need to be added as a collaborator first (ask the repo owner), then accept the email invite.

## 2. Make your own branch

```powershell
git checkout main
git pull
git checkout -b yourname/short-description
```

Never commit to `main`. It is protected: direct pushes are rejected.

## 3. Claim before you code

Add your name next to the challenge in [docs/challenges.md](docs/challenges.md) and open a small PR (or tell the team) **before** patching. If two challenges touch the same file (e.g. `routes/login.ts`), agree who edits it.

## 4. One challenge = one commit (or a small set)

Commit message format:

```
fix(<challenge>): <what changed>

Course technique(s): <e.g. salted hashing + data minimisation>
Outside fix (if any): <e.g. parameterized query>
```

## 5. Evidence

Put proof in `evidence/<challenge-name>/`:

- `before/`: the exploit working (screenshot, request/response, log)
- `after/`: the same exploit failing on the patched build
- `notes.md`: steps to reproduce, the risk score before and after (likelihood × impact)

## 6. Test locally

```powershell
docker compose -f docker-compose.project.yml up -d --build
```

Run the exploit on `http://localhost:3000` (it should work) and on `http://localhost:3001` (it should fail).

## 7. Open a pull request into `main`

- Fill in the PR template.
- The repo owner reviews and approves; only then can it be merged.
- Keep your branch up to date: `git pull origin main` before opening the PR.

## Don'ts

- Don't commit secrets, `.env` files, or real personal data.
- Don't reformat files you aren't fixing (keeps diffs small and avoids conflicts).
- Don't change `package.json` / lock files unless your fix really needs it. Say why in the PR.
