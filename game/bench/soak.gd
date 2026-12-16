extends Node
## Soak test (idea I19): repeatedly loads and frees the 2D and 3D samples for --minutes,
## sampling memory, object count and frame time. Writes CSV for bones.ps1 soak / soak.yml.

var _minutes := 10.0
var _out := "user://soak.csv"
var _end_ms := 0
var _next_sample := 0
var _interval_ms := 10000
var _current: Node = null
var _cycle := 0
var _file: FileAccess
var _t0 := 0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--minutes="): _minutes = float(a.substr(10))
		elif a.begins_with("--out="): _out = a.substr(6)
	_t0 = Time.get_ticks_msec()
	_end_ms = _t0 + int(_minutes * 60000.0)
	_interval_ms = clampi(int(_minutes * 60000.0 / 30.0), 500, 10000)
	_file = FileAccess.open(_out, FileAccess.WRITE)
	if _file == null:
		push_error("cannot write %s" % _out)
		get_tree().quit(1)
		return
	_file.store_line("t_s,memory_mb,objects,frame_ms,cycles")

func _process(_delta: float) -> void:
	if _current:
		_current.queue_free()
	var path := "res://scenes/main.tscn" if _cycle % 2 == 0 else "res://scenes/main_3d.tscn"
	_current = load(path).instantiate()
	add_child(_current)
	_cycle += 1
	var now := Time.get_ticks_msec()
	if now >= _next_sample:
		_next_sample = now + _interval_ms
		_file.store_line("%.1f,%.2f,%d,%.3f,%d" % [
			(now - _t0) / 1000.0,
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			Performance.get_monitor(Performance.OBJECT_COUNT),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			_cycle])
		_file.flush()
	if now >= _end_ms:
		_file.close()
		get_tree().quit(0)
