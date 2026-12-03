# Raw scanner output

Commit the files exactly as the tools produce them; don't edit them.

- `zap/`: OWASP ZAP reports (HTML/JSON/XML)
- `nmap/`: Nmap `-oA` output (.nmap / .xml / .gnmap)

Run with:

```powershell
docker compose -f docker-compose.project.yml --profile scan run --rm zap
docker compose -f docker-compose.project.yml --profile scan run --rm nmap
```
