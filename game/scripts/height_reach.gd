class_name HeightReach
extends RefCounted
## Pure 3D reachability on a height grid (K16: 3D counterpart of Reachability).
## heights[z][x] = floor height in metres, -1 = hole. A walker can step up at most max_step
## and drop down at most max_drop between neighbouring cells (4-neighbourhood).

static func is_reachable(heights: Array, start: Vector2i, goal: Vector2i, max_step: float = 0.5, max_drop: float = 3.0) -> bool:
	var depth := heights.size()
	if depth == 0:
		return false
	var width: int = heights[0].size()
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		if cur == goal:
			return true
		var h: float = heights[cur.y][cur.x]
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = cur + d
			if n.x < 0 or n.y < 0 or n.x >= width or n.y >= depth or seen.has(n):
				continue
			var nh: float = heights[n.y][n.x]
			if nh < 0.0:
				continue
			if nh - h > max_step or h - nh > max_drop:
				continue
			seen[n] = true
			queue.append(n)
	return false
