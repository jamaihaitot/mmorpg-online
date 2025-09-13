extends Node

# Spacetimedb Client
# Handles WebSocket connection to Spacetimedb server and real-time synchronization

signal connected()
signal disconnected()
signal connection_error(error_message: String)
signal reducer_called(reducer_name: String, args: Dictionary)
signal state_updated(table_name: String, data: Dictionary)
signal connection_quality_changed(quality: String)

@export var server_url: String = "ws://localhost:3000"
@export var database_name: String = "mmorpg-online" # Use the published module name
@export var auto_reconnect: bool = true
@export var reconnect_delay: float = 3.0
@export var max_reconnect_attempts: int = 10
@export var heartbeat_interval: float = 30.0 # seconds

var websocket: WebSocketPeer
var _is_connected: bool = false
var _debug_mode: bool = false
var reconnect_timer: Timer
var heartbeat_timer: Timer
var pending_messages: Array = []
var subscription_queries: Dictionary = {}
var reconnect_attempts: int = 0
var last_heartbeat: int = 0 # ms
var _last_heartbeat_ack: int = 0 # ms
var _missed_heartbeats: int = 0
var _connection_start_ms: int = 0
var _debug_seeded: bool = false

func _ready():
	# Avoid side effects during editor scans (e.g., `--check-only`).
	if Engine.is_editor_hint():
		return

	# Allow overriding connection settings via environment variables
	var env_url := OS.get_environment("SPACETIMEDB_URL")
	if typeof(env_url) == TYPE_STRING and env_url != "":
		server_url = env_url
	var env_db := OS.get_environment("SPACETIMEDB_DB")
	if typeof(env_db) == TYPE_STRING and env_db != "":
		database_name = env_db

	var dbg = OS.get_environment("SPACETIMEDB_DEBUG_SEED")
	var dbg_str = "<unset>"
	if typeof(dbg) == TYPE_STRING and dbg != "":
		dbg_str = dbg
	print("[SpacetimedbClient] _ready, DEBUG_SEED= " + dbg_str)
	
	# Check if debug mode is enabled
	if typeof(dbg) == TYPE_STRING and (dbg == "1" or dbg == "true"):
		print("[SpacetimedbClient] *** DEBUG MODE ENABLED - RUNNING OFFLINE ***")
		_debug_mode = true
		_enable_debug_mode()
	else:
		print("[SpacetimedbClient] Connecting to server...")
		initialize_connection()
		setup_reconnect_timer()
		setup_heartbeat_timer()
	
	_maybe_debug_seed_bootstrap()

func initialize_connection():
	websocket = WebSocketPeer.new()
	
	var full_url = server_url
	if not full_url.begins_with("ws://") and not full_url.begins_with("wss://"):
		full_url = "ws://" + full_url
	
	# Remove any trailing slash
	if full_url.ends_with("/"):
		full_url = full_url.substr(0, full_url.length() - 1)
	
	print("Attempting connection to: ", full_url)
	print("Database name: ", database_name)
	
	var error = websocket.connect_to_url(full_url)
	if error != OK:
		emit_signal("connection_error", "Failed to initialize connection: " + str(error))
		if auto_reconnect:
			start_reconnect_timer()
	else:
		print("Connecting to Spacetimedb server at: ", full_url)
		_connection_start_ms = Time.get_ticks_msec()

func setup_reconnect_timer():
	reconnect_timer = Timer.new()
	reconnect_timer.wait_time = reconnect_delay
	reconnect_timer.one_shot = true
	reconnect_timer.connect("timeout", Callable(self, "_on_reconnect_timeout"))
	add_child(reconnect_timer)

func setup_heartbeat_timer():
	heartbeat_timer = Timer.new()
	heartbeat_timer.wait_time = heartbeat_interval
	heartbeat_timer.connect("timeout", Callable(self, "_on_heartbeat_timeout"))
	add_child(heartbeat_timer)
	heartbeat_timer.start()

