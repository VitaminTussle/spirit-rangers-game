class_name Player extends Node3D

var controller: CharacterBody3D

func _ready() -> void:
	controller = %PlayerBody
