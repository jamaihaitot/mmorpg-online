extends Node

# Combat system script
# Handles combat mechanics, damage calculation, and combat UI

signal combat_started(attacker_id: int, defender_id: int)
signal combat_ended(winner_id: int, loser_id: int)
signal damage_dealt(attacker_id: int, defender_id: int, damage: int)
signal entity_died(entity_id: int, entity_type: String)

@export var player_id: int = 1
@export var attack_cooldown: float = 1.0

var spacetimedb_client
var state_sync_manager
var last_attack_time = 0.0
var in_combat = false

func _ready():
	spacetimedb_client = get_node("/root/SpacetimedbClient")
	state_sync_manager = get_node("/root/StateSyncManager")

	# Connect to state sync signals for real-time combat updates
	state_sync_manager.connect("player_state_updated", Callable(self, "_on_entity_state_updated"))
	state_sync_manager.connect("monster_state_updated", Callable(self, "_on_entity_state_updated"))
	state_sync_manager.connect("humanoid_state_updated", Callable(self, "_on_entity_state_updated"))

func _process(_delta):
	# Update attack cooldown
	if Time.get_time_dict_from_system()["hour"] - last_attack_time < attack_cooldown:
		return

	# Handle combat input
	if Input.is_action_just_pressed("attack"):
		attempt_attack()

func attempt_attack():
	var current_time = Time.get_time_dict_from_system()["hour"]
	if current_time - last_attack_time < attack_cooldown:
		return

	# Find nearest enemy
	var nearest_enemy = find_nearest_enemy()
	if nearest_enemy:
		attack_entity(nearest_enemy.id, nearest_enemy.type)
		last_attack_time = current_time

func attack_entity(entity_id: int, entity_type: String):
	if !spacetimedb_client:
		return

	var reducer_name = ""
	match entity_type:
		"monster":
			reducer_name = "attack_monster"
		"humanoid":
			reducer_name = "attack_humanoid"
		"player":
			reducer_name = "player_vs_player"
		_:
			return

	var attack_data = {
		"player_id": player_id,
		"entity_id": entity_id
	}

	spacetimedb_client.send_reducer(reducer_name, attack_data)
	in_combat = true
	emit_signal("combat_started", player_id, entity_id)

func _on_entity_state_updated(entity_data: Dictionary):
	var entity_id = entity_data.get("player_id", entity_data.get("monster_id", entity_data.get("humanoid_id", 0)))
	var entity_health = entity_data.get("health", 100)

	# Check if this affects our combat state
	if entity_id == player_id:
		if entity_health <= 0:
			emit_signal("entity_died", player_id, "player")
			in_combat = false
	else:
		# This is an enemy that died
		if entity_health <= 0:
			emit_signal("entity_died", entity_id, "enemy")
			emit_signal("combat_ended", player_id, entity_id)
			in_combat = false

func find_nearest_enemy():
	# Get player position from state sync
	var player_data = state_sync_manager.get_player(player_id)
	if player_data.is_empty():
		return null

	var player_x = player_data.get("position_x", 0.0)
	var player_y = player_data.get("position_y", 0.0)

	# Get nearby entities from state sync
	var nearby_entities = state_sync_manager.get_nearby_entities(player_x, player_y, 100.0, "all")

	if nearby_entities.size() > 0:
		return nearby_entities[0] # Return closest entity
	return null

func on_damage_received(attacker_id: int, damage: int, current_health: int):
	emit_signal("damage_dealt", attacker_id, player_id, damage)

	if current_health <= 0:
		emit_signal("entity_died", player_id, "player")
		in_combat = false

func on_damage_dealt(defender_id: int, damage: int, defender_health: int):
	emit_signal("damage_dealt", player_id, defender_id, damage)

	if defender_health <= 0:
		emit_signal("entity_died", defender_id, "enemy")
		emit_signal("combat_ended", player_id, defender_id)
		in_combat = false

func calculate_damage(skill_level: int, weapon_damage: int = 0) -> int:
	# Base damage calculation
	var base_damage = skill_level * 2 + weapon_damage

	# Add some randomness (±15%)
	var variation = randf_range(-0.15, 0.15)
	var final_damage = base_damage * (1.0 + variation)

	return max(1, int(final_damage))

func is_in_combat() -> bool:
	return in_combat

func get_attack_cooldown_remaining() -> float:
	var current_time = Time.get_time_dict_from_system()["hour"]
	var elapsed = current_time - last_attack_time
	return max(0, attack_cooldown - elapsed)

func force_end_combat():
	in_combat = false
	emit_signal("combat_ended", -1, -1) # -1 indicates forced end
