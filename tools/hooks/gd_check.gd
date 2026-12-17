extends SceneTree
## Parse-checks the scripts named after `--` the way the game loads them: after the autoloads are in
## the tree, so their names resolve (`--check-only` doesn't register them and fails every script that
## uses one). Errors print as SCRIPT ERROR lines; one "CHECKED <path> ok|FAILED" line per script.
##   godot --headless --path . -s res://tools/hooks/gd_check.gd -- res://scripts/a.gd ...
## Run by tools/hooks/gd_check.sh. Kept the same in every Godot repo by the godot-repo-setup skill.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	for p in OS.get_cmdline_user_args():
		var s := ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE) as Script
		print("CHECKED ", p, " ok" if s and s.can_instantiate() else " FAILED")
	quit()
