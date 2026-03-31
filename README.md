# OpenClaw + Telegram Starter Kit

A batteries-included setup for running a personal AI assistant on your own machine, reachable via Telegram.

This is the same workspace structure used in a production daily-driver setup — with all personal data removed, but all the operational wisdom left in.

---

## What You Get

- **OpenClaw** running as a local gateway on your Mac or Linux box
- **Telegram bot** as your chat interface (only you can message it)
- **Persistent memory** — the agent remembers across sessions via markdown files
- **Lossless Claw** — SQLite-backed message persistence so nothing is lost on long sessions
- **Heartbeat system** — agent can proactively check things and reach out
- **Cron jobs** — schedule recurring tasks (briefings, health checks, reminders)
- **Sub-agents** — delegate heavy work to background agents while staying in conversation
- **Tavily** — web search + content extraction built in
- **Skills system** — repeatable workflows as markdown files the agent loads on demand
- **Auto memory flush** — agent distills sessions to daily memory files automatically on compaction

---

## Requirements

| Requirement | Notes |
|-------------|-------|
| macOS 12+ or Ubuntu 22.04+ | Windows: use WSL2 |
| Node.js 18+ | Installer will set this up via nvm if missing |
| Claude Max subscription | Used via Claude Code CLI — no API key needed |
| Claude Code CLI | Installer will set this up |
| Telegram account | To create a bot |

---

## Quick Install

```bash
git clone https://github.com/YOUR_USERNAME/openclaw-starter-kit.git
cd openclaw-starter-kit
./install.sh
```

The script will:
1. Install/update Node.js (if needed)
2. Install OpenClaw globally via npm
3. Walk you through creating a Telegram bot
4. Copy workspace template files to `~/.openclaw/workspace/`
5. Write your config

---

## Manual Install (if you prefer)

### Step 1 — Install OpenClaw

```bash
npm install -g openclaw
```

### Step 2 — Create a Telegram Bot

1. Open Telegram → search **@BotFather**
2. Send `/newbot`
3. Follow the prompts, get your **bot token**
4. Message **@userinfobot** to get your **Telegram user ID**

### Step 3 — Configure OpenClaw

Create `~/.openclaw/config.json`:

```json
{
  "workspace": "/Users/YOUR_USERNAME/.openclaw/workspace",
  "plugins": {
    "entries": {
      "telegram": {
        "enabled": true,
        "config": {
          "token": "YOUR_BOT_TOKEN_HERE",
          "allowedUsers": ["YOUR_TELEGRAM_USER_ID"]
        }
      }
    }
  }
}
```

**Important:** Set `allowedUsers` to your Telegram user ID. Without it, anyone who finds your bot can send it messages.

### Step 4 — Authenticate with Claude Code (Claude Max)

Install Claude Code CLI and log in with your Claude Max account:

```bash
npm install -g @anthropic-ai/claude-code
claude login
```

This opens a browser window — log in with the same account your Claude Max subscription is on. No API key needed. Claude Code handles auth automatically.

Verify it works:

```bash
claude --version
```

### Step 5 — Copy Workspace Templates

```bash
mkdir -p ~/.openclaw/workspace/memory
cp workspace-templates/* ~/.openclaw/workspace/
```

### Step 6 — Start the Gateway

```bash
openclaw gateway start
```

### Step 7 — Message Your Bot

Open Telegram and send your bot a message. The `BOOTSTRAP.md` file will guide it through introducing itself and learning who you are.

---

## Workspace File Guide

| File | Purpose |
|------|---------|
| `BOOTSTRAP.md` | First-run script — agent reads this, introduces itself, then deletes it |
| `SOUL.md` | Core personality and operating principles — the agent's character |
| `AGENTS.md` | How to operate: memory rules, safety, heartbeats, group chat behavior |
| `USER.md` | About you — fill this in during first conversation |
| `IDENTITY.md` | The agent's name, vibe, emoji |
| `MEMORY.md` | Long-term memory — curated, updated over time |
| `TOOLS.md` | Your local setup notes (SSH hosts, camera names, etc.) |
| `HEARTBEAT.md` | Periodic check tasks — add items here for the agent to monitor |
| `WORKFLOW_AUTO.md` | Scheduled + on-demand workflow definitions; re-read after compaction resets |
| `memory/` | Daily notes folder — `YYYY-MM-DD.md` files |
| `skills/` | Custom skills — one folder per skill, each with a `SKILL.md` |

