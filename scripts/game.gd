extends Node3D

var player: Player
var enemies: Array[Enemy]

func _ready() -> void:
	# init player
	player = %Player
	# spawn enemies
	var enemy_scene = preload("res://scenes/enemy.tscn")
	var enemy1: Enemy = enemy_scene.instantiate()
	enemy1.position = Vector3(-6, 1, 7)
	enemy1.player_controller = player
	var enemy2: Enemy = enemy_scene.instantiate()
	enemy2.position = Vector3(7, 1, 6)
	enemy2.player_controller = player
	add_child(enemy1)
	add_child(enemy2)
	enemies.push_back(enemy1)
	enemies.push_back(enemy2)

func _process(delta: float) -> void:
	var nearest_enemy: Enemy = null
	var nearest_enemy_distance: float = 999999
	# clear out defeated enemies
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