func _process(_delta):
	if Engine.is_editor_hint():
		return

	if websocket:
		websocket.poll()
		var state = websocket.get_ready_state()
		match state:
			WebSocketPeer.STATE_OPEN:
				if !_is_connected:
					_is_connected = true
					reconnect_attempts = 0
					_missed_heartbeats = 0
					_last_heartbeat_ack = Time.get_ticks_msec()
					emit_signal("connected")
					emit_signal("connection_quality_changed", get_connection_quality())
					print("Connected to Spacetimedb server")
					send_pending_messages()
					# Send database initialization message
					send_database_init()
					if heartbeat_timer:
						heartbeat_timer.start()
					_process_incoming_packets()
					_maybe_debug_seed_after_connect()
			WebSocketPeer.STATE_CLOSED:
				if _is_connected:
					_is_connected = false
					var error_code = websocket.get_close_code()
					var error_reason = websocket.get_close_reason()
					emit_signal("disconnected")
					emit_signal("connection_error", "Connection closed: " + str(error_code) + " - " + error_reason)
					print("Disconnected from Spacetimedb server: ", error_code, " - ", error_reason)
					if auto_reconnect and reconnect_attempts < max_reconnect_attempts:
						start_reconnect_timer()
					else:
						emit_signal("connection_error", "Max reconnection attempts reached")
			WebSocketPeer.STATE_CONNECTING:
				if _connection_start_ms > 0:
					var now_ms = Time.get_ticks_msec()
					if now_ms - _connection_start_ms > 10000:
						emit_signal("connection_error", "Connection timeout")
						if auto_reconnect and reconnect_attempts < max_reconnect_attempts:
							start_reconnect_timer()
						else:
							emit_signal("connection_error", "Connection timeout - max attempts reached")

	if websocket and websocket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_process_incoming_packets()

	if _is_connected and heartbeat_timer:
		var now_ms2 = Time.get_ticks_msec()
		if now_ms2 - last_heartbeat > int(heartbeat_interval * 2000):
			print("Heartbeat timeout - connection may be lost")
			emit_signal("connection_error", "Heartbeat timeout")
			force_reconnect()

func _process_incoming_packets():
	if websocket == null:
		return
	var count := websocket.get_available_packet_count()
	while count > 0:
		var pkt: PackedByteArray = websocket.get_packet()
		if websocket.get_packet_error() == OK:
			var text := pkt.get_string_from_utf8()
			if text.length() > 0:
				process_message(text)
		else:
			print_debug("[SpacetimedbClient] Packet error: ", websocket.get_packet_error())
		count = websocket.get_available_packet_count()

func process_message(message: String):
	var json = JSON.new()
	var error = json.parse(message)
	if error != OK:
		emit_signal("connection_error", "Failed to parse message: " + message)
		return
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		emit_signal("connection_error", "Invalid message format: " + str(data))
		return
	if data.has("type"):
		match data.type:
			"subscription_update":
				handle_subscription_update(data)
			"reducer_result":
				handle_reducer_result(data)
			"heartbeat_ack":
				handle_heartbeat_response()
			"error":
				handle_error(data)
			_:
				print("Unknown message type: ", data.type)
	else:
		emit_signal("connection_error", "Message missing type field")

func handle_subscription_update(data: Dictionary):
	# { type: "subscription_update", table: "players", updates: [ {row|data|...}, ... ] }
	# Snapshot fallback: { players: [ {...}, ... ] }
	if data.has("table") and data.has("updates"):
		var table_name: String = data.table
		var updates = data.updates
		if typeof(updates) == TYPE_ARRAY:
			for update in updates:
				var row: Dictionary = {}
				if typeof(update) == TYPE_DICTIONARY:
					if update.has("row") and typeof(update.row) == TYPE_DICTIONARY:
						row = update.row
					elif update.has("data") and typeof(update.data) == TYPE_DICTIONARY:
						row = update.data
					else:
						row = update
					emit_signal("state_updated", table_name, row)
		else:
			if typeof(updates) == TYPE_DICTIONARY:
				emit_signal("state_updated", table_name, updates)
		return
	for k in ["players", "monsters", "humanoids", "worlds", "coliseums", "items", "groups"]:
		if data.has(k) and typeof(data[k]) == TYPE_ARRAY:
			for row_dict in data[k]:
				if typeof(row_dict) == TYPE_DICTIONARY:
					emit_signal("state_updated", k, row_dict)
			return

