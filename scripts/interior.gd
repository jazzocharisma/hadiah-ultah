extends Node3D

const Builder := preload("res://scripts/builder.gd")
const Door := preload("res://scripts/door.gd")


func _ready() -> void:
	Builder.box(self, Vector3(0, -0.5, 0), Vector3(10, 1, 8), Color(0.6, 0.45, 0.3))
	Builder.box(self, Vector3(0, 1.5, -4.25), Vector3(11, 3, 0.5), Color(0.9, 0.84, 0.72))
	Builder.box(self, Vector3(0, 1.5, 4.25), Vector3(11, 3, 0.5))
	for side: float in [-1.0, 1.0]:
		Builder.box(self, Vector3(5.25 * side, 1.5, 0), Vector3(0.5, 3, 8), Color(0.82, 0.74, 0.62))
	Builder.label(self, GameState.place, Vector3(0, 2.5, -3.5))
	var door := Door.new()
	door.prompt = "E: keluar"
	door.position = Vector3(0, 0, 3.3)
	door.action = func() -> void:
		get_tree().change_scene_to_file("res://scenes/village.tscn")
	add_child(door)
