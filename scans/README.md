# Raw scanner output

Commit the ZAP reports exactly as ZAP produces them; don't edit them.

- `zap/<challenge>-before.*`: scan of the original app (port 3000)
- `zap/<challenge>-after.*`: scan of your patched app (port 3001)

Run a scan (both apps must be running):

```powershell
$env:ZAP_TARGET = "juice-shop-vulnerable"   # or "juice-shop-patched"
$env:ZAP_NAME = "login-sqli-before"         # report file name
docker compose -f docker-compose.project.yml --profile scan run --rm zap
```

See [../docs/WORKFLOW.md](../docs/WORKFLOW.md) for the full flow.
