#!/usr/bin/env bash
# Project helper: one command per task. Works in Git Bash (Windows), macOS and Linux.
#
#   ./dp.sh setup                 first time: download everything, build, start both apps
#   ./dp.sh start                 start both apps (no rebuild)
#   ./dp.sh rebuild               rebuild + restart ONLY the patched app (after code changes)
#   ./dp.sh scan original <name>  ZAP scan of the original app (3000) -> scans/zap/<name>.*
#   ./dp.sh scan patched  <name>  ZAP scan of your patched app (3001) -> scans/zap/<name>.*
#   ./dp.sh status                show what is running
#   ./dp.sh logs                  last log lines of the patched app
#   ./dp.sh stop                  stop everything
set -u
cd "$(dirname "$0")"

COMPOSE=(docker compose -f docker-compose.project.yml)
ORIGINAL_URL="http://localhost:3000"
PATCHED_URL="http://localhost:3001"

say()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m  OK  %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  !!  %s\033[0m\n' "$*"; }
die()  { printf '\033[1;31m  XX  %s\033[0m\n' "$*"; exit 1; }

check_tools() {
  command -v git >/dev/null    || die "Git is not installed."
  command -v docker >/dev/null || die "Docker is not installed. Install Docker Desktop first."
  ok "Git and Docker are installed"
}

ensure_docker() {
  if docker info >/dev/null 2>&1; then ok "Docker engine is running"; return; fi
  warn "Docker engine is not running, trying to start Docker Desktop..."
  if [ -x "/c/Program Files/Docker/Docker/Docker Desktop.exe" ]; then
    "/c/Program Files/Docker/Docker/Docker Desktop.exe" >/dev/null 2>&1 &
  elif command -v open >/dev/null; then
    open -a Docker
  fi
  for _ in $(seq 1 60); do
    docker info >/dev/null 2>&1 && { ok "Docker engine is running"; return; }
    sleep 3
  done
  die "Docker did not start. Open Docker Desktop yourself, wait for 'Engine running', then run this again."
}

check_ports() {
  local port owners
  for port in 3000 3001; do
    owners=$(docker ps --filter "publish=$port" --format '{{.Names}}' | grep -v '^juice-shop-' || true)
    if [ -n "$owners" ]; then
      warn "Port $port is used by another container: $owners"
      read -r -p "      Stop it now? (it can be started again later with: docker start $owners) [y/N] " ans
      if [[ "$ans" =~ ^[Yy]$ ]]; then docker stop $owners >/dev/null && ok "Stopped $owners"
      else die "Port $port is busy. Free it and run again."; fi
    fi
  done
  ok "Ports 3000 and 3001 are free for Juice Shop"
}

wait_for() { # url name
  printf '  ..  waiting for %s (%s)' "$2" "$1"
  for _ in $(seq 1 90); do
    if curl -s -o /dev/null -w '%{http_code}' "$1" 2>/dev/null | grep -q 200; then
      printf '\n'; ok "$2 is up at $1"; return 0
    fi
    printf '.'; sleep 2
  done
  printf '\n'; warn "$2 did not answer yet. Check: ./dp.sh status  and  ./dp.sh logs"; return 1
}

open_browser() {
  if command -v explorer.exe >/dev/null; then explorer.exe "$1" >/dev/null 2>&1 || true
  elif command -v open >/dev/null; then open "$1"
  elif command -v xdg-open >/dev/null; then xdg-open "$1" >/dev/null 2>&1; fi
}

cmd_setup() {
  say "1/5 Checking tools";            check_tools; ensure_docker
  say "2/5 Checking ports";            check_ports
  say "3/5 Downloading images (Juice Shop + ZAP; ZAP is ~1-2 GB the first time)"
  "${COMPOSE[@]}" pull juice-shop-vulnerable || die "Could not download Juice Shop."
  "${COMPOSE[@]}" --profile scan pull zap    || die "Could not download ZAP."
  say "4/5 Building the patched app from source (first time: 5-15 min)"
  "${COMPOSE[@]}" build juice-shop-patched   || die "Build failed. Read the error above."
  say "5/5 Starting both apps";        cmd_start
}

cmd_start() {
  ensure_docker
  "${COMPOSE[@]}" up -d --force-recreate juice-shop-vulnerable juice-shop-patched || die "Could not start the apps."
  wait_for "$ORIGINAL_URL" "ORIGINAL (vulnerable)"
  wait_for "$PATCHED_URL"  "PATCHED (your branch)"
  say "Ready"
  echo "  Original : $ORIGINAL_URL"
  echo "  Patched  : $PATCHED_URL   (branch: $(git branch --show-current 2>/dev/null))"
  open_browser "$ORIGINAL_URL"; open_browser "$PATCHED_URL"
}

cmd_rebuild() {
  ensure_docker
  say "Rebuilding the patched app from branch '$(git branch --show-current 2>/dev/null)'"
  "${COMPOSE[@]}" up -d --build juice-shop-patched || die "Build failed. Read the error above."
  wait_for "$PATCHED_URL" "PATCHED (your branch)"
}

cmd_scan() {
  local which="${1:-}" name="${2:-}" target
  case "$which" in
    original) target=juice-shop-vulnerable ;;
    patched)  target=juice-shop-patched ;;
    *) die "Usage: ./dp.sh scan original|patched <report-name>   e.g. ./dp.sh scan original login-sqli-before" ;;
  esac
  [ -n "$name" ] || die "Give the report a name, e.g. ./dp.sh scan $which login-sqli-$([ "$which" = original ] && echo before || echo after)"
  ensure_docker
  say "ZAP baseline scan of the $which app -> scans/zap/$name.html/.json/.xml"
  ZAP_TARGET="$target" ZAP_NAME="$name" "${COMPOSE[@]}" --profile scan run --rm zap
  [ -f "scans/zap/$name.html" ] && { ok "Report: scans/zap/$name.html"; open_browser "scans\\zap\\$name.html"; } \
                                || warn "No report was written. Are both apps running? (./dp.sh status)"
}

cmd_status() { "${COMPOSE[@]}" ps; }
cmd_logs()   { docker logs --tail 40 juice-shop-patched; }
cmd_stop()   { "${COMPOSE[@]}" down && ok "Stopped. Data resets next time (normal for Juice Shop)."; }

case "${1:-help}" in
  setup)   cmd_setup ;;
  start)   cmd_start ;;
  rebuild) cmd_rebuild ;;
  scan)    shift; cmd_scan "$@" ;;
  status)  cmd_status ;;
  logs)    cmd_logs ;;
  stop)    cmd_stop ;;
  *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//' ;;
esac
