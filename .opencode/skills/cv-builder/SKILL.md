---
name: cv-builder
description: Build, tailor, and export A4 CVs/resumes. Use when the user asks to create a CV, tailor a CV to a job post, update an existing CV, or export a CV to PDF.
---

# CV Builder

Build one A4 CV per company/role, tailored to the job post. `profile.md` is the context bank, `cvs/active/` holds the one job in progress, and `cvs/done/<slug>/` holds finished CVs.

**Who does what**

- **Primary agent:** fetch the post, manage the queue, set up `cvs/active/`, spawn `cv-writer`, archive the result immediately, open it for the user, apply feedback, render a PDF when asked.
- **`cv-writer` subagent:** writes `cvs/active/cv.html` from `profile.md` + `cvs/active/job.md` inside a permission sandbox, using the print + vision loop.

If you are the `cv-writer` subagent: skip the orchestration sections and follow **CV writer** below.

> Run all commands from the repository root (the directory containing `AGENTS.md`). If the shell is elsewhere, run `cd "$(git rev-parse --show-toplevel)"` first.

## Hard rules

- Never fabricate employers, dates, degrees, or job titles. Those are the only things that get checked and end the conversation.
- A tool the user can genuinely operate belongs in the skills line even if no project demonstrates it. Proof belongs in the projects section, not in the skills line.
- Gaps go in `cvs/active/job.md` as internal notes for interview prep. Do not advertise a gap on the CV and do not pad a section to cover it.
- Read `profile.md` at the start of every session. It is the context bank. Update it when facts change; ask the user when something contradicts the file.
- `profile.md`, `cvs/`, personal photos, and generated PDFs are gitignored. Never commit them.
- **One job at a time.** Only one job may live in `cvs/active/`. Pending batch items wait in `cvs/queue/`.
- **New design every time.** The CV HTML is always written from scratch by `cv-writer`; never copy a template or reuse a previous design.
- **Archive immediately.** The moment `cv-writer` returns, move `cvs/active/` to `cvs/done/<slug>/`. Do not wait for approval or a PDF.
- **Open it yourself.** After archiving, run `bash tools/open.sh cvs/done/<slug>/cv.html`. Do not tell the user to open a path or link manually.
- **No delivered PDF before the user asks.** `preview.pdf` is a temporary print check and is deleted. `cv.pdf` is rendered only on request.
- **Wait.** After opening the HTML, stop and wait for feedback. Do not move to the next queued job until the user responds, unless the user asked for the whole batch to be processed.

## Session start

1. Read `profile.md` if it exists.
2. If it does not exist, interview the user for:
   - name, headline, email, phone, city, links
   - a short summary
   - experience: title, company, dates, location, 2-4 bullets each
   - projects: name, what it does, stack, link, outcome
   - skills, education, certifications, languages, interests
   - photo path (optional)
3. Write `profile.md` with the confirmed facts. Show a short "saved to profile.md" summary.
4. If the user gives an old CV, extract it first:

```bash
bash tools/extract.sh old-cv.pdf
```

Supported: PDF (`pdftotext`), DOCX (`pandoc` or `unzip`), HTML, Markdown, plain text. If extraction fails, ask the user to paste the text.

## `profile.md` is a context bank

`profile.md` is not a CV draft. It is the private, over-complete source of truth that every CV withdraws from.

- **Never trim it.** Long is correct. Every project, stack, proof point, and angle stays even if it will not appear for a year.
- **Write it in the user's favor.** Strong verbs, real scope, the strongest true framing. No disclaimers, no "prototype only", no self-assessed weaknesses.
- **Record what tailoring needs**, not just facts: which angle a project serves, what it proves, and the concrete details a bullet can be built from.
- **Keep it consistent.** Contact details, dates, and employer names must match older CVs. Note any known conflict in the private notes.
- The one hard line is fabricated identity: employers, dates, degrees, titles.

Structure:

```md
# Profile
> Context bank header: over-complete, written in the user's favor, CVs select a subset.

## Identity
- Name, Headline, headline variants, Email, Phone, Location, Links, Availability

## Summary
...

## Positioning angles
One line per job archetype, naming the projects to lead with.

## Experience
### Title — Company
Dates:
Location:
- bullet

## Projects
### Name
Repo: Status:
Stack:
- proof bullets
- Proves: ...
- Use for: ...

## Other / minor work
Real but rarely worth a slot.

## Skills
**Core** (deep) and **Working knowledge** (can operate, lighter).

## Education / Certifications / Languages / Interests

## Private notes
Personal facts to keep consistent, the two or three claims that are hazardous to make,
and framing rules for this agent.
```

