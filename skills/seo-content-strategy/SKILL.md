---
name: seo-content-strategy
description: Build a content plan that grows topical authority — find content gaps (new pages to write), map topic clusters, and resolve keyword cannibalization (two of your pages fighting for the same keyword). Use when the goal is what content to create or how to structure topics, not technical fixes. For technical/on-page issues use seo-audit; for near-page-1 rank pushes use seo-striking-distance.
trigger: /digispot:seo-content-strategy
---

# /digispot:seo-content-strategy

Plan the content that builds topical authority: which pages to write, how they
cluster into authoritative topics, and where existing pages cannibalize each
other. Output is a prioritized content roadmap with briefs.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope + crawl.

## When to use

- "What content should we create?" / "build our topical authority".
- The site has thin topic coverage or pages competing for the same term.

Reach for a sibling instead when: the page already ranks 4–20 and just needs a
push → `/digispot:seo-striking-distance`; the issue is technical/on-page → `/digispot:seo-audit`.

## Procedure

1. **Scope + crawl** (FOUNDATIONS §1–2).
2. **Content gaps — new pages to write:**
   `get_content_opportunities { section: "gaps", priority: "high" }` (then
   medium). Each gap returns title, why it matters, an outline, target keywords,
   the existing pages it extends, and priority/impact/intent.
2b. **Competitor-evidenced gaps (if any rival is tracked — free, Spider 1.0.9+):**
   `list_competitors` → if the set is non-empty, `get_competitor_gaps` for the
   URL-section gap, then `get_competitor_gaps { section: "section", competitor,
   sectionKey }` on each `absent` row for the exact rival pages you have no
   counterpart for. Where standing was bought, `section: "keywords"` adds the
   queries they rank for and you don't, already mapped onto your own clusters.
   These gaps carry *evidence a competitor invested in the topic*, so rank them
   above equally-sized gaps that have none. Honesty rules ("Competitors" in
   `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md`) apply verbatim: an unverifiable rival or an unmeasurable section
   is unknown, never zero, and a shallow crawl of your own site inflates the
   missing list — the drill-down reports its coverage so you can weigh that.
3. **Topic clusters — the authority map:**
   `get_content_opportunities { section: "clusters" }`. Use this to group gaps
   into pillar → cluster structure and spot under-built topics.
4. **Cannibalization — pages fighting each other:**
   `get_content_opportunities { section: "cannibalization" }`. For each clash,
   decide: merge, differentiate intent, or canonicalize one to the other.
   With GSC connected, confirm each clash against real search data:
   `get_gsc_cannibalization { window: "28d" }` lists the queries where two or more
   of your pages split impressions and names the strongest page to consolidate
   into; a `high` split is a merge or re-intent job, a `moderate` one usually just
   needs the secondary page pointed away from that query.
   **Thin pages to expand or merge:** `list_pages { isThinContent:true,
   indexabilityStatus:"indexable" }` — these are existing pages that need depth
   before they can carry a cluster; rank by `sortBy:"inboundLinkCount"` so you
   reinforce the ones already getting link equity rather than rewriting orphans.
