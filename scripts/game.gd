extends Node3D

const MIN_ATTACK_FRAME_INTERVAL := 100
const MAX_ATTACK_FRAME_INTERVAL := 300

var frames_since_start := 0
var last_attack_frame := 0
var between_attack_frames_random_interval := 0
var player: Player
var enemies: Array[Enemy]

func _ready() -> void:
	# init player
	player = %Player
	# spawn debug enemies
	var enemy_scene = preload("res://scenes/enemy.tscn")
	var enemy1: Enemy = enemy_scene.instantiate()
	enemy1.position = Vector3(-6, 1, 7)
	enemy1.player_controller = player
	enemy1.id = 1
	var enemy2: Enemy = enemy_scene.instantiate()
	enemy2.position = Vector3(7, 1, 6)
	enemy2.player_controller = player
	enemy2.id = 2
	add_child(enemy1)
	add_child(enemy2)
	enemies.push_back(enemy1)
	enemies.push_back(enemy2)
	# get first random attack range timing
	between_attack_frames_random_interval = _get_next_attack_interval_frame_count()

func _process(delta: float) -> void:
	frames_since_start += 1
	
	var nearest_enemy: Enemy = null
	var nearest_enemy_distance: float = 999999
	# clear out defeated enemies from the back of the array to prevent array size shrinkage shenanigans
	for i in range(enemies.size() -1, -1, -1):
		var enemy = enemies[i]
		if enemy == null:
			enemies.remove_at(i)
	
	# find closest alive one
	for enemy in enemies:
		var distance_to_player = abs(player.position.distance_to(enemy.position))
		if distance_to_player < nearest_enemy_distance:
			nearest_enemy_distance = distance_to_player
			nearest_enemy = enemy
	player.nearest_enemy = nearest_enemy
	
	# trigger attack by nearest enemy if it's been long enough
	if frames_since_start - last_attack_frame >= between_attack_frames_random_interval:
		_trigger_attack(nearest_enemy)
		last_attack_frame = frames_since_start
		between_attack_frames_random_interval = _get_next_attack_interval_frame_count()

func _get_next_attack_interval_frame_count() -> int:
	return randi_range(MIN_ATTACK_FRAME_INTERVAL, MAX_ATTACK_FRAME_INTERVAL)

func _trigger_attack(enemy: Enemy) -> void:
	enemy.prep_attack.emit()
