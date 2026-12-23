---
name: cv-workflow
description: Orchestrate CV creation and export: set up jobs, launch the sandboxed cv-writer subagent, archive and open results, and render PDFs on request. Use when the user asks to create, tailor, update, or export a CV.
---

# CV Workflow

One A4 CV per company/role. The main agent orchestrates; `cv-writer` designs and writes every CV.

**Who does what**

- **Main agent (orchestrator):** fetch or accept the post, manage the queue, set up `cvs/active/`, launch a fresh `cv-writer`, archive the result immediately, open it for the user, apply user-requested feedback, render a PDF when asked. It does not tailor or design.
- **`cv-writer` subagent:** its full contract lives in `.opencode/agents/cv-writer.md`, which is always loaded when the subagent runs.

If you are the `cv-writer` subagent, your agent instructions are the contract; ignore this skill.

> Run all commands from the repository root (the directory containing `AGENTS.md`). If the shell is elsewhere, run `cd "$(git rev-parse --show-toplevel)"` first.

## Hard rules

- Never fabricate employers, dates, degrees, or job titles. Those are the only things that get checked and end the conversation.
- Read `profile.md` at the start of every session. It is the context bank. Update it when facts change; ask the user when something contradicts the file.
- `profile.md`, `cvs/`, personal photos, and generated PDFs are gitignored. Never commit them.
- **One job at a time.** Only one job may live in `cvs/active/`. Pending items wait in `cvs/queue/`.
- **One fresh `cv-writer` subagent per CV.** Never reuse a session for a different job, even for the same company or a similar role. If a run is abandoned or needs a redesign, start a new session.
- **The orchestrator does not tailor.** `job.md` holds the posting and plain context only: no angle, project shortlist, keywords, gaps, or design preferences. The subagent makes every CV decision itself. Pass through only changes the user explicitly asks for.
- **New design every time.** The CV HTML is always written from scratch by `cv-writer`; never copy a template or reuse a previous design.
- **Archive immediately.** The moment `cv-writer` returns, move `cvs/active/` to `cvs/done/<slug>/`. Do not wait for approval or a PDF.
- **Open it yourself.** After archiving, run `bash tools/open.sh cvs/done/<slug>/cv.html`. Do not tell the user to open a path or link manually. Do not replace it with a direct `termux-open` on a `file://` path, which exits `0` but opens nothing on Android.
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

5. Write `cvs/active/job.md`: source URL, fetch date, the post text itself (or a faithful extraction), and any plain context the user supplied (for example, "same company has two roles; one email with a merged CV"). Nothing else: no tailoring notes, angle, project shortlist, keywords, gaps, or design hints.
6. Launch a fresh `cv-writer` subagent with a short prompt that only names the files, the slug, and the task:

```text
Read `profile.md` and `cvs/active/job.md`. Write `cvs/active/cv.html` from scratch. Follow your agent instructions. Slug: <slug>.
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
3. Launch a fresh `cv-writer` subagent with the assigned slug:

```text
Read `profile.md` and `cvs/active/job.md`. Write `cvs/active/cv.html` from scratch. Follow your agent instructions. Slug: <slug>.
```

For a URL item, prepend: `Fetch <url> and write it to cvs/active/job.md, then `.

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

Then report the path, the design note the subagent returned, and the page count. Do not render a PDF.

### Feedback

- Apply user-requested feedback with targeted edits to `cvs/done/<slug>/cv.html` (the `edit` tool). Keep the design.
- Re-open the HTML if the user needs to see it again.
- For a redesign request, copy the archived `job.md` back to `cvs/active/`, launch a fresh `cv-writer` session (never reuse an earlier session), and archive as `cvs/done/<slug>-v2/`.

### PDF on request

Only after an explicit "make the PDF", "looks good", "approved", or equivalent:

```bash
bash tools/to-pdf.sh cvs/done/<slug>/cv.html cvs/done/<slug>/cv.pdf
pdfinfo cvs/done/<slug>/cv.pdf | grep -E 'Pages|Page size'
```

Expect A4 (595 x 842 pts). Report the HTML and PDF paths.

## Preview troubleshooting

`tools/open.sh` serves the CV over `http://127.0.0.1` on purpose. On Android, `termux-open` with a `file://` URI exits `0` but opens nothing, and `ps`/`pidof` cannot see other apps' processes, so "no browser running" proves nothing. If a preview does not appear:

- Re-run `bash tools/open.sh cvs/done/<slug>/cv.html` and use the URL it prints.
- Confirm the page is being served: `curl -fsS -o /dev/null -w '%{http_code}\n' <printed-url>`.
- The server is per-directory and reused while alive; if the session ended, re-running the script starts a fresh one.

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

- A fresh `cv-writer` wrote `cvs/active/cv.html` from scratch, after refining `cvs/active/cv-plan.md`.
- `cvs/active/` was archived to `cvs/done/<slug>/` immediately.
- The HTML was opened for the user with `tools/open.sh`.
- `job.md` holds the source and the posting or plain context supplied by the user.
- A PDF exists only if the user asked for it, is A4, and has the expected page count.
- No personal data was committed.
