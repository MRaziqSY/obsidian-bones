class_name MainLevel
extends RefCounted
## The 2D sample level as data (content as data, idea I12). Rendered by main.gd, validated by tests.

const TILE := 32
const ROWS: Array[String] = [
	"....................",
	"................G...",
	"............######..",
	"........###.........",
	"....###.............",
	"S...................",
	"####################",
]

static func rows() -> PackedStringArray:
	return PackedStringArray(ROWS)
