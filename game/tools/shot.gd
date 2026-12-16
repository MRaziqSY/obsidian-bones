extends SceneTree
## Screenshot of a scene from the real renderer (shot pool / docs, idea I14). Not headless: a window opens briefly.
## Run: godot --path game -s res://tools/shot.gd -- --scene=res://scenes/main.tscn --out=C:/path/shot.png --frames=30

var _scene := "res://scenes/main.tscn"
var _out := "user://shot.png"
var _frames := 30

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="): _scene = a.substr(8)
		elif a.begins_with("--out="): _out = a.substr(6)
		elif a.begins_with("--frames="): _frames = int(a.substr(9))
	root.add_child(load(_scene).instantiate())

func _process(_delta: float) -> bool:
	_frames -= 1
	if _frames > 0:
		return false
	var img := root.get_texture().get_image()
	img.save_png(_out)
	print("shot saved: ", _out)
	return true
