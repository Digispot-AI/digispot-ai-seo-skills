---
name: seo-audit
description: Run a full graded SEO audit of the Digispot-bound site and return an ROI-ranked, paste-ready fix plan. Use for a complete health check or baseline. Covers technical, duplicates/canonical, schema/AEO, mobile parity, and indexation as dimensions. For just the cheap wins use seo-quick-wins; for near-page-1 ranking gains use seo-striking-distance.
trigger: /digispot:seo-audit
---

# /digispot:seo-audit

The entry-point audit. Produces a graded baseline and a fix plan ranked by
`traffic-at-risk × severity × ease`, with paste-ready remediations.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and follow its scope +
crawl-freshness protocol — every step below assumes it.

## When to use

- A new site / first engagement (establish the baseline).
- A periodic full health check.
- The user asks "audit the site" / "what's wrong with my SEO".

Reach for a sibling instead when: only cheap wins matter → `/digispot:seo-quick-wins`;
chasing rankings already near page 1 → `/digispot:seo-striking-distance`; the question is
content → `/digispot:seo-content-strategy`; verifying past fixes → `/digispot:seo-progress-report`.

## Procedure

1. **Scope + crawl** (FOUNDATIONS §1–2). Confirm project; get the latest
   completed crawl or run one. State the crawl date you're auditing.
2. **Grade.** Open with `get_project_overview` (the Pulse: site and audit
   score, funnel from sitemap to indexed, ranked next actions, setup gaps), then
   `get_project_health` (letter grade + trend) and
   `get_crawl_summary { crawlId }` (site scores + Core Web Vitals). Core Web
   Vitals come in two kinds: **lab** values (throttled Chromium, measured on a
   sample of key pages only, so percentages cover those pages, not the site;
   tablet audits are not lab-tested) and **real-user field** data (CrUX origin,
   28-day p75). Lead with the CrUX verdict when Google has it, since that is
   what ranking uses, and use lab grades to point at which pages to fix. If the user
   already generated the AI executive summary, quote it with
   `get_ai_insight { scope: "project", taskType: "executive-summary" }` — a cache
   read; if it says "not generated yet", move on and tell the user it can be
   generated in the app (never write one yourself as if it were that summary).
3. **Get the traffic-weighted spine of the audit:**
   - GSC connected → `get_issues_with_traffic { crawlId }` and
     `get_high_traffic_at_risk` (project-scoped: reads the latest completed crawl). These ARE your ranking — lead here.
   - No GSC → `get_critical_issues { crawlId }` + `get_quick_wins { crawlId }`,
     rank by severity × ease, and note the missing traffic signal.
4. **Sweep the audit dimensions** (these replace separate skills). Pull each,
   keep only material findings:
   - **Technical/crawl:** `get_critical_issues`, `get_broken_links`,
     `get_redirects`, `get_robots_blocked_urls`.
   - **Duplicates/canonical:** `get_duplicates`.
   - **Indexation/sitemap:** `get_sitemap_coverage`; with GSC connected,
     `get_index_coverage { section: "summary" }` (indexed vs not, Google's
     exclusion reasons), `{ section: "gap" }` (crawled pages with no index
     evidence and the likely cause) and `{ section: "zero-traffic" }` (indexed
     pages earning nothing); spot-check key URLs with `get_url_inspection`.
   - **Site architecture:** `get_site_graph` for orphan pages, link depth, and
     non-indexable structure — a full audit covers architecture, not just pages.
   - **Site-level files:** `get_site_analysis` for `robots`, `sitemap`, `ssl`,
     and **`llms`** (llms.txt — the LLM/AEO discoverability file; required for
     any audit that claims AEO coverage). These are **site-wide** — one call each
     with any device's crawlId (FOUNDATIONS §3); don't run them per device.
   - **GSC × audit correlation** (GSC connected): `get_google_opportunities` —
     unifies traffic, severity, and rank proximity into one ranked opportunity
     list. Pairs with `get_issues_with_traffic` from step 3.
   - **Mobile parity:** `get_device_comparison { crawlId }` then
     `get_device_url_gaps { deviceGroup }` (note: this one takes the
     **deviceGroup**, not a crawlId — get it from `get_device_comparison`).
   - **Schema/AEO + on-page:** `list_issue_definitions { category: "schema-markup" }`
     / `{ category: "aeo" }` to learn the rubric, then `get_issue_pages` for the
     ones flagged on this crawl.
   - **Off-page / backlinks**: a full audit covers off-page authority, not just
     on-page. Call **`get_backlinks { section: "all" }`** — free, cached, no
     workflow, no credits, and the domain comes from the project. Report referring
     domains, follow-vs-nofollow, spam, and domain rank as the off-page dimension.
     Three traps the tool guards but your PROSE must respect: `rank N/A` is
     unranked/unknown (never call it low authority), an `ALL-NOFOLLOW` domain passes
     zero equity no matter how many links it has, and a non-`ok` status means the
     profile could not be read — say that instead of reporting zero.
     If the profile is empty or stale, the fresh pull is a human action: tell the
     user to hit **Sync from cloud** on the project's Backlinks page (it spends a
     credit). Skip gracefully if unlicensed — backlinks need Tracker or above.
     When spam shows up, follow with **`get_backlinks { section: "disavow" }`**
     and report the stage: `ready` or `outdated` = a disavow file is due (the
     owner reviews and generates it under Backlinks → Disavow); `generated` = a
     file exists but was never uploaded to Search Console, a cheap action to flag.
     Fewer than 5 planned domains is normal background spam, so don't sell a
     disavow file for it. Recommend; never claim a domain is disavowed unless
     the owner's decisions say so.
