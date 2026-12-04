# Step-by-step workflow (for every team member)

Follow this for **each challenge** you fix. All commands are for **PowerShell**, run in the project folder (VS Code → Terminal → New Terminal).

- **3000** = original Juice Shop (never changes, "before")
- **3001** = built from **your** branch ("after")

> **Shortcut:** a helper script does all the Docker and ZAP steps for you.
>
> | Step | Git Bash | PowerShell |
> |------|----------|------------|
> | B4 (first time) | `./dp.sh setup` | `.\dp.ps1 setup` |
> | B4 (other days) | `./dp.sh start` | `.\dp.ps1 start` |
> | C2 / E3 (ZAP) | `./dp.sh scan original <name>` / `./dp.sh scan patched <name>` | `.\dp.ps1 scan original <name>` / `.\dp.ps1 scan patched <name>` |
> | D3 (rebuild) | `./dp.sh rebuild` | `.\dp.ps1 rebuild` |
> | Stop | `./dp.sh stop` | `.\dp.ps1 stop` |
>
> The manual commands below still work if you prefer them.

---

## Part A: one-time setup (first day only)

**A1. Install:** Git, Docker Desktop and VS Code.

**A2. Accept the GitHub invite** from the repo owner (check your email or github.com/notifications).

**A3. Clone the repo and open it in VS Code:**
```powershell
git clone https://github.com/Ahmed1XL/DP-Threat-Model-Attack-and-Remediation-on-a-Vulnerable-App.git
cd DP-Threat-Model-Attack-and-Remediation-on-a-Vulnerable-App
code .
```

---

## Part B: start your work session (every time)

**B1. Open Docker Desktop** and wait until it says *Engine running*. Check:
```powershell
docker version
```
If it prints an error, Docker isn't ready yet. Wait and try again.

**B2. Get the latest `main`:**
```powershell
git checkout main
git pull
```

**B3. Create your branch** (only once per challenge; after that, just `git checkout` it):
```powershell
git checkout -b yourname/challenge-name
```
Example: `ahmed/login-sqli`. **Never work on `main`.** It's protected, and your push will be rejected.

**B4. Start both apps:**
```powershell
docker compose -f docker-compose.project.yml up -d --build
```
The first time takes several minutes because it builds 3001 from source.

**B5. Check both are up.** Open `http://localhost:3000` and `http://localhost:3001` in two tabs. Before you change any code, **both are identical and both are vulnerable**. That's correct.

---

## Part C: before the fix

**C1. Claim your challenge** in [challenges.md](challenges.md) (your name, branch, stars).

**C2. ZAP scan of the original app (before):**
```powershell
$env:ZAP_TARGET = "juice-shop-vulnerable"
$env:ZAP_NAME = "login-sqli-before"
docker compose -f docker-compose.project.yml --profile scan run --rm zap
```
Reports appear in `scans/zap/login-sqli-before.html` / `.json` / `.xml`. Open the HTML report and note the alerts related to your challenge.

**C3. Exploit it manually on 3000** (browser, DevTools, Burp or curl):
- Confirm Juice Shop shows the green **"You successfully solved a challenge"** banner.
- Save proof to `evidence/<challenge>/before/`: screenshots, plus the request and response.

**C4. Write `evidence/<challenge>/notes.md`:**
- the exact exploit steps or payload (so anyone can replay them)
- the risk score **before**: likelihood × impact (1–5 each)

**C5. Sanity check:** run the same exploit on **3001**. It should **also work**, because you haven't fixed it yet. This proves your 3001 build is fine.

---

## Part D: fix the code

**D1. Find the vulnerable code** in VS Code (mostly `routes/`, `lib/`, `models/`, `server.ts`, `frontend/src/`). Search for the endpoint you attacked.

**D2. Write the fix.** It must use **at least 1–2 course techniques** ([course-techniques.md](course-techniques.md)). Outside fixes, such as parameterized queries, output encoding or CSP, can be added on top.

**D3. Rebuild only the patched app:**
```powershell
docker compose -f docker-compose.project.yml up -d --build juice-shop-patched
```
- Saving a file does **not** update 3001. You must rebuild every time.
- 3000 keeps running, untouched.
- 3001's data resets on rebuild. That's normal.

If the build fails, read the error (usually a TypeScript mistake), fix it, and rebuild.

---

## Part E: prove the fix (make sure it's correct)

**E1. Replay the exact exploit from `notes.md`:**

| Target | Expected |
|--------|----------|
| 3000 | still **works** (banner appears) |
| 3001 | **fails** (error / blocked / no banner) |

Save proof to `evidence/<challenge>/after/`.

**E2. Regression check: did you break the normal app on 3001?**
- Register a new user and log in normally.
- Browse products, add one to the basket and check out.
- Use the feature you patched the **normal** way (e.g. a normal login if you patched the login).
If anything normal is broken, go back to Part D.

**E3. ZAP scan of your patched app (after):**
```powershell
$env:ZAP_TARGET = "juice-shop-patched"
$env:ZAP_NAME = "login-sqli-after"
docker compose -f docker-compose.project.yml --profile scan run --rm zap
```
Compare the `-before` and `-after` reports:
- The alerts related to your fix should be gone or lower.
- There should be **no new** alerts.

ZAP's baseline scan won't detect every challenge. If ZAP never flagged yours, the manual exploit (E1) is the main proof. Say so in `notes.md`.

**E4. Finish `notes.md`:**
- the course technique(s) used and why
- the outside fix (if any)
- the risk score **after**
- a one-line before/after ZAP comparison

**E5. Update [challenges.md](challenges.md):** set the status to `verified`.

---

## Part F: commit and push

**F1. Check what changed.** Only your fix files and your evidence/scan files should appear:
```powershell
git status
git diff
```

**F2. Commit:**
```powershell
git add .
git commit -m "fix(login-sqli): use parameterized query and salted hashing" -m "Course technique(s): salted hashing, data minimisation" -m "Outside fix: parameterized query"
```

**F3. Push your branch** (not main):
```powershell
git push -u origin yourname/challenge-name
```

**F4. Open a pull request on GitHub:**
1. Click the yellow **Compare & pull request** button.
2. Set **base: `main`** and **compare: your branch**.
3. Fill in the PR template and tick the checklist.

**F5. Wait for the owner's approval.** If changes are requested: fix them, rebuild, re-test (Part E), commit and push again. The PR updates by itself.

---

## Part G: after your PR is merged

```powershell
git checkout main
git pull
docker compose -f docker-compose.project.yml up -d --build juice-shop-patched
```
Now 3001 contains **everyone's merged fixes**. For your next challenge, go back to **B3** with a new branch.

**If `main` changed while you're still working** (to avoid conflicts):
```powershell
git checkout yourname/challenge-name
git merge main
```

---

## Part H: owner's review checklist (for each PR)

1. Fetch the PR branch:
```powershell
git fetch
git checkout their-branch
```
2. Rebuild 3001:
```powershell
docker compose -f docker-compose.project.yml up -d --build juice-shop-patched
```
3. Replay their exploit from `evidence/<challenge>/notes.md`. It should work on 3000 and fail on 3001.
4. Do a quick regression check (log in, basket, checkout).
5. Look at their ZAP before and after reports.
6. Check that at least 1–2 course techniques are used and named.
7. Approve and merge on GitHub (**Squash and merge** keeps history clean).

---

## Stop for the day
```powershell
docker compose -f docker-compose.project.yml down
```
Juice Shop resets its data every time it starts. That's normal.
