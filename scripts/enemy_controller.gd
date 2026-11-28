extends RigidBody3D

const SPEED = 5.0
const PLAYER_PATH = ^"/root/Game/Player"
const MIN_DISTANCE = 4

var player_controller: CharacterBody3D

func _ready() -> void:
	var player: Player = get_node(PLAYER_PATH)
	player_controller = player.controller

func _process(delta: float) -> void:
	if player_controller == null:
		return
	var distance = global_position.distance_to(player_controller.global_position)
	var raw_direction = global_position.direction_to(player_controller.global_position)
	var direction = Vector3(raw_direction.x, 0, raw_direction.z).normalized()
	if distance >= MIN_DISTANCE:
		linear_velocity = direction * SPEED
		angular_velocity = Vector3.ZERO