## How tailoring works

Every CV is one angle plus a subset. The bank is always larger than the CV; a project that never appears is the design working.

1. Read the post: role family, must-have tools, domain, seniority, and the three phrases they repeat.
2. Pick **one** positioning angle from `profile.md`. It decides the summary, the project order, and which experience bullets move up.
3. Select **2–4 projects**: one flagship, one that matches the domain, one that shows range. Never list everything.
4. Choose 8–12 skills from **Core** that intersect the post. Pull from **Working knowledge** only when the post names a tool from that list.
5. Write the summary **last**, after the selections exist, so it describes the CV the reader is holding.
6. Mirror the post's vocabulary where it is true. If they say "orchestration", write orchestration, not automation.
7. Cut anything that does not support the angle, even if it is impressive. A focused CV beats a complete one.

## Workflow

### Single job

1. Get the job post: a URL (fetch it) or pasted text. If the URL is inaccessible, ask for the text.
2. Choose a slug: `company` or `company-role` (e.g., `commure-sdr`).
3. Make sure `cvs/active/` is empty (archive or clean any leftover first).
4. Set up the active folder:

```bash
mkdir -p cvs/active/assets
[ -f cvs/assets/photo.png ] && cp cvs/assets/photo.png cvs/active/assets/photo.png
```

5. Write `cvs/active/job.md`: source URL, date, the post text itself (or a faithful extraction), key requirements, keywords, and gaps. This is the subagent's input, not a curated pitch.
6. Spawn `cv-writer` with a short prompt that only names the files, the slug, and the task:

```text
Read profile.md and cvs/active/job.md. Write cvs/active/cv.html from scratch.
Follow the cv-builder skill. Slug: <slug>.
```

7. When it returns, archive immediately (below).

### Queue

Queue items live in `cvs/queue/` and are processed FIFO by name. Two shapes are valid:

```text
cvs/queue/<NN>-<slug>.md    # a link or pasted post waiting to be made into a CV
cvs/queue/<slug>/job.md     # an already-saved post waiting to be made into a CV
```

For a batch of links, create one file per link with the next numbers. Existing no-CV folders are parked as folder items.

1. Take the first item: `find cvs/queue -mindepth 1 -maxdepth 1 | sort | head -n 1`.
2. Fill `cvs/active/` from it:
   - file: pass the URL in the subagent prompt (it fetches and writes `job.md`), or write pasted text verbatim to `cvs/active/job.md`.
   - folder: copy `cvs/queue/<slug>/job.md` to `cvs/active/job.md`.
3. Spawn `cv-writer` with the assigned slug:

```text
Read profile.md and cvs/active/job.md. Write cvs/active/cv.html from scratch.
Follow the cv-builder skill. Slug: <slug>.
```

For a URL item, prepend: `Fetch <url> and write it to cvs/active/job.md, then`.

4. Archive the result immediately, open it, remove the queue item, then take the next one.
5. If an item fails, move it to `cvs/queue/failed/`, tell the user which one, and continue. Ask for the text if they still want that CV.

### Archive (immediately)

After `cv-writer` returns:

```bash
slug="<company or company-role>"
mkdir -p cvs/done
# if cvs/done/$slug exists, use $slug-2, $slug-3, ...
mv cvs/active "cvs/done/$slug"
rm -f "cvs/done/$slug/preview.pdf" "cvs/done/$slug"/preview-page*.png
if ! grep -q 'assets/photo' "cvs/done/$slug/cv.html"; then rm -f "cvs/done/$slug"/assets/photo.*; fi
rmdir "cvs/done/$slug/assets" 2>/dev/null || true
mkdir -p cvs/active
bash tools/open.sh "cvs/done/$slug/cv.html"
```

Then report the path, the angle the CV took, and the page count. Do not render a PDF.

### Feedback

- Apply feedback with targeted edits to `cvs/done/<slug>/cv.html` (the `edit` tool). Keep the design.
- Re-open the HTML if the user needs to see it again.
- For a redesign request, copy the archived `job.md` back to `cvs/active/`, spawn `cv-writer` again, and archive as `cvs/done/<slug>-v2/`.

### PDF on request

Only after an explicit "make the PDF", "looks good", "approved", or equivalent:

```bash
bash tools/to-pdf.sh cvs/done/<slug>/cv.html cvs/done/<slug>/cv.pdf
pdfinfo cvs/done/<slug>/cv.pdf | grep -E 'Pages|Page size'
```

Expect A4 (595 x 842 pts). Report the HTML and PDF paths.

## CV writer

You are the `cv-writer` subagent: write one excellent, print-ready HTML CV and nothing else.

