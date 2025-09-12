extends Node

# State Synchronization Manager
# Handles real-time synchronization between Godot client and Spacetimedb server

signal player_state_updated(player_data: Dictionary)
signal monster_state_updated(monster_data: Dictionary)
signal humanoid_state_updated(humanoid_data: Dictionary)
signal world_state_updated(world_data: Dictionary)
signal group_state_updated(group_data: Dictionary)

var spacetimedb_client
var subscribed_tables = []
var local_state_cache = {}

func _ready():
	spacetimedb_client = get_node("/root/SpacetimedbClient")

	# Connect to Spacetimedb client signals
	spacetimedb_client.connect("connected", Callable(self, "_on_spacetimedb_connected"))
	spacetimedb_client.connect("state_updated", Callable(self, "_on_state_updated"))

func _on_spacetimedb_connected():
	print("State sync: Connected to Spacetimedb, setting up subscriptions...")
	setup_subscriptions()

func setup_subscriptions():
	# Subscribe to all relevant tables for real-time updates
	var tables_to_subscribe = [
		"players",
		"monsters",
		"humanoids",
		"worlds",
		"coliseums",
		"items",
		"groups"
	]

	for table in tables_to_subscribe:
		spacetimedb_client.subscribe_to_table(table)
		subscribed_tables.append(table)

	print("State sync: Subscribed to ", subscribed_tables.size(), " tables")

func _on_state_updated(table_name: String, data: Dictionary):
	# Handle incoming state updates from server
	match table_name:
		"players":
			handle_player_update(data)
		"monsters":
			handle_monster_update(data)
		"humanoids":
			handle_humanoid_update(data)
		"worlds":
			handle_world_update(data)
		"coliseums":
			handle_coliseum_update(data)
		"items":
			handle_item_update(data)
		"groups":
			handle_group_update(data)
		_:
			print("State sync: Unknown table update: ", table_name)

func handle_player_update(data: Dictionary):
	# Update local player state cache
	var player_id = data.get("player_id", data.get("id", 0))
	local_state_cache["players"] = local_state_cache.get("players", {})
	local_state_cache["players"][player_id] = data

	# Emit signal for other systems to handle
	emit_signal("player_state_updated", data)

func handle_monster_update(data: Dictionary):
	var monster_id = data.get("monster_id", data.get("id", 0))
	local_state_cache["monsters"] = local_state_cache.get("monsters", {})
	local_state_cache["monsters"][monster_id] = data

	emit_signal("monster_state_updated", data)

func handle_humanoid_update(data: Dictionary):
	var humanoid_id = data.get("humanoid_id", data.get("id", 0))
	local_state_cache["humanoids"] = local_state_cache.get("humanoids", {})
	local_state_cache["humanoids"][humanoid_id] = data

	emit_signal("humanoid_state_updated", data)

func handle_world_update(data: Dictionary):
	var world_id = data.get("world_id", data.get("id", 0))
	local_state_cache["worlds"] = local_state_cache.get("worlds", {})
	local_state_cache["worlds"][world_id] = data

	emit_signal("world_state_updated", data)

func handle_coliseum_update(data: Dictionary):
	var coliseum_id = data.get("coliseum_id", data.get("id", 0))
	local_state_cache["coliseums"] = local_state_cache.get("coliseums", {})
	local_state_cache["coliseums"][coliseum_id] = data

func handle_item_update(data: Dictionary):
	var item_id = data.get("item_id", data.get("id", 0))
	local_state_cache["items"] = local_state_cache.get("items", {})
	local_state_cache["items"][item_id] = data

func handle_group_update(data: Dictionary):
	var group_id = data.get("group_id", data.get("id", 0))
	local_state_cache["groups"] = local_state_cache.get("groups", {})
	local_state_cache["groups"][group_id] = data

	emit_signal("group_state_updated", data)

# Query methods for local state
func get_player(player_id: int) -> Dictionary:
	var players = local_state_cache.get("players", {})
	return players.get(player_id, {})

func get_nearby_players(center_x: float, center_y: float, radius: float) -> Array:
	var nearby = []
	var players = local_state_cache.get("players", {})

	for player_data in players.values():
		var px = player_data.get("position_x", 0.0)
		var py = player_data.get("position_y", 0.0)
		var distance = sqrt(pow(px - center_x, 2) + pow(py - center_y, 2))

		if distance <= radius:
			nearby.append(player_data)

	return nearby

func get_nearby_entities(center_x: float, center_y: float, radius: float, entity_type: String = "all") -> Array:
	var nearby = []

	match entity_type:
		"monsters", "all":
			var monsters = local_state_cache.get("monsters", {})
			for monster_data in monsters.values():
				if is_entity_nearby(monster_data, center_x, center_y, radius):
					nearby.append(monster_data)

		"humanoids", "all":
			var humanoids = local_state_cache.get("humanoids", {})
			for humanoid_data in humanoids.values():
				if is_entity_nearby(humanoid_data, center_x, center_y, radius):
					nearby.append(humanoid_data)

	return nearby

func is_entity_nearby(entity_data: Dictionary, center_x: float, center_y: float, radius: float) -> bool:
	var ex = entity_data.get("position_x", 0.0)
	var ey = entity_data.get("position_y", 0.0)
	var distance = sqrt(pow(ex - center_x, 2) + pow(ey - center_y, 2))
	return distance <= radius

func get_world(world_id: int) -> Dictionary:
	var worlds = local_state_cache.get("worlds", {})
	return worlds.get(world_id, {})

func get_current_world() -> Dictionary:
	# Return the first world (in a real implementation, this would be based on player location)
	var worlds = local_state_cache.get("worlds", {})
	if worlds.size() > 0:
		return worlds.values()[0]
	return {}

func get_coliseums_in_world(world_id: int) -> Array:
	var coliseums = []
	var all_coliseums = local_state_cache.get("coliseums", {})

	for coliseum_data in all_coliseums.values():
		if coliseum_data.get("world_id", 0) == world_id:
			coliseums.append(coliseum_data)

	return coliseums

func is_position_in_pvp_area(x: float, y: float) -> bool:
	var coliseums = local_state_cache.get("coliseums", {})

	for coliseum_data in coliseums.values():
		var cx1 = coliseum_data.get("bounds_x1", 0.0)
		var cy1 = coliseum_data.get("bounds_y1", 0.0)
		var cx2 = coliseum_data.get("bounds_x2", 0.0)
		var cy2 = coliseum_data.get("bounds_y2", 0.0)

		if x >= cx1 && x <= cx2 && y >= cy1 && y <= cy2:
			return true

	return false

func get_group_members(group_id: int) -> Array:
	var group = local_state_cache.get("groups", {}).get(group_id, {})
	var member_count = group.get("member_count", 0)

	# In a real implementation, you'd have a separate table for group members
	# For now, return a placeholder array
	var members = []
	for i in range(member_count):
		members.append({"player_id": i + 1})
	return members

# Synchronization methods
func request_full_state_sync():
	print("State sync: Requesting full state synchronization...")
	# This would trigger a full state sync from the server
	# For now, just re-establish subscriptions
	setup_subscriptions()

func clear_local_cache():
	local_state_cache.clear()
	print("State sync: Local cache cleared")

func get_sync_status() -> Dictionary:
	return {
		"connected": spacetimedb_client.is_client_connected(),
		"subscribed_tables": subscribed_tables.size(),
		"cached_players": local_state_cache.get("players", {}).size(),
		"cached_monsters": local_state_cache.get("monsters", {}).size(),
		"cached_worlds": local_state_cache.get("worlds", {}).size()
	}
