---
name: seo-striking-distance
description: Turn near-page-1 rankings (position 4-20 / striking distance) and high-traffic pages that have on-page issues into a concrete rank-gain plan. Use when GSC is connected and the goal is more organic traffic from queries you almost rank for. For cheap fixes regardless of rank use seo-quick-wins; for a full audit use seo-audit.
trigger: /digispot:seo-striking-distance
---

# /digispot:seo-striking-distance

The biggest growth lever on an established site: pages already ranking 4–20
need a nudge, not a rewrite. This skill marries GSC rank data with on-page
audit problems and outputs the specific moves to push them onto page 1.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below).** This skill **requires
GSC connected** — if `list_gsc_imports` / the GSC tools return no data, say so
and suggest connecting GSC, then offer `/digispot:seo-audit` as the non-GSC fallback.

## When to use

- GSC is connected and the user wants traffic growth, not just hygiene.
- "Which pages are about to break into page 1?" / "where's the easy traffic?".

## Procedure

1. **Scope + crawl** (FOUNDATIONS §1–2) and confirm GSC data exists
   (`list_gsc_imports`).
2. **Find striking-distance demand:**
   - `get_gsc_import_top_queries { strikingDistance: true, limit: 30 }` —
     position 4–20 queries: high impressions, low clicks, close to page 1.
   - `get_query_lens { window: "28d" }` — the same demand sliced by intent
     (questions, buying, comparison, local, brand, long-tail) with brand vs
     non-brand clicks and an estimated click gain per striking query against the
     site's own CTR curve. Use it to pick which queries deserve the page work first
     and to exclude brand queries from the "growth" story.
   - `get_high_traffic_at_risk { minClicks: 10 }` (project-scoped: reads the latest completed crawl) — pages with real
     traffic that *also* carry issues (fixing these protects + grows).
   - **If keywords are imported:** `get_keywords { section: "opportunities" }` —
     the `improve` lane is this skill's exact target (imported keywords at GSC
     pos 4–20, with volume/KD/intent and the mapped page attached), and the
     `defend` lane (pos ≤7) flags pages to protect while you edit them. Volumes
     like "50K+" are banded floors — never sum them. Skip gracefully if the
     tool reports no keywords or a plan gate.
   Before any Page Writer rewrite of a striking-distance page: `check_keyword`
   first and read its ranking guard ("Page Writer rules" in `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md`) — improve
   mode only, never retarget the page off the search it already wins; confirm
   credits with the user.
3. **Correlate rank × on-page problem:**
   - `get_google_opportunities { limit: 20 }` (project-scoped: reads the latest completed crawl) — the unified score
     (traffic × severity × rank proximity). This is the master list; lead here.
   - `get_issues_with_traffic { crawlId }` — the on-page issues ranked by GSC
     clicks-at-risk. This is the issue-side spine of "high-traffic pages that
     have on-page issues" (the second half of this skill's purpose); cross it
     with the opportunity list so a near-page-1 page with a fixable issue rises
     to the top.
4. **Read the top 5 target pages before you write the plan.** For each, in parallel:
   - `list_pages` → its page ID.
   - `get_page_report { crawlId, pageId }` → its current title, meta description, H1
     and headings. You need these for step 5.
   - `get_page_issues { crawlId, pageId }` → what is wrong with it.
   Asked for more pages, send the rest to parallel subagents. Find *why* each is stuck at 4–20:
   thin content vs the query, missing intent coverage, weak title match, missing
   schema, slow LCP, few internal links.
