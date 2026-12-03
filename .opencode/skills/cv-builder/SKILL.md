---
name: cv-builder
description: Build, tailor, and export A4 CVs/resumes. Use when the user asks to create a CV, tailor a CV to a job post, update an existing CV, or export a CV to PDF.
---

# CV Builder

Build one A4 CV per company/role, tailored to the job post. The conversation is the live source of truth; `profile.md` is the durable snapshot. Reuse the approved design unless the user asks for a new one.

> Run all commands from the repository root (the directory containing `AGENTS.md`). If the shell is elsewhere, run `cd "$(git rev-parse --show-toplevel)"` first.

## Hard rules

- Never invent employers, dates, degrees, certifications, metrics, or skills. If the job asks for something the user lacks, record it as a gap in `job.md`; do not put it on the CV.
- Read `profile.md` at the start of every session. Update it when facts change. If a new fact contradicts the file, ask the user which is correct.
- `profile.md`, `cvs/`, personal photos, and generated PDFs are gitignored. Never commit them.
- Default to one page. Use the multi-page template only when the content genuinely needs it.
- Reuse the approved design. Do not redesign per company unless the user asks.
- Keep the CV truthful and specific. Prefer 2-3 real metrics over many adjectives.
- **Copy, then edit.** Copy the general design to `cvs/<slug>/cv.html` and make targeted edits. Do not rewrite the whole HTML file unless the design itself must change.
- **Open it yourself.** After editing, run `bash tools/open.sh cvs/<slug>/cv.html`. Do not tell the user to open a path or link manually. The script serves the CV's folder over `http://127.0.0.1` and opens that URL; it prints the URL it opened.
- **No PDF before approval.** Do not run `tools/to-pdf.sh` until the user explicitly says the HTML looks good, approves it, or asks for the PDF.
- **Wait.** After opening the HTML, stop and wait for feedback. Do not generate a PDF, do not ask the user to open anything, and do not move to the next company until the user responds.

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

## profile.md format

Use this structure and omit empty sections:

```md
# Profile

## Identity
- Name:
- Headline:
- Email:
- Phone:
- Location:
- Links:

## Summary
...

## Experience
### Title — Company
Dates:
Location:
- bullet
- bullet

## Projects
### Name
Stack:
Link:
- bullet

## Skills
...

## Education
...

## Certifications
...

## Languages
...

## Interests
...
```

## Create a CV for a job

1. Get the job post: a URL (fetch it) or pasted text. If the URL is inaccessible, ask for the text.
2. Choose a slug: `company` or `company-role` (e.g., `commure-sdr`).
3. Save the post and notes to `cvs/<slug>/job.md`. Include the source URL, date, key requirements, keywords, and gaps.
4. Copy the general design and its assets:

```bash
mkdir -p cvs/<slug>
cp -r design/assets cvs/<slug>/assets
cp design/one-page.html cvs/<slug>/cv.html
```

Use `design/multi-page.html` only when the content is long. The copied `cv.html` is the working copy; `design/one-page.html` remains the general design.

5. If the user has a photo, copy it to `cvs/<slug>/assets/photo.png` (or `.jpg`; update the `src`).

6. Edit the copied `cvs/<slug>/cv.html` with targeted edits. Keep the existing structure, CSS, classes, and spacing. Change only the content blocks that need to change. Do not regenerate the whole file. Add a new section only if the content genuinely requires it, and reuse the existing classes.

7. Tailor:
   - Rewrite the summary for the role.
   - Reorder experience and bullets so the most relevant evidence comes first.
   - Mirror the job post's vocabulary where it is truthful.
   - Move the most relevant skills to the top.
   - Keep dates and facts exact.
   - Add a "Selected Projects" section when the role is technical.

8. Open the HTML yourself:

```bash
bash tools/open.sh cvs/<slug>/cv.html
```

The script starts a local HTTP server for the CV's folder (reusing one already running) and opens `http://127.0.0.1:<port>/cv.html`. This is deliberate: `termux-open` on a `file://` URI exits 0 but opens nothing on Android, so never replace this with a direct `termux-open` call. It prints the URL it opened — use that if the user needs to reopen the page.

9. Stop and wait for the user's review. Do not render a PDF yet. Ask for changes or approval in one short message.

10. Apply feedback with targeted edits. Re-open the HTML if needed. Repeat until the user approves.

11. Only after explicit approval — "looks good", "approved", "make the PDF", or equivalent — render:

```bash
bash tools/to-pdf.sh cvs/<slug>/cv.html cvs/<slug>/cv.pdf
```

12. Verify:

```bash
pdfinfo cvs/<slug>/cv.pdf | grep -E 'Pages|Page size'
```

Expect A4 (595 x 842 pts). A one-page CV should report `Pages: 1`.

13. Report the HTML and PDF paths.

## Tailoring examples

- **Bookkeeping / automation:** lead with invoice and receipt extraction, reconciliation, API integrations, and time saved. Keep high-stakes accuracy experience as proof.
- **Agentic / product engineering:** lead with harness/skill/tool orchestration, autonomous pipelines, and shipped demos. Keep domain experience as context.
- **SDR / healthcare:** lead with US clinician communication, healthcare workflow fluency, and outbound/CRM experience.
- **Data / RCM:** lead with clinical documentation, claims/billing exposure, data quality, and process improvement.

## Design and print

- `design/one-page.html`: sidebar layout, exactly A4, `overflow: hidden` in print. On screen, overflow is visible outside the white page; if content spills, trim it or switch templates.
- `design/multi-page.html`: single-column flow, `@page A4`, `break-inside: avoid` on entries, `break-after: avoid` on headings. Use for long CVs.
- One-page: `@page { size: A4; margin: 0; }`.
- Multi-page: `@page { size: A4; margin: 14mm 16mm; }`.
- Do not use `position: fixed`, `100vh`, or full-height sidebars in multi-page mode.
- Keep the photo at `assets/photo.png`; the template falls back to `assets/photo-placeholder.svg`.

## Preview troubleshooting

`tools/open.sh` serves the CV over `http://127.0.0.1` on purpose. On Android, `termux-open` with a `file://` URI exits `0` but opens nothing, and `ps`/`pidof` cannot see other apps' processes, so "no browser running" proves nothing. If a preview does not appear:

- Re-run `bash tools/open.sh cvs/<slug>/cv.html` and use the URL it prints.
- Confirm the page is being served: `curl -fsS -o /dev/null -w '%{http_code}\n' <printed-url>`.
- The server is per-directory and reused while alive; if the session ended, re-running the script starts a fresh one.



```
profile.md
cvs/<slug>/job.md
cvs/<slug>/cv.html
cvs/<slug>/cv.pdf
cvs/<slug>/assets/...
```

## Definition of done

- `cvs/<slug>/cv.html` was created by copying the general design and editing the copy with targeted edits.
- The HTML was opened for the user with `tools/open.sh` (served over `http://127.0.0.1`).
- The user explicitly approved the HTML before any PDF was generated.
- `cvs/<slug>/cv.pdf` exists, is A4, and has the expected page count.
- `job.md` records the source and any gaps.
- No personal data was committed.
