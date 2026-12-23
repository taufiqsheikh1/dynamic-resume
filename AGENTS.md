# CV Workflow for opencode

This repository is an opencode project with a project-level skill.

When the user asks to create, tailor, update, or export a CV:

1. Read `.opencode/skills/cv-workflow/SKILL.md`.
2. Follow it exactly.
3. Upgrading an older checkout? Clean up the stale layout first - see "Upgrading from the old layout" in `README.md`.

If you are the `cv-writer` subagent, your instructions are in `.opencode/agents/cv-writer.md`; the orchestration rules below do not apply to you.

Hard workflow:

- One job at a time in `cvs/active/`. Pending items wait in `cvs/queue/`; finished CVs (HTML and any requested PDF) live in `cvs/done/<slug>/`.
- One fresh `cv-writer` subagent per CV. Never reuse a session for a different job, even for the same company or a similar role.
- The orchestrator does not tailor. `job.md` holds the posting and plain context only - no angle, project shortlist, keywords, gaps, or design preferences - and the subagent makes every CV decision itself. Pass through only changes the user explicitly asks for.
- The CV HTML is always written from scratch by the `cv-writer` subagent. Never copy a template or reuse a previous design.
- Archive `cvs/active/` to `cvs/done/<slug>/` the moment the subagent returns. Do not wait for approval or a PDF.
- Open the archived HTML yourself with `bash tools/open.sh cvs/done/<slug>/cv.html`. Do not ask the user to open a path or link. It serves the folder over `http://127.0.0.1` and opens that URL; do not replace it with a direct `termux-open` on a `file://` path, which exits `0` but opens nothing on Android.
- Do not render a PDF until the user explicitly asks for it. `preview.pdf` is a temporary print check, not a deliverable.
- User-requested feedback is applied as targeted edits to the archived HTML. A redesign request starts a fresh `cv-writer` session and is archived as `<slug>-v2`.

## Profile philosophy

`profile.md` is a context bank, not a CV. It is private and deliberately over-complete: every project, stack, proof point, and positioning angle stays, including many that no single CV will use.

- A CV withdraws one positioning angle and 2–4 projects. It never dumps the bank and never trims it to look modest.
- Write the profile and every CV in the user's favor: strong verbs, real scope, the strongest true framing. Do not volunteer gaps, disclaimers, or weaknesses.
- A tool the user can genuinely operate belongs on a CV even if no project demonstrates it. The projects section carries the proof.
- Never fabricate employers, dates, degrees, or job titles. That is the only line that costs the user an interview.
- Keep contact details, dates, and employer names consistent with older CVs.

Never commit `profile.md`, `cvs/`, personal photos, or generated PDFs.