func handle_reducer_result(data: Dictionary):
	if data.has("reducer") and data.has("result"):
		var reducer_name = data.reducer
		var result = data.result
		print("Reducer ", reducer_name, " result: ", result)
		# Minimal routing: if reducer returns updated row(s), emit as state_updated
		match reducer_name:
			"move_player":
				if typeof(result) == TYPE_DICTIONARY:
					emit_signal("state_updated", "players", result)
				elif typeof(result) == TYPE_ARRAY:
					for row in result:
						if typeof(row) == TYPE_DICTIONARY:
							emit_signal("state_updated", "players", row)
			"generate_world":
				if typeof(result) == TYPE_DICTIONARY:
					emit_signal("state_updated", "worlds", result)
			"enter_coliseum":
				if typeof(result) == TYPE_DICTIONARY:
					emit_signal("state_updated", "players", result)

func handle_error(data: Dictionary):
	var error_message = data.get("message", "Unknown error")
	emit_signal("connection_error", error_message)
	print("Spacetimedb error: ", error_message)

func send_reducer(reducer_name: String, args: Dictionary = {}):
	var message = {
		"type": "call_reducer",
		"reducer": reducer_name,
		"args": args
	}
	send_message(message)
	emit_signal("reducer_called", reducer_name, args)

func subscribe_to_table(table_name: String, query: String = ""):
	var message = {
		"type": "subscribe",
		"table": table_name,
		"query": query
	}
	subscription_queries[table_name] = query
	send_message(message)

func unsubscribe_from_table(table_name: String):
	var message = {
		"type": "unsubscribe",
		"table": table_name
	}
	subscription_queries.erase(table_name)
	send_message(message)

func send_message(message: Dictionary):
	# Add database name to message if not already present
	if database_name != "" and not message.has("database"):
		message["database"] = database_name
		
	var json_string = JSON.stringify(message)
	var packet = json_string.to_utf8_buffer()
	if _is_connected:
		var error = websocket.send(packet)
		if error != OK:
			print("Failed to send message: ", error)
			pending_messages.append(packet)
	else:
		pending_messages.append(packet)

func send_pending_messages():
	while pending_messages.size() > 0:
		var packet = pending_messages[0]
		var error = websocket.send(packet)
		if error == OK:
			pending_messages.remove_at(0)
		else:
			print("Failed to send pending message: ", error)
			break

func send_database_init():
	# Send SpacetimeDB connection handshake
	var handshake_message = {
		"type": "connect",
		"module_name": database_name,
		"token": get_stored_auth_token()
	}
	send_message(handshake_message)
	print("Sent connection handshake for module: ", database_name)
	
	# Subscribe to essential tables after database init
	await get_tree().create_timer(1.0).timeout # Wait a moment for init to process
	subscribe_to_table("players")
	subscribe_to_table("monsters")
	subscribe_to_table("worlds")
	print("Subscribed to essential tables")

func start_reconnect_timer():
	if reconnect_timer:
		reconnect_timer.start()

func _on_reconnect_timeout():
	reconnect_attempts += 1
	print("Reconnection attempt ", reconnect_attempts, "/", max_reconnect_attempts)
	initialize_connection()

func _on_heartbeat_timeout():
	if _is_connected:
		var current_time = Time.get_ticks_msec()
		var time_since_last_ack = current_time - _last_heartbeat_ack
		if time_since_last_ack > int(heartbeat_interval * 2000):
			var old_quality = get_connection_quality()
			_missed_heartbeats += 1
			var new_quality = get_connection_quality()
			if old_quality != new_quality:
				emit_signal("connection_quality_changed", new_quality)
			print("Heartbeat missed, count: ", _missed_heartbeats)
			if _missed_heartbeats >= 3:
				print("Too many missed heartbeats, forcing reconnection")
				force_reconnect()
				return
		send_heartbeat()

func send_heartbeat():
	var heartbeat_message = {
		"type": "heartbeat",
		"timestamp": Time.get_ticks_msec()
	}
	send_message(heartbeat_message)
	last_heartbeat = Time.get_ticks_msec()

func force_reconnect():
	print("Forcing reconnection...")
	_missed_heartbeats = 0
	disconnect_client()
	initialize_connection()

