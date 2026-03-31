# SKILL: Example Skill (rename this)

## When to Load This Skill

List the trigger phrases or situations that should cause the agent to load this skill:

- When the user asks about [topic]
- When generating [type of report]
- Any mention of [keyword]

---

## Purpose

One paragraph: what does this skill do and why does it exist?

---

## Data Sources

Where does the data come from? How do you access it?

```bash
# Example: run a script
node /path/to/your/script.mjs

# Example: read a file
cat /tmp/your-report.json
```

---

## What to Pull / What to Do

Step-by-step instructions for the agent. Be specific.

1. Check if cached data is fresh (< 6 hours old)
2. If stale, run the refresh script
3. Parse the output and extract: field1, field2, field3

---

## Output Format

What should the result look like? Show an example.

```
📊 REPORT TITLE — Date

Item 1: value
Item 2: value

⚠️ FLAGS
- Anything that needs attention
```

---

## Tone

- How should the agent communicate findings for this skill?
- Direct? Detailed? Casual?
- Any specific things to avoid?

---

## Error Handling

What should happen if something goes wrong?

- If script fails → say X, don't silently skip
- If data is missing → do Y
- Never send a fake/empty result without flagging it

---

*Rename this file and folder to match your skill. One SKILL.md per skill directory.*
