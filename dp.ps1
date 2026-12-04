# Project helper for PowerShell. Same commands as dp.sh.
#
#   .\dp.ps1 setup                 first time: download everything, build, start both apps
#   .\dp.ps1 start                 start both apps (no rebuild)
#   .\dp.ps1 rebuild               rebuild + restart ONLY the patched app (after code changes)
#   .\dp.ps1 scan original <name>  ZAP scan of the original app (3000) -> scans/zap/<name>.*
#   .\dp.ps1 scan patched  <name>  ZAP scan of your patched app (3001) -> scans/zap/<name>.*
#   .\dp.ps1 status                show what is running
#   .\dp.ps1 logs                  last log lines of the patched app
#   .\dp.ps1 stop                  stop everything
#
# If PowerShell blocks the script, run once:  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
param([string]$Command = "help", [string]$Which = "", [string]$Name = "")

Set-Location $PSScriptRoot
$Compose = @("compose", "-f", "docker-compose.project.yml")
$OriginalUrl = "http://localhost:3000"
$PatchedUrl  = "http://localhost:3001"

function Say($m)  { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "  OK  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  !!  $m" -ForegroundColor Yellow }
function Die($m)  { Write-Host "  XX  $m" -ForegroundColor Red; exit 1 }

function Test-Tools {
  if (-not (Get-Command git -ErrorAction SilentlyContinue))    { Die "Git is not installed." }
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { Die "Docker is not installed. Install Docker Desktop first." }
  Ok "Git and Docker are installed"
}

function Start-DockerEngine {
  docker info *> $null
  if ($LASTEXITCODE -eq 0) { Ok "Docker engine is running"; return }
  Warn "Docker engine is not running, trying to start Docker Desktop..."
  $exe = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
  if (Test-Path $exe) { Start-Process $exe }
  for ($i = 0; $i -lt 60; $i++) {
    docker info *> $null
    if ($LASTEXITCODE -eq 0) { Ok "Docker engine is running"; return }
    Start-Sleep -Seconds 3
  }
  Die "Docker did not start. Open Docker Desktop yourself, wait for 'Engine running', then run this again."
}

function Test-Ports {
  foreach ($port in 3000, 3001) {
    $owners = docker ps --filter "publish=$port" --format "{{.Names}}" | Where-Object { $_ -notlike "juice-shop-*" }
    if ($owners) {
      Warn "Port $port is used by another container: $($owners -join ', ')"
      $ans = Read-Host "      Stop it now? (start it again later with: docker start $($owners -join ' ')) [y/N]"
      if ($ans -match '^[Yy]$') { docker stop $owners | Out-Null; Ok "Stopped $($owners -join ', ')" }
      else { Die "Port $port is busy. Free it and run again." }
    }
  }
  Ok "Ports 3000 and 3001 are free for Juice Shop"
}

function Wait-For($url, $label) {
  Write-Host -NoNewline "  ..  waiting for $label ($url)"
  for ($i = 0; $i -lt 90; $i++) {
    try {
      $r = Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 3
      if ($r.StatusCode -eq 200) { Write-Host ""; Ok "$label is up at $url"; return }
    } catch {}
    Write-Host -NoNewline "."; Start-Sleep -Seconds 2
  }
  Write-Host ""; Warn "$label did not answer yet. Check: .\dp.ps1 status  and  .\dp.ps1 logs"
}

function Invoke-Start {
  Start-DockerEngine
  docker @Compose up -d --force-recreate juice-shop-vulnerable juice-shop-patched
  if ($LASTEXITCODE -ne 0) { Die "Could not start the apps." }
  Wait-For $OriginalUrl "ORIGINAL (vulnerable)"
  Wait-For $PatchedUrl  "PATCHED (your branch)"
  Say "Ready"
  Write-Host "  Original : $OriginalUrl"
  Write-Host "  Patched  : $PatchedUrl   (branch: $(git branch --show-current))"
  Start-Process $OriginalUrl; Start-Process $PatchedUrl
}

switch ($Command) {
  "setup" {
    Say "1/5 Checking tools"; Test-Tools; Start-DockerEngine
    Say "2/5 Checking ports"; Test-Ports
    Say "3/5 Downloading images (Juice Shop + ZAP; ZAP is ~1-2 GB the first time)"
    docker @Compose pull juice-shop-vulnerable; if ($LASTEXITCODE -ne 0) { Die "Could not download Juice Shop." }
    docker @Compose --profile scan pull zap;    if ($LASTEXITCODE -ne 0) { Die "Could not download ZAP." }
    Say "4/5 Building the patched app from source (first time: 5-15 min)"
    docker @Compose build juice-shop-patched;   if ($LASTEXITCODE -ne 0) { Die "Build failed. Read the error above." }
    Say "5/5 Starting both apps"; Invoke-Start
  }
  "start" { Invoke-Start }
  "rebuild" {
    Start-DockerEngine
    Say "Rebuilding the patched app from branch '$(git branch --show-current)'"
    docker @Compose up -d --build juice-shop-patched
    if ($LASTEXITCODE -ne 0) { Die "Build failed. Read the error above." }
    Wait-For $PatchedUrl "PATCHED (your branch)"
  }
  "scan" {
    $target = switch ($Which) { "original" { "juice-shop-vulnerable" } "patched" { "juice-shop-patched" } default { $null } }
    if (-not $target) { Die "Usage: .\dp.ps1 scan original|patched <report-name>   e.g. .\dp.ps1 scan original login-sqli-before" }
    if (-not $Name)   { Die "Give the report a name, e.g. .\dp.ps1 scan $Which login-sqli-before" }
    Start-DockerEngine
    Say "ZAP baseline scan of the $Which app -> scans/zap/$Name.html/.json/.xml"
    $env:ZAP_TARGET = $target; $env:ZAP_NAME = $Name
    docker @Compose --profile scan run --rm zap
    Remove-Item Env:ZAP_TARGET, Env:ZAP_NAME -ErrorAction SilentlyContinue
    if (Test-Path "scans\zap\$Name.html") { Ok "Report: scans\zap\$Name.html"; Start-Process "scans\zap\$Name.html" }
    else { Warn "No report was written. Are both apps running? (.\dp.ps1 status)" }
  }
  "status" { docker @Compose ps }
  "logs"   { docker logs --tail 40 juice-shop-patched }
  "stop"   { docker @Compose down; Ok "Stopped. Data resets next time (normal for Juice Shop)." }
  default  { Get-Content $PSCommandPath -TotalCount 10 | ForEach-Object { $_ -replace '^# ?', '' } }
}