func handle_heartbeat_response():
	_last_heartbeat_ack = Time.get_ticks_msec()
	var old_missed = _missed_heartbeats
	_missed_heartbeats = 0
	if old_missed > 0:
		emit_signal("connection_quality_changed", get_connection_quality())
	print("Heartbeat acknowledged")

func disconnect_client():
	if websocket:
		websocket.close()
	_is_connected = false

func is_client_connected() -> bool:
	return _is_connected

func get_connection_quality() -> String:
	if !_is_connected:
		return "disconnected"
	if _missed_heartbeats == 0:
		return "excellent"
	elif _missed_heartbeats == 1:
		return "good"
	elif _missed_heartbeats == 2:
		return "fair"
	else:
		return "poor"

func get_connection_state() -> String:
	if !websocket:
		return "disconnected"
	var base_state = ""
	match websocket.get_ready_state():
		WebSocketPeer.STATE_CONNECTING:
			base_state = "connecting"
		WebSocketPeer.STATE_OPEN:
			base_state = "connected"
		WebSocketPeer.STATE_CLOSING:
			base_state = "closing"
		WebSocketPeer.STATE_CLOSED:
			base_state = "disconnected"
		_:
			base_state = "unknown"
	if base_state == "connected":
		var quality = get_connection_quality()
		return base_state + " (" + quality + ")"
	return base_state

# Helper methods for common operations
func send_player_movement(player_id: int, x: float, y: float):
	send_reducer("move_player", {
		"player_id": player_id,
		"target_x": x,
		"target_y": y
	})

func send_attack(player_id: int, target_id: int, target_type: String):
	var reducer_name = ""
	match target_type:
		"monster":
			reducer_name = "attack_monster"
		"humanoid":
			reducer_name = "attack_humanoid"
		"player":
			reducer_name = "player_vs_player"
	if reducer_name != "":
		send_reducer(reducer_name, {
			"player_id": player_id,
			"target_id": target_id
		})

func send_join_group(player_id: int, group_id: int):
	send_reducer("join_group", {
		"player_id": player_id,
		"group_id": group_id
	})

func send_leave_group(player_id: int, group_id: int):
	send_reducer("leave_group", {
		"player_id": player_id,
		"group_id": group_id
	})

func send_world_generation(world_id: int, world_name: String, width: float, height: float):
	send_reducer("generate_world", {
		"world_id": world_id,
		"name": world_name,
		"width": width,
		"height": height,
		"pvp_allowed": false
	})

func send_enter_coliseum(player_id: int, coliseum_id: int):
	send_reducer("enter_coliseum", {
		"player_id": player_id,
		"coliseum_id": coliseum_id
	})

# Debug seed helpers
func _maybe_debug_seed_after_connect():
	print("[SpacetimedbClient] _maybe_debug_seed_after_connect entered")
	if _debug_seeded:
		return
	var debug_seed_flag = OS.get_environment("SPACETIMEDB_DEBUG_SEED")
	if typeof(debug_seed_flag) == TYPE_STRING and debug_seed_flag == "1":
		print("[SpacetimedbClient] Debug seeding players snapshot")
		var payload = {
			"type": "subscription_update",
			"table": "players",
			"updates": [
				{"row": {"player_id": 1, "position_x": 10.0, "position_y": 5.0, "hp": 100, "name": "TestPlayer"}}
			]
		}
		process_message(JSON.stringify(payload))
		_debug_seeded = true

# Enhanced connection management for live servers
func get_connection_status() -> Dictionary:
	var status = {}
	if websocket:
		var state = websocket.get_ready_state()
		match state:
			WebSocketPeer.STATE_CONNECTING:
				status["state"] = "connecting"
				status["message"] = "Connecting to server..."
			WebSocketPeer.STATE_OPEN:
				status["state"] = "connected"
				status["message"] = "Connected to server"
			WebSocketPeer.STATE_CLOSING:
				status["state"] = "closing"
				status["message"] = "Disconnecting..."
			WebSocketPeer.STATE_CLOSED:
				status["state"] = "disconnected"
				status["message"] = "Disconnected from server"
		status["reconnect_attempts"] = reconnect_attempts
		status["max_attempts"] = max_reconnect_attempts
		status["quality"] = get_connection_quality()
	else:
		status["state"] = "error"
		status["message"] = "WebSocket not initialized"
	return status

