extends GdUnitTestSuite
## GdUnit4 tests for the reachability validator (pattern for every new level).

func test_sample_level_is_reachable() -> void:
	var level := PackedStringArray([
		"..........",
		"........G.",
		"......####",
		"S.........",
		"####..####",
	])
	assert_bool(Reachability.is_reachable(level, 2, 3)).is_true()

func test_wall_too_high_is_not_reachable() -> void:
	var level := PackedStringArray([
		".....G",
		".....#",
		".....#",
		"S....#",
		"######",
	])
	# Goal stands on a 3-high wall: rise 3 > max_rise 2.
	assert_bool(Reachability.is_reachable(level, 2, 3)).is_false()

func test_gap_too_wide_is_not_reachable() -> void:
	var level := PackedStringArray([
		"S.......G",
		"#.......#",
	])
	assert_bool(Reachability.is_reachable(level, 2, 3)).is_false()

func test_main_level_is_reachable() -> void:
	assert_bool(Reachability.is_reachable(MainLevel.rows(), 2, 3)).is_true()
