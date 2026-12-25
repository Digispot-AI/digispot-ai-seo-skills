---
name: seo-traffic-drop
description: Use when organic traffic, clicks, impressions or rankings fell, suddenly or slowly, and the user wants to know why - after a redesign, migration, deploy or Google update, or for no obvious reason. Finds the cause and the fix. To prove that shipped fixes worked, or for a regular report, use seo-progress-report.
trigger: /digispot:seo-traffic-drop
---

# /digispot:seo-traffic-drop

Name the cause, show the evidence, give the fix. Work down the checks in order and
**stop as soon as one cause explains the drop's date, size and pages**, then check the
user's own theory if you haven't yet. Everything here is a free read.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope.

## Procedure

**1. Is it real, and what shape is it?** Open the homepage first: a site that is down
explains everything. Then one call each:

- `get_google_report { service: "gsc", startDate, endDate }` for the period the user
  means. Compare equal lengths: a part-month against a full month always looks like a
  drop. Seasonal business, or no idea → also run it with `compare: "previous_year"`.
- `get_google_report { service: "ga4", ... }` with the same dates. Every channel fell
  together, or GA4 fell while Search Console held → **tracking**, not SEO.

From these two write down the **start date**, the **pages** that lost, and what moved:

| What fell | Look for |
|---|---|
| A few pages or one folder, the rest steady | Something changed on those pages → step 2 |
| Impressions, on most pages, positions steady | Less demand, or a season → step 4 |
| Positions, across many queries | An update or stronger rivals → step 3 |
| Clicks only, impressions and positions steady | The results page changed: AI answers, ads, a rewritten title → step 4 |
| Brand queries only | Marketing or PR, not SEO → say so |

**2. Did the site change?**

- `get_url_inspection` on the two or three biggest losers: noindex, wrong canonical,
  redirect, not found, blocked. It shows Google's last visit, not today: confirm on
  the newest crawl (`get_page_issues`), and if the two disagree, make "check the live
  page" the first step of the fix.
- `list_crawls { status: "completed" }`, then `compare_audits` with the last crawl
  before the start date and the newest one, and `get_audit_deltas { crawlId }` for the
  new issues. No crawl since the drop → offer one and wait for the yes.
- Removed or moved pages: `get_redirects`, `get_broken_links`.

**3. Did Google change?** `get_google_search_incidents { from, to }`, from two weeks
before the start date. **An update only counts if the drop began during or after it**,
and the losses fit it (many pages, positions down). Same-month isn't enough.

**4. Did demand or the results page change?** `get_query_lens` for brand against
non-brand and by intent, the year-ago comparison from step 1, and `get_rank_tracking
{ filter: "movers" }` if keywords are tracked.

**5. Conclude.**

- **One cause fits** → name it, then give the exact fix, in the order to ship it.
- **Two fit** → say which data would separate them, and get that.
- **None fits, or there is no earlier period to compare with** → say the cause isn't
  known yet. Ask for the one thing that would settle it, normally a Search Console
  comparison export for two equal periods. Don't offer unrelated issues as the cause.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Platform-only:** the cloud holds the last 30 days of Google data and the 30 days
before. It can show a fall between those two, but not the day it began or an older
one, and it has no list of Google updates. These reads are enough:

- `digispot_gsc_analytics`, `currentData` against `previousData`: which queries lost
  clicks, positions or impressions. If the tool lists `dimension`, also read
  `{ dimension: "page", limit: 100 }` for the pages that lost. If it doesn't, you see ten
  queries per period: a hint, not proof (FOUNDATIONS §0.5).
- `digispot_gsc_analytics` against `digispot_ga_analytics`: Google clicks and organic
  sessions close to each other → tracking is fine today.
- `digispot_audit_deltas`: what changed on the site. It covers a sample of pages, so a
  clean result doesn't clear the whole site. Check the run dates sit either side of
  the drop.

If the fall is older than that or these don't settle the cause, ask for the Search
Console export: Performance → Compare → Custom → Export. Give
them the exact dates: two periods of whole weeks, starting on the same weekday, ending
at least three days ago, with no big holiday in only one of them. Add a short table of
what each result would mean, and mention once that the Spider reads any past period
directly.

**Dual:** the Spider answers this alone. Don't repeat the checks on the Platform.

## Output template

```
# Why traffic fell — <site>

**<The cause in one sentence, with the start date.>**  Confidence: <high | medium | not known yet>

| | Before | After |
| Clicks (<equal periods>) | | |
| Worst pages | | |

## Evidence      (2 to 4 lines, each with its source)
## Ruled out     (one line each, starting with the user's own theory)
## Fix           (ordered, paste-ready, with who does it)
## Recovery      (what to watch, when to check again; no promises on timing)

<Cause not known yet: replace Fix and Recovery with "What I need from you" and what each
 result would mean. Boss or client waiting: add two or three sentences they can paste.>

[handoff] from: /digispot:seo-traffic-drop · next: <the skill the cause points to | /digispot:seo-progress-report after the fix ships | —> · chain: <name or —> ·
          pages: <pages that lost> · queries: <queries that lost> · note: <cause>
```

| Cause | Next skill |
|---|---|
| Blocked, removed or broken pages | `/digispot:seo-progress-report`, once the fix is live |
| Rivals moved ahead | `/digispot:seo-competitor` |
| Rankings slipped on good pages | `/digispot:seo-striking-distance` |
| An update hit thin or dated content | `/digispot:seo-content-strategy` |
| AI answers took the clicks | `/digispot:seo-ai-visibility` |