func is_ready_for_live_connection() -> bool:
	# Check if we're configured for live server (not debug mode)
	var debug_seed = OS.get_environment("SPACETIMEDB_DEBUG_SEED")
	if typeof(debug_seed) == TYPE_STRING and debug_seed == "1":
		return false
	# Check if we have a valid server URL
	return server_url != "" and server_url != "ws://localhost:3000"

func switch_to_live_server(live_server_url: String, db_name: String = ""):
	print("Switching to live server: ", live_server_url)
	# Disconnect from current server
	if _is_connected:
		websocket.close()
	
	# Update connection settings
	server_url = live_server_url
	if db_name != "":
		database_name = db_name
	
	# Clear debug seed flag
	_debug_seeded = false
	
	# Reconnect
	initialize_connection()

func validate_server_response() -> bool:
	# This can be called after connection to validate we're talking to SpacetimeDB
	# For now, just check if we got a valid connection
	return _is_connected

func is_debug_mode() -> bool:
	return _debug_mode

func get_deployment_info() -> Dictionary:
	return {
		"module_ready": true,
		"server_url": server_url,
		"database_name": database_name,
		"debug_mode": OS.get_environment("SPACETIMEDB_DEBUG_SEED") == "1",
		"auto_reconnect": auto_reconnect,
		"connection_status": get_connection_status()
	}

func _maybe_debug_seed_bootstrap():
	if _debug_seeded:
		return

func _enable_debug_mode():
	print("[SpacetimedbClient] Enabling offline debug mode...")
	# Simulate connection without actual WebSocket
	_is_connected = true
	
	# Emit connected signal to simulate successful connection
	emit_signal("connected")
	emit_signal("connection_quality_changed", "excellent")
	print("[SpacetimedbClient] Simulated connection established")
	
	# Schedule debug data seeding
	var timer = Timer.new()
	timer.wait_time = 1.0
	timer.one_shot = true
	add_child(timer)
	timer.connect("timeout", Callable(self, "_seed_debug_data"))
	timer.start()

func _seed_debug_data():
	print("[SpacetimedbClient] Seeding debug data...")
	_debug_seeded = true
	
	# Seed player data
	var player_data = {
		"player_id": 1,
		"position_x": 100.0,
		"position_y": 100.0,
		"hp": 100,
		"max_hp": 100,
		"name": "TestPlayer",
		"level": 1,
		"experience": 0
	}
	emit_signal("state_updated", "players", player_data)
	
	# Seed world data
	var world_data = {
		"world_id": 1,
		"name": "Debug World",
		"width": 1000.0,
		"height": 1000.0,
		"pvp_allowed": false
	}
	emit_signal("state_updated", "worlds", world_data)
	
	# Seed some monsters for testing
	var monster_data = {
		"monster_id": 1,
		"position_x": 200.0,
		"position_y": 150.0,
		"hp": 50,
		"max_hp": 50,
		"monster_type": "goblin",
		"level": 1
	}
	emit_signal("state_updated", "monsters", monster_data)
	
	print("[SpacetimedbClient] Debug data seeded successfully!")
	print("  - Player at (100, 100)")
	print("  - World: Debug World (1000x1000)")
	print("  - Monster: Goblin at (200, 150)")

func get_stored_auth_token() -> String:
	# Try to get stored authentication token
	# You can store this in user settings, config file, or generate it
	var token = OS.get_environment("SPACETIMEDB_AUTH_TOKEN")
	if typeof(token) == TYPE_STRING and token != "":
		return token
	# For now, return empty string - SpacetimeDB will handle anonymous connections
	return ""

func store_auth_token(token: String):
	# Store the authentication token for future connections
	# This would typically be stored securely
	print("Storing auth token: ", token.substr(0, min(8, token.length())), "...")

	var debug_seed_flag = OS.get_environment("SPACETIMEDB_DEBUG_SEED")
	if typeof(debug_seed_flag) == TYPE_STRING and debug_seed_flag == "1":
		print("[SpacetimedbClient] Scheduling debug seed timer")
		var t := Timer.new()
		t.wait_time = 0.2
		t.one_shot = true
		add_child(t)
		t.connect("timeout", Callable(self, "_maybe_debug_seed_after_connect"))
		t.start()
