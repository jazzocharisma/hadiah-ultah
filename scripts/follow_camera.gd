extends Camera3D

@export var target: Node3D
@export var offset := Vector3(0, 8, 9.5)
@export var smoothness := 6.0


func _ready() -> void:
	global_position = target.global_position + offset
	look_at(target.global_position)


func _physics_process(delta: float) -> void:
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, 1.0 - exp(-smoothness * delta))
