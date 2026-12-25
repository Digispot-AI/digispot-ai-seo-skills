---
name: seo-create-content
description: Use when the user asks for a page, blog post, article, landing page or draft to be written for their website ("write a blog post targeting X", "draft the page for X"), with or without a cover image. Load it before writing any copy - it checks whether an existing page already ranks for the topic and grounds the draft in the owner's facts. For deciding what to write use seo-content-strategy; for fixing existing pages use seo-audit.
trigger: /digispot:seo-create-content
---

# /digispot:seo-create-content

Create, don't just diagnose: draft a new page (MDX) for a chosen content gap or
keyword and generate its on-brand cover image, using the project's own workflow
engine so results land inside Spider for review.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope + crawl.
**Then read the whole of `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-details.md`**: it holds the
Page Writer rules and the run order, and you need both before you choose a mode or quote a run.

## When to use

- A content gap or keyword target is already chosen and the user wants the page.
- "Write the page for X" / "draft this with an image".

Reach for a sibling instead when: still deciding WHAT to write →
`/digispot:seo-content-strategy`; improving an existing page's title/meta →
`/digispot:seo-striking-distance` or the Title & Meta Refresh recipe.

## Procedure

1. **Scope + crawl** (FOUNDATIONS §1–2). A completed crawl is not optional
   here: the Page Writer grounds internal links in crawl data. If the run
   result reports internal links unavailable (`internalLinkCount: 0` with a
   crawl notice), STOP and offer `start_crawl` before publishing anything —
   an orphan draft with zero internal links is not shippable.
2. **Setup preflight — the quality inputs live in the app UI.** Output quality
   tracks three owner-configured inputs. Check each BEFORE spending credits;
   when one is missing, tell the user exactly where in the Spider app to set
   it up, then ask whether to proceed degraded or wait:
   - **Knowledge base** — `get_knowledge { view: "context" }`. Empty → point
     the user to the app's **Knowledge** page (offerings, people/credentials,
     locations, policies, pricing). Without it the draft can only lean on
     crawl facts and may omit or invent business specifics.
   - **Reference images** — `list_image_references`. Empty → point the user to
     **Image Studio → Reference library** in the app (upload the real people,
     premises, products, logo). Only `referenceImage: "library:<id>"` is
     reliable; URL references are often NOT ingested. After every image run,
     read `usedReference` in the result — if `false`, say so plainly: the
     image shows representative people/scenes, not the owner's real ones.
   - **Brand guidelines / cover system** — before generating any cover, look
     at the site's existing covers. If a consistent cover template exists,
     match it (prefer a template/code-generated cover over free generation) —
     one "nice" off-template cover in a uniform set is a visual regression.
     If the app has brand guidelines configured, describe colors and mood in
     `imageNote` and pick `coverStyle` from its listed values only
     (`list_workflows { workflowId }`); if not, suggest setting them up in the
     app's brand/settings page. For exact hex colors, title side or pixel size,
     make the cover with `/digispot:seo-create-image`.
   If a preflight tool is not exposed by this MCP build, that's a version gap,
   not an error: name the missing capability, continue on the degraded path,
   and state what quality is lost.
3. **Ground in the business.** `get_knowledge { view: "context" }` — the draft
   must state the owner's real facts (offerings, locations, people, policies),
   never invented ones. If the target topic has no covering knowledge, say so
   and (only with owner-confirmed facts) capture it via `propose_knowledge`.
4. **Pick the target.** If not already given:
   `get_content_opportunities { section: "gaps", priority: "high" }` and/or
   `get_keywords { section: "opportunities" }` — prefer a gap in the "new" or
   "expand" lane with clear intent. Confirm the choice with the user before
   spending workflow credits.
   **Then call `check_keyword { keyword }` first** (free): use `mode: "new"` only when
   coverage is `no_page`; otherwise run the Page Writer with `mode: "improve"` and
   `targetUrl` (from its prefill). When coverage is `unknown`, do not draft — ask the
   user to re-check (a crawl). For improve, read check_keyword's "What this page
   already ranks for": never retarget a page off its winning search — if the target
   is smaller (risk high), propose a new section instead. A duplicate stop in step 7
   is expected: rerun with the improve input it returns. For a local business, a
   service, location or cost prefill already carries the business's primary place
   as `location`; keep it, and never write a phone number, address or review that is
   not in the business details or knowledge.
   **Then sharpen the brief with free reads.** `keyword_pulse { keyword }` gives
   a volume estimate, intent and the similar keywords to cover on the same page
   (pass up to 20 in `keywords` to choose between candidate primary keywords). If it
   answers for a different, closest keyword, that volume is not your keyword's — say
   the volume is unknown.
   Read what the site already says on the topic so the draft extends it rather
   than repeats it: `get_topic_skeleton { topicKey }` (key from
   `get_knowledge_graph`) for the topic's pages and outlines, and
   `get_page_outline { pageId }` for the pillar or the page you will link from;
   pass the must-cover points and the sections already owned elsewhere to the
   writer as `outlineHints`.
5. **Find the recipes.** `list_workflows` — the page recipe is
   "AI - Page Writer (MDX)"; standalone images use "AI - Image Studio".
