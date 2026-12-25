---
name: seo-competitor
description: Compare your page head-to-head against a competitor's ranking page and get a prioritized plan to beat them — point-by-point scores, content/schema/speed gaps, and the backlink gap. Also starts tracking a rival domain in the Spider (sitemap profile, no crawl) when the user names one. Use when a rival outranks you for a query and you want to know exactly why and what to change. For your own near-page-1 pushes use seo-striking-distance; for a full site audit use seo-audit.
trigger: /digispot:seo-competitor
---

# /digispot:seo-competitor

The head-to-head. Given your page and a competitor's page (the one outranking you
for a query you care about), this skill runs the comparison workflow and turns the
diff into a concrete "beat them" plan — what to add, fix, and earn.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below).** This skill is driven by a
**workflow** (`Competitor Page Comparison`), so **also read the
whole of `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md` (called DETAILS below)
before you call a competitor or workflow tool.** Follow its
pattern (list → match by name → run → poll) and its **diagnose-vs-produce** consent
rule — the comparison drives crawl + AI and (with backlinks) cloud credits.

## When to use

- A competitor outranks you for a target query and you want to know **why**.
- "What does <rival page> have that mine doesn't?" / "how do I beat this page?".
- You have (or can name) the specific competitor URL to compare against.
- "Track <rival.com>" / "add <rival> as a competitor" — start tracking the domain
  (Spider 1.0.9+, `add_competitor`), then compare pages as above.

Reach for a sibling instead when: the goal is pushing your own pos-4–20 pages and
links are only part of it → `/digispot:seo-striking-distance`; you want a full site health
check → `/digispot:seo-audit`; you need the backlink profile of *your* site alone →
`get_backlinks` (free, cached, no workflow and no credits).

## Procedure

1. **Scope** (FOUNDATIONS §1). Confirm the project, then open with
   `get_project_overview { section: "competitive" }`: you vs each tracked rival on
   pages, keywords, top-10 keywords, AI mentions and referring domains, plus the
   AI questions a rival is mentioned for and you are not. Null means unmeasured,
   never zero.
1b. **Track the rival domain when the user names one** (DETAILS,
   Competitors). If the user gives a *domain* ("we lose to rival.com") rather than
   a page, confirm it and call `add_competitor { url: "rival.com" }`. It is free
   (sitemap read only — no crawl, no AI, no credits) and answers with the rival's
   shape: URL count, sections, topics. A cap or plan-gate reply is the answer;
   don't retry.

   **Read what is already tracked before asking the user anything** (all free,
   Spider 1.0.9+): `list_competitors` for the tracked set and their ids;
   `get_competitor { competitor: "rival.com" }` for one rival's size, sections,
   topics and AI-answer readiness — plus `section: "standing"` / `"backlinks"`
   whenever the user has already bought those; `get_competitor_comparison` for the
   topic gaps across every rival; `get_competitor_gaps` for the URL-section gap and,
   drilling in, the exact rival pages you have no counterpart for.

   **Read the "You" block first.** `list_competitors` and `get_competitor` open with
   your side: the provider's estimate of your site (the only figure comparable with
   rivals), then Search Console context (actual clicks, query and top-10 counts),
   your referring domains, tracked top-10 and AI mentions. Compare you and rivals on
   estimates only, via each rival's "vs you" verdict (estimate vs estimate); never
   compare, divide or rank a Search Console figure against an estimate. When the
   verdict says the estimate is too thin to compare, make no ahead or behind claim:
   relay the "provider sees ~X% of your real clicks" calibration instead.

   **In `get_competitor_gaps { section: "keywords" }`** each row carries `you:`
   (missing / appears, plus your all-market Search Console average position, which is
   NOT comparable with their single-market position: never call a row ahead or behind).
   Lead with *missing*; for *appears* improve the existing page instead of a new one.
   The provider total is not "keywords you lack": quote the summary line (missing /
   appears among the loaded rows, and the non-brand reachable missing remainder).

   **Relay every outcome honestly.** `blocked` / `unreachable` / `no-sitemap` means
   *unverifiable*, not small. A standing or backlink column that was never bought is
   *unmeasured*, never zero — and buying it stays a click in the app's **Competitors**
   tab (the tools return its `ui_url`), because it spends cloud credits. No competitor tool
   will spend for you.

   Then continue: the page-level comparison below is still where the "beat them"
   plan comes from.
2. **Get the two URLs.** `urlA` = your page, `urlB` = the competitor's page.
   - If the user only gives a query ("who beats me for `<query>`"), pull *your*
     ranking page from `get_gsc_import_top_queries` / `get_high_traffic_at_risk`,
     and ask the user for the competitor URL that outranks it (the skill compares
     two specific pages — it does not discover competitors, and tracking a domain
     does not pick the page for you).
3. **Run the comparison** (DETAILS, Workflows):
   - `list_workflows` → find **"Competitor Page Comparison"**, read its `id`.
   - `run_workflow { workflowId: <that id>, input: { urlA, urlB, fetchBacklinks: true } }`.
     `fetchBacklinks:true` adds the off-page gap (referring domains / authority) —
     it uses cloud credits, so name that and run on the user's go-ahead; pass
     `false` to skip off-page.
   - Poll `get_workflow_run { runId }` until `completed`; read the verdict + diff.
