# SEO MCP details

Second part of `seo-mcp-foundations.md` (§ numbers refer to that file). Read only the
section you need.

## Workflows (actions that PRODUCE, not just read)

Beyond the read tools above, the MCP exposes **workflows** — curated multi-step
recipes that *do* things a single read can't: rewrite a title with AI, draft a
blog post, compare your page against a competitor's, pull a backlink profile,
build a combined GSC+GA4 report. Three tools drive them:

| Need | Tool |
|---|---|
| See the recipes available for this project (+ their inputs) | `list_workflows` |
| One recipe's full input contract (allowed values + their meaning, formats, defaults) | `list_workflows { workflowId }` |
| Start a recipe | `run_workflow { workflowId, input }` → returns a `runId` |
| Generate one image with typed options + inline preview (Spider 1.0.10+) | `generate_image { brief, profile?, style?, titleSide?, … }` — see `/digispot:seo-create-image` |
| Get a run's status + result | `get_workflow_run { runId }` |
| Recent runs for this project (status, outcome, failure reason) — find a run you lost the id of | `list_workflow_runs { status?, limit? }` |
| Reference images the owner uploaded (ids for `referenceImage: "library:<id>"`) | `list_image_references { purpose?: person\|product\|style\|logo }` |
| Pull a generated image to a local file (Spider 1.0.8+) | `download_workflow_image { runId, stepKey?, format?, variant? }` → absolute path you can copy into the site repo; `variant: "raw"` = the cover without its composited title (1.0.10+) |

**The pattern (always these four steps):**

1. `list_workflows` → find the recipe by its **name** (e.g. "Competitor Page
   Comparison"), read its `id` and its declared inputs. Before passing any
   `select` input, read `list_workflows { workflowId }` (1.0.10+): it lists the
   exact allowed values and what each means. Pass values **verbatim** — a value
   that is not listed rejects the run with the valid list, and a key the recipe
   does not declare is ignored and reported back in an `IGNORED` line (never
   claim an ignored option took effect).
2. `run_workflow { workflowId: <that id>, input: { …the recipe's inputs } }`
   → returns `{ runId }`. **`projectId` is injected automatically — never pass it.**
   Inputs with a declared default (e.g. the page-draft recipe's `pageType`) may be
   omitted — the server fills them; pass a value only to override. One exception:
   Page Writer improve runs (rule 4 below).
3. Poll `get_workflow_run { runId }` until it's `completed` (like
   `start_crawl` → `wait_for_crawl`). Tell the user "running <recipe>…" while you wait.
4. Read the result (the terminal step's deliverable) and fold it into your output.

**HARD RULE — never hardcode a recipe id.** Recipe ids are per-project and change
between installs; resolve the id from `list_workflows` by matching the recipe
**name**, every run. (Same discipline as never hardcoding a crawlId/projectId.)

**Recipe → job (match by name):**

| Recipe | Inputs you supply | Produces |
|---|---|---|
| AI SEO Page Review | `url` | AI section-by-section review (content/AEO/schema/CWV/indexability) |
| Title & Meta Refresh | `url` | AI-written title + meta, keyword-informed |
| Heading Structure Cleanup | `url` | A clean H1–H6 outline |
| Competitor Page Comparison | `urlA`, `urlB`, `fetchBacklinks?` | Point-by-point verdict + beat-them plan + backlink gap |
| AI - Page Writer (MDX) *(renamed in Spider 1.0.4; older installs may still show "AI Page Draft (MDX)" or "AI Blog Draft (MDX)" — match whichever `list_workflows` returns)* | `title`, `keyword`, `pageType?` (`blog`\|`service`\|`cost`\|`comparison`\|`location`, default `blog`; Spider 1.0.9 and older: `blog`\|`service`), `intent?`, `location?`, `outlineHints?` (must-cover points, one per line), `mode?` (`new`\|`improve`, 1.0.10+) + `targetUrl?` (the page to rewrite in place) | An on-brand MDX draft grounded in the site's knowledge graph (no repeated sections, links up to the topic's main page) plus a list of existing pages that should link to it — `blog` article (length by `length`); `service` 900–1300 words; `cost` 1000–1600 with price ranges and caveats; `comparison` 1200–2000; `location` 800–1200; `improve` keeps the page's URL, facts and ranking searches |
| AI - Image Studio *(1.0.10+: prefer the typed `generate_image` tool; see `/digispot:seo-create-image`)* | `brief`, `profile?` (`people-scene`\|`product-shot`\|`blog-cover`), `style?` (`photorealistic`\|`illustration`\|`flat-vector`\|`minimal`\|`3d-render`), `referenceImage?` (`library:<id>`), `coverTitle?`, `coverDescription?`, `imageNote?`, `aspectRatio?`; 1.0.10+: `titleSide?`, `palette?`, `outputSize?`, `scrim?`, `textColor?`, `fontFamily?` | One rendered image (cover / working scene / product shot) with alt text; covers get the exact title composited in brand colors in measured empty space |
| Project Backlink Profile | *(none)* | Referring domains, dofollow, authority |
| Striking-Distance Keywords → CSV | *(none)* | Position-≤20 queries, prioritized CSV |
| High-Traffic Pages at Risk → CSV | *(none)* | Traffic-weighted fix list, CSV |
| Quick Wins to Spreadsheet | `crawlId` | Prioritized quick-wins CSV |
| Traffic & Engagement Report (GSC + GA4) | *(none)* | Combined traffic + engagement report |
| Search & AI Visibility Report *(1.0.10+)* | `checkRankings?`, `checkAiVisibility?` (both default off = free, stored data) | Tracked-keyword rankings (striking distance, movers, outside top 10) + AI-answer mentions and share of voice, CSV of rankings |

**Page Writer rules (any skill that drafts or rewrites a page).**
1. Call `check_keyword { keyword }` first (free). `mode: "new"` only for `no_page`;
   `has_page`/`related_page` → `mode: "improve"` + the `targetUrl` from its
   `page_writer_prefill`; `unknown` → don't draft, ask for a crawl.
2. For improve, read its "What this page already ranks for" section. The run keeps
   the page's winning search in title/H1 — never retarget a page off it. If risk is
   high (the target is a smaller search), propose a new section on the page instead.
3. A duplicate stop from the writer (`get_workflow_run` explains it) is expected,
   not a failure: switch to the improve input it returns.
4. **Improve runs need a real `pageType`.** `check_keyword`'s prefill says `auto`, and
   when the Spider can't tell what kind of page the target is (common for feature and
   product pages) the run stops before spending anything. Set `blog`, `service`,
   `cost`, `comparison` or `location` yourself when it is obvious, else ask the user.