4b. **Check each candidate topic before you recommend it** (free), wherever it came
   from, search queries included: `check_keyword { keyword }` says whether a page
   already owns the search. If one does, recommend improving that page, not a new one.
   `keyword_pulse
   { keyword: "<head keyword>" }` gives a volume estimate, intent and similar
   keywords (which to cover on the same page vs a separate one) — or pass up to 20
   candidates in `keywords` to choose the primary keyword ("not in dataset" = unknown;
   never quote the closest keyword's volume instead — FOUNDATIONS §0.5). Then see what the site
   already says: `search_skeleton { q: "<topic words>" }` finds pages whose
   headings already cover it, `get_topic_skeleton { topicKey }` (key from
   `get_knowledge_graph`) shows the whole topic's outlines, and
   `get_page_outline { pageId }` one page in full. A topic with covering headings
   is an extend/merge, not a new page.
5. **Keyword demand — the market's vote (if keywords are imported):**
   `get_keywords { section: "opportunities" }`. The `expand` lane is gold here:
   keywords inside a topic the site already owns with NO covering page — each is
   a ready-made gap with volume/intent/KD evidence. The `new` lane proposes
   topics the site doesn't cover at all. Cross-check step 2's gaps against these
   lanes — a gap backed by real search volume outranks one without. Before
   briefing into a topic, drill in with `get_keywords { topic: "<clusterKey>" }`
   (keys from `section: "topics"`) to see its pages, `create`-state keywords,
   and whether it lacks a pillar page. Rows are page-target units (variants
   folded) — one brief per row, never one per variant. If no keywords are
   loaded or the plan lacks the module, relay the tool's note and continue with
   steps 2–4 alone.
6. **Weight by demand (if GSC connected):** `get_query_lens { window: "90d" }`
   shows which intents the site already earns clicks for (questions, buying,
   comparison, local) and where it is missing; cross-reference gap keywords with
   `get_gsc_import_top_queries` to prioritize topics with proven impressions,
   and check `get_google_opportunities` so you don't propose content that
   duplicates a page already ranking.
   **AI-answer demand** (Spider 1.0.10+): `get_ai_visibility { section: "mentions" }`
   lists the questions AI answers mention the site for, with AI search volume. A
   high-volume question where the site is mentioned but not cited is a page to write or
   restructure answer-first. `get_ai_visibility { section: "gaps" }` lists the questions
   where AI mentions a competitor instead of the site — direct content gaps.
6.5. **Live demand check (Platform, metered — §0.6):** only for the top "Write now"
   candidates that step 4b's free estimate left undecided. `digispot_keyword_lookup`
   (volume/CPC/difficulty) and `digispot_related_keywords` (adjacent terms for the
   brief) charge 1 DATA credit each **even on cache hits** — check
   `digispot_usage_limits` (the `creditPools.DATA` balance), then ONE batched
   consent for the whole set ("validating 8 keywords = 8 DATA credits, you have <n>
   left — go?"). For a site outside the US, first get the codes from
   `digispot_keyword_locations { query }` and `digispot_keyword_languages` (free).
7. **Rank** the roadmap by `impact × intent-value × ease-to-produce` and group
   **Write now / Next / Later**. For "Write now" items, produce a full brief.
8. **Optional — DRAFT a "Write now" page, don't just brief it** (workflow —
   read "Page Writer rules" in `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md`: run `check_keyword` first — `new` only for
   `no_page`, else `improve` + prefill `targetUrl`, `unknown` → no draft; never
   retarget a page off its winning search; a duplicate stop means switch to improve). Offer to turn the top brief into an actual draft with the
   **`AI - Page Writer (MDX)`** recipe (renamed in Spider 1.0.4; older installs may
   still list it as "AI Page Draft (MDX)" or "AI Blog Draft (MDX)" — match whichever
   name `list_workflows` actually returns):
   `input: { title, keyword, pageType?, intent?, location?, outlineHints?, mode?, targetUrl? }`
   — pull `keyword`/`intent` from the brief and pass the **Page type** that
   `get_content_opportunities` prints for the gap (Spider 1.0.10+): `blog`
   (informational), `service` (a service you offer), `cost` (price ranges, what
   moves the price, a comparison table, honest caveats — a cost page is NOT a
   service page), `comparison` (options weighed on stated criteria), `location`
   (the service in one place). Pass the gap's `location` when it has one; pass the
   brief's must-cover points as `outlineHints` (one per line). For an **improve
   existing page** gap pass `mode: "improve"` and `targetUrl` — the writer
   rewrites that page in place instead of drafting a competing one. Older Spiders
   know only `blog`/`service`. It returns an on-brand MDX file. This is
   an **action** (AI + cloud credits) — name that, run only on the user's
   go-ahead, poll `get_workflow_run`, and hand back the draft. Skip gracefully if
   unlicensed / no AI model, and deliver the brief alone.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode adds:** step 6.5 (live demand). Everything else stays Spider-led.

**Platform-only floor** (no Spider): `digispot_content_opportunities` replaces
`get_content_opportunities` for gaps/clusters (cloud audit data); cached
`digispot_gsc_analytics` replaces the GSC import cross-check (labeled "as of
last sync"); step 4b's free estimate becomes `digispot_lookup_keyword_pulse
{ keyword, market }`, one keyword per call; step 6.5 works unchanged. Check
`digispot_articles_list { projectId, keyword }` so you don't plan a page that is
already drafted. AI-answer demand: `digispot_mentions_top_pages { projectId }`
(your most-cited pages) and `digispot_mentions_timeseries { projectId, dateFrom,
dateTo }` (answers gained and lost; take both dates from the points that
`digispot_mentions_timeline { projectId }` returns). Lost: the `list_pages` thin-content
targeting (step 4's expand-or-merge list) — derive merge candidates from
`digispot_audit_issues` duplicate/thin-content issue types instead, and say the
targeting is issue-based, not attribute-based. For drafting, see
`/digispot:seo-create-content`'s Platform notes.

## Output template

```
# Content Strategy — <project> — crawl <date>

## Topical authority map (pillars → clusters)
- Pillar: <topic> — existing: <urls> — gaps: <titles>
…

## Cannibalization to resolve
- "<keyword>": <urlA> vs <urlB> → <merge | differentiate | canonicalize A→B>

## Content roadmap (ranked)
### Write now
**<Working title>**  ·  intent: <informational/commercial>  ·  ~<imp>/mo
- Why: <one line>
- Target keywords: <list>
- Outline (H2s): <list>
- Interlink with: <existing urls>  (and from them, anchor "<text>")
### Next / Later: <titles>

## Verify after shipping: publish → re-crawl → /digispot:seo-progress-report

[handoff] from: /digispot:seo-content-strategy · next: /digispot:seo-create-content · chain: <name or —> ·
          pages: <"Interlink with" urls> · queries: <Write-now target keywords> · note: <Write-now working title>
```

## Worked example

> User: `/digispot:seo-content-strategy`

1. Scope + crawl confirmed.
2. `get_content_opportunities {section:"gaps",priority:"high"}` → gap: "How <service>
   works, explained" — extends the overview page, target "<service> process".
3. `section:"clusters"` → the "How it works" pillar is thin (only 1 page).
4. `section:"cannibalization"` → two pages both target "<service>" → recommend
   merging the weaker into the stronger with a 301.
5. GSC: "<service> process" shows 1,800 imp with no ranking page → strong
   Write-now.
6. Brief for the new page: intent informational, step-by-step H2s, an FAQ block,
   interlink to the overview + services + the new pricing page.