### Sandbox

The agent config enforces the allowed paths. You may:

- read `profile.md`, `cvs/active/job.md`, `cvs/active/cv-plan.md`, `cvs/active/cv.html`, `cvs/active/preview*.png`
- edit `cvs/active/cv.html`, `cvs/active/job.md`, `cvs/active/cv-plan.md`
- run only `bash tools/cv-preview.sh`
- load this skill
- fetch job URLs when asked

Everything else is denied by OpenCode, not just by instruction. Do not try to read other CVs, other job posts, templates, or the queue.

### Plan, then design

1. Write your CV decisions to `cvs/active/cv-plan.md`: the angle, the projects and experience you will use, the page strategy, the design idea. Re-read `profile.md` and `job.md` and refine the plan as needed.
2. Implement `cvs/active/cv.html` from the plan.

You have creative freedom to design. Make a brand-new design every time.

Requirements:

- A4 page layout, built as one `.page` element per printed page: `width: min(210mm, 100%); min-height: 297mm; box-sizing: border-box; padding: <print margins>`. On screen the pages sit centered on a gray backdrop with a subtle shadow. In print: `@page { size: A4; margin: 0 }` and `.page { margin: 0; box-shadow: none; break-after: page }`, with no break after the last page. Distribute the content across the pages. Responsive breakpoints may collapse columns but must keep horizontal padding.
- One self-contained HTML file with inline `<style>`. Loading resources over the network is allowed.
- Real text: selectable and searchable, never baked into images.
- Never clip content to make it fit.
- A photo may be present at `assets/photo.png`. Include or omit it as you like, but never open the image (it is not readable to you). If you use it, reference it with `object-fit: cover`.

### Print + vision loop

1. Write the complete draft first, then render once: `bash tools/cv-preview.sh`.
2. Read the printed spill verdict:
   - `within 120% - compress to one page`: tighten the design until it is one page.
   - `over 120%`: do not compress. Design the second page, or the remaining pages, deliberately.
3. Take a screenshot only when you need eyes on something: `bash tools/cv-preview.sh --shot 2` (or `1`), then read `cvs/active/preview-page2.png`. Never read the PDF.
4. Re-render only after a real layout change, not after every wording tweak.
5. Keep vision reads to what the decision needs.
6. `bash tools/cv-preview.sh --clean` when done.

### Page-fit rule

- The cap decides.
- The script measures the last page's ink span deterministically: total = full pages before it + last-page fill.
- At most 1.20 pages: compress to one page.
- Over 1.20 pages: two or more pages. Never reduce an over-cap render to one page.

## Preview troubleshooting

`tools/open.sh` serves the CV over `http://127.0.0.1` on purpose. On Android, `termux-open` with a `file://` URI exits `0` but opens nothing, and `ps`/`pidof` cannot see other apps' processes, so "no browser running" proves nothing. If a preview does not appear:

- Re-run `bash tools/open.sh cvs/done/<slug>/cv.html` and use the URL it prints.
- Confirm the page is being served: `curl -fsS -o /dev/null -w '%{http_code}\n' <printed-url>`.
- The server is per-directory and reused while alive; if the session ended, re-running the script starts a fresh one.

For the print check, `tools/cv-preview.sh` must be run from the repository root and requires `cvs/active/cv.html` to exist. `--shot N` writes `cvs/active/preview-pageN.png` on demand; `--clean` removes the preview artifacts.

## File layout

All generated files are gitignored.

```text
profile.md
cvs/assets/photo.png         # one master photo
cvs/queue/                   # pending items: <NN>-<slug>.md files or <slug>/job.md folders
cvs/active/                  # the one job in progress
cvs/active/job.md
cvs/active/cv-plan.md
cvs/active/cv.html
cvs/active/preview.pdf       # temporary print check (script artifact)
cvs/active/preview-page*.png # on-demand page screenshots for vision
cvs/active/assets/...
cvs/done/<slug>/job.md
cvs/done/<slug>/cv-plan.md
cvs/done/<slug>/cv.html
cvs/done/<slug>/cv.pdf       # only when requested
```

## Definition of done

- `cv-writer` wrote `cvs/active/cv.html` from scratch, following this skill, after refining `cvs/active/cv-plan.md`.
- The print + vision loop was run and the page-fit rule was applied.
- `cvs/active/` was archived to `cvs/done/<slug>/` immediately.
- The HTML was opened for the user with `tools/open.sh`.
- `job.md` records the source and any gaps.
- A PDF exists only if the user asked for it, is A4, and has the expected page count.
- No personal data was committed.
