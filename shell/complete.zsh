# Apple FM autocomplete: grey text that finishes the word being typed. Sourced by help.zsh, which owns Tab and Escape.
# The shell starts no process per keystroke: it writes the line to the session socket and the session waits out the pause.
zmodload zsh/net/socket 2>/dev/null || return 0
typeset -g _FMC_FD=-1 _FMC_SUFFIX='' _FMC_STATE='' _FMC_SEEN='' _FMC_BUFFER='' _FMC_SKIP_NEXT=0
typeset -g _FMC_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/apple-fm-terminal

_fmc_state() { REPLY=$PWD$'\x1f'$BUFFER$'\x1f'$CURSOR }
# Counts only (shown, accepted, dismissed), never text.
_fmc_count() { print -rn -- $1 >> $_FMC_DIR/autocomplete-events } 2>/dev/null
_fmc_close() {
  emulate -L zsh
  if (( _FMC_FD >= 0 )); then zle -F $_FMC_FD 2>/dev/null; exec {_FMC_FD}<&-; _FMC_FD=-1; fi
}
_fmc_clear() {
  emulate -L zsh
  [[ -n $_FMC_SUFFIX ]] || return 0
  [[ $POSTDISPLAY == $_FMC_SUFFIX ]] && POSTDISPLAY=''
  region_highlight=( ${region_highlight:#*memo=apple-fm} )
  _FMC_SUFFIX=''
  (( $+functions[_fmh_sync_escape] )) && _fmh_sync_escape
}
_fmc_redraw() {
  emulate -L zsh
  local REPLY; _fmc_state
  if (( _FMC_SKIP_NEXT )); then
    _FMC_SKIP_NEXT=0; _FMC_SEEN=$REPLY; _FMC_BUFFER=$BUFFER
    _fmc_close; _fmc_clear
    return 0
  fi
  [[ $REPLY == $_FMC_SEEN ]] && return
  local previous_buffer=$_FMC_BUFFER
  _FMC_SEEN=$REPLY; _FMC_BUFFER=$BUFFER
  _fmc_close; _fmc_clear
  # Don't immediately suggest the characters the user just deleted.
  [[ $previous_buffer == "$BUFFER"?* ]] && return 0
  # Skip while more input is queued (fast bursts, pending Escape/sequences) or outside normal line editing.
  (( ! PENDING && ! KEYS_QUEUED_COUNT && ! REGION_ACTIVE )) || return
  [[ -z $PREBUFFER && $CONTEXT == start && $KEYMAP == (main|emacs|viins) ]] || return
  # On only while the switch file exists, so `fm-autocomplete off` reaches every open shell.
  [[ -e $_FMC_DIR/autocomplete-on && -z $_FMH_COMMAND && -z $POSTDISPLAY && $CURSOR -eq $#BUFFER ]] || return
  [[ $#BUFFER -ge 3 && $#BUFFER -le 400 && $BUFFER != [[:space:]]* && $BUFFER != *[[:cntrl:]]* && $PWD != *[[:cntrl:]]* ]] || return
  zsocket $_FMH_SOCKET 2>/dev/null || return
  _FMC_FD=$REPLY; _FMC_STATE=$_FMC_SEEN
  local line=${BUFFER//\\/\\\\} cwd=${PWD//\\/\\\\}
  print -r -u $_FMC_FD -- '{"action":"complete","line":"'${line//\"/\\\"}'","cwd":"'${cwd//\"/\\\"}'"}' 2>/dev/null
  zle -F -w $_FMC_FD _fmc_reply
}
_fmc_reply() {
  emulate -L zsh
  local suffix='' REPLY
  IFS= read -r -u $1 suffix 2>/dev/null
  _fmc_close; _fmc_state
  (( ! PENDING && ! KEYS_QUEUED_COUNT && ! REGION_ACTIVE )) || return
  [[ -z $PREBUFFER && $CONTEXT == start && $KEYMAP == (main|emacs|viins) ]] || return
  [[ -n $suffix && $suffix != *[[:cntrl:]]* && $REPLY == $_FMC_STATE && -z $POSTDISPLAY && -z $_FMH_COMMAND ]] || return
  _FMC_SUFFIX=$suffix; POSTDISPLAY=$suffix
  region_highlight+=( "$#BUFFER $(( $#BUFFER + $#suffix )) fg=8 memo=apple-fm" )
  (( $+functions[_fmh_sync_escape] )) && _fmh_sync_escape
  _fmc_count s
  zle -R
}
# Returns 0 when grey text was showing and is now part of the line.
_fmc_accept() {
  emulate -L zsh
  [[ -n $_FMC_SUFFIX && $POSTDISPLAY == $_FMC_SUFFIX ]] || return 1
  local suffix=$_FMC_SUFFIX REPLY; _fmc_state
  _fmc_clear
  [[ $REPLY == $_FMC_STATE ]] || return 1
  BUFFER+=$suffix; CURSOR=$#BUFFER; _fmc_count a
}
_fmc_dismiss() {
  emulate -L zsh
  [[ -n $_FMC_SUFFIX ]] || return 1
  _fmc_clear; _fmc_count d; zle -R
}
_fmc_line_init() { emulate -L zsh; _FMC_SEEN=''; _FMC_BUFFER='' }
# Enter never accepts: the grey text is removed before the line runs.
_fmc_line_finish() { emulate -L zsh; _fmc_close; _fmc_clear; _FMC_SEEN='' }
# Ctrl-C ends the line without line-finish, so without this grey text or an ask preview stays in the scrollback (issue #12).
_fmc_interrupt() {
  emulate -L zsh
  local had_display=0
  [[ -n $_FMC_SUFFIX || ${_FMH_OWN_PREVIEW:-0} == 1 ]] && had_display=1
  _fmc_close; _fmc_clear
  (( $+functions[_fmh_dismiss] )) && _fmh_dismiss
  (( had_display )) && zle -R
}
_fmc_trapint() {
  emulate -L zsh
  if zle && { [[ -n $_FMC_SUFFIX || ${_FMH_OWN_PREVIEW:-0} == 1 ]] || (( _FMC_FD >= 0 )); }; then
    zle _fmc_interrupt
  fi
  return $(( 128 + $1 ))
}
# Installed only when the shell has no INT trap of its own. Traps are listed to a file because $(trap) runs in a subshell.
() {
  emulate -L zsh; setopt no_local_traps
  (( $+functions[TRAPINT] )) && return
  local file listing; file=$(mktemp -t apple-fm-traps.XXXXXX) || return
  trap >| $file; listing=$(<$file); rm -f -- $file
  [[ -n ${(M)${(f)listing}:#* INT} ]] && return
  functions[TRAPINT]=${functions[_fmc_trapint]}
}
_fmc_disable() {
  emulate -L zsh
  _fmc_close; _fmc_clear
  [[ ${functions[TRAPINT]-} == ${functions[_fmc_trapint]} ]] && unfunction TRAPINT
  add-zle-hook-widget -d line-pre-redraw _fmc_redraw; add-zle-hook-widget -d line-init _fmc_line_init
  add-zle-hook-widget -d line-finish _fmc_line_finish
  unfunction fm-autocomplete _fmc_accept _fmc_dismiss 2>/dev/null
}

fm-autocomplete() {
  emulate -L zsh
  case ${1:-} in
    on)
      mkdir -p $_FMC_DIR && : > $_FMC_DIR/autocomplete-on || return 1
      print -r -- 'Apple FM autocomplete is on. Tab or right-arrow accepts grey text; Escape dismisses it; Enter never accepts it.';;
    off)
      rm -f $_FMC_DIR/autocomplete-on
      print -r -- 'Apple FM autocomplete is off.';;
    stats)
      local events=''
      [[ -r $_FMC_DIR/autocomplete-events ]] && events=$(<$_FMC_DIR/autocomplete-events)
      print -r -- "Suggestions shown: ${#${events//[^s]/}}, accepted: ${#${events//[^a]/}}, dismissed with Escape: ${#${events//[^d]/}}. Counts only; no text is kept.";;
    *)
      [[ -e $_FMC_DIR/autocomplete-on ]] && print -r -- 'Apple FM autocomplete is on.' || print -r -- 'Apple FM autocomplete is off.'
      print -r -- 'Usage: fm-autocomplete on | off | stats';;
  esac
}

zle -N _fmc_interrupt; zle -N _fmc_reply; zle -N _fmc_redraw; zle -N _fmc_line_init; zle -N _fmc_line_finish
add-zle-hook-widget line-pre-redraw _fmc_redraw
add-zle-hook-widget line-init _fmc_line_init
add-zle-hook-widget line-finish _fmc_line_finish
