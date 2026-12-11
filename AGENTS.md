# apple-fm-terminal

Terminal Ask CLI and opt-in zsh autocomplete powered by Apple Foundation Models. `CLAUDE.md` only imports this file.

## Commands
- Test: `swift test`
- Build: `swift build`

## Guardrails
- **Apple-provided models only**; zsh autocomplete stays opt-in.
- Verify interactive TTY/ZLE fixes in real `Terminal.app` or PTY tests — never claim a TTY race is fixed conceptually.
- For cloud work, read `docs/CLOUD-WORK.md`; follow Fleet's current `/council` and `docs/model-routing.md` policy.
- Include before/after command/test evidence in every PR. Keep repo bugs in GitHub Issues (`Closes #<n>`); cross-project status in Linear (`MON-12`).
