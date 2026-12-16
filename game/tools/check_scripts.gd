extends SceneTree
## Loads every GDScript outside addons/ and tests/ so parse errors fail CI early.
## Run: godot --headless --path game -s res://tools/check_scripts.gd

func _init() -> void:
	var bad := 0
	for path in _scan("res://"):
		var s := load(path) as GDScript
		if s == null or not s.can_instantiate() and not s.is_abstract():
			push_error("script failed: %s" % path)
			bad += 1
	print("check_scripts: %d failed" % bad)
	quit(1 if bad > 0 else 0)

func _scan(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		if d.begins_with(".") or d in ["addons", "tests", "build"]:
			continue
		out.append_array(_scan(dir.path_join(d)))
	return out
