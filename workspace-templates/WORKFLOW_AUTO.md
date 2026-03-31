# WORKFLOW_AUTO.md — Automated Workflows

This file is read after context compaction to restore operating protocols.
Add your own scheduled and on-demand workflows here as you build them out.

---

## Scheduled Workflows (Cron)

Add your cron jobs here so the agent can reconstruct context after a compaction reset.

| Name | Schedule | What it does |
|------|----------|-------------|
| *(example)* `daily-health-refresh` | 5:00 AM daily | Refreshes account/data cache silently |
| *(example)* `morning-briefing` | 6:00 AM daily | Weather, alerts, priorities → messaging channel |
| *(example)* `daily-report` | 8:00 PM daily | End-of-day summary → messaging channel |

To view active cron jobs:
```bash
openclaw cron list
```

---

## On-Demand Workflows

Document any scripts or workflows you run on-demand so the agent knows how to invoke them.

### Example: Data Refresh
- Script: `node /path/to/your/refresh-script.mjs`
- Output: `/tmp/your-report.json`

### Example: Email Triage
- Script: `node /path/to/check-email.mjs`
- Config: `/path/to/imap-config.json`

---

## Key File Locations

Document your important files here so the agent can find them after compaction.

| File | Purpose |
|------|---------|
| `/path/to/dashboard/index.html` | Dashboard frontend |
| `/path/to/dashboard/server.mjs` | Dashboard server |
| `~/.openclaw/cron/` | Cron job definitions |

---

## Post-Compaction Checklist

After context reset, the agent should:

1. ✅ Read `SOUL.md` — identity + philosophy
2. ✅ Read `USER.md` — user profile
3. ✅ Read `MEMORY.md` — long-term memory
4. ✅ Read `memory/YYYY-MM-DD.md` (today + yesterday) — recent context
5. ✅ Read this file — workflow protocols

---

*Fill this in as your workflows mature. It's your agent's "what to do after waking up" guide.*
