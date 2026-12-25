---
name: seo-quick-wins
description: Find the highest-impact, lowest-effort SEO fixes to ship this week — ROI-ranked quick wins with paste-ready remediations. Use when the user wants fast results or a "what should I fix first" shortlist. For a full graded audit use seo-audit; for ranking gains near page 1 use seo-striking-distance.
trigger: /digispot:seo-quick-wins
---

# /digispot:seo-quick-wins

A tight, ship-this-week shortlist. Maximize `traffic-at-risk × severity × ease`
while filtering hard for **high ease** (edits done in minutes, not sprints).

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and follow its scope +
crawl-freshness protocol.

## When to use

- "What should I fix first?" / "give me fast wins".
- Limited time or a stakeholder who needs visible movement quickly.

Reach for a sibling instead when: the user wants the *complete* picture →
`/digispot:seo-audit`; the wins require new content → `/digispot:seo-content-strategy`.

## Procedure

1. **Scope + crawl** (FOUNDATIONS §1–2).
2. **Pull the win lists:**
   - `get_quick_wins { crawlId, limit: 20 }` — Digispot's own ROI ranking. Core.
   - Always also `get_issues_with_traffic { crawlId }` and
     `get_high_traffic_at_risk { minClicks: 10 }` (project-scoped: reads the latest
     completed crawl) to weight by real traffic. Clicks in the answer mean Google is
     connected. Say it isn't only when one of these tools says so.
3. **Filter for ease.** Keep only fixes that are genuinely cheap: title/meta
   edits, a canonical tag, one redirect, an alt text, a missing H1, an internal
   link. Drop anything needing new content or template/re-architecture work
   (that belongs in `/digispot:seo-audit` Plan/Backlog or `/digispot:seo-content-strategy`).
   To pinpoint these precisely instead of eyeballing, use `list_pages` filters:
   `{ hasMissingMetaDesc:true }`, `{ titleStatus:"missing,duplicate" }`,
   `{ h1Status:"missing" }` — each returns the exact paste-target pages, and
   `sortBy:"inboundLinkCount"` floats the highest-value ones first.
4. **Rank** the survivors by `priority_score` (FOUNDATIONS §5).
5. **Read the pages behind the top 5, then write each fix.** `get_quick_wins` gives
   issue names and page counts only. Before you write the report, for each of the five:
   - `get_issue_pages { crawlId, issueKey }` → the URLs and page IDs (issue keys:
     `list_issues { crawlId }`).
   - `get_page_report { crawlId, pageId }` → the current title, meta and H1. For an
     issue on many pages, read the three with the most clicks.
   - Fill all three lines of the template: Page, Now, Replace with.
6. **Optional — GENERATE the fix, don't just recommend it** (FOUNDATIONS §4
   Workflows). For the top title/meta or heading wins, offer to produce the exact
   new copy with AI instead of hand-writing it:
   - Title or meta on a page → **`Title & Meta Refresh`** (`input: { url }`) —
     returns an AI-written, keyword-informed title + meta.
   - Broken/duplicate heading hierarchy → **`Heading Structure Cleanup`**
     (`input: { url }`) — returns a clean H1–H6 outline.
   These are **actions** (AI + cloud credits): name that, run only on the user's
   go-ahead, then poll `get_workflow_run` and paste the result into the fix line.
   If workflows aren't licensed / no AI model, skip this and hand-write the fix.
   If a win turns out to need a Page Writer run, follow "Page Writer rules" in
   `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md`: `check_keyword` first, improve (never retarget a winning search), confirm credits.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode:** no change — the Spider path is strictly better here.

**Platform-only floor** (no Spider): `digispot_seo_insights` is the cloud
analogue of `get_quick_wins` — lead with it. Then `digispot_audit_issues`
(severity filter, cheap-fix categories) for the shortlist, and
`digispot_audit_issues { projectId, pageUrl }` per surviving page for everything
wrong on it (`digispot_page_report { projectId, reportType, pageUrl }` narrows to
one area). `digispot_issue_definition { issueKey }` gives the official fix and its
effort category — use it for the ease filter. Fetch the live page for its current
title/meta before writing the replacement. Use `digispot_audit_pages`
(worst-score inventory) to pick which pages to check first. Targeting is per-issue rather than
per-attribute (`list_pages` filters don't exist in the cloud) — same fixes,
blunter aim; note it. Traffic weighting only from cached
`digispot_gsc_analytics` ("as of last sync"). The AI generate-the-fix
workflows are Spider-side; hand-write the fixes instead.

## Output template

```
# SEO Quick Wins — <project> — crawl <date>
Ranked by ROI · all shippable this week · GSC signal: <on/off>

1. <issue> · <sev> · ~<clicks>/mo · ease HIGH
   Page: <url>
   Now: <the current text or tag, copied from get_page_report, or "none">
   Replace with: <the exact title/meta/H1/canonical/redirect/anchor to paste>
   (many pages: repeat Page / Now / Replace with for the top three, then list the rest)
2. …

## Est. total traffic at stake: ~<clicks>/mo across <n> fixes
## Verify after shipping: re-crawl → /digispot:seo-progress-report

[handoff] from: /digispot:seo-quick-wins · next: /digispot:seo-progress-report · chain: <name or —> ·
          pages: <urls of the fixes above> · queries: — · note: run after the fixes ship and a newer crawl exists
```

## Worked example

> User: `/digispot:seo-quick-wins`

1. `get_mcp_scope` → confirms project. `list_crawls` → reuse 1-day-old crawl.
2. `get_quick_wins {limit:20}` → 14 wins. `get_high_traffic_at_risk` → the FAQ
   page (600 clicks) is missing a meta description.
3. Filter: keep 9 (6 meta/title edits, 1 canonical, 1 redirect, 1 alt text);
   drop 5 that need new sections.
4. Rank: FAQ meta first (600 clicks, trivial), then the duplicate title on the
   contact page, etc.
5. Output #1, with `Page: /faq` and `Now: none`:
   `Replace with: <meta name="description" content="Answers to common questions about our
   services, pricing, booking and what to expect — straight from our team."> (142 chars)`