---

## Key Concepts

### Memory System

The agent wakes up fresh each session. These files are its continuity:

- **`memory/YYYY-MM-DD.md`** — raw daily logs
- **`MEMORY.md`** — curated long-term memory (distilled from daily logs)

The agent is instructed to write things down immediately, not rely on "mental notes."

### Heartbeats

OpenClaw can poll the agent on a schedule. When it does, the agent reads `HEARTBEAT.md` and acts on anything listed there. Add items like:

```markdown
# HEARTBEAT.md
- Check email for urgent messages
- Check calendar for events in the next 2 hours
```

### Non-Negotiable Rules (already in MEMORY.md)

These are lessons learned the hard way and baked into the starter kit:

- **Never commit/push code without showing the diff and getting a yes**
- **Never send/delete emails without explicit approval**
- **Always stay in timezone context** (never confuse UTC with local time in reports)
- **No silent failures** — if something breaks, say so immediately
- **Write it down** — mental notes don't survive restarts

---

## Skills System

Skills are markdown files that give the agent repeatable, domain-specific instructions. Instead of explaining how to do something every time, you write it once in a `SKILL.md` and the agent loads it when needed.

**Structure:**
```
workspace/
  skills/
    your-skill-name/
      SKILL.md        ← instructions, data sources, output format, tone
```

**When to create a skill:**
- You've explained the same workflow more than twice
- A task has a specific format, tone, or data source
- You want consistent output every time (daily reports, health checks, etc.)

**How the agent uses them:**
The agent scans available skills at the start of each session. When a task matches a skill's trigger phrases, it reads the SKILL.md and follows it. Zero extra cost — it loads into existing context.

An example skill template is included at `skills/example-skill/SKILL.md`.

---

## WORKFLOW_AUTO.md

Add this file to your workspace to document your scheduled cron jobs and on-demand scripts. The agent reads it after context compaction to restore its operating protocols — otherwise it wakes up not knowing what it's supposed to be doing.

Especially important for:
- Cron jobs (morning briefing, health checks, nightly reports)
- Script paths and cache file locations
- Post-compaction checklist (what to read on startup)

---

## Config Template

A full `config-template.json` is included with all settings pre-configured:

- Model: `claude-sonnet-4-5` primary, `claude-opus-4-5` fallback
- Memory search: Voyage provider, hybrid vector+text (70/30 split), session memory enabled
- Context pruning: cache-ttl mode, 6h TTL, keeps last 3 assistant turns
- Auto memory flush: triggers on compaction, writes to `memory/YYYY-MM-DD.md`
- Heartbeat: every 1 hour
- Telegram: allowlist mode (only your user ID), partial streaming
- Lossless Claw + Tavily plugins enabled

Copy it to `~/.openclaw/openclaw.json` and replace the `YOUR_*` placeholders.

**Tavily** (optional but recommended) — adds real web search capability. Free tier available at https://tavily.com. If you skip it, remove the tavily block from the config.

---

## Remote Access via Another MacBook (Tailscale)

### Part 1 — Screen Sharing (the main use case)

Tailscale is the easiest way to remotely control your Mac mini from a MacBook Air, from anywhere. No port forwarding, no router config, no VPN setup. Just Tailscale on both machines and you're done.

**Setup (one time):**

1. Install Tailscale on your Mac mini: https://tailscale.com/download/mac
2. Install Tailscale on your MacBook Air (same link)
3. Log into the **same Tailscale account** on both
4. On the Mac mini: System Settings → General → Sharing → **Screen Sharing** ✅ and **Remote Login** ✅
5. From your MacBook Air: Finder → Go → Connect to Server → `vnc://mac-mini.your-tailnet.ts.net`

Or just open Screen Sharing.app and type the Tailscale hostname. You'll get a full desktop session as if you were sitting at the machine.

That's the whole setup. OpenClaw config doesn't change at all for this.

**Why Tailscale over everything else:**
- Works from any network (home, coffee shop, hotel) without touching your router
- Stable `*.ts.net` hostname — no tracking IP changes
- Private to your tailnet — not exposed to the internet
- Free for personal use (up to 3 users / 100 devices)

---

