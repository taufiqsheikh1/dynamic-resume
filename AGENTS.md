# CV Builder for opencode

This repository is an opencode project with a project-level skill.

When the user asks to create, tailor, update, or export a CV:

1. Read `.opencode/skills/cv-builder/SKILL.md`.
2. Follow it exactly.

Hard workflow:

- Copy the general design (`design/one-page.html`) to `cvs/<slug>/cv.html` and edit the copy with targeted edits. Do not rewrite the whole HTML unless the design itself must change.
- Open the HTML yourself with `bash tools/open.sh cvs/<slug>/cv.html`. Do not ask the user to open a path or link. It serves the folder over `http://127.0.0.1` and opens that URL; do not replace it with a direct `termux-open` on a `file://` path, which exits `0` but opens nothing on Android.
- Do not render a PDF until the user explicitly approves the HTML.
- Render the PDF only after approval: "looks good", "approved", "make the PDF", or equivalent.

## Profile philosophy

`profile.md` is a context bank, not a CV. It is private and deliberately over-complete: every project, stack, proof point, and positioning angle stays, including many that no single CV will use.

- A CV withdraws one positioning angle and 2–4 projects. It never dumps the bank and never trims it to look modest.
- Write the profile and every CV in the user's favor: strong verbs, real scope, the strongest true framing. Do not volunteer gaps, disclaimers, or weaknesses.
- A tool the user can genuinely operate belongs on a CV even if no project demonstrates it. The projects section carries the proof.
- Never fabricate employers, dates, degrees, or job titles. That is the only line that costs the user an interview.
- Keep contact details, dates, and employer names consistent with older CVs.

Never commit `profile.md`, `cvs/`, personal photos, or generated PDFs.
