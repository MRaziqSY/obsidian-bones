class_name Reachability
extends RefCounted
## Pure reachability check for a 2D platformer level stored as text (W6, idea I10).
## '#' solid, '.' empty, 'S' start, 'G' goal. A cell is "standable" when it is empty and the cell below is solid.
## Moves: walk to a neighbour standable cell; fall straight down from a ledge; jump up to max_rise rows
## and across up to max_gap empty columns, if the column above the start is free (headroom).

static func _solid(rows: PackedStringArray, r: int, c: int) -> bool:
	if r >= rows.size():
		return false  # below the level = bottomless pit
	if r < 0 or c < 0 or c >= rows[r].length():
		return true
	return rows[r][c] == "#"

static func _standable(rows: PackedStringArray, r: int, c: int) -> bool:
	return not _solid(rows, r, c) and _solid(rows, r + 1, c)

static func _find(rows: PackedStringArray, ch: String) -> Vector2i:
	for r in rows.size():
		var c := rows[r].find(ch)
		if c >= 0:
			return Vector2i(r, c)
	return Vector2i(-1, -1)

static func is_reachable(rows: PackedStringArray, max_rise: int = 2, max_gap: int = 3) -> bool:
	var start := _find(rows, "S")
	var goal := _find(rows, "G")
	if start.x < 0 or goal.x < 0:
		return false
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		if cur == goal:
			return true
		for nxt in _moves(rows, cur, max_rise, max_gap):
			if not seen.has(nxt):
				seen[nxt] = true
				queue.append(nxt)
	return false

static func _moves(rows: PackedStringArray, cur: Vector2i, max_rise: int, max_gap: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var r := cur.x
	var c := cur.y
	# headroom: how many free cells above the start
	var head := 0
	while head < max_rise and not _solid(rows, r - head - 1, c):
		head += 1
	for dir in [-1, 1]:
		for dx in range(1, max_gap + 2):
			var tc: int = c + dir * dx
			if _solid(rows, r, tc) and _solid(rows, r - head, tc):
				break
			# land at the same height or up to `head` rows higher
			for up in range(0, head + 1):
				if _standable(rows, r - up, tc):
					out.append(Vector2i(r - up, tc))
			# fall down from this column
			var fr := r
			while not _solid(rows, fr + 1, tc) and fr + 1 < rows.size():
				fr += 1
			if fr != r and _standable(rows, fr, tc):
				out.append(Vector2i(fr, tc))
	return out