### Part 2 — Remote OpenClaw Control from macOS App (Optional)

If you also want the **OpenClaw macOS companion app** on your MacBook Air to connect to the Mac mini's agent — not just screen share but actually run commands, open web chat, etc. — you have three options:

**Option A — SSH Tunnel (recommended, no config change)**

The OpenClaw macOS app can SSH into the host and forward the gateway port. Gateway stays loopback-only.

1. Set up SSH key auth: `ssh-copy-id yourusername@mac-mini.ts.net`
2. In OpenClaw macOS app: Settings → General → Remote over SSH
3. SSH target: `yourusername@mac-mini.ts.net`
4. Transport: **SSH tunnel**
5. Click **Test remote**

Done. Everything works as if you were local.

**Option B — Tailscale Serve (direct WS, no SSH)**

Add to `~/.openclaw/openclaw.json` on the Mac mini:
```json
{
  "gateway": {
    "bind": "loopback",
    "tailscale": { "mode": "serve" },
    "auth": { "allowTailscale": true }
  }
}
```
Then `openclaw gateway restart`. Connect via `wss://mac-mini.ts.net` in the app.
Requires HTTPS + MagicDNS enabled in Tailscale admin console.

**Option C — Bind to Tailnet IP**

```json
{
  "gateway": {
    "bind": "tailnet",
    "auth": { "mode": "token", "token": "YOUR_STRONG_TOKEN_HERE" }
  }
}
```
Connect at `http://<tailscale-ip>:18789`. Note: local loopback stops working in this mode.

**For most people: Option A.** You'll already have SSH working for screen sharing — no extra config needed in OpenClaw.

**Security note:** Never use `bind: "0.0.0.0"` — that exposes the gateway to your entire local network. Tailscale keeps everything private to devices you own.

---

## Lossless Memory (Highly Recommended)

By default, OpenClaw uses in-memory context that gets compacted when sessions run long. If a session hits the token limit and compaction fails, you can lose everything in that session.

Install the **Lossless Claw** plugin to persist all messages to SQLite — nothing gets lost even if compaction times out:

```bash
openclaw plugins install @martian-engineering/lossless-claw
openclaw gateway restart
```

That's it. The plugin runs silently in the background. Every message is written to a local SQLite database and can be searched/expanded later via the `lcm_*` tools the agent has access to.

**Why it matters:** Long working sessions (debugging, building features, research) can easily hit 100k–500k+ tokens. Without this, a context flush mid-session means the agent loses all the work context it built up. With it, everything is recoverable.

This is installed on every production setup — treat it as essential, not optional.

---

## Running as a Service (macOS)

To have OpenClaw start automatically on login:

```bash
openclaw gateway install   # installs as launchd service
openclaw gateway start
```

---

## Useful Commands

```bash
openclaw gateway status    # is it running?
openclaw gateway restart   # restart after config changes
openclaw gateway logs      # tail the logs
openclaw ui                # open web chat UI
```

---

## Troubleshooting

**Bot not responding?**
- Check `openclaw gateway status`
- Check logs: `openclaw gateway logs`
- Make sure Claude Code is authenticated: `claude --version` and `claude login` if needed

**"Unauthorized" errors in Telegram?**
- Your user ID isn't in `allowedUsers` in the config
- Get your ID from @userinfobot and update config, then restart

**Agent doesn't remember previous conversations?**
- Check that `MEMORY.md` and `memory/` folder exist in workspace
- The agent should be writing to `memory/YYYY-MM-DD.md` — check if files are being created

---

## Dev Workflow — QA + Smoke Test on Every Code Change

This is baked into the workspace templates. Every time the agent makes a code change, before it asks to commit or push, it must spawn two sub-agents **in parallel**:

**1. QA Agent (Claude Code)**
- Reads every changed file
- Audits logic, checks for bugs, edge cases, regressions
- Reports PASS/FAIL per check with code snippets
- Spawned via `sessions_spawn(runtime="acp", mode="run")`

**2. Smoke Test (Claude computer use)**
- Boots the dev server
- Opens a real browser and navigates to the changed feature
- Interacts with the UI (clicks, form fills, etc.)
- Screenshots the result
- Spawned via `sessions_spawn(runtime="acp", mode="run", pty=true)`

Both run in the same turn — parallel, not sequential. The agent waits for both reports, delivers them to you, and only *then* asks if you want to commit.

