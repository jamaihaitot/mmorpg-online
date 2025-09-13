extends Node

func _ready():
	print("=== MMORPG Debug Mode Test ===")
	
	# Check if SpacetimeDB client is available
	var client = get_node("/root/SpacetimedbClient")
	if not client:
		print("ERROR: SpacetimedbClient not found in autoload!")
		get_tree().quit(1)
		return
	
	print("✓ SpacetimedbClient found")
	
	# Check for debug mode environment variable
	var debug_env = OS.get_environment("SPACETIMEDB_DEBUG_SEED")
	print("Environment SPACETIMEDB_DEBUG_SEED: ", debug_env)
	
	# Wait a moment to let the client initialize
	await get_tree().create_timer(2.0).timeout
	
	# Check if client is in debug mode
	if client.has_method("is_debug_mode"):
		var debug_mode = client.is_debug_mode()
		print("Client debug mode: ", debug_mode)
	else:
		print("Client debug mode property not found")
	
	# Check connection status
	if client.has_method("validate_server_response"):
		var connected = client.validate_server_response()
		print("Client connected: ", connected)
	else:
		print("Client connection status unknown")
	
	print("=== Test Complete ===")
	
	# Quit after a short delay
	await get_tree().create_timer(1.0).timeout
	get_tree().quit(0)
