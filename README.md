# Apple FM Terminal

Ask questions in your normal zsh session using Apple's on-device model. Review an
explanation and one proposed command, press **Tab to insert**, and press **Enter
separately to execute**. Jot is not required.

## Install the preview

Version **0.3.0-preview.2** is a GitHub prerelease. The latest stable release,
0.1.0, is the older autocomplete prototype, not this experience.

Requirements: **macOS 26 or later**, **Apple Silicon**, native execution (not
Rosetta), zsh, and Apple Intelligence enabled with its model downloaded.
**No Xcode, developer tools, Python installation, Jot, or paid API account is
required.** A private CPython runtime is included in the package.

```sh
sh -c "$(curl -fsSL https://github.com/StoneHub/apple-fm-terminal/releases/download/v0.3.0-preview.2/install.sh)"
```

The script downloads the package from the same prerelease, verifies its SHA-256
against the release's `SHA256SUMS` (a check for a damaged download, not proof
of origin), refuses archives with unsafe paths or links,
and starts the setup wizard. Then:

1. Review the managed shell changes the wizard shows and confirm them.
2. Open a new Terminal tab and type `ask "How can I list attached disks?"`.
3. Review the proposal, press Tab to insert it, then Enter to run it.

To remove everything: `~/.local/bin/apple-fm-terminal uninstall`. After setup,
new tabs also accept the short name `apple-fm-terminal`.

