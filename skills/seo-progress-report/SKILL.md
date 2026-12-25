---
name: seo-progress-report
description: Prove whether SEO fixes worked — compare two crawls (issues fixed vs new, score/page deltas) and overlay GSC/GA4 trends. Use after shipping fixes to verify gains, catch regressions, and report to stakeholders. For finding new problems use seo-audit; for the cheap-fix shortlist use seo-quick-wins.
trigger: /digispot:seo-progress-report
---

# /digispot:seo-progress-report

Close the loop. After fixes ship, this skill compares crawls and trends to show
what actually improved, what regressed, and what's still open — the report you
hand a stakeholder.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope.

## When to use

- After shipping fixes from `/digispot:seo-audit`, `/digispot:seo-quick-wins`, etc.
- Periodic stakeholder reporting ("are we winning?").
- Checking a deploy for regressions. Traffic already fell and nobody knows why? Use
  `/digispot:seo-traffic-drop`.

## Procedure

**Did one specific change work?** (new titles, one rewritten page) Lead with those pages'
own numbers: `get_google_report { service: "gsc", url }` for equal periods before and
after the change went live. Titles show in CTR, content in positions. Use the crawl
comparison only to confirm the change is live. Under four weeks of data → say it is an
early read. The full report below is for everything else.

1. **Scope** (FOUNDATIONS §1). Confirm project, then open with
   `get_project_overview` for the current Pulse (scores and deltas, funnel, what
   moved since the last audit). If the user already generated an AI summary,
   read it with `get_ai_insight { scope: "project", taskType: "executive-summary" }`
   (or `taskType: "progress-report"`) and use it as the stakeholder framing; both
   are cache reads — on "not generated yet", say it can be generated in the app
   and write the report from the data below instead.
2. **Pick the two crawls to compare:**
   `list_crawls { status:"completed", limit:10 }`. Default: newest vs the crawl
   just before the fixes shipped (ask the user if the baseline is ambiguous). If
   the newest crawl predates the fixes, offer to `start_crawl` + `wait_for_crawl`
   first so the comparison reflects shipped work.
3. **Diff the audits:**
   - `compare_audits { baselineCrawlId, comparisonCrawlId }` — score changes,
     pages added/removed, issues fixed vs newly introduced.
   - `get_audit_deltas` — the change detail.
4. **Overlay the trend:** `get_project_trends { limit: 10 }` — is the score line
   going up over several crawls, not just two points? Then `get_project_health`
   for the current **letter grade + direction** — this populates the
   `Grade <x>→<y>` headline (compare_audits/trends give the numeric score; the
   grade comes from here).
5. **Overlay real traffic.** Always call `get_google_report { service: "gsc",
   period: "last_28_days" }`. Its answer is how you know whether Google is connected:
   the Pulse and crawl tools don't show it. Only when it says not connected, report
   without traffic. Then:
   - **Reporting a named period** (a month, a quarter, "last month", given dates):
     call `get_google_report` for `gsc` and for `ga4` with that `period` or
     `startDate`/`endDate`. It queries Google for exactly those dates and returns
     the comparison period (whole months compare with the preceding months:
     Nov vs Oct). Don't present a rolling 28/30-day window as a calendar month.
     **For a named period, every traffic figure in the report comes from
     `get_google_report`**: GSC page/query gainers and losers come with it (use
     them instead of the rolling `page-movers`/`query-movers`), pass `url` for a
     fixed page's before/after, and for GA4 call it again with
     `channel: "Organic Search"` for the SEO line. Figures from the rolling tools
     below (and `generate_report`'s 28-day chapters) either get their own dates
     in the report or stay out of it.
   - `get_gsc_import_top_pages` / `get_gsc_import_top_queries` — did clicks /
     positions move for the pages you fixed? `get_gsc_import_top_pages
     { breakdown: "page-movers" }` (and `"query-movers"`) lists the biggest
     gainers and losers against the previous period directly.
   - `get_ga4_sections` / `get_google_metrics` — sessions, **engagement rate**,
     and avg engagement duration trend (GA4 bounce = 1 − engagement, so lead with
     engagement rate; report bounce only if the stakeholder asks). These are UX
     signals, **not confirmed ranking factors** — don't credit a rank move to
     them, and pair engagement with conversion rate to stay interpretable.
   - **Judge the traffic's quality, not just its size** (read "Reading GA4" in
     `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md`).
     Rising sessions from the wrong **geography** isn't a win — a Chennai business
     gaining US sessions has a relevance problem, not progress; report the
     *serving-area* share and whether it grew. Read the **channel trend**: rising
     **Organic** is your strongest proof SEO worked — lead with it; sessions
     carried mostly by Paid is fragile, say so. Weigh **landing-page** behaviour
     (high sessions + high bounce = wrong-intent traffic, not a gain).
   - `get_url_inspection { url }` — confirm a specific fixed page is now indexed /
     its canonical resolved.
   - **Executive report in one call:** `generate_report` returns the app's tagged
     "where to invest" report (verdict, evidence per area, 30/60/90-day plan) from
     stored data, free. Use it as the backbone when the user wants a report to hand
     over, then add the period-over-period movement from the steps above.
   - **Optional one-shot stakeholder report** (workflow — FOUNDATIONS §4): the
     **`Traffic & Engagement Report (GSC + GA4)`** recipe builds a combined
     traffic + engagement report in one run — handy as the artifact you hand a
     stakeholder. Offer it (AI summary uses credits); the read tools above already
     give you the numbers, so this is a convenience, not a dependency.
   - **Rankings & AI visibility** (Spider 1.0.10+): `get_rank_tracking { filter: "movers" }`
     shows which tracked keywords moved since the previous check and the URL that ranks;
     `get_ai_visibility` shows AI-answer mentions and share of voice. Both read stored
     checks — if the last check predates the fixes, ask the user to run "Check rankings" /
     "Refresh" in the app (credits) or offer the **`Search & AI Visibility Report`** recipe
     with its check toggles on. Never report an unchecked keyword as a lost ranking.
   - **Off-page trend**: start with the free `get_backlinks { section: "summary" }`
     (last-synced profile) and `get_backlinks { section: "disavow" }`: report a
     disavow file generated or uploaded in the period as done work, and a `ready`,
     `outdated` or not-uploaded file as an open action. With the Platform
     connected, `digispot_backlinks_trend` (free) adds the referring-domains series
     across cloud audits. For a fresh comparison without it, run
     **`Project Backlink Profile`** to report whether referring domains / authority
     moved — progress isn't only on-page. Cloud credits; offer and run on go-ahead.
   - **Google fallback:** Spider's GSC/GA4 not connected but Platform present →
     `digispot_gsc_analytics` / `digispot_ga_analytics` /
     `digispot_google_summary`, labeled "as of last daily sync".
