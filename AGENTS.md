# Loom coding agent instructions

## Project purpose

A native Linux remote for Roon. Small backend that speaks the Core's
internal protocol, plus frontends for desktop and terminal. Unofficial and
not made by Roon Labs. See `ROADMAP.md` and `docs/` before making changes.

## Scope and style

- Write all publishable project material in English: source-code comments, documentation, UI strings, commit messages, pull-request descriptions and release notes. Chat with the user may use the user's language.
- Read the relevant source, tests, CMake files and documentation before editing. Keep changes minimal and match the surrounding C++23, QML, GTK and Python styles.
- Update affected call sites, tests and documentation together. Do not make unrelated cleanups.
- Inspect `git status` and `git remote -v` before Git operations. Remotes vary between clones; do not assume that `origin` is the upstream project.
- Use topic branches for new work. When working from a fork, fetch upstream and choose a CI-green base instead of blindly pulling the newest commit.
- Do not push, tag, publish a release, rewrite shared history, install system packages or change shared systems without explicit user approval.

## Central AI memory

All notes, documentation, learnings and logs for this project are stored in
the central memory repository:

```
C:\Repos\Omat\ai-memory\projects\loom\
```

At session start run `git -C /c/Repos/Omat/ai-memory pull --ff-only`.
After saving notes there, always commit and push ai-memory. Never store
API keys or other secrets in any repository.

## Build and tests

- Use an out-of-source CMake + Ninja build in an ignored `build-*` directory, such as `build-dev`. The project requires CMake 3.28+ and C++23.
- Enable only the components needed for the change with the `LOOM_BUILD_*` options. This keeps dependency installation and test time proportionate.
- Run the relevant tests, for example:

  ```sh
  cmake --build build-dev
  ctest --test-dir build-dev --output-on-failure
  ```

- After IPC changes, also run `python3 tools/arc/check-ipc-map.py`. After GTK icon changes, run `python3 tests/qtfree/gtk_icons.py .`.
- Report skipped or unrun tests explicitly. Never claim that a build or runtime test passed when dependencies or hardware were unavailable.
- CMake currently fixes the binary version to `1.0.0`. Record `git rev-parse --short HEAD` and the build directory when identifying a local test build.

## Runtime and audio testing

- Do not overwrite the user's existing AppImage, installed instance, settings or audio setup. Keep a known-good version available for A/B comparison.
- Start a test daemon explicitly and connect frontends with a named `--socket`; do not rely on frontend auto-spawn when testing a different binary.
- Use a unique `LOOM_DAEMON_SOCKET` or `ARC_DAEMON_SOCKET` and separate absolute `XDG_CONFIG_HOME`, `XDG_STATE_HOME`, `XDG_DATA_HOME` and `XDG_CACHE_HOME` directories.
- Never run two daemons with the same pairing token or Core identity, even on different sockets. Do not copy production pairing state into a concurrently running test instance.
- For RAAT, ARC, PipeWire, ALSA or recording changes, test the real signal path with the user's audio software, one variable at a time. Compilation alone is not an audio test.
- Check that `libraat-endpoint.so` was actually found and enabled when testing built-in RAAT output; a build without it does not exercise that path.

## Packaging

- The fork's Fedora RPM goal lives in `packaging/fedora/` (`build-in-mock.sh` and the spec files) and `packaging/repos/publish-fedora.sh`. Upstream COPR uses `packaging/rpm/`; treat these as alternative package sources and do not install both in the same test VM.
- When changing Fedora specs or workflow files, build the affected RPMs on Fedora 45 and test upgrade, reboot, systemd user units, the RAAT library and desktop launchers before publishing.
- Flatpak manifests and the AppImage build script use the local source tree.
- Manual Arch `PKGBUILD` builds default to the upstream Git repository and are not the local Fedora workflow. The AppImage script is Debian-13-oriented; do not improvise a Fedora AppImage build.
- Release update checks and About links currently point to the upstream project. Changes to fork branding or release ownership need an explicit decision.

## AI agent files

- Root and nested `AGENTS.md` files are shared project instructions and must remain tracked by Git. Mistral Vibe supports user-level, repository-level and directory-level files.
- Project-local `.vibe/` configuration and state are ignored. Personal Mistral instructions belong in `~/.vibe/AGENTS.md`, outside the repository.
- Never commit credentials, session journals, logs, tokens or real Core captures. `/tests/data/streams/` is intentionally ignored for local wire captures.

## Local issue notes

- Keep personal bug reports and requested changes in `.vibe/issues/`, with one Markdown file per bug or requested change. Use `.vibe/issues/TEMPLATE.md` as the starting point and `.vibe/issues/README.md` for the local workflow.
- The whole `.vibe/` directory is ignored. Do not commit these notes or add them with `git add -f`; they are working notes, not publishable project documentation.
- Record observations before the cause is known. Mark the upstream reproduction and suspected location as unknown until they have been investigated.

## Fork workflow

- Verify `git remote -v`: `origin` is the user's fork and `upstream` is the upstream project. Fetch both remotes before deciding what is current.
- Preserve intentional changes on `dev`; never reset or clean them away. Use a separate topic branch or worktree for an upstream fix.
- Base an upstream fix on a CI-green `upstream/senpai` commit rather than blindly taking the newest commit. Test the change before proposing it.
- **Every pull request is created as a draft** (`gh pr create --draft ...`), in this fork and against upstream. Never open a PR as ready for review, and never mark a PR ready, without the owner's explicit per-PR approval — the owner personally gates the step that triggers automatic Copilot code review. Draft PRs are not reviewed automatically. This overrides any other workflow guidance in this file.
- Before pushing a pull request, make sure the change is complete, necessary and tested. Do not publish incomplete work merely to trigger automated review; other incomplete work stays local.
- Draft pull requests may be pushed and opened online with explicit user approval when automated review of drafts is disabled. Use them for intentional early feedback.
- If asked to mark a PR ready, confirm first: "Marking this ready triggers automatic Copilot review — confirm?"
- Investigate and classify a note before filing it. Report reproducible upstream problems as English issues in `noas-slopware/loom`; keep fork-specific notes local.
- After explicit approval, push the topic branch to `origin` and open a draft pull request against upstream `senpai` from the fork. Link the upstream issue with `Fixes #...`. Do not push, open issues or pull requests, or change shared systems without explicit user approval.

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
