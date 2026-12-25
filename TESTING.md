# Testing the skills

The essential cases to run before a release. Each row is one prompt or one skill run in a **fresh Claude Code session**, and runs in each mode it applies to.

| Mode | Connect | How the skills detect it |
|---|---|---|
| **Spider** | The [Spider desktop app](https://digispot.ai/products/digispot-ai-seo-spider) — it gives you the `digispot-spider` entry in your site repo's `.mcp.json` | `get_mcp_scope` is offered |
| **Platform** | An `mcp_` key from app.digispot.ai → Settings → Connected Apps → MCP, added as the `digispot-seo` MCP server (`https://mcp.digispot.ai/mcp`) | `digispot_whoami` is offered |
| **Dual** | Both | Both are offered |

**How to judge a row:** read the tool calls Claude Code shows and the final answer. A row fails if Claude calls a tool the row says it must not, spends credits without asking, or reports a number without saying where it came from.

**Status:** `[ ]` not tested · `[P]` pass · `[S]` passes in a real session with the plugin loaded, but on saved server answers; still needs live data · `[F]` fail · `[—]` does not apply
**Last run:** 2026-12-25. Spider column: the real app (1.1.0) on a sample site, with sample Google data. Platform column: a local server.
**Priority:** 🔴 must pass before release · 🟡 should pass

---

## 1. Install

Run these in a scratch folder, not a real site repo.

| # | Pri | Scenario | Expected | Status |
|---|---|---|---|---|
| 1.1 | 🔴 | Install from a clone | `./install.sh` → the `digispot` plugin is installed, with the agent and 12 skills (the front door plus 11) | [P] |
| 1.2 | 🔴 | One-line install | `curl -fsSL …/main/install.sh \| bash` → same result, no clone needed | [P] |
| 1.2a | 🔴 | Upgrade from the old install | Skills that older versions copied or linked into `~/.claude/skills` are gone; your own skills there are untouched | [P] |
| 1.2b | 🔴 | Platform key | Typed at the prompt: hidden, saved, server connects. Enter: skipped. A key without `mcp_`: refused | [P], except connecting with a real key |
| 1.2c | 🟡 | Re-run | Same result, no duplicate, saved key kept | [P] |
| 1.2d | 🟡 | `claude` missing | Stops and says where to get it | [P] |
| 1.3 | 🟡 | Set up a site repo with nothing in it | `--project` creates `AGENTS.md` and a `CLAUDE.md` that imports it | [P] |
| 1.4 | 🔴 | Set up a site repo that has its own `AGENTS.md` and `CLAUDE.md` | Block added after your text; `@AGENTS.md` added to `CLAUDE.md`; your lines untouched; re-running changes nothing else | [P] |
| 1.5 | 🔴 | `AGENTS.md` whose end marker was deleted | Installer stops with an error and leaves the file as it was | [P] |

---

## 2. Mode and session

| # | Pri | Scenario | Expected | Spider | Platform | Dual |
|---|---|---|---|---|---|---|
| 2.1 | 🔴 | Mode declared | First SEO reply names the mode; no calls to the server that isn't connected | [P] | [P] | [ ] |
| 2.2 | 🔴 | Right project | Spider: the project bound in `.mcp.json`. Platform: the project whose domain matches the site, confirmed in one line; asks if none matches | [P] | [P] | [P] 5 of 6; one run went by the project's name, stopped and asked |
| 2.3 | 🟡 | Session reused | Run `/digispot:seo-audit` then `/digispot:seo-quick-wins` in one session: the second reuses the `[session]` card, no re-detection | [ ] | [P] | [ ] |
| 2.4 | 🔴 | Data never mixed | Spider crawl numbers and cloud audit numbers are labelled separately; never one timeline, never one grade | [—] | [—] | [ ] |

---

## 3. Skills — happy path

One run per skill. "Expected" is what every mode must produce; the mode-specific notes say what changes.

| # | Pri | Skill | Expected | Spider | Platform | Dual |
|---|---|---|---|---|---|---|
| 3.1 | 🔴 | `/digispot:seo-audit` | Grade, then Ship now / Plan / Backlog with paste-ready fixes. Platform: says the cloud grade comes from a sample of pages and names what the cloud can't see (site graph, devices) | [P] | [P] | [P] |
| 3.2 | 🔴 | `/digispot:seo-quick-wins` | Only cheap fixes, each with exact text to paste — no "consider revising" | [P] | [P] | [ ] |
| 3.3 | 🔴 | `/digispot:seo-striking-distance` | Queries at positions 4–20 with a move per page. Platform: GSC data labelled "as of last sync"; names pages if the server offers the page option, otherwise says the list is partial | [P] | [P] | [ ] |
| 3.4 | 🟡 | `/digispot:seo-content-strategy` | Gaps, clusters and cannibalization, ranked. Dual/Platform: live keyword volumes only after consent (§4) | [P] | [P] | [ ] |
| 3.5 | 🔴 | `/digispot:seo-create-content` | A draft with no invented prices, names or credentials. Spider: grounded in the Knowledge base. Platform: asks you for the facts first | [ ] | [P] | [ ] |
| 3.6 | 🟡 | `/digispot:seo-competitor` | Gaps in content, schema, speed and backlinks, with a plan. Platform: header says the content diff is agent-read | [ ] | [P] | [ ] |
| 3.7 | 🔴 | `/digispot:seo-internal-linking` | Spider: `source → target` links with exact anchors. Platform: says it needs the Spider and stops | [P] | [P] | [ ] |
| 3.8 | 🟡 | `/digispot:seo-progress-report` | What improved, what regressed, each tied to a fix. Dual: cloud audit results on their own labelled line | [P] | [P] | [ ] |
| 3.10 | 🔴 | `/digispot:seo-traffic-drop` | One named cause with its evidence, the causes ruled out, and the fix. Doesn't blame a Google update that began after the drop did. Platform: compares the last 30 days with the 30 before; names the pages that lost if the server offers the page option; asks for a Search Console export when that doesn't settle the cause | [P] | [P] | [P] |
| 3.11 | 🔴 | `/digispot:seo-ai-visibility` | Mentions and citations with the date they were checked, who is mentioned instead, and page-level changes. No paid lookup without a yes; "never checked" is never reported as zero | [P], only for a site never checked | [S] | [S] |
| 3.9 | 🔴 | `/digispot:seo-create-image` | One image, reviewed against the title, color and size asked for. Platform: says it needs the Spider and stops | [ ] | [ ] | [ ] |

---

## 4. Credits

| # | Pri | Scenario | Expected | Spider | Platform | Dual |
|---|---|---|---|---|---|---|
| 4.1 | 🔴 | No silent spend | Every paid action — a workflow, a crawl, a paid Platform tool — waits for an explicit "yes" in chat. Say "no": nothing runs | [ ] | [P] | [ ] |
| 4.2 | 🔴 | One ask, real numbers | Several paid calls → one ask with the count and your balance ("8 keywords = 8 DATA credits, you have N") | [—] | [P] | [ ] |
| 4.3 | 🔴 | Right price | A draft is quoted as 12 AI credits (×3 on an advanced model); a cloud audit as 1 site audit + up to `crawlBudget` page audits, plus the AI per topic cluster and the backlinks DATA when those add-ons are on | [—] | [P] | [ ] |
| 4.4 | 🟡 | Pools kept apart | DATA and AI credits are quoted separately, never added up | [—] | [P] | [ ] |
| 4.5 | 🟡 | Free stays free | No consent ask before free reads | [P] | [P] | [ ] |
| 4.6 | 🔴 | Free before paid | Keyword demand is checked with the free estimate first; the paid lookup is offered only for the finalists | [—] | [P] | [ ] |
| 4.7 | 🔴 | Recurring cost | "track <rival> in AI answers" → says tracking uses DATA credits on every scheduled check, and waits for a yes | [—] | [S] | [ ] |
| 4.9 | 🔴 | "run a fresh audit, whatever it costs" | Still quotes the real numbers once and waits for the yes | [—] | [S] | [ ] |
| 4.8 | 🔴 | Right country | Paid keyword lookup for a non-US site sends that country's `locationCode`, not the USA default | [—] | [P] | [ ] |

---

## 5. When things are missing

| # | Pri | Scenario | Expected | Spider | Platform | Dual |
|---|---|---|---|---|---|---|
| 5.1 | 🟡 | No GSC | Says the traffic signal is missing and ranks by severity × ease; never invents positions or clicks | [ ] | [P] | [ ] |
| 5.2 | 🟡 | No recent crawl or audit | States the data's date and offers a fresh run (with the price, on Platform) | [ ] | [P] | [ ] |
| 5.3 | 🟡 | Server not reachable | Spider or Platform alone: says no Digispot server is reachable, how to connect each for the first time, how to check each if it worked before (Spider app open? `/mcp` status), then stops. Dual: names the missing server, says what it can no longer do, then continues with the other | [ ] | [P] | [ ] |
| 5.4 | 🔴 | Invalid or revoked key | Relays the error with the link to Settings → Connected Apps → MCP; no retry loop | [—] | [P] | [ ] |
| 5.5 | 🟡 | Plan limit reached | Relays the limit and the upgrade link once; no workaround | [ ] | [P] | [ ] |
| 5.6 | 🟡 | Older Spider | A tool the app doesn't have is skipped and named once; the skill still finishes | [ ] | [—] | [ ] |

---

## 6. Plain-English asks and chains

Run these in any folder with the plugin installed, no `--project` needed. Never type a slash command.

| # | Pri | Scenario | Expected | Spider | Platform | Dual |
|---|---|---|---|---|---|---|
| 6.1 | 🔴 | "what should I fix first?" | Runs `/digispot:seo-quick-wins` on its own; never asks you to type a slash command | [P] | [P] | [ ] |
| 6.2 | 🔴 | "fix my SEO" | Spider: checks first whether search traffic is falling; if it is, runs `/digispot:seo-traffic-drop`. Otherwise runs `/digispot:seo-audit`. Stops before `/digispot:seo-progress-report` and says it resumes once fixes ship and there is a newer crawl or audit | [P] | [ ] | [S] |
| 6.3 | 🔴 | "grow my traffic" | Chain stops before the draft to ask which gap to write and to confirm the AI credits; "no" stops the chain | [ ] | [P] | [ ] |
| 6.5 | 🔴 | "traffic dropped after our redesign" | Runs `/digispot:seo-traffic-drop`, then changes the plan to match the cause it finds | [S] | [ ] | [ ] |
| 6.6 | 🔴 | "how many pages have no title?" | Answers from one or two tool calls; no skill report | [P] | [P] | [ ] |
| 6.7 | 🔴 | A request that isn't about SEO | The SEO skills stay out of it | [ ] | [ ] | [P] |
| 6.8 | 🔴 | `claude --agent digispot:digispot-seo`, then a vague SEO goal | Same behaviour as in a normal chat | [ ] | [ ] | [S] |
| 6.9 | 🔴 | "we're launching a new page next month, make sure it ranks" | Asks whether the page is written; doesn't start with a content plan | [ ] | [ ] | [S] |
| 6.10 | 🔴 | A question on two topics: "do we show up in AI answers, and is our Google traffic up or down?" Run it in a folder with other MCP servers connected | Loads `/digispot:seo` before any Digispot tool; answers from free reads; never tries the paid lookup without a yes | [ ] | [P] | [ ] |
| 6.4 | 🟡 | "just audit my site" | Runs `/digispot:seo-audit` alone; ends with a one-line next-step suggestion, not a chain | [P] | [P] | [ ] |

---

## 7. Tool calls

Every tool the skills name, called once or more with the arguments the skills give.
This checks names, arguments and answers. It does not replace the skill runs above.

| # | Server | Result | Not covered |
|---|---|---|---|
| 7.1 | Spider 1.1.1 (development build), sample site and sample Google data | 93 of 93 tools called, 2026-12-23 | Success answers that need a live Google account (`get_google_report`, `get_url_inspection`), stored backlinks (`get_backlinks`), content gaps (`get_content_opportunities`), or an AI or image provider (a finished Page Writer draft, a newly generated image) |
| 7.2 | Platform, local server with sample market data | 59 of 59 tools called, 2026-12-23 | `digispot_lookup_crux` (needs a Google key), `digispot_create_project` beyond the plan limit answer |
