extends CharacterBody2D

# Monster entity script
# Handles monster behavior and state

@export var entity_id: int = 0
@export var monster_type: String = "basic"
@export var health: int = 100
@export var max_health: int = 100
@export var damage: int = 10

func _ready():
	# Initialize monster
	pass

func _process(_delta):
	# Update monster behavior
	pass

func take_damage(amount: int):
	health -= amount
	if health <= 0:
		die()

func die():
	# Handle monster death
	queue_free()

func get_health_percentage() -> float:
	return float(health) / float(max_health)
