# Apple FM Terminal 0.3.0-preview.5

Ask Apple's on-device model for help in your normal zsh session. No separate
Python install, Xcode, Jot or API account is required. This preview includes its
own private runtime and a setup wizard that preserves existing shell settings.

Use ask or Ctrl-X then ?. Review the explanation and proposed command; Tab
inserts it, and a separate Enter executes it. Normal completion remains available.
Scripts never trigger help. Recent bounded session context stays in memory.
The last three questions and answers are kept in memory so a follow-up question
is understood; ask --clear forgets them. Each answer ends with how long it took.

New in preview.5: terminal editing and opt-in autocomplete hardening (#12, #30,
#31, #32). Preserves outer PTY `termios` (`iutf8`) for clean UTF-8/CJK
backspacing, leaves bare `Escape` unbound at rest in emacs mode, stops
autocomplete from immediately re-suggesting deleted characters, clears grey
suggestions and `ask` previews on `Ctrl-C`, `Ctrl-R` (`isearch`), and bracketed
paste, skips autocomplete during queued input bursts / `vi` `Escape` / `PS2`
continuations, and prevents socket errors from leaking into the prompt.
Autocomplete remains opt-in (`fm-autocomplete on`, off by default).

New in preview.4: commands that Terminal types into a new tab now run.
Double-clicked `.command` files and AppleScript `do script` windows opened but
never ran their command with preview.3 installed (#26, #28). If you are updating
from preview.3, run the install command from a Terminal tab that is already open;
a double-clicked `Install.command` hits the same bug until the update is in place.

New in preview.3: autocomplete, off by default. `fm-autocomplete on` shows grey
text that finishes the word being typed: a file or folder name or a command name
when exactly one matches (no model is used), or a subcommand of tools such as
git, brew, npm, docker and swift (the on-device model is asked). Tab or
right-arrow accepts, Escape dismisses, Enter never accepts. It does not suggest
options or new arguments.

Requires a native Apple Silicon Mac running macOS 26 or later with Apple
Intelligence enabled and its model downloaded. Install with:

    sh -c "$(curl -fsSL https://github.com/StoneHub/apple-fm-terminal/releases/download/v0.3.0-preview.5/install.sh)"

Complete the wizard and open a new Terminal tab. The package is not signed with
a Developer ID and is not notarized; a notarized disk image is planned.

Use apple-fm-terminal doctor for status, disable to remove the shell integration,
and uninstall to remove the installed package. There is no login item or permanent
model service. Settings backups are private; package updates exclude macOS
metadata debris. Model proposals still need review for correctness.

Preview limitations: zsh only; no guarantee of compatibility with every prompt or
completion plugin. Remote use requires installation and model readiness on the
remote Mac. No automatic execution, cloud fallback or unattended error fixing.