**This preview is not signed with a Developer ID and is not notarized by Apple.**
Its binaries carry ad-hoc signatures only. That is why it is installed by a
plain shell script, not from a double-clickable download. To read the script
first, download `install.sh` from the release page and run `sh install.sh`. A notarized
disk image is planned and tracked in
[#17](https://github.com/StoneHub/apple-fm-terminal/issues/17); the procedure is
in [docs/preview-release.md](docs/preview-release.md).

The installer checks hardware and OS support before unpacking and checks model
readiness before changing shell files. If Apple Intelligence is not ready, finish
setup in System Settings and run `~/.local/bin/apple-fm-terminal setup` again. Uninstall also
works when shell setup was cancelled or model readiness prevented activation.

From a source checkout, the same wizard installs a locally built archive:

```sh
sh dist/install.sh --archive dist/apple-fm-terminal.tar.gz --checksums dist/SHA256SUMS
```

The install wizard previews and confirms the managed shell changes. `--yes`
applies that displayed setup without prompting. It installs the package under
`~/.local/share/apple-fm-terminal` and links `~/.local/bin/apple-fm-terminal`.
No sudo, login item or always-running model process is needed.

The wizard prepends a guarded block to your startup `.zshenv` and appends the
help bridge to your active `.zshrc`. Your original startup content runs once in
the captured shell, including normal login/profile behavior. Your prompt, aliases,
options and history settings are retained. Only ready proposals consume Tab;
ordinary completion uses the binding captured from your shell. Both emacs and
vi insert mode are supported. If `ask` already belongs to you, it is preserved;
use `fm-ask` or the shortcut instead.

Existing files receive private backups only when they actually change. Symlinks
and file permissions are preserved. Repeating setup is idempotent. Malformed
managed blocks are refused before any shell file is changed. For a custom active
`ZDOTDIR`, pass `--config-dir PATH` to `apple-fm-terminal setup` if it is not exported.

Open a new Terminal tab/window after setup. Existing shells are left alone. The
prototype's separate clean shell is no longer the main workflow.

## Use

```text
ask "Why did the last command fail?"
ask "How can I list attached disks?"
ask
ask --context
ask --clear
ask --pause
ask --resume
```

- **Ctrl-X then ?**: use the current buffer as the question, or ask about the last
  command when it is empty. Your buffer remains intact until you accept.
- **Tab**: replace the unchanged buffer with the reviewed command. It never
  executes the command. Enter without accepting does not execute a preview.
- **Enter**: execute the text actually in the shell buffer, as usual.
- **Escape** or editing: dismiss the preview. Typing/Ctrl-C during generation
  cancels it, so queued Tab/Enter cannot accept an unseen answer.
- A simple missing command offers the shortcut without starting the model.

```text
apple-fm-terminal doctor
apple-fm-terminal setup
apple-fm-terminal disable
apple-fm-terminal uninstall
```

`doctor` reports the version, interpreter, native model readiness and managed
setup. `apple-fm-help-disable` disables help immediately in the current shell and
restores bindings it still owns; `disable` removes the managed startup blocks for
future shells. `uninstall` additionally removes inventoried package files and its
backup copies, preserving unrelated files/edits. `APPLE_FM_DISABLE=1 zsh` starts
an ordinary shell without capture or help.

## Context and privacy

Each open assisted shell has one Python controller using the private bundled runtime, a local socket,
and its normal zsh. The Swift model helper runs only while you explicitly ask.
It uses the AppleFM library's typed availability and structured-generation calls.
Deadlines, one-request concurrency, prompts and command validation belong here
in Terminal. Model availability checks do not generate text.

Context stays in memory: up to five completed commands, working directories,
exit statuses and at most 1,800 characters of output each, with a 7,000-character
JSON request budget. No prompts, replies, commands or terminal output are written
to generation logs. One private temporary directory contains only the session
socket and is removed on normal exit. A forced kill can leave that small directory
behind; it contains no retained context. Apple's own model memory is separate.

The last three questions with their answers and proposed commands are also kept
in memory, so a follow-up such as `ask "and for the other disk?"` is understood.

`ask --context` shows what will be included; `ask --clear` forgets it. `--pause`
clears context and stops capture until `--resume`. Help output shown in the
terminal is not captured as command output. Nested shells, SSH sessions and common full-screen
programs are excluded from the parent shell's capture. Script output can be
included as output of the top-level script invocation, but scripts do not invoke
help or run model requests. There is no general secret detector: pause before
commands whose output you do not want included in subsequent local requests.

The shell bridge is scoped to its exact interactive shell PID. It does not load
for noninteractive scripts, `zsh -c`, pipelines or pasted command blocks, and
`ask` refuses calls from sourced scripts, functions, loops and substitutions.
Command output remains attached to a real TTY; it is not redirected through tee.
On a supported remote Mac, setup belongs on that Mac; SSH transport still needs
an actual device trial.

## Optional read-only Safari questions

The separate [Safari Agent Apple FM adapter](https://github.com/StoneHub/safari-agent/tree/main/clients/apple-fm) can answer explicit questions using tabs you grant in its Safari extension. It is an optional developer integration; it is not bundled or installed by Terminal setup. Build the adapter separately with Xcode and supply its executable, Node.js, and Safari Agent server paths explicitly:

```sh
apple-fm-terminal browser --adapter /path/to/safari-apple-fm \
  --node /path/to/node --server /path/to/safari-agent/src/server.mjs \
  --prompt 'Summarize the test page I grant to this session'
```

Pair the private bridge token shown in that terminal and grant only the intended tab. The adapter waits up to 120 seconds for a grant and exposes only `list_tabs` and `read_page`. Keep pairing tokens and page contents out of reports. Use `--check-bridge` instead of `--prompt` for a transport-only check, or `--check-model` to explicitly test on-device model invocation of `list_tabs` without reading a page; that check suppresses generated text. An already running broker on the same port must be stopped by its owner or use an explicitly selected free `SAFARI_AGENT_PORT` for this session.

This subcommand passes only your explicit question, never captured shell context. Ordinary `ask`, completion, Tab insertion and separate Enter execution retain their existing behavior. There are no browser mutation tools and no automatic browser requests. No global MCP configuration or browser permissions are changed by the launcher. From a source checkout, use `python3 scripts/management.py browser ...` before packaging an update.

## Model quality

A structured answer is not proof of command correctness. The helper checks that
an executable exists, rejects shell operators/control characters and unchanged
failed commands, and withholds known privileged/destructive commands. Specific
checks cover the observed ambiguous `sw_vers` and unrelated `diskpart` proposals.
Other flags and effects still need your review. The model may clarify or abstain.

The functional prototype is preserved on branch `prototype/terminal-ask-session`.
Native testing repaired `sw_vers -product` using captured usage output, inserted
`sw_vers --productVersion` with Tab, and ran it only after a separate Enter.

## Development and packaging

Build hosts need Xcode 27 / Swift 6.4 and Python 3.9+. These are developer
requirements only. Generation uses the existing
[AppleFM Swift library](https://github.com/StoneHub/apple-fm-swift) pinned to
`5b937241b0236f892af28588e75a78dd557acf21`, with no `/usr/bin/fm` or cloud fallback.

```sh
./scripts/build-install.sh --build-only
PYTHONDONTWRITEBYTECODE=1 python3 tests/check.py
python3 -B tests/packaging.py
./scripts/prepare-preview.sh
python3 -B tests/preview.py
```

`build/` holds disposable compiler/staging/download outputs. `dist/` holds the
reviewable disk image, archives, installer and SHA256SUMS. The private runtime is
pinned and checksum-verified from
[python-build-standalone](https://github.com/astral-sh/python-build-standalone/releases/tag/20261013).
Its interpreter, standard library, dependency license texts and provenance ship
inside `runtime/`. It adds no system-wide Python, pip commands or PATH entries.
Build-time downloads are not needed during local archive/disk image installation.
The candidate is approximately 22 MB as a tar archive, 29 MB as a disk image and
58 MB installed. Sizes vary with builds and signing.

## Autocomplete (not released yet, off by default)

`fm-autocomplete on` shows grey text that finishes the word you are typing, about
a third of a second after you stop. **Tab or right-arrow accepts it, Escape
dismisses it, Enter never accepts it.** With nothing showing, Tab and right-arrow
do what they did before. `fm-autocomplete off` turns it off in every open shell;
`fm-autocomplete stats` prints how many suggestions were shown, accepted and
dismissed (counts only).

What it finishes, and where the answer comes from:

- A file or folder name, when exactly one matches. No model is used.
- A command name, when exactly one command on `PATH` matches. No model is used.
- A subcommand of `git`, `brew`, `npm`, `docker`, `swift` and similar tools, or a
  command name with several matches. The on-device model is asked, and its
  command must exist.

It does not suggest options, new arguments, anything after `rm`, `sudo`, `doas`,
`dd` or `shred`, or text inside quotes. In measurement the model invented those
(see `STATUS.md`), so they are left to zsh's own completion.

The model request holds the typed line, the working directory, up to 50 file
names in it and the text of the last five commands. It stays on this Mac and is
not written to disk. No request is made for a line that starts with a space or
looks like it holds a secret (`token`, `password`, `Authorization`,
`export NAME=value`, a long key-like string), or while context is paused.

To measure on this Mac: `python3 scripts/measure-completion.py`. It runs
`tests/completion-cases.txt` through the real model.

The legacy suffix plugin remains in `apple-fm.zsh` for existing source consumers;
the wizard removes only its recognized old managed block during migration and
installs request-only Terminal Ask. It does not enable both Tab handlers.
In the legacy plugin, `APPLE_FM_TRIGGER` is captured when enabled: to change the
request key, disable it, set the new trigger, then enable it again. Disabling or
removing restores the captured binding even if the setting changed meanwhile.

## Apple FM and Safari projects

Part of the [Apple FM developer tools](https://monroes.tech/work/apple-fm/) family. These projects work independently and share optional local integrations:

- [Apple FM Swift](https://github.com/StoneHub/apple-fm-swift): native on-device FoundationModels library and helper.
- [Apple FM ACP](https://github.com/StoneHub/apple-fm-acp): offline, read-only ACP agent for T3 Code and Xcode.
- [Apple FM Terminal](https://github.com/StoneHub/apple-fm-terminal): request-only shell assistance with reviewed insertion and separate execution.
- [Apple FM VS Code](https://github.com/StoneHub/apple-fm-vscode): local inline suggestions, refactors and explicit image questions.
- [Safari Agent](https://github.com/StoneHub/safari-agent): agent browser tools with explicit tab access and an optional read-only Apple FM client.
- [Android OTP for Safari](https://github.com/StoneHub/android-otp-for-safari): a separate Android-to-Safari verification-code workflow.

Read each repository's requirements and release notes before installing. Public source, downloadable artifacts, signing/notarization and successful installation are separate milestones.

## License

MIT. See [LICENSE](LICENSE).
