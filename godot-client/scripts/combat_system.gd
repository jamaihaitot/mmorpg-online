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
var last_attack_time = 0.0
var in_combat = false

func _ready():
	spacetimedb_client = get_node("/root/SpacetimedbClient")

func _process(delta):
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

func find_nearest_enemy():
	# This would query the Spacetimedb client for nearby entities
	# For now, return a placeholder
	if spacetimedb_client:
		var nearby_entities = spacetimedb_client.get_nearby_entities(player_id)
		if nearby_entities.size() > 0:
			return nearby_entities[0]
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
