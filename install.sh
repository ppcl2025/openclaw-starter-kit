#!/usr/bin/env bash
# ============================================================
#  OpenClaw + Telegram Starter Kit — Install Script
#  Tested on macOS (Apple Silicon & Intel) and Ubuntu 22.04+
# ============================================================

set -e

BOLD="\033[1m"
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
RED="\033[0;31m"
RESET="\033[0m"

info()    { echo -e "${GREEN}✔${RESET}  $*"; }
warn()    { echo -e "${YELLOW}⚠${RESET}  $*"; }
error()   { echo -e "${RED}✖${RESET}  $*"; exit 1; }
section() { echo -e "\n${BOLD}━━━ $* ━━━${RESET}"; }

# ── OS detection ──────────────────────────────────────────────
OS="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
  OS="mac"
elif [[ -f /etc/os-release ]]; then
  . /etc/os-release
  OS="linux"
fi

# ─────────────────────────────────────────────────────────────
section "1 / 6  Prerequisites"
# Security baseline: install trash so agent never uses rm
# ─────────────────────────────────────────────────────────────

# Homebrew (macOS only)
if [[ "$OS" == "mac" ]]; then
  if command -v brew &>/dev/null; then
    info "Homebrew already installed"
  else
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add brew to PATH for Apple Silicon
    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    info "Homebrew installed"
  fi
fi

# Node.js ≥ 18
if ! command -v node &>/dev/null; then
  warn "Node.js not found — installing via nvm"
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
  nvm install --lts
  nvm use --lts
else
  NODE_VER=$(node -e "process.stdout.write(process.version)")
  info "Node.js $NODE_VER found"
fi

NODE_MAJOR=$(node -e "process.stdout.write(String(parseInt(process.version.slice(1))))")
if [[ "$NODE_MAJOR" -lt 18 ]]; then
  error "Node.js 18+ required (found $NODE_MAJOR). Run: nvm install --lts"
fi

# npm
if ! command -v npm &>/dev/null; then
  error "npm not found. Install Node.js first."
fi
info "npm $(npm --version) found"

# trash (safe delete — agent uses this instead of rm)
if ! command -v trash &>/dev/null; then
  if [[ "$OS" == "mac" ]] && command -v brew &>/dev/null; then
    brew install trash --quiet && info "trash installed"
  else
    npm install -g trash-cli 2>/dev/null && info "trash-cli installed" || warn "Could not install trash — install manually: npm install -g trash-cli"
  fi
else
  info "trash already installed"
fi

# ─────────────────────────────────────────────────────────────
section "2 / 6  Install Claude Code CLI + OpenClaw"
# ─────────────────────────────────────────────────────────────

# Claude Code CLI
if command -v claude &>/dev/null; then
  info "Claude Code CLI already installed ($(claude --version 2>/dev/null || echo 'version unknown'))"
else
  echo "Installing Claude Code CLI..."
  npm install -g @anthropic-ai/claude-code
  info "Claude Code CLI installed"
fi

# Authenticate with Claude Max
if claude --version &>/dev/null; then
  echo ""
  echo "  Claude Code needs to be logged in with your Claude Max account."
  echo "  This will open a browser window — log in with your Anthropic account."
  echo ""
  read -r -p "  Press Enter to open the login page (or Ctrl+C to skip and do it manually later)..."
  set +e
  claude login
  LOGIN_EXIT=$?
  set -e
  [[ $LOGIN_EXIT -ne 0 ]] && warn "Login skipped or failed — run 'claude login' manually before starting OpenClaw"
fi

# OpenClaw
if command -v openclaw &>/dev/null; then
  CURRENT=$(openclaw --version 2>/dev/null || echo "unknown")
  info "OpenClaw already installed (version: $CURRENT)"
  echo "   Updating to latest..."
  npm install -g openclaw
else
  echo "Installing OpenClaw globally..."
  npm install -g openclaw
fi

info "OpenClaw $(openclaw --version) installed"

# ─────────────────────────────────────────────────────────────
section "3 / 6  Lossless Memory Plugin"
# ─────────────────────────────────────────────────────────────

echo "Installing Lossless Claw plugin (SQLite-backed message persistence)..."
echo "This prevents losing context if a long session hits the token limit."
echo ""

if openclaw plugins list 2>/dev/null | grep -q "lossless-claw"; then
  info "Lossless Claw already installed"
else
  openclaw plugins install @martian-engineering/lossless-claw && \
    info "Lossless Claw installed" || \
    warn "Plugin install failed — run manually: openclaw plugins install @martian-engineering/lossless-claw"
fi

# ─────────────────────────────────────────────────────────────
section "4 / 6  Telegram Bot Setup"
# ─────────────────────────────────────────────────────────────

echo ""
echo "You'll need a Telegram bot token. If you don't have one yet:"
echo ""
echo "  1. Open Telegram and search for @BotFather"
echo "  2. Send /newbot"
echo "  3. Follow the prompts — give it a name and username"
echo "  4. BotFather will send you a token like: 123456:ABCDef..."
echo ""
echo "  Paste your Telegram bot token below (or press Enter to skip and set it up later):"
read -r -p "  Token: " TELEGRAM_TOKEN