5. The writer spends AI credits/keys — confirm with the user first.

**Diagnose-vs-produce — the consent rule.** Reads are free to run. A workflow that
*generates or spends* (any AI draft/rewrite, or a recipe that uses cloud credits
like backlinks/keyword data) is an **action**: name what it will do and that it
consumes AI/cloud credits, then run it only on the user's go-ahead. This extends
the "diagnose + propose, never silently edit" principle to "never silently spend."
Workflows need a paid plan and an AI model connected (for the AI recipes); if a run
comes back not-licensed or no-model, say so and fall back to the read-only path.

---

## Competitors (tracked rivals — Spider 1.0.9+)
| Need | Tool |
|---|---|
| Start tracking a rival domain and profile it in the same call | `add_competitor { url, name? }` |
| Which rivals are tracked, and their ids | `list_competitors` |
| Rivals Google shows for the project's money searches, to propose before adding one | `get_competitor_suggestions` — free, reads the last "Find Competitors" run |
| One rival: size, sections, topics, AI readiness — and standing / backlinks / timeline | `get_competitor { competitor, section? }` |
| You vs every rival on the industry taxonomy (topic gaps, moats, unverifiable rivals) | `get_competitor_comparison` |
| The URL-section gap, one section's missing pages, or the keyword gap | `get_competitor_gaps { section?, competitor?, sectionKey? }` |
| Rival's page vs your page, point-by-point (+ backlink gap) | workflow **Competitor Page Comparison** (§4 Workflows) |
| Your own off-page authority | `get_backlinks` |

**Every competitor tool above is a free, read-only local read.** `add_competitor` reads
the rival's sitemaps — no crawl, no AI, no cloud credits — and the rest read what the app
has already measured. Start with `list_competitors`; don't ask the user for a domain the
project already tracks.

**No competitor tool spends credits, and none re-profiles a site.** Market standing and rival
backlinks are bought in the app's **Competitors** tab (the tools return its `ui_url`); the
read tools show that data only once the user has bought it. There is no `refresh`
parameter anywhere in this family — that is deliberate, not an oversight.

Rules the data will punish you for ignoring:
- **Two bases, never compared.** `list_competitors` / `get_competitor` lead with a "You" block:
  the provider's estimate for your own site (the only figure comparable with rivals) plus
  Search Console context (clicks, queries, top-10). The per-rival "vs you" verdict is estimate
  vs estimate; "too thin to compare" means no verdict. Never compare or divide a Search
  Console figure against an estimate.
- **Keyword-gap rows carry `you:`** (missing / appears + your all-market Search Console
  position, not comparable with theirs): the provider total overstates the real gap, so use
  the printed summary.
- **`blocked` / `unreachable` / `no-sitemap` mean UNVERIFIABLE, not small.** A rival whose
  WAF refused the read has unknown size; never rank it below one that answered.
