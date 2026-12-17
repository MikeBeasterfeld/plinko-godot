#!/usr/bin/env bash
# Claude Code hook: parse-check GDScript with Godot (about a second a file).
#   gd_check.sh post   PostToolUse on Edit|Write: checks the .gd file just edited.
#   gd_check.sh stop   Stop: checks every .gd file changed in the working tree (git status).
# A parse error exits 2 with the errors on stderr, which Claude Code hands back to Claude.
# A check that couldn't run (no Godot binary, a timeout, a non-zero exit with no error line) doesn't
# block, but says so (a note to the user, and to Claude after an edit): it never passes in silence.
# The repo's full tests are too long for a hook: run them before shipping.
# Kept the same in every Godot repo by the godot-repo-setup skill: change it there.
mode=$1
input=$(cat)
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0
field() { printf '%s' "$input" | perl -MJSON::PP -0777 -e 'my $k = shift; my $d = eval { decode_json(<STDIN>) } || {}; my @k = split /\./, $k; for (@k) { $d = ref $d eq "HASH" ? $d->{$_} : undef } print defined $d ? $d : ""' "$1"; }
# a non-blocking note: shown to the user; after an edit also handed to Claude
note() {
  printf '%s' "$1" | perl -MJSON::PP -0777 -e 'my $m = <STDIN>; my $o = { systemMessage => $m };
    $o->{hookSpecificOutput} = { hookEventName => "PostToolUse", additionalContext => $m } if $ARGV[0] eq "post";
    print JSON::PP->new->canonical->encode($o)' "$mode"
  exit 0
}

files=()
if [ "$mode" = post ]; then
  f=$(field tool_input.file_path)
  f=${f//\\//}
  case "$f" in *.gd) ;; *) exit 0 ;; esac
  root=$(pwd -W 2>/dev/null || pwd)
  rel=${f#"$root"/}; rel=${rel#"$(pwd)"/}
  case "$rel" in tmp/*|/*|?:/*) exit 0 ;; esac     # scratch scripts and files outside the repo
  files=("$rel")
else
  [ "$(field stop_hook_active)" = 1 ] && exit 0  # already sent back once: don't loop
  while IFS= read -r f; do files+=("$f"); done < <(git status --porcelain --untracked-files=all | sed -E 's/^.. //; s/.* -> //' | grep -E '\.gd$' | grep -v '^tmp/')
fi
[ ${#files[@]} -eq 0 ] && exit 0

godot=$(ls Godot_v*_console.exe 2>/dev/null | sort -V | tail -1)
[ -n "$godot" ] && godot=./$godot
errs=""; unsure=""
[ -n "$godot" ] && [ -x "$godot" ] || { unsure="no Godot_v*_console.exe in the repo root, so ${#files[@]} changed .gd file(s) were not parse-checked"$'\n'; godot=""; }
for f in "${files[@]}"; do
  [ -f "$f" ] || continue
  if [ -n "$godot" ]; then
    if [ -f tools/hooks/gd_check.gd ] && [ "$f" != tools/hooks/gd_check.gd ]; then   # loads with the autoloads (not itself: reloading the running script breaks it)
      # the autoloads' startup code runs, so user:// (saves, settings, logs) is pointed at a throwaway
      # folder: the check never reads or writes the real game data (Godot keeps it under %APPDATA%)
      out=$(APPDATA="$(pwd -W 2>/dev/null || pwd)/tmp/gd_check_data" timeout 60 "$godot" --headless --path . -s res://tools/hooks/gd_check.gd -- "res://$f" 2>&1); rc=$?
      [ $rc -eq 0 ] && ! printf '%s\n' "$out" | grep -q "^CHECKED " && rc=1
    else
      out=$(timeout 60 "$godot" --headless --path . --check-only -s "res://$f" 2>&1); rc=$?
    fi
    bad=$(printf '%s\n' "$out" | grep -E "SCRIPT ERROR|Parse Error|Compile Error" | sort -u | head -8)
    if [ -n "$bad" ]; then errs+="$f:"$'\n'"$bad"$'\n'
    elif [ $rc -eq 124 ]; then unsure+="$f: TIMED OUT after 60 s, not checked"$'\n'
    elif [ $rc -ne 0 ]; then unsure+="$f: Godot exited $rc with no error line: $(printf '%s\n' "$out" | grep -v '^[[:space:]]*$' | tail -2 | tr '\n' ' ')"$'\n'
    fi
  fi
  # the user's rule: tests and captures never touch the host's mouse, so the real pointer is set in
  # one place only (a setter that just records the mode under a script), marked `# host-mouse-ok`
  mouse=$(grep -nE 'Input\.mouse_mode[[:space:]]*=[^=]|set_mouse_mode\(|warp_mouse\(' "$f" | grep -v 'host-mouse-ok' | head -5)
  [ -n "$mouse" ] && errs+="$f: sets the real mouse directly; use the game's mouse setter (records the mode under -s scripts and captures, applies it otherwise) and simulated input events, never warp_mouse(). Mark the one line that must touch the real pointer with # host-mouse-ok:"$'\n'"$mouse"$'\n'
done
if [ -n "$errs" ]; then
  printf 'Godot script check failed:\n%s%s' "$errs" "$unsure" >&2
  exit 2
fi
[ -n "$unsure" ] && note "GDScript parse check incomplete:"$'\n'"$unsure"
exit 0