echo ""
echo "  Your Telegram user ID (so only you can message it)."
echo "  To find it: message @userinfobot on Telegram."
echo "  (Press Enter to skip — you can add this later):"
read -r -p "  Your Telegram user ID: " TELEGRAM_USER_ID

# ─────────────────────────────────────────────────────────────
section "5 / 6  Initialize Workspace"
# ─────────────────────────────────────────────────────────────

WORKSPACE="$HOME/.openclaw/workspace"
mkdir -p "$WORKSPACE/memory"

# Copy template files (only if they don't already exist)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES="$SCRIPT_DIR/workspace-templates"

copy_if_missing() {
  local src="$TEMPLATES/$1"
  local dst="$WORKSPACE/$1"
  if [[ -f "$dst" ]]; then
    warn "$1 already exists — skipping (not overwriting)"
  else
    cp "$src" "$dst"
    info "Created $1"
  fi
}

copy_if_missing "AGENTS.md"
copy_if_missing "SOUL.md"
copy_if_missing "USER.md"
copy_if_missing "TOOLS.md"
copy_if_missing "IDENTITY.md"
copy_if_missing "MEMORY.md"
copy_if_missing "HEARTBEAT.md"
copy_if_missing "BOOTSTRAP.md"
copy_if_missing "WORKFLOW_AUTO.md"

# Copy skills directory
if [[ -d "$TEMPLATES/skills" ]]; then
  if [[ -d "$WORKSPACE/skills" ]]; then
    warn "skills/ already exists — skipping (not overwriting)"
  else
    cp -r "$TEMPLATES/skills" "$WORKSPACE/skills"
    info "Created skills/ (with example skill template)"
  fi
fi

# ─────────────────────────────────────────────────────────────
section "6 / 6  Apply Config"
# ─────────────────────────────────────────────────────────────
# No Anthropic API key needed — OpenClaw uses Claude Code CLI auth (Claude Max subscription)

echo ""
echo "  (Optional) Tavily API key — enables real web search for the agent."
echo "  Free tier: https://tavily.com → Sign Up → copy your API key."
echo "  Press Enter to skip (you can add it later):"
read -r -p "  Tavily API key: " TAVILY_KEY

echo ""
echo "  (Optional) Voyage AI API key — enables semantic memory search."
echo "  Without it, the agent can't search past conversations for relevant context."
echo "  Free tier: https://dash.voyageai.com → Sign up → API Keys → Create key."
echo "  Press Enter to skip (memory search will be disabled until you add one):"
read -r -p "  Voyage API key: " VOYAGE_KEY

CONFIG_DIR="$HOME/.openclaw"
CONFIG_FILE="$CONFIG_DIR/openclaw.json"
mkdir -p "$CONFIG_DIR"

