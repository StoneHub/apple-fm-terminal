# Terminal Ask status

## Current release: `v0.3.0-preview.5` (2026-12-20)

- Published script-install prerelease `v0.3.0-preview.5` (PR `#35`, `4de2e37`), verified on macOS 27.3 and installed locally at `~/.local/share/apple-fm-terminal`.
- Issue `#12` (Terminal.app editing/garbling races) is closed; `fm-autocomplete` stays opt-in (off by default).
- Open issues: `#17` (signed/notarized DMG & second-Mac gates only), `#24` (bash autocomplete), `#9`, `#3`.

## Historical: Terminal Ask 0.2.0 local preview

Outcome: integrate explicit help into normal zsh, using the existing AppleFM Swift
library. The install wizard owns setup/removal; Tab insertion and Enter execution
remain separate. Tracking: https://github.com/StoneHub/apple-fm-terminal/issues/16.

AppleFM is pinned to published revision 5b937241b0236f892af28588e75a78dd557acf21.
The compiled helper owns native generation; Python retains the proven PTY/context
transport for this slice. No shared-library source changes are required.

The normal-shell setup uses guarded .zshenv/.zshrc blocks so user initialization
runs once. Shell settings/history are preserved; emacs/vi bindings are captured
and restored, and an existing ask command is not replaced. Context pause/clear,
nested-shell exclusions, cancellation, bounded retention and script isolation
are part of the checked contract.

Task ownership: this chat owns build/, dist/, temporary PTYs/test homes and the
local installation. Build and package staging are disposable after installation
and verification. Keep installed files and private setup backups for use/removal;
keep the historical prototype source branch as the original experiment. No
persistent service or unrelated process is to be stopped for this task.

Finish line: focused checks, native generation, setup through the actual wizard,
installed binary readback, new normal-shell acceptance, source on main remotely,
and an updated issue. Public release/package-manager publication is not requested.

## Verified October 17, 2026

- Release build linked the pinned AppleFM Swift library. Native availability is
  `available`; no `/usr/bin/fm` call is used.
- 13 focused checks passed: normal startup once, aliases/options, custom vi Tab,
  existing ask preservation, cancellation/typeahead, scripts, context bounds,
  pause/resume, nested-shell isolation, idempotent wizard, symlinks, malformed
  block refusal and uninstall preservation.
- The checksum-verified local archive was installed through the actual wizard.
  Original .zshenv/.zshrc content outside managed blocks compared byte-for-byte.
- Installed model-helper SHA-256 equals the built payload:
  ba8d98ac436b33703fb1267d5e703fd819dfbb808d91f05e4eb689a2f2a970f0.
- A new normal login PTY using Monroe's real settings loaded help and kept the
  normal prompt. Native generation corrected the captured sw_vers error. Tab
  inserted the command with no execution; a separate Enter returned the version.
  This establishes installed PTY behavior, not a physical Terminal.app key trial.
- Existing user windows/prototype processes were not stopped. Open a new tab to
  use the installed setup. Physical Terminal.app polish, other shell plugins,
  full-screen compatibility and an actual SSH host remain dogfood checks.

Cleanup disposition: stop all task-created sessions and remove task-owned build/,
dist/, test directories and Python cache files after the installed readback. Keep
only source, the installed payload/private setup backups, and the historical
prototype branch. Public release and Homebrew publication remain separate.

## Packaging cleanup verified October 18, 2026

- Release archives suppress macOS AppleDouble generation and exclude existing
  `._*` and `.DS_Store` entries. Directory installs also filter these entries.
- Upgrades remove genuine AppleDouble sidecars only for package-owned paths;
  unrelated files and similarly named ordinary text files are preserved.
- `python3 tests/packaging.py` passed on macOS: real extended attributes,
  archive creation/extraction, dirty directory installs, upgrade cleanup,
  payload/inventory checks and unrelated-file preservation. Shell syntax passed.
