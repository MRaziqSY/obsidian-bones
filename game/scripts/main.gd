extends Node2D
## 2D sample: draws MainLevel as tiles, moves a square with arrows/A D + jump, shows translated hints.

const SPEED := 220.0
const JUMP := -520.0
const GRAVITY := 1400.0

var _player := CharacterBody2D.new()

func _ready() -> void:
	for r in MainLevel.ROWS.size():
		var row: String = MainLevel.ROWS[r]
		for c in row.length():
			var pos := Vector2(c, r) * MainLevel.TILE
			if row[c] == "#":
				_add_tile(pos, Color("3b3f4a"), true)
			elif row[c] == "G":
				_add_tile(pos, Color("ffd36b"), false)
			elif row[c] == "S":
				_player.position = pos + Vector2(16, 0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20, 28)
	shape.shape = rect
	_player.add_child(shape)
	var body := ColorRect.new()
	body.size = rect.size
	body.position = -rect.size / 2
	body.color = Color("7fd1ff")
	_player.add_child(body)
	add_child(_player)
	var label := Label.new()
	label.text = "%s  -  %s" % [tr("HINT_MOVE"), tr("HINT_GOAL")]
	label.position = Vector2(8, 8)
	add_child(label)

func _add_tile(pos: Vector2, color: Color, solid: bool) -> void:
	var rect := ColorRect.new()
	rect.size = Vector2.ONE * MainLevel.TILE
	rect.position = pos
	rect.color = color
	add_child(rect)
	if solid:
		var body := StaticBody2D.new()
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = pos + rect.size / 2
		body.add_child(shape)
		add_child(body)

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("ui_left", "ui_right")
	_player.velocity.x = dir * SPEED
	_player.velocity.y += GRAVITY * delta
	if _player.is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		_player.velocity.y = JUMP
	_player.move_and_slide()
