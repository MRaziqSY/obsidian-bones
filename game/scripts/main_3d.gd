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
			mesh.position = Vector3(x, (h + 0.2) / 2.0 - 0.2, z)
			add_child(mesh)
	var cam := Camera3D.new()
	cam.position = Vector3(2, 5, 7)
	add_child(cam)
	cam.look_at(Vector3(2, 0.5, 1))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
