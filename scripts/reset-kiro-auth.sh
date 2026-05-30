#!/usr/bin/env bash
# Reset Kiro authentication — run when token expires (403 errors)
# Step-by-step: logout → remove old token → login → copy DB → restart gateway

set -euo pipefail

echo "============================================"
echo "  Kiro Auth Reset"
echo "============================================"
echo ""

# 1. Logout
echo "[1/6] Logging out of kiro-cli..."
if command -v kiro-cli &>/dev/null; then
  kiro-cli logout 2>/dev/null || true
  echo "  ✓ Logout complete"
else
  echo "  ⚠ kiro-cli not found, skipping logout"
fi

# 2. Remove old token
echo "[2/6] Removing expired token..."
if [ -f "$HOME/.aws/sso/cache/kiro-auth-token.json" ]; then
  rm -f "$HOME/.aws/sso/cache/kiro-auth-token.json"
  echo "  ✓ Removed old token"
else
  echo "  - No token file found"
fi

# 3. Login (interactive)
echo "[3/6] Starting device-code login..."
echo "  ⚠ Follow the URL in your browser and enter the code shown"
echo ""
if command -v kiro-cli &>/dev/null; then
  kiro-cli login --license free
else
  echo "  ✗ kiro-cli not installed. Install from: https://github.com/kiro-api/kiro-cli"
  exit 1
fi

# 4. Copy to accounts pool
echo "[4/6] Adding to accounts pool..."
if [ -f "$HOME/.local/share/kiro-cli/data.sqlite3" ]; then
  mkdir -p "$HOME/.config/kiro-accounts"
  cp "$HOME/.local/share/kiro-cli/data.sqlite3" "$HOME/.config/kiro-accounts/kiro-cli-main.sqlite3"
  echo "  ✓ Copied to accounts pool"
else
  echo "  ✗ No kiro-cli database found at ~/.local/share/kiro-cli/data.sqlite3"
  exit 1
fi

# 5. Restart gateway
echo "[5/6] Restarting kiro-gateway..."
if systemctl --user is-active kiro-gateway.service &>/dev/null; then
  systemctl --user restart kiro-gateway.service
  echo "  ✓ Gateway restarted"
else
  echo "  ⚠ kiro-gateway service not running, skipping restart"
fi

# 6. Verify
echo "[6/6] Verifying..."
sleep 2
code=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8333/health 2>/dev/null || echo "000")
if [ "$code" = "200" ]; then
  echo "  ✓ Gateway healthy (:8333)"
else
  echo "  ✗ Gateway not responding (:8333 → $code)"
fi

echo ""
echo "============================================"
echo "  Auth reset complete!"
echo "============================================"
