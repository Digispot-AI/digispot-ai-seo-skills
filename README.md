# Digispot SEO for Claude Code

An SEO agent for your website, with 11 skills behind it. Ask for anything in plain
English. The agent works out the goal, pulls real data from
[Digispot AI](https://digispot.ai), runs the right skills in order, and hands you
fixes you can paste: titles, meta, JSON-LD, redirect maps, internal links, drafts.

```bash
curl -fsSL https://raw.githubusercontent.com/digispot-ai/digispot-ai-seo-skills/main/install.sh | bash
```

Then restart Claude Code and ask:

- "What should I fix first on my site?"
- "Traffic dropped after our redesign. Find out why."
- "Do we show up in ChatGPT?"

It works with **two** Digispot servers and adapts to whichever you have: the
**Spider** desktop app (deep local crawls, live GSC/GA4, site graph, workflows) and
the **Platform** cloud (audit history, live keyword volumes, backlinks, AI drafts).
Either alone works; together is best.

> **Get the app → [digispot.ai/products/digispot-ai-seo-spider](https://digispot.ai/products/digispot-ai-seo-spider)** ·
> **or a Platform token →** app.digispot.ai/settings/connected-apps/mcp

## How it works

```
Your request → the agent → understands the goal
                         → checks what is connected and what data exists
                         → plans, runs skills or tools, changes the plan if the data disagrees
                         → asks you only for credits, choices, or fixes to ship
                         → findings, fixes, one next step
```

There are two ways in, with the same behaviour:

| | |
|---|---|
| **Any chat** | Just ask. SEO requests go to the `/digispot:seo` front door automatically. |
| **A session only about SEO** | `claude --agent digispot:digispot-seo` |

Nothing is tied to an industry: it works the same for a store, a SaaS site, a local
business, a publisher or a docs site.

## The two servers

Mode is detected once per session — see
[`_shared/seo-mcp-foundations.md`](_shared/seo-mcp-foundations.md) §0.5:

| | Spider (desktop app) | Platform (cloud, `digispot_*` tools) |
|---|---|---|
| Brings | Deep local crawls, live GSC/GA4, site graph, device parity, workflows | Cloud audit history, live keyword volumes, backlink intel, CrUX/PageSpeed on any URL, AI drafts |
| Cost | Free reads | Free reads + a few **credit-metered** tools |
| Alone? | ✅ Full classic experience | ✅ 9 of 11 skills run cloud-only; `/digispot:seo-internal-linking` and `/digispot:seo-create-image` need the Spider |

**Three modes:** *dual* (Spider leads, Platform upgrades slot in), *spider-only*,
*platform-only*. Skills degrade honestly — when a capability doesn't exist on the
connected server, they say so rather than improvising a substitute.

**Never mixed:** a Spider crawl and a Platform cloud audit are different data
stores with different IDs. Skills label every number with its source and never
merge them into one timeline.

## Credits — you are always asked first

Platform tools are mostly free reads, but the ones below spend real credits,
drawn from two separate pools — **DATA** (keyword, SERP, backlink and AI-mentions
lookups) and **AI** (drafts, summaries, images):

| Tool | Cost |
|---|---|
| `digispot_keyword_lookup`, `digispot_related_keywords` | 1 DATA each — charged even on a cache hit |
| `digispot_backlinks_anchors`, `digispot_backlinks_competitors` | 1 DATA, only on a fresh fetch; cached reads are free |
| `digispot_mentions_lookup`, `digispot_mentions_compare`, `digispot_mentions_timeseries_summary`, `digispot_mentions_top_pages_refresh` | Variable DATA, only on a fresh fetch; 24h cache hits are free |
| `digispot_mentions_competitors` (turning a rival's tracking **on**) | The call is free, but each tracked rival then uses DATA credits on every scheduled check |
| `digispot_content_generate` | 12 AI (×3 on an advanced model) |
| `digispot_run_audit` | 1 site audit + crawlBudget × page audits (not pooled), plus add-ons that are on by default: content opportunities = 3 AI per topic cluster found (×3 on an advanced model), backlinks = 2 DATA on the domain's first fetch each billing period |
| `digispot_create_project` | 1 project slot (not pooled) |

Before any of them, a skill will:

1. Check the relevant pool's balance (`digispot_usage_limits`, free).
2. Ask once **with real numbers** — *"validating 12 keywords = 12 DATA credits,
   you have 508 — go?"* — batched, never one prompt per call.
3. Quote variable costs precisely: a cloud audit is `1 site + crawlBudget × page`,
   read from your actual config before asking, plus the AI and DATA its add-ons
   use (content opportunities, backlinks).

Free tools never prompt. A running cloud audit can be cancelled for a refund of
unused credits. Full rules: [`_shared/seo-mcp-foundations.md`](_shared/seo-mcp-foundations.md) §0.6.

## Requirements

- **At least one of:**
  - The **Digispot AI Spider** desktop app
    ([download](https://digispot.ai/products/digispot-ai-seo-spider)) — the
    `digispot-spider` MCP server, bound to one project per repo in `.mcp.json`.
  - The **Digispot Platform** MCP — an `mcp_` token from
    app.digispot.ai/settings/connected-apps/mcp. The installer asks for it.
- [Claude Code](https://claude.com/claude-code).
- For traffic-weighted ranking: Google Search Console / GA4 connected in
  Digispot. Without it the skills still work, ranking by severity × ease.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/digispot-ai/digispot-ai-seo-skills/main/install.sh | bash
```

The script installs the `digispot` plugin, asks for your Platform key (press Enter to
skip), and removes the skills that older versions copied into `~/.claude/skills`.
Re-run it any time to update.

Prefer Claude Code's own commands? This does the same, and asks for the key in the
plugin's settings:

```
/plugin marketplace add digispot-ai/digispot-ai-seo-skills
/plugin install digispot@digispot-ai
```

**Connect your data**

| Server | How |
|---|---|
| **Platform** | Create a key at [app.digispot.ai](https://app.digispot.ai/settings/connected-apps/mcp). Paste it when the installer asks, or later with `/plugin configure digispot@digispot-ai`. Claude Code keeps it in its credential store. |
| **Spider** | Open your project in the app, choose **Connect AI agent**, and run what it shows in your site's folder. |

Without a key, Claude Code lists the Platform server as failed. That is harmless if you
only use the Spider.

**Using other AI tools in the same repo?** `./install.sh --project ~/code/my-site`, from
a clone, adds a short marked block to that repo's `AGENTS.md`. Your own text is kept.

<details>
<summary>Working on the plugin itself</summary>

```bash
git clone https://github.com/digispot-ai/digispot-ai-seo-skills
cd digispot-ai-seo-skills
./install.sh --no-key                   # installs the plugin from your clone
claude plugin validate .
```

Raise `version` in `.claude-plugin/plugin.json` for every release, or users won't get
the update.
</details>

## The skills

You never need these names; the agent picks them. They are here if you want to call one.

| Skill | Use it when you want to… |
|---|---|
| **`/digispot:seo`** | The front door: any goal, in any words. |
| **`/digispot:seo-audit`** | Run a full, graded audit and get a ranked fix plan. The entry point. Covers technical, duplicates/canonical, schema/AEO, mobile parity, indexation as audit dimensions. |
| **`/digispot:seo-quick-wins`** | Find the highest-impact, lowest-effort fixes to ship *this week*. |
| **`/digispot:seo-striking-distance`** | Turn position-4–20 rankings + high-traffic-at-risk pages into a rank-gain plan. The biggest growth lever. |
| **`/digispot:seo-content-strategy`** | Find content gaps, build a topic-cluster / topical-authority map, and kill keyword cannibalization. Checks demand with free keyword estimates, then live volumes when the Platform is connected. |
| **`/digispot:seo-create-content`** | Turn a chosen gap or keyword into a publish-ready page draft with an on-brand cover image, grounded in the owner's Knowledge base when the Spider is connected. |
| **`/digispot:seo-create-image`** | Generate or edit one on-brand image (blog cover with a readable title, working scene with the owner's real people, or product shot) with exact title side, colors and size, then review it before handing it over. *(Spider required.)* |
| **`/digispot:seo-internal-linking`** | Fix orphans, deep pages, and weak anchors — get an exact internal-link plan from the site graph. *(Spider required.)* |
| **`/digispot:seo-competitor`** | Compare your page head-to-head against a competitor's ranking page — point-by-point gaps + a prioritized plan to beat them, including the backlink gap and free field/lab speed data on *their* URL. Can also start tracking a rival domain in the Spider. |
| **`/digispot:seo-traffic-drop`** | Find out why traffic or rankings fell: tracking, Google, the site, or demand. |
| **`/digispot:seo-ai-visibility`** | See whether ChatGPT and Google's AI answers mention you, who they mention instead, and what to change. |
| **`/digispot:seo-progress-report`** | Compare audits + GSC/GA4 trends to prove which fixes worked and what regressed. |

All of them share one operating procedure: [`_shared/seo-mcp-foundations.md`](_shared/seo-mcp-foundations.md).
Several skills
can also **run workflows** — curated recipes that *produce* things (AI title/meta and blog
drafts, a competitor comparison, a backlink profile, a combined GSC+GA4 report) — not just
read audit data. These are actions: a skill names what a workflow will do (and that it uses
AI / cloud credits) and runs it only on your go-ahead. With the Platform connected, the
cloud equivalents (AI content generation, keyword research, backlink intelligence) are
available too — same consent discipline.

## Recommended engagement flow

```
1. /digispot:seo-audit            → graded baseline + ranked fix plan
2. /digispot:seo-quick-wins       → ship the cheap high-ROI fixes first
3. /digispot:seo-striking-distance→ chase the near-page-1 traffic
4. /digispot:seo-competitor       → when a rival outranks a page, see why + how to beat them
5. /digispot:seo-content-strategy → plan the content that builds authority
6. /digispot:seo-create-content   → draft the top-priority page from that plan
7. /digispot:seo-internal-linking → wire the new + orphaned pages in
   …ship fixes…
8. /digispot:seo-progress-report  → re-audit, prove the gains, find regressions → loop
```

Multi-step asks run as a **chain**, with no slash commands: "fix my SEO" checks for a
traffic drop, audits the site, waits for you to ship the first fixes, then proves what
worked. It stops for credits, for choices only you can make, and for work you have to ship.

## Design notes

- **An agent in your chat, not in the background** — a background agent can't ask you
  anything, so it couldn't get your yes before spending credits.
- **11 focused skills, not 20** — granular sub-areas (duplicates, schema, mobile,
  sitemap) overlap in the router, so they live as *dimensions inside `/digispot:seo-audit`*.
  Competitor comparison earns its own skill because it takes a different input
  (a rival URL) and produces a different deliverable (a beat-them plan).
- **Diagnose + propose by default** — skills never edit your site repo unless you
  say "apply". Anything that *generates or spends* (AI drafts, credit-metered
  lookups) is named as an action and runs only on your go-ahead — never silently.
- **Never silently spend** — credit costs are checked and quoted with real
  numbers before the ask, batched into one consent, never one prompt per call.
- **Capability-probed, not assumed** — one skill set adapts to whichever servers
  are connected; no duplicate "cloud" variants to choose between. When something
  genuinely isn't available, the skill says so instead of faking it.
- **Portable** — no hardcoded project, crawl, or recipe IDs, no vertical
  assumptions; everything is resolved at runtime, so the same skills work across
  every site.

**What still needs the Spider**: competitor-domain tracking, rank tracking, image
generation, and internal-link planning. Keyword estimates are free on either
server; exact live volumes need the Platform (`digispot_keyword_lookup` —
credit-metered, always consented).

> **Server names:** the Spider registers as `digispot-spider` and the Platform as
> `digispot-seo`. Spiders older than 1.0.10 used `digispot-seo` themselves — if your
> `.mcp.json` has a `digispot-seo` entry that launches the Spider app, replace it
> with the config shown in the current app.

## License

Licensed under the [Apache License 2.0](LICENSE). "Digispot" and "Digispot AI
Spider" are trademarks of Digispot AI; the license grant does not include
trademark rights (see [`NOTICE`](NOTICE)).
