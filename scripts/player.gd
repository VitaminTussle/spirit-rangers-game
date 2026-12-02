class_name Player extends CharacterBody3D

signal damage_player(amount: int)

const SPEED := 5.0
const JUMP_VELOCITY := 4.5
const ATTACK_RANGE := 2
const HITBOX_ACTIVE_FRAMES := 10
const COMBO_TIMING_FRAMES := 20
const MAX_HEALTH := 5

var remaining_hitbox_frames := 0
var attack_active := false
var nearest_enemy: Enemy = null
var combo := 0
var remaining_combo_frames := 0
var combo_active = false
var health := MAX_HEALTH

func _init() -> void:
	damage_player.connect(_take_damage)

func _process(delta: float) -> void:
	# DEBUG HITBOX COLORATION
	var hitbox_collision_shape: CollisionShape3D = %AttackHitbox.get_child(0)
	if remaining_hitbox_frames > 0:
		hitbox_collision_shape.debug_color = Color('f405866b') 
	else:
		hitbox_collision_shape.debug_color = Color('6a9a106b')
	
	# count down combo continuation frames
	if !attack_active && remaining_combo_frames > 0:
		remaining_combo_frames -= 1
	elif !attack_active && remaining_combo_frames == 0:
		if combo_active:
			combo = 0
			combo_active = false
			print("COMBO BROKEN BY TIMEOUT!")
	
	# count down hitbox active frames
	if remaining_hitbox_frames > 0:
		remaining_hitbox_frames -= 1
	else:
		%AttackHitbox.monitoring = false
		if attack_active && remaining_combo_frames == 0:
			attack_active = false
			remaining_combo_frames = COMBO_TIMING_FRAMES
	
	# detect attack
	if Input.is_action_just_pressed("player_attack"):
		if remaining_hitbox_frames == 0:
			%AttackHitbox.monitoring = true
			attack_active = true
			remaining_hitbox_frames = HITBOX_ACTIVE_FRAMES
			remaining_combo_frames = 0
		elif combo_active:
			combo = 0
			combo_active = false
			print("COMBO BROKEN BY SPAMMING ATTACK!")
	
	# rotate attack hitbox toward nearest enemy if one is close enough
	if nearest_enemy != null and position.distance_to(nearest_enemy.position) <= ATTACK_RANGE:
		# I accidentally wrote my own version of look_at before I knew that existed, leaving it here for sillies bc the way I got atan2 to work correctly is weird
		# it turns out this is because the hitbox was offset by -1 in the Z direction rather than +1, but still weird that the engine treats -Z as forward??
		#var self_2d_pos = Vector2(position.x, position.z)
		#var enemy_2d_pos = Vector2(nearest_enemy.position.x, nearest_enemy.position.z)
		#var direction_2d = self_2d_pos.direction_to(enemy_2d_pos).normalized()
		#var y_rotation = atan2(direction_2d.x * -1, direction_2d.y * -1)
		#%HitboxPivot.rotation.y = y_rotation
		%HitboxPivot.look_at(nearest_enemy.position)
		if %AttackHitbox.monitoring:
			combo += 1
			combo_active = true
			print("COMBO " + str(combo) + "x!!!")
			nearest_enemy.damage_enemy.emit(combo)
			%AttackHitbox.monitoring = false

func _physics_process(delta: float) -> void:
	# gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# jump
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY
	
	# directional movement
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func _take_damage(amount: int) -> void:
	health -= amount
	print('ow PLAYER!')
	combo = 0
	combo_active = false
	print("COMBO BROKEN BY TAKING DAMAGE!")
	if health <= 0:
		print('GAME OVER')
		get_tree().quit()
