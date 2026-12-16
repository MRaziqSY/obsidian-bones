extends Node3D
## 3D sample: builds a stepped height-grid arena from HEIGHTS with boxes, a camera and a light.

const HEIGHTS := [
	[0.0, 0.0, 0.5, 1.0, 1.5],
	[0.0, -1.0, 0.5, -1.0, 1.5],
	[0.0, 0.0, 0.5, 1.0, 2.0],
]

func _ready() -> void:
	for z in HEIGHTS.size():
		for x in HEIGHTS[z].size():
			var h: float = HEIGHTS[z][x]
			if h < 0.0:
				continue
			var mesh := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(1, h + 0.2, 1)
			mesh.mesh = box
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("3b3f4a").lerp(Color("8a90a8"), h / 2.0)
			box.material = mat
			mesh.position = Vector3(x, (h + 0.2) / 2.0 - 0.2, z)
			add_child(mesh)
	_add_marker(Vector3(0, 0.5, 0), Color("7fd1ff"), false)
	_add_marker(Vector3(4, 2.5, 2), Color("ffd36b"), true)
	var cam := Camera3D.new()
	cam.position = Vector3(2, 5, 7)
	add_child(cam)
	cam.look_at(Vector3(2, 0.5, 1))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)

func _add_marker(pos: Vector3, color: Color, glow: bool) -> void:
	var m := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.25
	cap.height = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if glow:
		mat.emission_enabled = true
		mat.emission = color
	cap.material = mat
	m.mesh = cap
	m.position = pos
	add_child(m)
