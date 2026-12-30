extends Area3D

const Builder := preload("res://scripts/builder.gd")

var prompt := "E: masuk"
var action: Callable
var hint: Label3D


func _ready() -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2, 2, 1.4)
	shape.shape = box
	shape.position.y = 1.0
	add_child(shape)
	hint = Builder.label(self, prompt, Vector3(0, 2.3, 0))
	hint.hide()
	body_entered.connect(_on_body.bind(true))
	body_exited.connect(_on_body.bind(false))


func _on_body(body: Node3D, inside: bool) -> void:
	if body is CharacterBody3D:
		hint.visible = inside


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_E and hint.visible:
		action.call()
