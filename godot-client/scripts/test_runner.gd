extends MainLoop

# Simple test runner for Godot
# This is a basic implementation - in production, use GUT or another testing framework

var tests_passed = 0
var tests_failed = 0
var test_results = []
var scene_tree: SceneTree
var root_node: Node

func _initialize():
	print("Initializing test runner...")
	# Create a minimal scene tree for testing
	scene_tree = SceneTree.new()
	root_node = Node.new()
	root_node.name = "TestRoot"
	scene_tree.root.add_child(root_node)

func _process(_delta):
	# Run tests once
	if tests_passed == 0 and tests_failed == 0:
		run_all_tests()
		return true # Exit after running tests
	return false

func run_all_tests():
	print("Running Godot tests...")
	test_results.clear()
	tests_passed = 0
	tests_failed = 0

	# Run individual test files
	run_test("res://tests/test_player_setup.gd")
	run_test("res://tests/test_cooperative_combat.gd")
	run_test("res://tests/test_voice_chat.gd")
	run_test("res://tests/test_world_generation.gd")
	run_test("res://tests/test_pvp_coliseum.gd")
	run_test("res://tests/test_skill_balance.gd")
	run_test("res://tests/test_integration.gd")

	print("\nTest Results:")
	print("Passed: ", tests_passed)
	print("Failed: ", tests_failed)
	print("Total: ", tests_passed + tests_failed)

func run_test(test_path: String):
	var test_script = load(test_path)
	if test_script:
		var test_instance = test_script.new()
		if test_instance.has_method("set_test_runner"):
			test_instance.set_test_runner(self)
		if test_instance.has_method("set_root_node"):
			test_instance.set_root_node(root_node)
		test_instance.run_tests()
		if test_instance.has_signal("test_completed"):
			await test_instance.test_completed
		tests_passed += test_instance.get("passed", 0)
		tests_failed += test_instance.get("failed", 0)
	else:
		print("Failed to load test: ", test_path)
		tests_failed += 1

func assert_true(condition: bool, message: String = ""):
	if condition:
		tests_passed += 1
		print("✓ PASS: ", message)
	else:
		tests_failed += 1
		print("✗ FAIL: ", message)

func assert_false(condition: bool, message: String = ""):
	assert_true(!condition, message)

func assert_equal(a, b, message: String = ""):
	assert_true(a == b, message + " (Expected: " + str(a) + ", Got: " + str(b) + ")")

func _finalize():
	if scene_tree:
		scene_tree.quit()
