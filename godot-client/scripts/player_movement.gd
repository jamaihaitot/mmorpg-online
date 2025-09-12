extends CharacterBody2D

# Player movement script
# Handles player input, movement, and server synchronization

@export var speed: float = 200.0
@export var player_id: int = 1

var target_position: Vector2
var is_moving: bool = false
var spacetimedb_client
var state_sync_manager
var last_sent_position: Vector2
var position_sync_threshold: float = 5.0 # Only sync if moved more than 5 units
var reconcile_lerp_factor: float = 0.2  # 0..1, closer to 0 = smoother

func _ready():
	# Initialize Spacetimedb connection
	spacetimedb_client = get_node("/root/SpacetimedbClient")
	state_sync_manager = get_node("/root/StateSyncManager")

	# Connect to state sync signals
	state_sync_manager.connect("player_state_updated", Callable(self, "_on_player_state_updated"))

	target_position = position
	last_sent_position = position

func _physics_process(delta):
	# Handle input
	var input_direction = Vector2.ZERO

	if Input.is_action_pressed("ui_right"):
		input_direction.x += 1
	if Input.is_action_pressed("ui_left"):
		input_direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		input_direction.y += 1
	if Input.is_action_pressed("ui_up"):
		input_direction.y -= 1

	# Normalize diagonal movement
	if input_direction != Vector2.ZERO:
		input_direction = input_direction.normalized()

	# Calculate movement
	var movement = input_direction * speed * delta

	# Move the character
	if movement != Vector2.ZERO:
		velocity = movement
		move_and_slide()

		# Send position update to server if moved significantly
		if position.distance_to(last_sent_position) > position_sync_threshold:
			send_position_to_server()
			last_sent_position = position

func _input(event):
	# Handle mouse/touch input for movement
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			target_position = get_global_mouse_position()
			is_moving = true
			move_to_target()

func move_to_target():
	if is_moving and position.distance_to(target_position) > 5:
		var direction = (target_position - position).normalized()
		velocity = direction * speed
		move_and_slide()

		# Send position update to server
		send_position_to_server()
	else:
		is_moving = false
		velocity = Vector2.ZERO

func send_position_to_server():
	if spacetimedb_client and spacetimedb_client.is_client_connected():
		spacetimedb_client.send_player_movement(player_id, position.x, position.y)

func set_position_from_server(x: float, y: float):
	var server_vec = Vector2(x, y)
	# Smoothly approach server position to reduce visual pops
	position = position.lerp(server_vec, reconcile_lerp_factor)
	last_sent_position = position

func _on_player_state_updated(player_data: Dictionary):
	# Only update if this is our player and the position is different
	if player_data.get("player_id", 0) == player_id:
		var server_x = player_data.get("position_x", position.x)
		var server_y = player_data.get("position_y", position.y)
		var server_position = Vector2(server_x, server_y)

		# Only update if server position is significantly different (to avoid jitter)
		if position.distance_to(server_position) > 1.0:
			set_position_from_server(server_x, server_y)

func _on_ready():
	print("Player movement script ready")
