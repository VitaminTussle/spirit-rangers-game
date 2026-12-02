class_name Enemy extends RigidBody3D

signal prep_attack()
signal damage_enemy(amount: int)

const SPEED := 2.0
const MIN_DISTANCE := 3
const MAX_HEALTH := 3
const ATTACK_RANGE := 2
const MAX_ATTACK_WARNING_FRAMES := 60

var id: int
var player_controller: Player
var health := MAX_HEALTH
var attack_warning_frames := 0
var attack_upcoming := false

func _ready() -> void:
	prep_attack.connect(_prep_attack)
	damage_enemy.connect(_take_damage)

func _process(delta: float) -> void:
	# DEBUG HITBOX COLORATION
	var hitbox_collision_shape: CollisionShape3D = %AttackHitbox.get_child(0)
	if attack_warning_frames > 0:
		hitbox_collision_shape.debug_color = Color('00c4f46b') # for some reason affects hitboxes on all enemies but only one enemy is actually in the attacking state, idk for now
	else:
		hitbox_collision_shape.debug_color = Color('6a9a106b')
	
	# reduce warning frames if exist
	if attack_warning_frames > 0:
		attack_warning_frames -= 1
	
	# deal damage if warning period is up and attack was not canceled
	if attack_upcoming && attack_warning_frames == 0:
		player_controller.damage_player.emit(1)
		attack_upcoming = false
	
	if player_controller != null and position.distance_to(player_controller.position) <= ATTACK_RANGE:
		%HitboxPivot.look_at(player_controller.position)

func _physics_process(delta: float) -> void:
	if player_controller == null:
		return
	
	# move toward player
	var distance = global_position.distance_to(player_controller.global_position)
	var raw_direction = global_position.direction_to(player_controller.global_position)
	var direction = Vector3(raw_direction.x, 0, raw_direction.z).normalized()
	if distance >= MIN_DISTANCE:
		linear_velocity = direction * SPEED

func _prep_attack() -> void:
	print('prep attack command received on enemy ' + str(id))
	if player_controller != null and position.distance_to(player_controller.position) <= ATTACK_RANGE:
		attack_warning_frames = MAX_ATTACK_WARNING_FRAMES
		attack_upcoming = true

func _take_damage(amount: int) -> void:
	health -= amount
	attack_warning_frames = 0
	attack_upcoming = false
	print("ow enemy!")
	if health <= 0:
		queue_free()