- Existing installed metadata debris was removed and the installer updated;
  shell settings and running/model behavior were unchanged. No Swift rebuild
  was needed for this packaging-only change.
- Test when using the next package: install/update normally; no `._*` files
  should appear in the installed payload, and normal shell startup should work.

Cleanup: packaging tests remove their isolated homes, archives and staging
folders. No build/dist outputs, temporary processes or test installs retained.

## Self-contained preview candidate - October 18, 2026

Version 0.3.0-preview.1. Public publication remains on hold. The staged public
package uses the published AppleFM revision; private local overlays are excluded.

- Private CPython 3.12.15 runtime (python-build-standalone 20261013, arm64)
  bundled with checksum-pinned provenance and dependency licenses. No user-side
  Xcode, developer tools or separate Python install is required. Runtime is
  isolated from Python environment/user packages, with bytecode writes disabled.
- macOS 26+, native Apple Silicon and model readiness checked before activation.
  Users launch Install.command from the disk image/folder, complete the existing
  wizard, and open a normal zsh tab. Managed settings and Tab/Enter stay separate.
- Build/13 focused shell checks and metadata packaging regression passed. Exact
  archive tested with external Python/Swift/Xcode commands deliberately failing,
  poisoned Python environment, native model generation, actual shell-buffer
  insertion before Enter, idempotent update and full runtime removal. Original
  shell bytes and unrelated files preserved. PTY proof is not physical GUI proof.
- Added explicit-identity Mach-O signing, disk image signing, notarytool submit,
  acceptance/stapling/assessment and checksum generation. No certificate is chosen
  automatically. No GitHub release, tag or asset upload occurs in preparation.
- Local tar/disk image candidates prepared (approximately 22/29 MB; payload 58 MB).

Remaining gates: maintainer's Developer ID Application identity and notarytool
profile, accepted/stapled notarization, quarantine/Terminal.app installation on a
second supported Mac without developer tools (including intended macOS 26 minimum),
and actual SSH/custom-shell trial. Publication requires separate authorization.
See docs/preview-release.md for the exact procedure and draft release notes.

Cleanup owner: Terminal task. Remove build/compiler/download/staging/test outputs
after final readback. Keep only final dist/ candidates/checksums for Monroe's
review until replaced or publication is cancelled. No temporary test runtime or
service should survive this task.

## December 4 release checkpoint

The public release is still v0.1.0 (legacy autocomplete). The v0.3.0-preview.1
Terminal Ask candidate is not published. The local signing inventory has no
Developer ID Application identity for the intended maintainer; an Apple
Development identity is not sufficient. Keep the October unsigned artifacts in
dist/ as local reference only; they also predate the trigger-key fix on main.
Current main built successfully and passed all 13 shell checks, the packaging
regression and the trigger-binding PTY replay (`./pty-bindings.exp`). Temporary
build and staging outputs were removed; the old dist/ candidate was untouched.