5. **For each page, prescribe the rank-gain move(s)** in the template's block, with the
   current text next to the replacement:
   - **Title/meta** — write the new title and meta yourself, for all five pages, to
     match the striking-distance query. This is free and is the main thing the user
     came for.
   - **Content** — the H2s / entities to add to fully answer the query (pull the
     query from step 2; outline what's missing).
   - **Internal links** — anchor-rich links *to* this page (cross-check with
     `get_link_insights { section:"suggestions" }`).
   - **Schema** — JSON-LD for the query type. Promise a *rich result* only for
     types Google still renders (Product/Review/Article/Recipe/Video/Org/
     LocalBusiness/Event/Breadcrumb); FAQ/HowTo are AEO/extraction wins, not
     rich-result wins (FOUNDATIONS §6).
   - **Beat the page ranking above you** — when the user asks *why* a competitor
     outranks them for the target query, hand off to **`/digispot:seo-competitor`** (it runs
     the `Competitor Page Comparison` workflow: your URL vs theirs → a point-by-point
     gap + plan).
6. **Rank** by combined opportunity score; group **Ship now / Plan**. The report has one
   `## Page:` block from the template for each of the five pages, each with its current
   and new title and meta.
7. **Set up the measurement** (Spider 1.0.10+): offer to track the target queries with
   `add_tracked_keywords { keywords }` (free; confirm the list — it counts against the
   tier limit). `get_rank_tracking { filter: "striking-distance" }` then shows where they
   sit after each check, and /digispot:seo-progress-report can prove the move.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode adds:**
- **Volumes for the target queries:** start with the free `keyword_pulse`
  estimate. When the order still hinges on exact numbers, `digispot_keyword_lookup`
  (metered — §0.6) adds current volume/CPC/difficulty for the finalists.
  Batched consent, charges even on cache hits.
- Free competitor context on a blocked query: `digispot_lookup_pagespeed` /
  `digispot_lookup_crux` on the page ranking above you.

**Platform-only floor** (no Spider, needs cached GSC on the Platform):
`digispot_gsc_analytics` (labeled "as of last sync"). If it lists `minPosition`, ask
for `{ minPosition: 4, maxPosition: 20, sortBy: "impressions", limit: 50 }`, then the
same with `dimension: "page"`. If it doesn't, it returns the top 10 queries by clicks
and no pages: filter those to 4–20 yourself and say the list is partial
(FOUNDATIONS §0.5). No row links a query to its page: match them by reading the page,
and say when it is your match. Issue spine from
`digispot_seo_insights` + `digispot_audit_issues`; per-page diagnosis via
`digispot_audit_issues { projectId, pageUrl }`; free demand estimates via
`digispot_lookup_keyword_pulse { keyword, market }`. Lost: the precomputed traffic×issue join
(`get_issues_with_traffic`) — do the join yourself across the two lists — and
`get_link_insights` for the internal-links move (skip that prescription, or
route to `/digispot:seo-internal-linking` which requires the Spider).

## Output template

```
# Striking-Distance Plan — <project> — crawl <date>
GSC window: <dates> · queries pos 4-20: <n> · opportunity pages: <n>

## Page: <url>  ·  ~<impressions>/mo  ·  avg pos <x.x>  ·  opp score <n>
**Target queries (pos 4-20):** "<q1>" (pos <x>, <imp>), "<q2>" …
**Why it's stuck:** <diagnosis from page issues>
**Moves:**
- Title now: "<current>" → new: "<exact new title>" (<chars>)
- Meta now: "<current>" → new: "<exact new meta>" (<chars>)
- Content → add H2s: <list>; cover entities: <list>
- Links → from <url> anchor "<text>"; from <url> anchor "<text>"
- Schema → <JSON-LD block>
**Expected:** push "<q1>" from pos <x> toward page 1.

## Verify after shipping: re-crawl + watch GSC position → /digispot:seo-progress-report

[handoff] from: /digispot:seo-striking-distance · next: /digispot:seo-content-strategy (or /digispot:seo-competitor if a rival is the blocker) · chain: <name or —> ·
          pages: <opportunity page urls> · queries: <target queries> · note: <queries no existing page can win → new content | —>
```

## Worked example

> User: `/digispot:seo-striking-distance`

1. Scope confirmed; `list_gsc_imports` → GSC present.
2. `get_gsc_import_top_queries {strikingDistance:true}` → "<service> cost" sits
   pos 11, 2,400 imp/mo, 40 clicks.
3. `get_google_opportunities` → the pricing page tops the list (high imp × thin
   content × pos 11).
4. Subagent `get_page_issues` on that page → no pricing schema, title is generic
   ("Services"), only 1 internal link.
5. Plan: title → "<Service> Cost in <city> — Transparent Pricing" (≤60 chars);
   add H2s "What affects the cost", "Payment & financing"; add 3 internal links
   with anchor "<service> cost"; add `Service` + `Offer` JSON-LD. Expected:
   pos 11 → page 1 for the head query.
