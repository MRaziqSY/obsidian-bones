extends GdUnitTestSuite
## GdUnit4 tests for the 3D height-grid reachability (K16).

const MAIN_3D := preload("res://scripts/main_3d.gd")

func test_stairs_are_reachable() -> void:
	var h := [[0.0, 0.5, 1.0, 1.5]]
	assert_bool(HeightReach.is_reachable(h, Vector2i(0, 0), Vector2i(3, 0))).is_true()

func test_step_too_high_blocks() -> void:
	var h := [[0.0, 1.0]]
	assert_bool(HeightReach.is_reachable(h, Vector2i(0, 0), Vector2i(1, 0), 0.5)).is_false()

func test_hole_blocks() -> void:
	var h := [[0.0, -1.0, 0.0]]
	assert_bool(HeightReach.is_reachable(h, Vector2i(0, 0), Vector2i(2, 0))).is_false()

func test_sample_arena_goal_reachable() -> void:
	assert_bool(HeightReach.is_reachable(MAIN_3D.HEIGHTS, Vector2i(0, 0), Vector2i(4, 2))).is_true()
