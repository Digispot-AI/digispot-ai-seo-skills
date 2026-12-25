---
name: seo-create-image
description: Generate an on-brand image with the Spider's Image Studio — a blog cover with a readable title, a working scene with the owner's real people, or a product shot — with exact layout, colors and size, then check it before handing it over. Use when the user wants an image on its own (a cover for an existing post, a hero, a product visual). For a new page plus its cover in one go use seo-create-content.
trigger: /digispot:seo-create-image
---

# /digispot:seo-create-image

Produce one publish-ready image through the Spider's **Image Studio** (the
"AI - Image Studio" workflow), on the owner's own image key, and review it before
you hand it over. The Spider does the rendering, text compositing and file
handling; your job is to pass it inputs it actually supports, read what it
reports back, and catch a bad result before the user does.

Everything here runs over the Digispot MCP server, so it works the same in any
MCP client (Claude Desktop, Claude Code, Cursor, …). Image tools return an inline
**preview image** with their result; if your client cannot display images, give
the user the saved file path and ask them to check the points in step 6.

**First, read the whole file, without a `limit`: `${CLAUDE_PLUGIN_ROOT}/_shared/seo-mcp-foundations.md` (called FOUNDATIONS below)** and resolve scope (§1).
No crawl is needed for an image.

> **Requires the Spider.** Image Studio over MCP is a Spider capability. In
> platform-only mode (FOUNDATIONS §0.5) say exactly that, point the user to the
> Spider app (https://digispot.ai/products/digispot-ai-seo-spider), and stop.

## When to use

- "Make a cover for this post", "a hero image for the dental page", "a product
  shot of the 500 ml bottle", "the doctor with a patient in our clinic".

Reach for a sibling instead when the page itself does not exist yet →
`/digispot:seo-create-content` (it writes the page and its cover together).

## Procedure

1. **Use the typed tool — never guess input values.**
   - **`generate_image`** (Spider 1.0.10+) is the entry point. Its schema IS the
     contract: every option is an enum whose description says what each value
     means. Pass only listed values.
   - **Older builds without `generate_image`:** `list_workflows` → find
     "AI - Image Studio" by **name** (never a hardcoded id) →
     `list_workflows { workflowId: "<its id>" }` for the input contract → run it
     with `run_workflow`. Pass select values **verbatim**.
   - Either way: a value that is not an option rejects the run and the reply lists
     the valid ones. Map the user's words onto the list (table below) and retry.
     A key the recipe does not support comes back in an `IGNORED` line: that
     option did not take effect, so tell the user and do not describe the image
     as if it had. If an input this skill describes is not offered at all, this
     Spider build predates it. Say which capability is missing and continue.

2. **Map the request onto the contract.** Typical translations (confirm against
   step 1's list):

   | The user says | Pass |
   |---|---|
   | "cover", "blog header", "featured image" | `profile: "blog-cover"` |
   | "the doctor with a patient", "our team at work" | `profile: "people-scene"` + a person reference |
   | "product photo", "catalog shot" | `profile: "product-shot"` + the product reference |
   | "flat vector", "flat illustration", "vector art of a microscope" | `style: "illustration"` |
   | "icons in our brand colors", "minimal brand graphic" | `style: "flat-vector"` (icon medallions, not a drawn subject) |
   | "photo", "realistic" | `style: "photorealistic"` |
   | "title on the left", "keep the left half empty" | `titleSide: "left"` |
   | "use #171f46 and #E0684C", "our navy and clay" (with hexes) | `palette: "#171f46, #E0684C"` |
   | "1200×675 for the site", "OG size" | `outputSize: "1200x675"` (overrides `aspectRatio`) |
   | "no dark box behind the text" | `scrim: "none"` |
   | "title in cream", "use Inter" | `textColor: "#F6F3EE"`, `fontFamily: "Inter"` |

   Put **what to depict** in `brief` (subject, setting, mood; one clear subject).
   Put **placement and colors in their own inputs**, not only in the brief:
   `titleSide` decides the composition and the title position, and `palette` is a
   hard color constraint. If a brief says "subject on the left" while
   `titleSide: "left"`, the title side wins and the scene is recomposed to match,
   so leave placement words out of the brief.

3. **Preflight — the quality inputs live in the app.**
   - **Reference images:** `list_image_references`. People scenes and product
     shots need the REAL person/product: pass `referenceImage: "library:<id>"`,
     matched to what the image is about (the doctor the page is about, the exact
     SKU). Never put one person's face on another person's topic. No matching
     reference → say so, offer a non-person image, and name the photo to upload in
     **Image Studio → Reference library**.
   - **Brand:** when no `palette` is given, colors come from the project's brand
     kit; for a title, so does the font. If the site has a fixed cover template
     (look at a few existing covers first), match its title side, colors and size.
   - **Exact title text:** `coverTitle` is composited programmatically in the
     brand font, so the wording comes out exactly as typed. Never ask the image
     model to draw words. It is drawn as a short headline: a brand suffix
     (`| Brand`) or long sub-clause is dropped, and a title too long to sit whole
     in the space (about 60 characters) ships the cover text-free with a notice.
     `coverDescription` is drawn only as a short tagline (one or two lines); a
     longer one is left off, so keep a meta description in the page, not on the
     picture. With no `coverTitle` the subject is centred and no space is reserved.

4. **Confirm, then run.** Every render is billed to the owner's image key (each
   result reports its `cost`). State the profile, style, title side, colors and
   size you will use, get a go-ahead, then call `generate_image { … }`. It waits
   for the render (about a minute at most) and returns the result facts and a
   preview. If it says the run is still rendering, poll `get_workflow_run { runId }`
   and then call `download_workflow_image { runId }` for the file and preview.
   (Older builds: `run_workflow` + `get_workflow_run`.)

5. **Read the result before you look at the image.** `generate_image` summarises
   these; `get_workflow_run` returns them as the image step's output fields:
   - `status` (`ok` or a failure kind) and `notice`: a non-empty notice always
     matters. Relay it. `disabled` or `no-key` with no image means no image
     provider is connected: ask the user to add a Gemini or OpenAI key under
     AI → Providers in the app, then run again. Don't retry before that.
   - `overlay.side` / `overlay.placement`: `clear` means the title sits in empty
     space on the requested side; `switched` means the render left the OTHER side
     empty and the title went there (tell the user). When no clear side exists the
     cover ships text-free (`overlay.applied` is `false`, with a notice) rather
     than drawing over the subject: re-run, see step 7.
   - `overlay.contrast`: the estimated WCAG contrast of the title. Below 4.5 is
     not AA; say so.
   - A title was asked for but `overlay.applied` is `false`: the image shipped
     text-free. Say so; re-adding the title needs no new render (the owner can do
     it in the app, or you can place the text yourself on the image).
   - `width` × `height`: the delivered size. With `outputSize` it must match exactly.
   - `alt`: ready-to-use alt text. Hand it over with the image.
   - `usedReference: false` with a reference passed → the image shows a
     representative person/product, not the owner's. Say so plainly.

6. **Look at it yourself.** Review the preview image returned by `generate_image`
   (or by `download_workflow_image { runId }`) as a reviewer would:
   - the title is fully in empty space and touches no part of the subject;
   - the title is readable at thumbnail size;
   - there are no stray letters, numbers, fake text or logos in the artwork;
   - the colors are the requested ones (no hue family the user did not ask for);
   - the background is one finished composition, not a half-filled or split canvas.
   Report each failed check specifically ("the title's last line runs into the
   microscope base").

7. **Fix with the cheapest lever.**
   - The art is right but the text placement or style is wrong, or the user wants
     to set the text themselves → `download_workflow_image { runId, variant: "raw" }`
     returns the same render without the title (no new spend).
   - The art itself is wrong (subject in the title space, wrong colors, stray
     text, unfinished background) → tighten the inputs that caused it (move
     placement out of the brief, add `palette`, set `titleSide`, simplify the
     subject) and re-run, with the user's go-ahead for each run. Stop after two
     re-runs and report what keeps failing; never loop silently.

## Editing an existing image

When the user wants an image changed rather than a new one ("make the sky
warmer", "remove the sticker", "swap the grey wall"), use the edit mode:

- `referenceMode: "edit"`, exactly **one** `referenceImage`, and the change in
  `imageNote` (required; one clear change). `brief` is optional, a short name for
  the image used for its file name and alt text.
- The reference is the base: composition, subject, framing and everything not
  mentioned stay as they are. No brand colors, scene or regional styling is added.
  The ratio follows the source unless you set `aspectRatio` or `outputSize`; no
  title is drawn unless `coverTitle` is given.
- Where the base comes from: `library:<id>` (`list_image_references`),
  `run:<runId>/<stepKey>/<file>` (a take from an earlier Image Studio run, in the
  same project), or `url:<https image URL>` (a site image: Spider fetches it,
  at most 10 MB, and re-encodes it). Take the URL from `get_page_section`
  (section `images`), made absolute with the page URL.
- Confirm before each run, as for any render. Review the preview for the one
  change and for anything else that moved.

## Alt text and file names for existing images

Spider has no MCP tool that spends credits for this, and you do not need one:

1. `get_page_section { crawlId, pageId, section: "images" }` lists each image's
   `src`, current alt (or missing), dimensions, format and weight, missing alt
   first.
2. `get_page_section` with `metadata` and `headings` give the page's title, H1 and
   section headings, which are the context the alt text should serve. Nearby text
   per image is not captured; read the page (or ask) when an image is ambiguous.
3. Write the alt text yourself: at most 125 characters, the image's purpose in
   this page's context, no "image of", no keyword stuffing; an empty alt for
   purely decorative images (say why). File names are lowercase, hyphenated and
   descriptive, extension kept.
4. For a local business, name the place only on images the page clearly ties to
   it (a storefront, the team on site, a local project), never on every image.
5. Hand the suggestions to the owner as a table; nothing is changed on the site.
   The app's page report (Media tab) has the same "Suggest alt text & file
   names" action for owners who prefer it there.

## Output

- The saved file's path from `download_workflow_image` (and the raw one if
  fetched), its size, and `alt`. The file is on the user's computer: an agent
  with file access can copy it into the site repo, otherwise the user opens it.
- One line on what was rendered: profile, style, title side, colors.
- Your review: each check from step 6 as pass/fail, plus anything `notice`,
  `placement` or `contrast` reported.
- A closing `[handoff]` line (FOUNDATIONS §0.5): `next: —` for an image on its own;
  `pages:` the page the image is for.
- Cost of the run(s) and the run id(s). Every take is also kept in the app under
  Automations → the run, where the owner can swap takes or edit the title for free.

## Guardrails

- Every run spends the owner's image key. Confirm before each one.
- Pass only inputs the contract lists. Never claim an option was applied when
  `run_workflow` reported it as ignored.
- Identity integrity: a person's or product's reference is used only on images
  about that person or product.
- Text belongs to the overlay (`coverTitle`), never to the image prompt.
