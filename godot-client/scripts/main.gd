extends Node

# Main game controller
# Handles overall game state and coordination

func _ready():
	print("MMORPG Online Game starting...")
	# Hook into Spacetimedb client and StateSyncManager signals for visibility
	if has_node("/root/SpacetimedbClient"):
		var client = get_node("/root/SpacetimedbClient")
		client.connect("connection_quality_changed", Callable(self, "_on_conn_quality"))
		client.connect("connection_error", Callable(self, "_on_conn_error"))
		client.connect("connected", Callable(self, "_on_conn_connected"))

	if has_node("/root/StateSyncManager"):
		var sync = get_node("/root/StateSyncManager")
		sync.connect("player_state_updated", Callable(self, "_on_player_state"))

func _process(_delta):
	# Main game loop
	pass

func _input(_event):
	# Handle global input events
	pass

func _on_conn_connected():
	print("Main: Connected to backend")

func _on_conn_quality(q: String):
	print("Main: Connection quality ", q)

func _on_conn_error(msg: String):
	print("Main: Connection error -> ", msg)

func _on_player_state(player_data: Dictionary):
	var pid = player_data.get("player_id", player_data.get("id", -1))
	var px = player_data.get("position_x", 0.0)
	var py = player_data.get("position_y", 0.0)
	print("Main: Player update id=", pid, " pos=(", px, ", ", py, ")")