6. **Reference images — match them to the topic via the Knowledge base.**
   `list_image_references` returns labeled references ("Dr. Priya — headshot",
   with a purpose label — person/product/logo/style; the label is for you, the
   recipe's image type decides how a reference is used). Don't pick "a person" — pick the RIGHT
   one: cross-reference the knowledge context from step 3 to find who or what
   this page is actually about (the doctor who leads the department being
   written about, the exact product/SKU, the branch being featured), then
   select the reference whose label matches. Pass its id as
   `referenceImage: "library:<id>"`.
   **Identity rule — never substitute:** if the knowledge names Dr. A but only
   Dr. B has a reference image, do NOT use Dr. B's face on Dr. A's topic —
   wrong-person attribution is worse than no person. Fall back to a non-person
   cover (product/style/brand-graphic) and tell the owner which reference
   photo to upload in Image Studio to unlock the authentic version. Same for
   products: the pictured item must be the item the page discusses.
7. **Run the draft.** `run_workflow` with the Page Writer recipe: keyword/title
   from step 3, outline points from the gap's brief, the gap's **Page type** and
   location as printed by `get_content_opportunities`, and the cover enabled. For
   an "improve existing page" gap pass `mode: "improve"` + `targetUrl` + an explicit
   `pageType` (`auto` often stops an improve run) instead of writing a second page
   (Spider 1.0.10+). To improve a crawled page ("improve this
   page"), that is all it takes: Spider resolves the page from `targetUrl` in its
   latest completed crawl, reads its open audit findings that a rewrite can fix
   (word count, title and meta length, headings, keyword use, internal links, image
   alt text, FAQ structure; for a local business also on-page local signals), and
   applies them automatically — pass no findings yourself. The result carries
   `auditFixReport`: each finding as `addressed` (verified on the new draft) or
   `check` (verify by hand). Include both lists in your hand-off and never call a
   `check` finding fixed. The result also lists existing pages that
   should link to the new page — include them in your hand-off. For a gap Google
   already shows on another page (its note says "Google already shows … for it at
   #N"), pass that page as `linkFrom` so it becomes the first link, with the
   keyword as link text. After the page is published, tell the owner to open it in
   Search Console URL Inspection and click "Request indexing" — Google offers no API
   for that on ordinary pages.
   Then `get_workflow_run` until it completes — report where the MDX + image
   landed (the run's artifacts, visible in Automations → run). The image's
   `imagePath` is app-internal and unreachable from outside: to place the cover
   in the site repo call `download_workflow_image { runId }` (Spider 1.0.8+;
   `format: png|jpeg` to convert) and use the absolute path it returns.
   Open the downloaded cover and review it the way `/digispot:seo-create-image` step 6
   does (title in empty space and readable, no stray text, the right colors).
   To redo only the cover, or for a cover with an exact title side, palette or
   pixel size, use `/digispot:seo-create-image`.
8. **Review pass.** Read the produced draft against the knowledge context from
   step 2: flag any claim not grounded in owner facts, thin sections vs the
   gap's outline, and missing internal links to the cluster's existing pages
   (`get_link_insights` suggestions for the new topic).

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Dual mode adds** (metered — §0.6): when `keyword_pulse`'s free estimate isn't
enough, validate the chosen target's demand with `digispot_keyword_lookup`, and pull
`digispot_related_keywords` to enrich the outline — one batched consent for
both.

**Platform-only floor** (no Spider): the draft engine becomes the Platform's:
1. Target selection from `digispot_content_opportunities` +
   `digispot_lookup_keyword_pulse { keyword, market }` (free estimate);
   `digispot_keyword_lookup` only if exact numbers are needed (consented). Then
   `digispot_articles_list { projectId, keyword }`: if a draft on this topic exists, offer to finish it
   (`digispot_article_detail`) instead of paying for a second one.
2. **Grounding without the Knowledge base** (a Spider-only store): ask the user
   for the business facts the draft needs (names, prices, credentials,
   locations) — the no-invented-facts guardrail applies with extra force, since
   there is no owner-approved fact source to check against. No reference-image
   step (Spider-only) — skip step 6 entirely.
3. Draft: `digispot_content_generate { projectId, topic, type, keywords,
   targetWordCount }` — costs 12 AI credits (2 planning + 10 draft), ×3 on an
   advanced text model (§0.6: quote it, go-ahead first; a failed plan
   auto-restores the planning credits — don't retry without asking). Poll `digispot_content_generate_status { requestId }`
   (free) until complete, then fetch via `digispot_article_detail`.
4. Same review pass, minus `get_link_insights` — suggest interlinks from the
   cluster pages named by `digispot_content_opportunities` instead.

## Output

- The chosen target + why (one line).
- Run id(s), where the draft + cover landed, and generation cost context.
- A short review: grounded-facts check, gaps vs outline, internal links to add.
- What the user should edit before publishing — never claim publish-ready
  without the owner reviewing facts.
- A closing `[handoff]` line (FOUNDATIONS §0.5): `next: /digispot:seo-internal-linking`
  (Spider) to wire the new page in, or `/digispot:seo-progress-report` once it's
  published and re-crawled; `pages:` the pages that should link to it;
  `queries:` its target keywords.

## Guardrails

- Workflow runs spend AI credits/tokens — always confirm before `run_workflow`,
  and never loop retries without asking.
- Facts come from the Knowledge base; the draft must not invent names, prices,
  credentials, or locations. YMYL topics (health, legal, finance) get a
  conservative, expert-review-required note.
- Identity integrity: a reference image of a person or product may only be
  used on pages ABOUT that person or product (knowledge-matched, step 6).
  When unsure who's pictured or who the page is about, generate without the
  reference and say why.