# Build the config
build_config() {
  local tg_token="$1"
  local tg_user="$2"
  local tavily="$3"
  local voyage="$4"

  # Build optional telegram allowFrom
  local allow_from="[]"
  [[ -n "$tg_user" ]] && allow_from='["'"$tg_user"'"]'

  # Build tavily block
  local tavily_block='"tavily": { "enabled": false }'
  [[ -n "$tavily" ]] && tavily_block='"tavily": { "enabled": true, "config": { "webSearch": { "apiKey": "'"$tavily"'" } } }'

  # Build memory search block (voyage required for semantic search)
  local memory_provider="none"
  local memory_enabled="false"
  [[ -n "$voyage" ]] && memory_provider="voyage" && memory_enabled="true"

  cat > "$CONFIG_FILE" <<EOF
{
  "agents": {
    "defaults": {
      "model": {
        "primary": "anthropic/claude-sonnet-4-5",
        "fallbacks": ["anthropic/claude-opus-4-5"]
      },
      "models": {
        "anthropic/claude-opus-4-5": { "alias": "opus" },
        "anthropic/claude-sonnet-4-5": { "alias": "sonnet" }
      },
      "memorySearch": {
        "enabled": $memory_enabled,
        "sources": ["memory", "sessions"],
        "experimental": { "sessionMemory": true },
        "provider": "$memory_provider",
        "model": "voyage-4-large",
        "fallback": "none",
        "sync": { "onSessionStart": true, "watch": true, "watchDebounceMs": 2000 },
        "query": { "hybrid": { "enabled": true, "vectorWeight": 0.7, "textWeight": 0.3 } }
      },
      "contextPruning": {
        "mode": "cache-ttl",
        "ttl": "6h",
        "keepLastAssistants": 3
      },
      "compaction": {
        "mode": "safeguard",
        "memoryFlush": {
          "enabled": true,
          "prompt": "Distill this session to memory/YYYY-MM-DD.md. Focus on decisions, state changes, lessons, blockers. If nothing worth saving: NO_FLUSH",
          "systemPrompt": "Extract only what is worth remembering long-term. No fluff. No redundancy."
        }
      },
      "typingMode": "instant",
      "heartbeat": { "every": "1h" },
      "maxConcurrent": 4,
      "subagents": { "maxConcurrent": 8 }
    }
  },
  "channels": {
    "telegram": {
      "enabled": $([ -n "$tg_token" ] && echo "true" || echo "false"),
      "botToken": "${tg_token:-YOUR_TELEGRAM_BOT_TOKEN}",
      "dmPolicy": "allowlist",
      "allowFrom": $allow_from,
      "groupPolicy": "allowlist",
      "groupAllowFrom": [],
      "streaming": "partial"
    }
  },
  "messages": { "ackReactionScope": "group-mentions" },
  "commands": { "native": "auto", "nativeSkills": "auto", "restart": true },
  "gateway": {
    "mode": "local",
    "controlUi": {
      "allowedOrigins": ["http://localhost:18789", "http://127.0.0.1:18789"]
    }
  },
  "plugins": {
    "entries": {
      "telegram": { "enabled": $([ -n "$tg_token" ] && echo "true" || echo "false") },
      "lossless-claw": { "enabled": true },
      $tavily_block
    }
  }$([ -n "$voyage" ] && echo ',
  "voyage": { "apiKey": "'"$voyage"'" }')
}
EOF
}

if [[ -f "$CONFIG_FILE" ]]; then
  warn "Config already exists — not overwriting. Edit manually or delete and re-run."
elif [[ -n "$TELEGRAM_TOKEN" && -n "$TELEGRAM_USER_ID" ]]; then
  build_config "$TELEGRAM_TOKEN" "$TELEGRAM_USER_ID" "$TAVILY_KEY" "$VOYAGE_KEY"
  info "Config written (Telegram + allowlist enabled)"
  [[ -z "$TELEGRAM_USER_ID" ]] && warn "No user ID set — anyone can message your bot until you add allowFrom in config"
elif [[ -n "$TELEGRAM_TOKEN" ]]; then
  build_config "$TELEGRAM_TOKEN" "" "$TAVILY_KEY" "$VOYAGE_KEY"
  warn "Config written — no user ID set. Add your ID to channels.telegram.allowFrom and restart."
else
  build_config "" "" "$TAVILY_KEY" "$VOYAGE_KEY"
  info "Config written (no Telegram — add your bot token to channels.telegram.botToken later)"
fi

# ─────────────────────────────────────────────────────────────
echo ""
# ── Optional: Tailscale ──────────────────────────────────────
echo ""
echo "  (Optional) Install Tailscale for remote access from another Mac?"
echo "  Lets you reach this machine from anywhere on your tailnet."
read -r -p "  Install Tailscale now? [y/N]: " INSTALL_TS
if [[ "$INSTALL_TS" =~ ^[Yy]$ ]]; then
  if command -v tailscale &>/dev/null; then
    info "Tailscale already installed"
  elif [[ "$OS" == "mac" ]]; then
    warn "On macOS, download Tailscale from the App Store or https://tailscale.com/download"
    warn "Then run: tailscale up"
  else
    curl -fsSL https://tailscale.com/install.sh | sh
    sudo tailscale up --ssh
    info "Tailscale installed — check 'tailscale status' after login"
  fi
  echo ""
  echo "  After Tailscale is connected, see the README for remote access options:"
  echo "  - Option A: SSH tunnel via OpenClaw macOS app (no config change needed)"
  echo "  - Option B: Tailscale Serve (add gateway.tailscale.mode: serve to config)"
  echo "  - Option C: Bind to tailnet IP (add gateway.bind: tailnet to config)"
fi

# ── Register gateway as a startup service ────────────────────
echo ""
echo "  Register OpenClaw gateway to start automatically on login?"
read -r -p "  Set up as a startup service? [Y/n]: " SETUP_SERVICE
if [[ ! "$SETUP_SERVICE" =~ ^[Nn]$ ]]; then
  if [[ "$OS" == "mac" ]]; then
    openclaw gateway install 2>/dev/null && info "Gateway registered as LaunchAgent (starts on login)" || \
      warn "Could not register service — start manually with: openclaw gateway"
  else
    warn "Auto-start not configured for Linux — set up a systemd unit or add 'openclaw gateway &' to your startup"
  fi
fi

echo -e "${BOLD}${GREEN}✅  Setup complete!${RESET}"
echo ""
echo "  Next steps:"
echo ""
echo "  1. Make sure Claude Code is logged in (Claude Max account):"
echo "       claude login"
echo ""
echo "  2. Start (or restart) the gateway:"
echo "       openclaw gateway restart"
echo ""
echo "  3. Open the dashboard:"
echo "       openclaw dashboard"
echo ""
if [[ -n "$TELEGRAM_TOKEN" ]]; then
echo "  4. Message your bot on Telegram to start your first conversation."
echo "     The BOOTSTRAP.md file will guide the agent to introduce itself."
echo ""
fi
echo "  5. Edit your workspace files to personalize your agent:"
echo "       $WORKSPACE/"
echo ""
echo "  Docs: https://docs.openclaw.ai"
echo "  Community: https://discord.com/invite/clawd"
echo ""
