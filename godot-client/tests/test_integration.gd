extends "res://scripts/test_runner.gd"

# Integration test for client-server sync path
# Tests the full chain: SpacetimedbClient -> StateSyncManager -> PlayerMovement

var passed = 0
var failed = 0
var spacetimedb_client
var state_sync_manager

func run_tests():
	print("Running integration tests...")
	test_spacetimedb_client_exists()
	test_state_sync_manager_exists()
	test_debug_seed_flow()
	test_player_update_signal()

func test_spacetimedb_client_exists():
	spacetimedb_client = get_node("/root/SpacetimedbClient")
	assert_true(spacetimedb_client != null, "SpacetimedbClient autoload should exist")
	assert_true(spacetimedb_client.has_method("is_client_connected"), "SpacetimedbClient should have is_client_connected method")

func test_state_sync_manager_exists():
	state_sync_manager = get_node("/root/StateSyncManager")
	assert_true(state_sync_manager != null, "StateSyncManager autoload should exist")
	assert_true(state_sync_manager.has_method("get_player"), "StateSyncManager should have get_player method")

func test_debug_seed_flow():
	# Test that debug seed environment variable is recognized
	var debug_flag = OS.get_environment("SPACETIMEDB_DEBUG_SEED")
	if typeof(debug_flag) == TYPE_STRING and debug_flag == "1":
		print("Debug seed enabled - testing flow")
		# Wait a moment for seed to trigger
		await get_tree().create_timer(0.5).timeout
		
		# Check if player data was seeded
		var player_data = state_sync_manager.get_player(1)
		assert_true(player_data.size() > 0, "Debug seed should populate player data")
		assert_equal(player_data.get("player_id", 0), 1, "Seeded player should have ID 1")
		assert_equal(player_data.get("position_x", 0.0), 10.0, "Seeded player should have x=10.0")
		assert_equal(player_data.get("position_y", 0.0), 5.0, "Seeded player should have y=5.0")
	else:
		print("Debug seed not enabled - skipping seed flow test")

func test_player_update_signal():
	# Test that StateSyncManager emits player_state_updated signal
	var signal_received = [false]  # Use array to allow modification from lambda
	var received_data = [{}]
	
	# Connect to the signal
	if state_sync_manager:
		var callable = func(data: Dictionary):
			signal_received[0] = true
			received_data[0] = data
		state_sync_manager.connect("player_state_updated", callable)
		
		# Manually trigger a player update through SpacetimedbClient
		if spacetimedb_client:
			var test_payload = {
				"type": "subscription_update",
				"table": "players",
				"updates": [
					{"row": {"player_id": 2, "position_x": 20.0, "position_y": 15.0, "hp": 80, "name": "TestPlayer2"}}
				]
			}
			spacetimedb_client.process_message(JSON.stringify(test_payload))
			
			# Wait a frame for signal to propagate
			await get_tree().process_frame
			
			assert_true(signal_received[0], "player_state_updated signal should be emitted")
			assert_equal(received_data[0].get("player_id", 0), 2, "Received player should have ID 2")
			assert_equal(received_data[0].get("position_x", 0.0), 20.0, "Received player should have x=20.0")