This catches bugs before they hit git. The agent doesn't get to skip it — it's written as a non-negotiable in MEMORY.md and SOUL.md.

**Why both?**
- QA catches logic errors the agent can't see by running the code
- Smoke test catches runtime errors, UI regressions, server crashes — things that only show up when you actually run it

**Model cost note:** The agent should spawn **Sonnet** subagents for QA and smoke tests, not Opus. Opus is for complex reasoning — coding/testing work runs on Sonnet.

---

## Security

This is a personal AI assistant with access to your files, shell, messaging, and potentially email and calendar. That's a lot of access. These are the security lessons learned from running this in production.

---

### Telegram Bot — Lock It Down Immediately

**The risk:** Anyone who finds your bot's username can send it messages. Bots are publicly searchable. A malicious message could attempt prompt injection — tricking the agent into running commands, exfiltrating data, or taking actions on your behalf.

**The fix (non-negotiable):**
- Set `allowFrom` in your config to your Telegram user ID — done by the install script
- Set `dmPolicy: "allowlist"` — only allowlisted users can DM the bot
- Set `groupPolicy: "allowlist"` with an empty `groupAllowFrom: []` — blocks all group access unless you explicitly add a group

Your install script configures all of this. If you ever add a group, add it explicitly to `groupAllowFrom`. Never leave the bot open.

---

### New Agents and Tools — Sandbox First

**The rule:** Any new agent, tool, or plugin starts in read-only/sandbox mode. Watch behavior for at least a week before granting shell access, write access, or external network calls.

Just because something asks for permissions doesn't mean it should get them. Understand what it does first.

---

### Never Hardcode Secrets

API keys, tokens, and passwords belong in:
- Environment variables (`export MY_KEY=...` in `~/.zshrc`)
- Separate config files outside the workspace (with `chmod 600`)

Never in workspace files. Never in prompts. Never pasted into chat.

If a secret ends up in a session (it happens) — rotate it immediately. Don't wait.

---

### `trash` Over `rm`

The agent is instructed to use `trash` instead of `rm` for any file deletion. Recoverable beats gone forever. Install `trash-cli` if it's not available:

```bash
# macOS
brew install trash

# Linux
npm install -g trash-cli
```

---

### launchctl — Confirm sudo Before Touching System Daemons

**Lesson learned the hard way:** Running `launchctl` on a system daemon as a non-root user can corrupt service state. On a remote machine, this can kill screen sharing and lock you out entirely.

Rule: Never run `launchctl` on system-level daemons without confirmed `sudo`. User-level agents (`~/Library/LaunchAgents`) are fine without sudo. System daemons (`/Library/LaunchDaemons`) always need it.

---

### macOS Firewall — Enable It

System Settings → Network → Firewall → Turn On

This is off by default on macOS and should be on. It doesn't block much in a home network context, but it's a baseline you want active.

---

### MEMORY.md — Main Session Only

MEMORY.md contains your personal context — projects, clients, preferences, history. The agent is instructed to load it only in direct (main) sessions, never in group chats or shared contexts. That segregation is intentional. Don't change it.

---

### Run a Security Audit

OpenClaw has a built-in healthcheck skill that audits your host's security posture:

```bash
openclaw security audit
openclaw security audit --deep
```

Run this after initial setup. It checks:
- Gateway bind address and auth
- Listening ports
- Firewall status
- OpenClaw version / update status

You can also schedule periodic audits via cron. The healthcheck skill will walk you through it — just ask the agent: *"run a security audit on this machine."*

---

### Summary Checklist

- [ ] Telegram `allowFrom` set to your user ID only
- [ ] `dmPolicy: allowlist`, `groupPolicy: allowlist` in config
- [ ] macOS Firewall enabled
- [ ] FileVault (disk encryption) enabled
- [ ] No API keys or tokens in workspace files
- [ ] `trash` installed and used instead of `rm`
- [ ] SSH key auth set up (password auth disabled if possible)
- [ ] Tailscale for remote access (not open ports)
- [ ] `openclaw security audit` run after setup
- [ ] New tools/plugins start in sandbox mode

---

## Docs & Community

- Docs: https://docs.openclaw.ai
- Community: https://discord.com/invite/clawd
- Skills marketplace: https://clawhub.com
