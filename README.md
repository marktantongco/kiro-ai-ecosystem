# Kiro AI Ecosystem

Multi-layer AI proxy stack combining **9Router**, **Kiro Gateway**, and **kiro-tokend** into a resilient fallback-chain architecture for accessing Claude models through Kiro, Antigravity, GitHub Copilot, and OpenAI Codex.

## Architecture

```
OpenCode ──→ 9Router (:20128) ──→ Mihomo (:7890)
                │
                ├── Combo: claude-sonnet-fallback
                │     ├── kr/claude-sonnet-4.5  (Kiro :8333)
                │     ├── ag/claude-sonnet-4-6  (Antigravity)
                │     ├── gh/claude-sonnet-4.5  (GitHub Copilot)  ⚠ sub needed
                │     └── cx/gpt-5.2-codex      (OpenAI Codex)    ⚠ sub needed
                │
                ├── Combo: auto-kiro-fallback
                └── Combo: claude-haiku-fallback
```

## Components

| Service | Port | Status |
|---------|------|--------|
| 9Router (v0.4.59) | 20128 | ✅ Active |
| Kiro Gateway | 8333 | ✅ Active |
| Kiro Token Daemon | 48321 | ✅ Active |
| Nginx → Kiro | 8330 | ✅ Active |
| Mihomo Proxy | 7890 | ✅ Active |

## Quick Start

```bash
# Install 9Router
npm install -g 9router

# Create systemd service for 9Router on port 20128
# Configure provider nodes and fallback combos via web UI

# Clone and run kiro-gateway
git clone https://github.com/marktantongco/kiro-gateway.git
cd kiro-gateway
pip install -r requirements.txt
python main.py --port 8333

# Set up kiro-tokend for token refresh
# Run kiro-cli login --license free

# Health check
./scripts/health-check.sh
```

## Full Documentation

Open [`docs/index.html`](docs/index.html) for the complete interactive documentation site.

## File Map

```
kiro-ai-ecosystem/
├── docs/
│   └── index.html          # Interactive documentation (GitHub Pages)
├── scripts/
│   ├── health-check.sh     # Test all services + fallback combos
│   ├── reset-kiro-auth.sh  # Re-authenticate Kiro when token expires
│   └── status.sh           # Full status report
├── configs/
│   └── (config files documented in docs/)
├── README.md
└── LICENSE
```

## Services (systemd user units)

```bash
# All three services
systemctl --user status 9router.service      # 9Router AI router
systemctl --user status kiro-gateway.service # Kiro API proxy
systemctl --user status kiro-tokend.service  # Token refresh daemon
```

## License

AGPL-3.0 — See individual component licenses for details.
