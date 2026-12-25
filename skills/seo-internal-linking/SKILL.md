---
name: seo-internal-linking
description: Fix internal link architecture — surface orphan pages (no internal links pointing to them), too-deep pages, and weak anchors, then output an exact internal-link plan (source → target, anchor text) from the site graph. Use to spread link equity, rescue orphans, or strengthen a target page. For external backlinks or content gaps use other skills.
trigger: /digispot:seo-internal-linking
---

# /digispot:seo-internal-linking

Internal links are the cheapest ranking lever you fully control. This skill
reads the site graph, finds pages that are orphaned / buried / under-linked, and
produces a precise `source → target` link plan with anchor text.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope + crawl.

> **Requires the Spider.** The site graph and link-insight engine are local-app
> capabilities; the Platform has no equivalent yet. In platform-only mode
> (FOUNDATIONS §0.5), say exactly that, point the user to the Spider app
> (https://digispot.ai/products/digispot-ai-seo-spider), and stop — do
> not improvise a link plan from issue lists.

## When to use

- Pages aren't getting crawled/ranked because nothing links to them.
- You just published new pages and need to wire them into the site.
- You want to push equity toward a money/target page.

Reach for a sibling instead when: the need is *new content* →
`/digispot:seo-content-strategy`; the page just needs a rank push and links are only one
part → `/digispot:seo-striking-distance` (which also calls link insights).

## Procedure

1. **Scope + crawl** (FOUNDATIONS §1–2).
2. **Read the structure:** `get_site_graph { crawlId }` — page/link counts,
   crawl depth, orphan pages, indexability. This frames the problem. For the
   exact actionable lists behind those counts, pull `list_pages` directly:
   `{ orphanPage:true }` (the orphans to rescue) and
   `{ sortBy:"linkDepth", sortOrder:"desc" }` (the most-buried pages first) —
   add `{ sortBy:"inboundLinkCount", sortOrder:"asc" }` to rank the least-linked first.
3. **Get linking suggestions by failure reason:**
   - `get_link_insights { section:"suggestions", reason:"orphan" }` — pages with
     no inbound internal links.
   - `{ reason:"low-inbound" }` — under-linked pages.
   - `{ reason:"deep" }` — buried >3 clicks from home.
   Each suggestion includes relevance, confidence, shared keywords, and a
   suggested anchor.
4. **Identify the hubs:** `get_link_insights { section:"hubs" }` — your
   authority pages. Prefer adding links *from* hubs to lift targets fastest.
5. **Check anchor health:** `get_link_insights { section:"anchors" }` — avoid
   over-optimized exact-match repetition; diversify anchors.
5b. **Find the right source pages by topic, not by guess.** For each target,
   `search_skeleton { q: "<target's topic words>" }` returns the pages whose
   titles and H2/H3 headings already discuss it — those are natural link sources.
   `get_topic_skeleton { topicKey }` (key from `get_knowledge_graph`) shows the
   whole topic's outlines and whether the pillar links out to its spokes; read
   `get_page_outline { pageId }` on a source page to see its existing links and
   the heading where the new link belongs, so the plan names the section.
6. **Prioritize targets by value.** If GSC is connected, weight targets by
   `get_high_traffic_at_risk` / striking-distance pages so links flow to pages
   that convert demand, not random orphans.
7. **Output the link plan** — concrete `source URL → target URL`, exact anchor,
   and where on the source page the link belongs.

## Output template

```
# Internal Linking Plan — <project> — crawl <date>
Pages: <n> · orphans: <n> · pages >3 clicks deep: <n> · hub pages: <list>

## Rescue orphans (no inbound links)
- <target url>  ← from <source url>, anchor "<text>", in <section/paragraph>

## Strengthen priority targets (traffic-weighted)
- <target url> (<clicks>/mo, pos <x>)  ← from <hub url>, anchor "<text>"
  ← from <url>, anchor "<text>"   (diversified anchors)

## Reduce depth
- <deep url> (depth <n>)  ← add link from <shallow url> anchor "<text>"

## Anchor cleanup
- <url>: <N> exact-match "<anchor>" inbound → vary to "<a>", "<b>"

## Verify after shipping: re-crawl → /digispot:seo-progress-report (orphans should drop)

[handoff] from: /digispot:seo-internal-linking · next: /digispot:seo-progress-report · chain: <name or —> ·
          pages: <target urls above> · queries: — · note: run after the links ship and a newer crawl exists
```

## Worked example

> User: `/digispot:seo-internal-linking`

1. Scope + crawl confirmed.
2. `get_site_graph` → 64 pages, 5 orphans, 9 pages deeper than 3 clicks.
3. `get_link_insights {section:"suggestions",reason:"orphan"}` → the new
   "how it works" page has 0 inbound; suggested anchor "how <service> works",
   confidence 0.9, from the overview page.
4. `section:"hubs"` → the services page is the top hub (28 inbound).
5. Plan: link the new page ← overview (anchor "how <service> works") and ←
   services hub (anchor "<service> process"); pull the pricing page from depth 4
   to 2 by linking it from the services hub.
