# CLAUDE.md

**plinko**: a Plinko board played from Twitch chat, in Godot 4.7: a viewer types `!ball <1-385>` and a ball with their name drops at that spot (queued, one at a time, a cooldown per viewer), falls through the pegs into a scoring alley, and the score panel keeps each viewer's total; a chaos bar shakes things up. `scripts/twitchchat.gd` logs in with the git-ignored `.twitch_client` (nick, OAuth token, channel) as soon as the level starts, so a check or capture must take out the `twitchchat` and `TwitchIRCClient` nodes first, never log in.

<!-- godot-repo-setup: start (the same in every Godot repo; the godot-repo-setup skill rewrites it, so change it there, not here) -->
## Working here (shared by all the Godot repos)

- **Godot** `4.7.2`: the binaries are in the repo root, git-ignored (`Godot_v4.7.2-stable_win64.exe` the editor, `Godot_v4.7.2-stable_win64_console.exe` for checks). Import / parse check: `./Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`. The `godot` skill holds the engine know-how.
- **Checks**: `(none yet: add a headless check in tests/)`, headless (`--headless --path . -s <script>`), each exiting non-zero on a failure; CI runs them on every PR (`.github/workflows/checks.yml` or the repo's own). A long one goes in the background with a log in `tmp/`; never two at once (they share one `user://` folder).
- **Hooks** (`.claude/settings.json`, `tools/hooks/gd_check.sh`): every edit of a `.gd` file outside `tmp/` is parse-checked, and every changed one when a turn ends. They don't replace the checks.
- **Scratch files go in `tmp/`** (git-ignored, with a `.gdignore` so Godot skips it); reusable tools in `tools/` (`tools/apply.pl TARGET PATCH` applies `@@@OLD`/`@@@NEW`/`@@@END` blocks).
- **Issues** (the `github` skill): every open issue but `question`, oldest first, related ones grouped in one PR. Code it, run the checks, then ship with the `ship-issue` skill: it commits, opens the PR, waits for CI, squash-merges and confirms the release, without asking. Then back to an up-to-date `main`.
- **Every commit updates `CHANGELOG.md`**, in the player's terms: a running log, newest first, grouped by the hour in US Central time. The heading is `## yyyy-MM-dd HH:00 CST` (`CDT` in daylight saving time), from `TZ=CST6CDT,M3.2.0,M11.1.0 date "+%Y-%m-%d %H:00 %Z"` (not `America/Chicago`: Git Bash has no zone database and silently gives GMT). Add each change under the current hour's heading, made at the top if it isn't there, split into `### Added` / `### Changed` / `### Fixed` / `### Removed`; changes only developers see start with "(Development)". Never move or reword older entries. A build gets a **Build:** line naming its file at the top of its hour's entry.
- **Tests never touch the host's mouse**: simulate the cursor (mouse modes recorded, not set, under `-s` scripts; simulated events, never `warp_mouse()`).
- **Assets must be free**: CC0, or free with attribution; each model or texture in its own folder with an `ATTRIBUTION.txt` (title, author, source URL, license, use). New 3D models are made by Codex (the `create-model` skill, `AGENTS.md`).

## Boundaries

- **Never delete, move, rename, recycle or overwrite saves or user data without asking first**: the game's `user://` files and anything outside the repo. Finding a problem with them (shared storage, an old folder, a stale file) is a reason to look and report, not to act: a real migration or cleanup needs the user's go-ahead naming the data it touches. Checks and captures use test storage only. Uncommitted work is set aside (a WIP commit or a tagged stash), never discarded.
- **No unrequested CHANGELOG entries**: every commit gets its entry, but only for what that commit does; nothing for work that isn't in it, nor for changes the user didn't ask for. Committing needs the user's ask, except issue work.
- **Tools on this machine** (Windows 11; Git Bash and PowerShell 5.1): Godot (the repo root); `gh` (`C:\Program Files\GitHub CLI\gh.exe`, logged in); `git`; `codex` (Codex CLI: close its stdin, `< /dev/null`, or it waits forever); Blender (`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`, not on PATH); Perl (JSON with `JSON::PP`); Python (`py`); Node and npm; `curl`. **Not installed**: `jq`, ImageMagick, `ffmpeg`, `bc`.
<!-- godot-repo-setup: end -->
