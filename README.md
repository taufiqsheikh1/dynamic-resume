# CV Builder for opencode

An opencode **project-level** skill that builds and tailors A4 CVs/resumes. The agent writes a standalone HTML CV, you review it in the browser, and one tool turns it into a PDF. No JSON, no templating engine, no build step.

## Requirements

- opencode
- `bash`
- Chromium or Chrome (`chromium-browser`, `chromium`, `google-chrome`, or `chrome`)
- Optional: `pdftotext` for PDF input, `unzip` or `pandoc` for DOCX input, `pdfinfo` for PDF verification

On Termux:

```bash
pkg install chromium poppler unzip python curl
```

## Use

Open this repository in opencode. The skill is auto-discovered from:

```
.opencode/skills/cv-builder/SKILL.md
```

No global install is needed; the skill is scoped to this project. Then ask:

> Make me a CV for this job: <url or pasted text>

## How it works

1. The agent reads `profile.md` or interviews you.
2. It saves the job post to `cvs/<slug>/job.md`.
3. It copies the approved design to `cvs/<slug>/cv.html` and edits the HTML directly.
4. You review the HTML in a browser — `tools/open.sh` serves the CV over `http://127.0.0.1` and opens it for you.
5. On approval, `tools/to-pdf.sh` renders `cvs/<slug>/cv.pdf`.

All commands run from the repository root.

## How tailoring works

`profile.md` is a context bank, not a CV. It is intentionally over-complete: every project, stack, proof point, and positioning angle lives there, and it stays there even when a particular CV does not use it.

Each CV withdraws from that bank:

1. Pick one positioning angle (automation, agent engineering, product, media, healthcare, voice).
2. Select 2–4 projects that fit that angle.
3. Choose the skills that intersect the post.
4. Write the summary last, from what actually made the page.
5. Reorder experience so the most relevant evidence is first.

A focused CV beats a complete one. The bank is meant to be larger than any single CV, which is what makes one repository serve many applications.

## File layout

```
.opencode/skills/cv-builder/SKILL.md
design/one-page.html
design/multi-page.html
design/assets/photo-placeholder.svg
tools/open.sh
tools/to-pdf.sh
tools/extract.sh
profile.md                 # context bank, gitignored
cvs/<slug>/job.md          # generated, gitignored
cvs/<slug>/cv.html         # generated, gitignored
cvs/<slug>/cv.pdf          # generated, gitignored
cvs/<slug>/assets/...      # generated, gitignored
```

## Design templates

- `design/one-page.html` — sidebar layout, exactly A4, for the normal one-page CV.
- `design/multi-page.html` — single-column flow, for long CVs. Uses `@page A4`, `break-inside: avoid`, and `break-after: avoid` so pages break predictably.

The one-page template is derived from the original `cv3.html` design.

## Tools

Run these from the repository root.

```bash
# Open a CV in the browser (serves it over http://127.0.0.1 and prints the URL)
bash tools/open.sh cvs/acme/cv.html

# Render to PDF (verifies page size and count when pdfinfo is available)
bash tools/to-pdf.sh cvs/acme/cv.html cvs/acme/cv.pdf

# Extract text from an old CV
bash tools/extract.sh old-cv.pdf
```

## Why `open.sh` uses a local server

On Android, `termux-open` on a `file://` URI exits `0` but opens nothing: the Termux app cannot hand a local file URI to a modern browser. `tools/open.sh` therefore serves the CV's folder over `http://127.0.0.1` and opens that URL with `termux-open-url`, which works. A server is started per directory and reused while it is alive; the script prints the URL it opened. On desktop it falls back to `xdg-open`/`open`.

## Privacy

Keep real personal data out of the public repo. `profile.md`, `cvs/`, photos, and PDFs are ignored by `.gitignore`. Do not force-add them.

`profile.md` is a local context bank that holds far more detail than any CV needs. It is never published, and the CVs generated from it stay local too.

## License

MIT
