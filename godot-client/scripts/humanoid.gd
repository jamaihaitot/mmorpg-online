extends CharacterBody2D

# Humanoid entity script
# Handles humanoid NPC behavior and state

@export var entity_id: int = 0
@export var humanoid_type: String = "villager"
@export var health: int = 80
@export var max_health: int = 80
@export var damage: int = 5

func _ready():
	# Initialize humanoid
	pass

func _process(_delta):
	# Update humanoid behavior
	pass

func take_damage(amount: int):
	health -= amount
	if health <= 0:
		die()

func die():
	# Handle humanoid death
	queue_free()

func get_health_percentage() -> float:
	return float(health) / float(max_health)
