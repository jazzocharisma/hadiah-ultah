extends Node3D

const Builder := preload("res://scripts/builder.gd")
const Door := preload("res://scripts/door.gd")
const Popup_ := preload("res://scripts/popup.gd")


func _ready() -> void:
	Builder.box(self, Vector3(0, -0.5, 0), Vector3(10, 1, 8), Color(0.6, 0.45, 0.3))
	Builder.box(self, Vector3(0, 1.5, -4.25), Vector3(11, 3, 0.5), Color(0.9, 0.84, 0.72))
	Builder.box(self, Vector3(0, 1.5, 4.25), Vector3(11, 3, 0.5))
	for side: float in [-1.0, 1.0]:
		Builder.box(self, Vector3(5.25 * side, 1.5, 0), Vector3(0.5, 3, 8), Color(0.82, 0.74, 0.62))
	Builder.label(self, GameState.place, Vector3(0, 2.8, -3.8))

	Builder.box(self, Vector3(0, 0.4, -2.8), Vector3(1.5, 0.8, 0.8), Color(0.45, 0.28, 0.18))
	var spot := Door.new()
	spot.prompt = "E: lihat"
	spot.position = Vector3(0, 0, -2)
	spot.action = _open_popup
	add_child(spot)

	var exit := Door.new()
	exit.prompt = "E: keluar"
	exit.position = Vector3(0, 0, 3.3)
	exit.action = func() -> void:
		get_tree().change_scene_to_file("res://scenes/village.tscn")
	add_child(exit)


func _open_popup() -> void:
	var popup := Popup_.new()
	if GameState.place == "Galeri":
		popup.pages = _read_json("res://data/gallery.json", [])
		popup.top = 0.05
	else:
		var lines: Array = _read_json("res://data/dialogs.json", {}).get(GameState.place, [])
		for line: String in lines:
			popup.pages.append({"judul": GameState.place, "cerita": line})
	if popup.pages.is_empty():
		popup.free()
		return
	var player: CharacterBody3D = $Player
	player.set_physics_process(false)
	popup.closed.connect(player.set_physics_process.bind(true))
	add_child(popup)


func _read_json(path: String, fallback: Variant) -> Variant:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != typeof(fallback):
		push_error("JSON salah atau tidak ada: " + path)
		return fallback
	return data
