#!/usr/bin/env bash
# Kiro AI Ecosystem — Health Check
# Tests all services: 9Router, Kiro Gateway, Kiro Token Daemon, Nginx, Mihomo
# Also validates all three fallback combos return HTTP 200

set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
PASS=0; FAIL=0

check() {
  local name=$1 url=$2 expected=$3 label=$4
  local code=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 3 "$url" 2>/dev/null || echo "000")
  if [ "$code" = "$expected" ]; then
    echo -e "  ${GREEN}✓${NC} $name ${label:+($label)}"
    PASS=$((PASS+1))
  else
    echo -e "  ${RED}✗${NC} $name → $code (expected $expected) ${label:+($label)}"
    FAIL=$((FAIL+1))
  fi
}

echo "============================================"
echo "  Kiro AI Ecosystem — Health Check"
echo "  $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================"
echo ""

echo "--- Services ---"
check "9Router"       "http://127.0.0.1:20128/"       "200" "AI Router"
check "Kiro Gateway"  "http://127.0.0.1:8333/health"  "200" "Kiro API Proxy"
check "Kiro Gateway (Nginx)" "http://127.0.0.1:8330/health" "200" "Rate-limited frontend"
check "Kiro Tokend"   "http://127.0.0.1:48321/"       "200" "Token Refresh Daemon"
check "Mihomo Proxy"  "http://127.0.0.1:7890/"        "200" "Upstream Proxy"

echo ""
echo "--- Fallback Combos ---"
for combo in "claude-sonnet-fallback" "auto-kiro-fallback" "claude-haiku-fallback"; do
  code=$(curl -s -o /dev/null -w "%{http_code}" \
    -X POST "http://127.0.0.1:20128/v1/chat/completions" \
    -H "Authorization: Bearer sk-9router-local" \
    -H "Content-Type: application/json" \
    -d "{\"model\":\"$combo\",\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}],\"max_tokens\":1}" 2>/dev/null || echo "000")
  if [ "$code" = "200" ]; then
    echo -e "  ${GREEN}✓${NC} $combo → $code"
    PASS=$((PASS+1))
  else
    echo -e "  ${RED}✗${NC} $combo → $code"
    FAIL=$((FAIL+1))
  fi
done

echo ""
echo "--- Summary ---"
echo -e "  ${GREEN}$PASS passed${NC}, ${RED}$FAIL failed${NC}"
echo "============================================"

# Exit with error if any checks failed
[ $FAIL -eq 0 ] || exit 1
