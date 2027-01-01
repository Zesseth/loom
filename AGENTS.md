# AGENTS.md — Loom

Guidance for AI agents (Mistral Vibe) working in this repository. Global
rules live in `~/.vibe/AGENTS.md`.

## Project purpose

A native Linux remote for Roon. Small backend that speaks the Core's
internal protocol, plus frontends for desktop and terminal. Unofficial and
not made by Roon Labs. See `ROADMAP.md` and `docs/` before making changes.

## Central AI memory

All notes, documentation, learnings and logs for this project are stored in
the central memory repository:

```
C:\Repos\Omat\ai-memory\projects\loom\
```

At session start run `git -C /c/Repos/Omat/ai-memory pull --ff-only`.
After saving notes there, always commit and push ai-memory. Never store
API keys or other secrets in any repository.

## Pull requests — fork drafts, upstream ready

- **PRs within this fork** (targeting `senpai`) **are created as drafts**
  (`gh pr create --draft ...`). Never mark a fork PR "Ready for review"
  without the owner's explicit, per-PR approval. GitHub Copilot automatically
  reviews all non-draft PRs; the owner gates that step personally. Draft PRs
  are not touched by Copilot review.
- **PRs against upstream** (`noas-slopware/loom`) are opened as **ready,
  complete PRs** that respect upstream's CI and review process. Upstream's own
  rules and checks apply there — the fork's protections do not extend upstream.
- If asked to open a fork PR, always open it as draft and tell the owner it is
  waiting for their review. If asked to mark it ready, confirm first:
  "Marking this ready triggers automatic Copilot review — confirm?"

### Ready-PR push discipline (Review new pushes is enabled)

Every push to a **ready** PR triggers a NEW Copilot review and consumes AI
credits (repo rulesets have `review_on_push=true`). Follow this workflow:

1. **Feature branches and draft PRs:** push freely in small increments — no
   review is triggered (`review_draft_pull_requests=false`).
2. **Ready PRs (in review):** WAIT for the Copilot review to finish, collect
   ALL fixes, and push them as ONE combined batch. Never push fix-by-fix to
   a ready PR.
3. **If small incremental changes are unavoidable on a ready PR:** ask the
   owner to convert the PR back to draft for the work period — pushes in
   draft trigger no review. Note: the draft-to-ready transition itself
   triggers a new review, so the round-trip costs one review; use judiciously.