4. **Translate the diff into a prioritized plan.** The workflow returns a
   point-by-point comparison (scores, title/meta, headings, keywords, schema,
   links, images, page speed, and — if requested — backlinks). Convert each gap
   where the competitor wins into a concrete move, ranked by
   `impact × ease` (FOUNDATIONS §5):
   - **Content/intent gaps** → the H2s / entities / questions their page answers
     that yours doesn't.
   - **Schema** → structured data they have and you don't (promise a *rich result*
     only for types Google still renders — FOUNDATIONS §6).
   - **Speed / Core Web Vitals** → where their page is faster.
   - **Backlink gap** → referring-domain / authority difference (this is a
     campaign, not a same-day fix — flag it as such).
5. **Write the paste-ready fixes** (FOUNDATIONS §6) for the on-page gaps, and a
   short "earn these links / this authority" note for the off-page gap.
6. **Where they beat you beyond the page** (Spider 1.0.10+, stored data, free):
   `get_rank_tracking { keyword }` shows the rival's position for the query you track,
   and `get_ai_visibility` shows share of voice in AI answers. If either was never
   checked, say so — don't infer a rival "wins" from missing data.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode adds** (do these even when the workflow runs — they're free and
measure the competitor's URL directly, which the Spider's crawl of *your* site
cannot):
- **Speed gap, both URLs:** `digispot_lookup_pagespeed { url }` (lab) and
  `digispot_lookup_crux { url }` (real-user field data) on `urlA` AND `urlB`.
  This is the authoritative CWV comparison — cite it over crawl-only numbers.
- **AI answers, you vs rivals:** `digispot_mentions_competitors { projectId }` lists
  the rivals set up for comparison (free). With at least one there,
  `digispot_mentions_compare { projectId }` compares all of them in one charge
  (metered — §0.6). Adding a rival is free but changes the project, so confirm it;
  turning on its tracking starts a recurring charge (§0.6).
- **Domain age context:** `digispot_lookup_site_age { url }` on both domains (free).
- **Who else wins their links:** `digispot_backlinks_competitors { domain }` —
  metered (1 DATA credit on a fresh fetch, free from 7-day cache — §0.6
  consent with numbers first).

**Platform-only floor** (no Spider workflow): run the comparison yourself —
you are the AI the workflow would have called.
Your page: `digispot_gsc_analytics` and `digispot_audit_pages`, or the site itself. The
rival's page: the user's link, or a web search for the query. No page of yours on the
topic is a finding, not a dead end: compare the rival against what you'd need to write.
1. Fetch both pages and diff them point-by-point: title/meta, heading outline,
   entities/questions covered, schema present (extract the JSON-LD), internal
   anchor usage, word count/depth.
2. Speed gap via the lookups above (free, identical to dual mode).
3. Off-page gap: `digispot_backlinks_overview` for your domain (free) vs what's
   publicly inferable for theirs; `digispot_backlinks_competitors` (consented)
   for the shared-link-source campaign list.
4. AI answers: `digispot_mentions_competitors` and `digispot_mentions_compare`, as in
   dual mode.
5. Deliver the same output template. What's lost vs the Spider workflow: the
   crawl-verified page scores — say "content diff is agent-read, not
   crawl-scored" in the header.

## Output template

```
# Competitor Comparison — <project>
You: <urlA>   vs   Competitor: <urlB>
Overall: you <n>/100 · them <m>/100   ·   backlinks: you <x> refdomains · them <y>

## Why they win (ranked by ROI)
1. <gap> — them: <their value> · you: <your value> — <one-line fix>
…

## Beat-them plan
### Ship now (on-page, paste-ready)
- Content → add H2s: <list>; cover entities/questions: <list>
- Schema → <JSON-LD block they have and you don't>
- Speed → <the specific CWV gap to close>
### Campaign (off-page)
- Backlink gap: them <y> vs you <x> referring domains → <how to close: digital PR,
  the specific sources linking to them worth pursuing>

## Verify after shipping: re-crawl your page → /digispot:seo-progress-report; re-run /digispot:seo-competitor to confirm the gap closed.

[handoff] from: /digispot:seo-competitor · next: /digispot:seo-content-strategy · chain: <name or —> ·
          pages: <urlA> · queries: <the contested query> · note: <topics/entities they cover and you don't>
```

## Worked example

> User: `/digispot:seo-competitor` — "example.com/pricing is beaten by rival.com/pricing for `<service> cost` — and start tracking rival.com"

1. Scope confirmed.
1b. User confirmed the domain → `add_competitor { url: "rival.com" }` → "Now tracking
   rival.com: 1,240 self-declared sitemap URLs, 9 sections." Relayed as directional.
   Then `get_competitor_gaps` → their `pricing` section has 4 pages to your 0, and the
   drill-down names `implant-cost` as having no counterpart on your site. Standing was
   never bought, so it is reported as unmeasured — not as zero visibility.
2. `urlA = example.com/pricing`, `urlB = rival.com/pricing` (user supplied the rival).
3. `list_workflows` → "Competitor Page Comparison" id; `run_workflow { input:
   { urlA, urlB, fetchBacklinks:true } }`; poll → completed.
4. Diff: rival has a pricing table + `Offer`/`Product` schema + an FAQ; loads 0.8s
   faster (LCP); and has 3× the referring domains.
5. Plan — Ship now: add a comparable pricing table, add `Product` + `Offer`
   JSON-LD, add the 4 FAQ questions their page answers, defer/lazy-load the hero
   image to close the LCP gap. Campaign: the rival earns links from 3 industry
   directories + 2 review sites — pursue those. Expected: close the on-page gap
   this week, chip the backlink gap over the quarter.