- **Unmeasured is never zero.** A standing or backlink column that was never bought, a
  section neither side mined, a drill-down marked not measurable — all mean *unknown*.
  Say so. Never report an unbought lookup as "no backlinks" or "no visibility", and never
  read an empty missing-pages list on an unmeasurable section as full coverage.
- **Your OWN side can fail too.** `get_competitor_comparison` reports whether your site
  profiled successfully — if it did not, never say you cover zero topics; nothing was read.
- **Counts are self-declared and directional.** A sitemap lists what the rival chose to
  publish, not what Google indexed — compare shape and coverage, never exact totals.
- **Tier-capped.** Lower plans track one competitor, and timeline/keyword-gap need higher
  tiers; a cap or plan-gate reply is the answer for this session — relay it, don't retry.
- **Never a bare "add".** Confirm the domain with the user first: tracking is visible in
  the app and counts against the cap.

---

## Reading GA4 like a consultant (not a reporter)

`get_ga4_sections` gives audience, geography, channels, and landing behaviour.
A reporter says "your top country is the US." A consultant asks **"is that
traffic worth anything to THIS business?"** Traffic only counts if it can convert.
Always judge the numbers against **business context** — ask for it if you don't
have it: *what/where does this business serve, and who is the customer?*

**First, establish the business's target market.** Infer it from signals you
already have (the domain's ccTLD/`.in`, the site's address/phone, GSC's top
country, service-area pages, currency) and **confirm it with the user** — don't
assume. A dentist in Chennai, a national Indian SaaS, and a global dev tool have
completely different "good geography."

**Then apply the relevance lens to each GA4 section:**

- **Geography (`countries`).** Match the traffic's location to the serving area.
  A **Chennai** clinic whose sessions are 60% **US** does not have a traffic
  win — it has a **relevance problem**: those visitors can't become patients, so
  they inflate sessions while bounce is high and key events (GA4's name for
  conversions) are ~0. Say so
  plainly: *"US is your #1 country by sessions but you serve Chennai — that
  traffic won't convert. The real signal is your India/Tamil Nadu share; grow
  that."* Cross-check with **bounce/engaged-time on those geos** (in landing
  pages) — mismatched geo usually shows junk engagement. Flag likely causes:
  wrong-intent keywords, scraper/bot referral, an off-target backlink, or content
  that reads globally when the business is local. For a local business,
  **recommend local SEO** (Google Business Profile, city+service pages, local
  schema, NAP consistency) over chasing more national/global impressions.
  *Exception:* if the business is deliberately global (SaaS, publisher,
  e-commerce that ships worldwide), foreign traffic IS the market — don't
  misread reach as noise. The lens is relevance, not "local always wins."

- **Channels (`channels` + `channelTrend`).** Don't just list the mix — read
  the **health** of it. Heavy **Direct** can mean brand strength *or* untagged
  campaigns/bad attribution. Thin **Organic Search** on a site that's spent on
  SEO is an underperformance flag. Rising **Organic** in `channelTrend` is the
  single best proof SEO is working — lead with it in a progress report. Near-zero
  Organic while Paid carries the site = fragile, one budget cut from silence.

- **Landing pages (`landing`).** High **sessions + high bounce + low engaged
  time** = attracting the wrong visitor or a poor match to intent (fix the page
  or the query it ranks for, don't celebrate the sessions). Low sessions + strong
  engagement = a page that deserves more visibility (internal links, refresh,
  promote). This is where GA4 behaviour tells you which GSC rankings are
  *actually* valuable.

- **Engagement rate.** Prefer the **native GA4** rate when present (the tool flags
  it); the 1−bounce estimate is a fallback. A high engagement rate on low-relevance
  geo traffic is contradictory — trust the geo/relevance read over a flattering
  average.

**Explain shifts before alarming the user.** If clicks/sessions dipped in a
window, call `get_google_search_incidents` for it. Blame a Google **core/spam
update** only when the dip **began during or after** the update and is spread across
many pages. A dip that began earlier, or that sits on a few pages or one folder, is a
change on the site: check those pages for noindex, redirects and removals. If the
user wants the cause of a real fall, run `/digispot:seo-traffic-drop`.

**Bottom line:** never report a GA4 number without its "so what for this
business." Sessions, top country, and channel mix are inputs — the deliverable
is *whether that traffic can convert and what to do about it.*

**Shortcut — `get_google_opportunities` already fuses all four layers per URL.**
It ranks pages by audit × search × GA4 behaviour and emits the verdict for you:
`ranks-but-bounces` (real sessions but high bounce → fix the PAGE, not the
ranking), `hidden-gem` (strong engagement but under-shown → grow visibility),
plus a site traffic-geography note for the relevance lens. Lead with this tool
for "what should I fix next" — then use `get_ga4_sections` when you need the
fuller geography/channel/landing detail behind it.