6. **Explain dips before blaming the site:** if clicks/sessions fell in the
   window, call `get_google_search_incidents` for that window. Blame a Google
   update only if the dip began during or after it and is spread across many pages.
   Anything else: `/digispot:seo-traffic-drop`.
7. **Report:** what improved (tie each win to the fix that caused it), what
   regressed (flag as new "Ship now"), what's still open. Be honest — don't
   credit a fix the data doesn't support.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode adds:** if the project also runs cloud audits, one extra labeled
line — `digispot_audit_runs` → two SUCCESS runs bracketing the fixes →
`digispot_audit_deltas` (auto-picks the previous run). Report it as
`cloud audit: <…>` — never merged into the Spider crawl timeline (§0.5 twins
rule: different stores, different IDs).

**Platform-only floor** (no Spider): the whole report runs on cloud data —
`digispot_audit_runs` → `digispot_compare_audits { baselineRunId,
comparisonRunId }` (or `digispot_audit_deltas` for auto-previous) for the
fixed-vs-new issue diff and score delta; `digispot_backlinks_trend` for
off-page; cached `digispot_gsc_analytics` / `digispot_ga_analytics` for the
traffic overlay (labeled "as of last sync"); `digispot_score_trend` for the
multi-run trend line; `digispot_mentions_timeline { projectId }` and
`digispot_mentions_timeseries { projectId, dateFrom, dateTo }` for AI-answer
mentions gained and lost (free; take both dates from the timeline's points);
`digispot_articles_list { projectId }` for pages drafted and published (count each
row's `status`); and `digispot_project_health` for the `Grade <x>→<y>`
headline — it uses the Spider's own bands, but say the grade is from a cloud
audit, whose issue load is a `crawlBudget`-sized sample (FOUNDATIONS §0.5).
The cloud GSC/GA data is a rolling window ending at the last sync, so never present
it as a named calendar month.
Live URL inspection has no cloud equivalent — drop that line rather than
inventing it.

## Output template

```
# SEO Progress Report — <project>
Baseline: crawl <date>  →  Latest: crawl <date>

## Headline
Score <a> → <b> (<+/-n>) · Issues fixed: <n> · New issues: <n> · Grade <x>→<y>

## Wins (fix → result)
- "<issue>" on <url> → cleared; GSC pos <x>→<y>, clicks <a>→<b>
…

## Regressions / new issues  (→ next Ship-now)
- <issue> on <url> · <sev> · ~<clicks>/mo

## Still open from last plan
- <issue> on <url>

## Traffic trend (GSC/GA4)
- Clicks <a>→<b> · avg pos <x>→<y> · sessions <a>→<b>
- Quality: Organic <a>→<b> (channel trend <↑/→/↓>) · serving-area geo share <x%> · <relevance note if geo is off-target>
- <if a dip: "Aligns with <Month> Google <core/spam> update — Google-side, not a site regression">

## Next: <re-run /digispot:seo-quick-wins on regressions | continue /digispot:seo-striking-distance>

[handoff] from: /digispot:seo-progress-report · next: /digispot:seo-quick-wins | /digispot:seo-striking-distance | — · chain: <name or —> ·
          pages: <regressed or still-open urls> · queries: <queries that lost position | —> · note: —
```

## Worked example

> User: `/digispot:seo-progress-report`

1. Scope confirmed.
2. `list_crawls` → baseline = the crawl from before last week's fixes; latest =
   today's.
3. `compare_audits {baselineCrawlId, comparisonCrawlId}` → score 72→79, 11
   issues fixed (all 6 meta fixes + the redirect chain), 2 new (a broken link
   from a new page).
4. `get_project_trends` → up 3 crawls running.
5. GSC: the FAQ page clicks 600→760, "<brand> faq" pos 9→6.
6. Report credits the meta fix for the FAQ lift, flags the 2 new broken links as
   the next Ship-now, notes the new "how it works" page still isn't indexed
   (`get_url_inspection` → "Discovered, not indexed" → needs internal links →
   route to `/digispot:seo-internal-linking`).