Next action (Terminal maintainer, [#17](https://github.com/StoneHub/apple-fm-terminal/issues/17)):
provide the intended Developer ID Application identity and notarytool profile,
then rebuild from current main and verify notarization, quarantined second-Mac
installation and SSH behavior before publishing the preview.

## December 4 decision: script-install prerelease

Monroe chose to publish 0.3.0-preview.1 as a script-install GitHub prerelease
and defer the notarized disk image. Signing, notarization and the second-Mac
trial stay open in #17 as gates for the disk image only. README and
docs/preview-release.md describe the script route; artifacts are rebuilt from
current main before upload.

## December 4: 0.3.0-preview.2

Adds follow-up questions (the last three exchanges, memory only, cleared by
`ask --clear` and `--pause`) and an "Answered on this Mac in N s." line.
0.3.0-preview.1 was never published; preview.2 is the first public preview.


## Autocomplete (2026-12-05, first shipped in 0.3.0-preview.3)

`shell/complete.zsh` plus a `complete` action in `terminal-session`. Off by
default; `fm-autocomplete on` enables it.

Measured with `python3 scripts/measure-completion.py --runs 3` on the 40 cases in
`tests/completion-cases.txt` (Mac, real model):

| Case type | good | nothing | wrong |
| --- | --- | --- | --- |
| finish a command | 9 | 6 | 0 |
| finish a subcommand | 39 | 3 | 0 |
| finish a path | 21 | 6 | 0 |
| options and new words (nothing expected) | 0 | 36 | 0 |
| all, after filters | 69 | 51 | 0 |

The model's unfiltered reply matched the expected line in 9 of 120 requests. It
finishes command and subcommand names and invents arguments, options and file
names (`rm -r` got every file in the folder; `xarg` got `xarg rm -rf
backup.tar.gz`). So only the word being typed is finished, and file and command
names come from the disk, not the model.

Model request time varied between passes: median 0.43 s in one pass of 40 and
0.99 s in a pass of 120 (p90 1.52 s, slowest 2.64 s). The 0.35 s pause is on top.

Issue #12 leads addressed in this design: the redraw hook starts no process and
does not call `zle -R` (the shell writes to the session socket; the session
waits out the pause), there are no helper subshells for Ctrl-Z to stop, and
Ctrl-C erases the grey text. Monroe checked it by eye in Terminal.app on 2026-12-06 (`cd GitRep` showed grey `os/`).


## Terminal-typed commands (2026-12-08, first shipped in 0.3.0-preview.4)

With preview.3 installed, Terminal.app opened `.command` files and `do script`
windows but never ran their command. Two causes, two fixes: the session's switch
to raw mode flushed input Terminal had already typed (#26), and Terminal waits
for the tab's shell process to own the terminal before typing a `.command` path,
which the session, running as the shell's child, prevented (#28). The managed
`.zshenv` block now execs the session; a session that cannot start replaces
itself with an ordinary zsh. Checked in Terminal.app on 2026-12-08: a
double-clicked `.command` ran within 2 s.


## Issue #12 editing and autocomplete hardening (first shipped in 0.3.0-preview.5)

Follow-up fixes on top of 0.3.0-preview.4 for typed-text garbling and editing
glitches in Terminal.app (#12):

- **PR #30 (`2f283d9`)**: suppress immediate autocomplete re-suggestion after
  backspacing characters.
- **PR #31 (`4b4aca9`)**: preserve outer PTY `termios` (including `iutf8`) on
  the inner PTY, unbind bare `Escape` at rest in emacs mode, harden `ksharrays`
  and `Ctrl-C` preview clearing.
- **PR #32 (`e2a20b2`)**:
  - Skip starting/displaying autocomplete while ZLE has queued input
    (`PENDING` / `KEYS_QUEUED_COUNT`), an active region, a `PS2` continuation
    (`PREBUFFER`), or a non-insert keymap (`vicmd`, `isearch`, `menuselect`).
    Fixes a `vi`-mode race where fast typing followed by `Escape` got swallowed
    by autocomplete instead of entering command mode, and avoids opening a
    socket per keystroke during fast bursts.
  - Clear grey autocomplete and `ask` previews on `isearch-update` (`Ctrl-R`)
    and before bracketed paste (skipping the immediate post-paste redraw).
  - Guard `os.listdir` over `PATH` and return an empty completion instead of
    JSON `{"error": ...}` on the plain-text completion socket so errors can
    never leak into `POSTDISPLAY`.

Verified on macOS 27.3 (26C60) on 2026-12-20: full automated suite (`check.py`
28/28, `packaging.py` 1/1, `browser.py` 3/3, `preview.py` 3/3), 9/9 PTY stress
scenarios, and live `Terminal.app` checks (both default off mode and isolated
`fm-autocomplete on`, including Monroe's physical `Terminal.app` `git sta` check).
Autocomplete remains opt-in (`fm-autocomplete on`, off by default).
