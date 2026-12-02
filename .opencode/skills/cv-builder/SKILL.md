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
4. Copy the design:

```bash
mkdir -p cvs/<slug>
cp -r design/assets cvs/<slug>/assets
cp design/one-page.html cvs/<slug>/cv.html
```

Use `design/multi-page.html` instead when the content is long.

5. If the user has a photo, copy it to `cvs/<slug>/assets/photo.png` (or `.jpg`; update the `src`).
6. Edit `cvs/<slug>/cv.html` directly. It is the source of truth for that CV. No JSON, no templating, no build step.
7. Tailor:
   - Rewrite the summary for the role.
   - Reorder experience and bullets so the most relevant evidence comes first.
   - Mirror the job post's vocabulary where it is truthful.
   - Move the most relevant skills to the top.
   - Keep dates and facts exact.
   - Add a "Selected Projects" section when the role is technical.
8. Open for review:

```bash
bash tools/open.sh cvs/<slug>/cv.html
```

9. Iterate on feedback. Keep the design stable.
10. On approval, export:

```bash
bash tools/to-pdf.sh cvs/<slug>/cv.html cvs/<slug>/cv.pdf
```

11. Verify:

```bash
pdfinfo cvs/<slug>/cv.pdf | grep -E 'Pages|Page size'
```

Expect A4 (595 x 842 pts). A one-page CV should report `Pages: 1`.

12. Report the HTML and PDF paths.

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

## File layout

```
profile.md
cvs/<slug>/job.md
cvs/<slug>/cv.html
cvs/<slug>/cv.pdf
cvs/<slug>/assets/...
```

## Definition of done

- `cvs/<slug>/cv.html` opens and looks correct.
- `cvs/<slug>/cv.pdf` exists, is A4, and has the expected page count.
- `job.md` records the source and any gaps.
- No personal data was committed.
