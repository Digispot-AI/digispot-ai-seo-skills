---
name: seo-ai-visibility
description: Use when the user asks whether ChatGPT, Google AI Overviews or other AI assistants mention, cite or recommend their site, why a rival is named instead, or how to get into AI answers (AEO, GEO, LLM SEO). Shows mentions, share of voice, cited pages and the questions rivals win, then gives page-level changes. For Google rankings use seo-striking-distance; for a head-to-head on one page use seo-competitor.
trigger: /digispot:seo-ai-visibility
---

# /digispot:seo-ai-visibility

Answer three questions in order: **are we in the answers, who is instead, and what
do we change on which page.** The free stored data usually answers all three in about
10 calls: work on the top three questions and at most five pages, then answer.
Steps 1 to 4 are free reads. Do them all before you answer; an answer that offers to run
them isn't finished.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope.

## Procedure

1. **Scope** (FOUNDATIONS §1), then read everything stored in one call:
   `get_ai_visibility { section: "all" }`. Free. The parts you need:

   | Section | Gives you |
   |---|---|
   | `summary` | Check date, mentions per AI engine, share of voice against tracked rivals. The share covers all engines together, so never present it as a ChatGPT figure |
   | `mentions` | The questions the site is mentioned for |
   | `pages` | Its own pages that AI cites, with their audit score |
   | `gaps` | **Questions found in a rival's lookup but not in the site's top answers.** This is the work list. It doesn't say which AI engine the rival appeared in |
   | `tracked` | Questions the user follows, and whether logged page changes worked |

   Never checked → say "not checked yet", not "no mentions". Tell the user where to
   run the check (the returned `ui_url`) and that it costs up to 12 DATA credits per
   domain. Then go on to step 3 with the pages they already have.
2. **Give each gap a page.** Take the top three questions in `gaps`: the ones a rival
   the user named wins come first, then by volume. Get the site's pages once
   (`get_knowledge_graph`, or `list_pages`) and match from that list; don't search
   question by question.
   - **A page fits** → improve that page (step 4).
   - **No page fits** → new page: hand it to `/digispot:seo-create-content`.
   - **Off-topic for this business** → drop it.
3. **Check that AI can reach those pages**, and the ones already cited:
   - `get_url_inspection { url }` on each: is it in Google's index? A page that isn't
     can't be cited in AI Overviews, so this comes before any rewriting. If Google's
     record is older than the latest crawl and they disagree, say both and have the
     live page checked.
   - `get_site_analysis { crawlId, type: "robots" }`: is any AI crawler blocked?
   - `llms.txt` is optional: no engine promises to use it. Never list it above a page fix.
4. **Write the change for each page**, ready to paste. Read the page first
   (`get_page_outline`, then `get_page_section { section: "content" }`; nothing stored →
   the live page), so you don't add what it already says:
   - the question as a heading, and a direct answer of 40 to 60 words right under it;
   - one thing a rival's page lacks: the owner's own number, table, example or limit.
     Take it from the page, the user or Knowledge. Never invent it;
   - schema that matches the page (FOUNDATIONS §6), and an updated date only if the
     content really changed.
5. **Look off the site too.** AI answers lean on third-party sources. If the data
   shows them (Platform `sourcesDomain`), name the ones that fit the business. If it
   doesn't, say this wasn't measured.
6. **Set up the proof.** Suggest the two or three questions to track in the app's
   **AI Visibility** page, and when to check again. Checks run weeks apart; one or two
   mentions up or down is noise, so don't call it a trend.

## Platform modes (FOUNDATIONS §0.5–§0.6)

**Platform-only**, free reads first:
`digispot_mentions_timeline { projectId, days: 90 }` (trend per engine) →
`digispot_mentions_top_pages { projectId }` (cited pages; also lists other sites'
pages, so separate yours) → `digispot_mentions_timeseries { projectId, dateFrom,
dateTo }` with both dates from the timeline's points (questions gained and lost) →
`digispot_mentions_competitors { projectId }` (tracked rivals).

The Platform tracks whole domains, not chosen questions, and only weekly. Want a monthly
check, or a fixed list of questions? Offer to rerun the lookup when they ask.

Paid, one ask with the balance from `digispot_usage_limits` (§0.6):

| Need | Tool |
|---|---|
| You against every tracked rival, one charge. Only if `digispot_mentions_competitors` lists some | `digispot_mentions_compare { projectId }` |
| The actual questions, answers and sources for one domain. On a rival's domain, the questions whose answers don't name or cite the user's site are the gaps | `digispot_mentions_lookup { domain }` |

**Dual:** if the Spider has a stored check, it is enough; skip the Platform reads. The
two count different samples, so never add or compare them (§0.5). Its `gaps` already
hold the questions rivals win: offer a paid lookup only for something it lacks, such as
the outside sources AI cites.

## Output template

```
# AI visibility — <site>
Checked <date> · <engines> · <country>, <language>

**<One-sentence answer to what they asked, naming the engine they asked about.>**

| | You | <rival> | <rival> |
| Share of AI mentions | | | |
| ChatGPT / Google mentions | <n> / <n> | <or "not measured"> | |

<In a hurry, or for a report: two or three sentences they can paste, here at the top.>

## Questions rivals win  (question · who · volume · your page or "new page")
## Fix first  (page · what blocks or weakens it · paste-ready change)
## Not measured  (only what matters to the question asked)

Next: <one step. If you're offering a paid lookup, that question comes last instead.>

[handoff] from: /digispot:seo-ai-visibility · next: /digispot:seo-create-content | /digispot:seo-competitor | — · chain: <name or —> ·
          pages: <pages to change> · queries: <gap questions> · note: —
```
