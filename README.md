# CV Workflow for opencode

An opencode **project-level** skill that orchestrates A4 CV/resume creation. A fresh, sandboxed `cv-writer` subagent plans and designs each CV from scratch, you review the HTML in the browser, and a tool turns it into a PDF when you ask. No JSON, no templating engine, no build step.

## Requirements

- opencode
- `bash`
- Chromium or Chrome (`chromium-browser`, `chromium`, `google-chrome`, or `chrome`)
- Python 3 with Pillow (used by the preview spill measurement)
- Optional: `pdftotext` for PDF input, `unzip` or `pandoc` for DOCX input, `pdfinfo` for PDF verification

On Termux:

```bash
pkg install chromium poppler unzip python curl
pip install pillow
```

## Use

Open this repository in opencode. The skill is auto-discovered from:

```
.opencode/skills/cv-workflow/SKILL.md
```

No global install is needed; the skill is scoped to this project. Then ask:

> Make me a CV for this job: <url or pasted text>

## How it works

1. The orchestrator reads `profile.md` or interviews you.
2. The job post and any plain context you gave are saved to `cvs/active/job.md`. The orchestrator adds no tailoring notes.
3. A fresh `cv-writer` subagent reads `profile.md` + `job.md`, writes and refines its plan in `cvs/active/cv-plan.md`, then writes a brand-new `cvs/active/cv.html` inside a permission sandbox. It renders a true A4 preview PDF, reads the deterministic spill verdict, and iterates. Its full contract is in `.opencode/agents/cv-writer.md`.
4. The moment it returns, the folder is archived to `cvs/done/<slug>/` and `tools/open.sh` serves it over `http://127.0.0.1` and opens it for you.
5. You review. User-requested feedback is edited directly. A redesign starts a fresh subagent and is archived as `<slug>-v2`. On request, `tools/to-pdf.sh` renders `cvs/done/<slug>/cv.pdf`.

For a batch of links, pending jobs wait in `cvs/queue/` and are processed one at a time. Every CV gets a new `cv-writer` session; the orchestrator does not tailor or design.

All commands run from the repository root.

## What the subagent decides

`profile.md` is a context bank, not a CV. It is intentionally over-complete: every project, stack, proof point, and positioning angle lives there, and it stays there even when a particular CV does not use it.

Each CV withdraws from that bank (the full tailoring method is in `cv-writer.md`):

1. Pick one positioning angle (automation, agent engineering, product, media, healthcare, voice).
2. Select 2–4 projects that fit that angle.
3. Choose the skills that intersect the post.
4. Write the summary last, from what actually made the page.
5. Reorder experience so the most relevant evidence is first.

A focused CV beats a complete one. The bank is meant to be larger than any single CV, which is what makes one repository serve many applications.

## File layout

```
.opencode/skills/cv-workflow/SKILL.md   # orchestrator skill
.opencode/agents/cv-writer.md           # sandboxed subagent contract
tools/open.sh
tools/to-pdf.sh
tools/cv-preview.sh              # true A4 preview render for the design loop
tools/extract.sh
profile.md                       # context bank, gitignored
cvs/assets/photo.png             # one master photo, gitignored
cvs/queue/                       # pending jobs, gitignored
cvs/active/                      # the one job in progress, gitignored
cvs/done/<slug>/job.md           # archived CV, gitignored
cvs/done/<slug>/cv-plan.md
cvs/done/<slug>/cv.html
cvs/done/<slug>/cv.pdf           # only when requested
```

## Upgrading from the old layout

If this checkout predates the `cv-workflow` layout, after pulling check for leftovers and remove them:

```bash
rm -rf .opencode/skills/cv-builder   # replaced by .opencode/skills/cv-workflow
rm -rf design                        # template layouts are gone; CVs are designed from scratch
rm -f "cv general.html"              # old sample CV
```

The old `cvs/<slug>/` folders are replaced by the queue/active/done layout:

- move finished CVs to `cvs/done/<slug>/` (`job.md`, `cv-plan.md`, `cv.html`, optional `cv.pdf`)
- move pending job posts to `cvs/queue/<slug>/job.md`
- delete the old `cvs/<slug>/` folders once moved
- keep `cvs/assets/photo.png` as the single master photo

Also clear any stale `cvs/active/` contents and remove old `preview.pdf` / `preview-page*.png` files.

## The cv-writer subagent

Each CV is written by a fresh subagent with no conversation context. Its permissions are restricted by OpenCode to the active job only:

- read `profile.md`, `cvs/active/job.md`, `cvs/active/cv-plan.md`, `cvs/active/cv.html`, and `cvs/active/preview*.png`
- edit `cvs/active/cv.html`, `cvs/active/job.md`, and `cvs/active/cv-plan.md`
- run only `bash tools/cv-preview.sh` (with its `--shot` and `--clean` flags)
- fetch job URLs over the network
- reference the photo at `assets/photo.png`, which it can never open

It cannot see the queue, archived CVs, other job posts, or the rest of the repository. That is what keeps every design independent and unique.

## Tools

Run these from the repository root.

```bash
# Open a CV in the browser (serves it over http://127.0.0.1 and prints the URL)
bash tools/open.sh cvs/done/acme/cv.html

# Render the active CV to a true A4 preview PDF and print the spill verdict
bash tools/cv-preview.sh

# Screenshot a page (96 dpi PNG) when vision is actually needed
bash tools/cv-preview.sh --shot 2

# Delete the preview artifacts
bash tools/cv-preview.sh --clean

# Render the deliverable PDF (verifies page size and count when pdfinfo is available)
bash tools/to-pdf.sh cvs/done/acme/cv.html cvs/done/acme/cv.pdf

# Extract text from an old CV
bash tools/extract.sh old-cv.pdf
```

## Why `open.sh` uses a local server

On Android, `termux-open` on a `file://` URI exits `0` but opens nothing: the Termux app cannot hand a local file URI to a modern browser. `tools/open.sh` therefore serves the CV's folder over `http://127.0.0.1` and opens that URL with `termux-open-url`, which works. A server is started per directory and reused while it is alive; the script prints the URL it opened. On desktop it falls back to `xdg-open`/`open`.

## Privacy

Keep real personal data out of the public repo. `profile.md`, `cvs/`, and personal photos are excluded locally via `.git/info/exclude` (not `.gitignore`, so no personal file names appear in the public repo); PDFs are ignored by `.gitignore`. Do not force-add any of them.

`profile.md` is a local context bank that holds far more detail than any CV needs. It is never published, and the CVs generated from it stay local too.

## License

MIT
