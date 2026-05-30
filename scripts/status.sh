#!/usr/bin/env bash
# Kiro AI Ecosystem — Full Status Report
# Shows: service status, port listeners, token expiry, accounts

set -euo pipefail

echo "============================================"
echo "  Kiro AI Ecosystem — Status Report"
echo "  $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================"
echo ""

echo "--- Services ---"
for svc in 9router kiro-gateway kiro-tokend; do
  active=$(systemctl --user is-active "$svc" 2>/dev/null || echo "not-found")
  enabled=$(systemctl --user is-enabled "$svc" 2>/dev/null || echo "not-found")
  printf "  %-18s %-12s %s\n" "$svc" "[$active]" "($enabled)"
done

echo ""
echo "--- Port Listeners ---"
for port in 20128 8333 8330 48321 7890; do
  info=$(ss -tlnp "sport = :$port" 2>/dev/null | tail -1)
  if [ -n "$info" ]; then
    pid=$(echo "$info" | grep -oP 'pid=\K[0-9]+' | head -1)
    proc=$(ps -p "$pid" -o comm= 2>/dev/null || echo "unknown")
    echo "  :$port → $proc (PID $pid)"
  else
    echo "  :$port → not listening"
  fi
done

echo ""
echo "--- Kiro Token Info ---"
if [ -f "$HOME/.aws/sso/cache/kiro-auth-token.json" ]; then
  python3 -c "
import json, datetime
with open('$HOME/.aws/sso/cache/kiro-auth-token.json') as f:
    d = json.load(f)
exp = d.get('expiresAt', 'unknown')
try:
    exp_dt = datetime.datetime.fromisoformat(exp.replace('Z', '+00:00'))
    now = datetime.datetime.now(datetime.timezone.utc)
    remaining = int((exp_dt - now).total_seconds())
    if remaining > 0:
        hours = remaining // 3600
        mins = (remaining % 3600) // 60
        print(f'  Expires: {exp} ({hours}h {mins}m remaining) ✓')
    else:
        print(f'  Expires: {exp} (EXPIRED — run reset-kiro-auth.sh) ✗')
except:
    print(f'  Expires: {exp}')
print(f'  Region: {d.get(\"region\", \"unknown\")}')
print(f'  Auth: {d.get(\"authMethod\", \"unknown\")}')
" 2>/dev/null || echo "  (error reading token)"
else
  echo "  No token file found"
fi

echo ""
echo "--- Kiro Accounts ---"
ACCOUNTS_DIR="$HOME/.config/kiro-accounts"
if [ -d "$ACCOUNTS_DIR" ]; then
  count=0
  for f in "$ACCOUNTS_DIR"/*.sqlite3; do
    [ -f "$f" ] || continue
    name=$(basename "$f" .sqlite3)
    size=$(du -h "$f" | cut -f1)
    modified=$(date -r "$f" "+%Y-%m-%d %H:%M" 2>/dev/null)
    echo "  $name (${size}, modified: ${modified})"
    count=$((count+1))
  done
  echo "  Total: ${count} account(s)"
else
  echo "  No accounts directory"
fi

echo ""
echo "--- 9Router Version ---"
if command -v 9router &>/dev/null; then
  9router --version 2>/dev/null || echo "  (check installed: npm list -g 9router)"
fi
npm list -g 9router 2>/dev/null | grep 9router || echo "  9router: not in global npm"

echo ""
echo "============================================"
