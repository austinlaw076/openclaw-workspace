---
name: google-workspace-gws
description: Use the gws (Google Workspace CLI) for Gmail, Calendar, Drive, Docs, Sheets, and other Google Workspace operations. Prefer this over the old google_workspace MCP setup. Use when the user wants Google Workspace actions or automation through the local gws CLI.
metadata:
  {
    "openclaw": {
      "requires": { "bins": ["gws"] }
    }
  }
---

# Google Workspace via gws

Use the local `gws` CLI instead of the legacy `google_workspace` MCP server.

## When to use
- Gmail reads/search/summaries
- Calendar events and schedule checks
- Drive / Docs / Sheets / Slides operations
- Google Workspace automations and reports

## Auth
Check auth with:

```bash
gws auth status
```

If needed, log in with:

```bash
gws auth login -s gmail,calendar,drive,sheets,docs
```

## Examples

List recent Gmail messages:

```bash
gws gmail users messages list --params '{"userId":"me","maxResults":10}'
```

Get a Gmail message:

```bash
gws gmail users messages get --params '{"userId":"me","id":"<messageId>","format":"full"}'
```

Search Gmail:

```bash
gws gmail users messages list --params '{"userId":"me","q":"newer_than:1d","maxResults":50}'
```

List today's calendar events:

```bash
gws calendar events list --params '{"calendarId":"primary","singleEvents":true,"orderBy":"startTime"}'
```

## Notes
- Prefer `--params` JSON instead of ad-hoc shell parsing.
- For multi-step summaries, fetch IDs first, then fetch only the messages/events you actually need.
- For automation jobs, explicitly say to use `gws`, not Gmail MCP.
