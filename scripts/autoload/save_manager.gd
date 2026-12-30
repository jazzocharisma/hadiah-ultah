extends Node

# Menyimpan otomatis setiap kali isi GameState berubah. F9 = hapus simpanan (untuk tes).
const PATH := "user://save.json"

var last := ""


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if data is Dictionary:
			var p: Array = data.get("position", [0, 0, 0])
			GameState.return_position = Vector3(p[0], p[1], p[2])
			GameState.visited.assign(data.get("visited", []))
			GameState.gate_open = data.get("gate_open", false)
	last = _snapshot()


func _process(_delta: float) -> void:
	var now := _snapshot()
	if now == last:
		return
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(now)
		last = now


func _snapshot() -> String:
	var p := GameState.return_position
	return JSON.stringify({
		"position": [p.x, p.y, p.z],
		"visited": GameState.visited,
		"gate_open": GameState.gate_open,
	})


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo or key.physical_keycode != KEY_F9:
		return
	GameState.return_position = Vector3.ZERO
	GameState.visited.clear()
	GameState.gate_open = false
	DirAccess.remove_absolute(PATH)
	last = _snapshot()
	get_tree().change_scene_to_file("res://scenes/village.tscn")
