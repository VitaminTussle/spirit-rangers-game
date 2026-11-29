class_name Enemy extends RigidBody3D

signal damage(amount: int)

const SPEED = 2.0
const PLAYER_PATH = ^"/root/Game/Player"
const MIN_DISTANCE = 3
const MAX_HEALTH = 3

var player_controller: CharacterBody3D
var health = MAX_HEALTH

func _ready() -> void:
	damage.connect(_take_damage)

func _physics_process(delta: float) -> void:
	if player_controller == null:
		return
	
	# move toward player
	var distance = global_position.distance_to(player_controller.global_position)
	var raw_direction = global_position.direction_to(player_controller.global_position)
	var direction = Vector3(raw_direction.x, 0, raw_direction.z).normalized()
	if distance >= MIN_DISTANCE:
		linear_velocity = direction * SPEED

func _take_damage(amount: int) -> void:
	health -= amount
	print("ow!")
	if health <= 0:
		queue_free()
