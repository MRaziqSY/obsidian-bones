extends Node
## Headless performance smoke test (idea I18). Loads the 2D and 3D samples plus a typical load,
## runs FRAMES frames and writes frame/memory numbers as JSON for bones.ps1 bench / perf.yml.
## Args (after --): --out=<path> --frames=<n> --load=<sprites>

var _frames := 300
var _load := 1500
var _out := "user://bench.json"
var _samples: Array[float] = []
var _peak_mem := 0.0
var _start_ms := 0
var _movers: Array[Node2D] = []

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): _out = a.substr(6)
		elif a.begins_with("--frames="): _frames = int(a.substr(9))
		elif a.begins_with("--load="): _load = int(a.substr(7))
	_start_ms = Time.get_ticks_msec()
	add_child(load("res://scenes/main.tscn").instantiate())
	add_child(load("res://scenes/main_3d.tscn").instantiate())
	for i in _load:
		var n := Sprite2D.new()
		n.position = Vector2(randf() * 640.0, randf() * 360.0)
		add_child(n)
		_movers.append(n)

func _process(_delta: float) -> void:
	if _samples.size() >= _frames:
		return
	var t0 := Time.get_ticks_usec()
	for n in _movers:
		n.position.x = fmod(n.position.x + 1.0, 640.0)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0 + Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	_samples.append(ms)
	_peak_mem = maxf(_peak_mem, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
	if _samples.size() >= _frames:
		_finish()

func _finish() -> void:
	var sorted := _samples.duplicate()
	sorted.sort()
	var total := 0.0
	for s in _samples: total += s
	var result := {
		"frames": _samples.size(),
		"frame_ms_avg": total / _samples.size(),
		"frame_ms_p99": sorted[int(sorted.size() * 0.99) - 1],
		"memory_mb_peak": _peak_mem,
		"startup_ms": _start_ms,
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"godot": Engine.get_version_info().string,
	}
	var f := FileAccess.open(_out, FileAccess.WRITE)
	if f == null:
		push_error("cannot write %s" % _out)
		get_tree().quit(1)
		return
	f.store_string(JSON.stringify(result, "  "))
	f.close()
	print("BENCH ", JSON.stringify(result))
	get_tree().quit(0)