5. **Target, then drill the top at-risk pages in parallel.** First
   `get_crawl_status_summary` to see the biggest broken bucket, then
   `list_pages` (filtered + sorted, e.g. `{ minIssueCount:1,
   sortBy:"inboundLinkCount" }`) to pull the right ~15–20 pages — union the top
   at-risk pages from step 3. Then **dispatch parallel subagents**, each running
   `get_page_issues { crawlId, pageId }` (and `get_page_report` if needed) for
   one page, returning a compact finding list. Synthesize in the main thread.
   - **Optional deep review of the single worst page** (workflow — FOUNDATIONS
     §4): for the top at-risk URL, run the **`AI SEO Page Review`** recipe
     (`input: { url }`) — an AI section-by-section read (content/AEO/schema/CWV/
     indexability) that goes beyond raw `get_page_issues`. Action (AI credits):
     offer it, run on go-ahead.
6. **Rank + group** every finding by `priority_score` (FOUNDATIONS §5) into
   **Ship now / Plan / Backlog**.
7. **Read the pages behind every "Ship now" item, then write its fix.** Before the
   report: `get_issue_pages { crawlId, issueKey }` for the URLs and page IDs, then
   `get_page_report { crawlId, pageId }` for the current text (an issue on many pages:
   the three with the most clicks). Fill Page, Now and Replace with — exact title/meta strings, canonical tags, redirect maps, JSON-LD.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode adds** (all free):
- Off-page trend: `digispot_backlinks_trend` alongside `get_backlinks` — the
  authority line over time, no workflow, no credits.
- Second-source CWV on any URL: `digispot_lookup_crux` (field) /
  `digispot_lookup_pagespeed` (lab) when a crawl CWV number needs confirming.
- If the project also runs cloud audits, add ONE labeled `cloud audit <date>`
  health line from `digispot_audit_overview` — never merged into crawl numbers.

**Platform-only floor** (no Spider — the audit runs on cloud data):
1. Resolve the platform project (§0.5). `digispot_audit_runs` → latest SUCCESS
   run. None (or stale and the user wants fresh)? Offer a cloud run: find or
   create a config (`digispot_list_audit_configs` → `digispot_get_audit_config`,
   else `digispot_create_audit_config`), then quote the §0.6 run_audit template
   — *1 SITE_AUDIT + up to crawlBudget PAGE_AUDIT, with the user's actual
   remaining credits* — and `digispot_run_audit` only on go-ahead. Poll
   `digispot_audit_runs`; `digispot_cancel_audit` refunds unused credits while
   it's still queued/running.
