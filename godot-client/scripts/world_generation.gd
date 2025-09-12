extends Node2D

# World generation script
# Handles procedural world generation and terrain rendering

@export var world_width: int = 1000
@export var world_height: int = 1000
@export var tile_size: int = 32
@export var world_id: int = 1

var spacetimedb_client
var terrain_tiles = {}
var entities = {}

func _ready():
	spacetimedb_client = get_node("/root/SpacetimedbClient")
	generate_world()

func generate_world():
	if !spacetimedb_client:
		return

	# Request world generation from server
	var world_data = {
		"world_id": world_id,
		"name": "Generated World",
		"width": world_width,
		"height": world_height,
		"pvp_allowed": false
	}

	spacetimedb_client.send_reducer("generate_world", world_data)

func on_world_generated(world_data: Dictionary):
	# Clear existing terrain
	clear_terrain()

	# Generate terrain from server data
	if world_data.has("terrain_data"):
		generate_terrain(world_data.terrain_data)

	# Spawn entities
	if world_data.has("entities"):
		spawn_entities(world_data.entities)

func generate_terrain(terrain_data: PackedByteArray):
	var tiles_wide = int(world_width / float(tile_size)) # Use float division and convert to int
	var tiles_high = int(world_height / float(tile_size)) # Use float division and convert to int

	for y in range(tiles_high):
		for x in range(tiles_wide):
			var index = y * tiles_wide + x
			if index < terrain_data.size():
				var terrain_value = terrain_data[index]
				var tile_type = get_tile_type_from_value(terrain_value)
				create_tile(x, y, tile_type)

func get_tile_type_from_value(value: int) -> String:
	# Simple terrain type determination based on value
	if value < 64:
		return "water"
	elif value < 128:
		return "grass"
	elif value < 192:
		return "forest"
	else:
		return "mountain"

func create_tile(x: int, y: int, tile_type: String):
	var tile_position = Vector2(x * tile_size, y * tile_size)

	# Create tile sprite
	var tile_sprite = Sprite2D.new()
	tile_sprite.position = tile_position

	# Set tile texture based on type
	match tile_type:
		"water":
			tile_sprite.modulate = Color.BLUE
		"grass":
			tile_sprite.modulate = Color.GREEN
		"forest":
			tile_sprite.modulate = Color.DARK_GREEN
		"mountain":
			tile_sprite.modulate = Color.GRAY

	add_child(tile_sprite)
	terrain_tiles[Vector2i(x, y)] = tile_sprite

func spawn_entities(entity_data: Array):
	for entity in entity_data:
		spawn_entity(entity)

func spawn_entity(entity: Dictionary):
	var entity_scene
	var entity_type = entity.get("type", "monster")

	match entity_type:
		"monster":
			entity_scene = preload("res://scenes/monster.tscn")
		"humanoid":
			entity_scene = preload("res://scenes/humanoid.tscn")
		_:
			return

	if entity_scene:
		var entity_instance = entity_scene.instantiate()
		entity_instance.position = Vector2(entity.x, entity.y)
		entity_instance.entity_id = entity.id
		add_child(entity_instance)
		entities[entity.id] = entity_instance

func clear_terrain():
	# Remove all terrain tiles
	for tile in terrain_tiles.values():
		if is_instance_valid(tile):
			tile.queue_free()
	terrain_tiles.clear()

	# Remove all entities
	for entity in entities.values():
		if is_instance_valid(entity):
			entity.queue_free()
	entities.clear()

func get_tile_at_position(world_position: Vector2) -> String:
	var tile_x = int(world_position.x / tile_size)
	var tile_y = int(world_position.y / tile_size)
	var tile_key = Vector2i(tile_x, tile_y)

	if terrain_tiles.has(tile_key):
		return get_tile_type_from_sprite(terrain_tiles[tile_key])
	return "unknown"

func get_tile_type_from_sprite(sprite: Sprite2D) -> String:
	# Determine tile type from sprite color
	if sprite.modulate == Color.BLUE:
		return "water"
	elif sprite.modulate == Color.GREEN:
		return "grass"
	elif sprite.modulate == Color.DARK_GREEN:
		return "forest"
	elif sprite.modulate == Color.GRAY:
		return "mountain"
	return "unknown"

func is_position_walkable(world_position: Vector2) -> bool:
	var tile_type = get_tile_at_position(world_position)
	return tile_type != "water" and tile_type != "mountain"

func get_world_bounds() -> Rect2:
	return Rect2(0, 0, world_width, world_height)

func regenerate_world():
	if spacetimedb_client:
		spacetimedb_client.send_reducer("regenerate_world", {})
