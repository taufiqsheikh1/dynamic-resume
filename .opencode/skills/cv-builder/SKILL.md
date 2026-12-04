---
name: cv-builder
description: Build, tailor, and export A4 CVs/resumes. Use when the user asks to create a CV, tailor a CV to a job post, update an existing CV, or export a CV to PDF.
---

# CV Builder

Build one A4 CV per company/role, tailored to the job post. The conversation is the live source of truth; `profile.md` is the durable snapshot. Reuse the approved design unless the user asks for a new one.

> Run all commands from the repository root (the directory containing `AGENTS.md`). If the shell is elsewhere, run `cd "$(git rev-parse --show-toplevel)"` first.

## Hard rules

- Never fabricate employers, dates, degrees, or job titles. Those are the only things that get checked and end the conversation.
- A tool the user can genuinely operate belongs in the skills line even if no project demonstrates it. Proof belongs in the projects section, not in the skills line.
- Gaps go in `cvs/<slug>/job.md` as internal notes for interview prep. Do not advertise a gap on the CV and do not pad a section to cover it.
- Read `profile.md` at the start of every session. It is the context bank. Update it when facts change; ask the user when something contradicts the file.
- `profile.md`, `cvs/`, personal photos, and generated PDFs are gitignored. Never commit them.
- Default to one page. Use the multi-page template only when the content genuinely needs it.
- Reuse the approved design. Do not redesign per company unless the user asks.
- Be specific and confident. Quantify with real numbers where they exist; when they do not, use scope (systems built, integrations, users served, manual steps removed) instead of adjectives.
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
   - Apply the chosen positioning angle first; it drives everything below.
   - Select 2–4 projects from the bank. Lead with the flagship, then the domain match, then range.
   - Rewrite the summary last, from what actually made it onto the page.
   - Reorder experience and bullets so the most relevant evidence comes first.
   - Mirror the job post's vocabulary where it is true.
   - Move the most relevant Core skills to the top; keep the line to one or two lines.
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

- **AI automation / workflow ops:** VastPilot, workflow automation, clinical cockpit. Reliability, approval gates, manual steps removed.
- **AI agent / autonomous systems:** VastPilot, BTB-G, video pipeline agent, agent-bench. Planning, tool selection, self-checking loops.
- **AI-native product engineer:** Utopian platform, voice agent, clinical cockpit. Shipping products, not demos.
- **Media / video automation:** lyric-vid, three-generation video pipeline, audio sync work. Remotion, headless rendering, QC loops.
- **Voice / conversational AI:** Vapi voice agent, cockpit push-to-talk and transcription, TTS pipelines.
- **Healthcare-adjacent:** Commure live scribing, clinical cockpit. Encounter flow, note structure, clinician review.
- **Full-stack / web:** Utopian platform, Dhaka RMG. Auth, data modeling, admin surfaces, SEO, client delivery.
- **Bookkeeping / finance ops:** invoice and receipt extraction, reconciliation, API integrations. Keep high-stakes accuracy experience as proof; never claim accounting software you have not used.
- **SDR / healthcare ops:** US clinician communication, healthcare workflow fluency, outbound and CRM experience.
- **Data / RCM:** clinical documentation, claims and billing exposure, data quality, process improvement.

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

## File layout

All generated files are gitignored.

```text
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