2. Grade + spine: `digispot_project_health` for the letter grade (Spider bands,
   but a cloud audit samples only `crawlBudget` pages — say so), then
   `digispot_audit_overview`, `digispot_executive_summary`,
   `digispot_seo_insights`, `digispot_audit_issues` (severity/category filters),
   and `digispot_site_report { projectId, reportType }` once each for `SITEMAP`,
   `ROBOTS_TXT`, `LLMS_TXT`, `SECURITY` and `SITELAYOUT`.
   `digispot_issue_definition { issueKey }` gives the official impact and fix for
   an issue; `digispot_issue_definitions { category }` lists what is checked in an
   area, so "no issues found" is never confused with "not checked".
   Rank by severity × ease. If `digispot_projects` shows `gscConnected: true`,
   also call `digispot_gsc_analytics` (free): report the search trend, labeled "as
   of last sync", and move up fixes on pages its top queries clearly belong to. Its
   rows are per query, not per page, so never state clicks for a page.
3. Per-page drilldown: `digispot_audit_pages` gives the worst-scoring pages to
   target first. For each, `digispot_audit_issues { projectId, pageUrl }` lists
   everything wrong; `digispot_page_report { projectId, reportType, pageUrl }`
   narrows to one area (e.g. `reportType: "SCHEMA_MARKUP"`). Field speed:
   `digispot_lookup_crux { url }`, or the last synced `digispot_web_vitals
   { projectId, url }`. `digispot_sitemap_coverage` covers indexation.
4. Off-page: `digispot_backlinks_overview` + `digispot_backlinks_referring_domains`
   (free cache reads). AI answers: `digispot_mentions_timeline { projectId }`
   (free; no history means not tracked yet, never zero mentions).
5. Visual proof: `digispot_page_screenshot` (15-minute signed URL).
6. Not available in the cloud: site graph, device comparison, `list_pages`
   attribute filters, and live URL inspection. Name the blind spots in the
   report instead of improvising around them.

## Output template

```
# SEO Audit — <project> — crawl <date>
**Grade:** <A–F> (<trend>)   **Site score:** <n>/100   **CWV:** <real users (CrUX p75): good/needs-improvement/poor, or "no field data"> · <lab: % LCP optimal of N lab-tested pages>
**Pages crawled:** <n>   **GSC traffic signal:** <on/off>

## Top 5 fixes by ROI
1. <issue> · <sev> · ~<clicks>/mo · ease <h/m/l> — <url> — <one-line fix>
…

## Ship now (this week)
<per item, FOUNDATIONS §6 block:>
### <issue> · <sev> · ~<clicks>/mo · ease <h/m/l>
Page: <url>
Now: <the current text or tag, or "none">
Replace with: <the exact text, tag or redirect to paste>

## Plan (this sprint)
…

## Backlog
…

## Verify after shipping
Re-crawl, then /digispot:seo-progress-report against crawl <date> to confirm fixes cleared.

[handoff] from: /digispot:seo-audit · next: /digispot:seo-quick-wins · chain: <name or —> ·
          pages: <Top 5 urls> · queries: — · note: <the dominant theme, e.g. "mostly content gaps" | —>
```

## Worked example

> User: `/digispot:seo-audit`

1. `get_mcp_scope` → "Auditing **Example Co**."
2. `list_crawls {status:"completed",limit:5}` → newest is 2 days old → reuse it.
3. `get_project_health` → C+, improving. `get_crawl_summary` → 72/100, 64% of pages LCP-optimal.
4. `get_issues_with_traffic` → "Missing meta description" tops it: 9 pages,
   ~340 clicks/mo. `get_high_traffic_at_risk {minClicks:10}` → the services
   page (1.2k clicks) has a duplicate H1 + no schema.
5. Sweep: `get_duplicates` (4 dup titles), `get_redirects` (one 3-hop chain, by
   inspecting per-URL `chainLength`), `get_site_graph` (6 orphan pages),
   `get_device_comparison` (mobile LCP 3.1s vs 1.9s desktop).
6. Fan out `get_page_issues` over the top 15 pages via subagents.
7. Output: services page → exact 58-char title, 152-char meta, a `Service`
   JSON-LD block, and the redirect chain collapsed to a single 301.
