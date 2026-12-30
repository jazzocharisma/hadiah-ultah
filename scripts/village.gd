extends Node3D

const Builder := preload("res://scripts/builder.gd")
const Door := preload("res://scripts/door.gd")

# nama: [posisi (x, z), ukuran (lebar, tinggi, dalam), warna]
# Ubah angka di sini untuk menggeser atau membesarkan gedung.
const PLACES := {
	"Rumah": [Vector2(0, 22), Vector3(5, 3, 4), Color(0.85, 0.55, 0.4)],
	"Galeri": [Vector2(-16, -7), Vector3(7, 4, 5), Color(0.8, 0.75, 0.62)],
	"Bioskop": [Vector2(-16, 9), Vector3(7, 5, 5), Color(0.55, 0.4, 0.65)],
	"Kafe": [Vector2(16, 9), Vector3(6, 3, 5), Color(0.6, 0.42, 0.3)],
	"Taman": [Vector2(16, -7), Vector3(4, 2.5, 3), Color(0.35, 0.55, 0.3)],
}


func _ready() -> void:
	_build_ground()
	_build_hill()
	for id: String in PLACES:
		_build_place(id, PLACES[id])
	if GameState.return_position != Vector3.ZERO:
		var player: CharacterBody3D = $Player
		player.global_position = GameState.return_position
		$Camera3D.global_position = player.global_position + $Camera3D.offset


func _build_ground() -> void:
	Builder.box(self, Vector3(0, -0.5, 0), Vector3(50, 1, 60), Color(0.42, 0.66, 0.34))
	var road := Color(0.76, 0.68, 0.5)
	# [posisi, ukuran] jalan dan alun-alun
	for part: Array in [
		[Vector3(0, 0, 2), Vector3(12, 0.04, 12)],
		[Vector3(0, 0, 5), Vector3(3, 0.03, 45)],
		[Vector3(0, 0, -2), Vector3(32, 0.02, 2.5)],
		[Vector3(0, 0, 14), Vector3(32, 0.02, 2.5)],
	]:
		var strip := Builder.mesh(part[1], road)
		strip.position = part[0]
		add_child(strip)
	# batas peta
	for side: float in [-1.0, 1.0]:
		Builder.box(self, Vector3(25.5 * side, 5, 0), Vector3(1, 10, 62))
		Builder.box(self, Vector3(0, 5, 30.5 * side), Vector3(52, 10, 1))


func _build_hill() -> void:
	var hill := CSGPolygon3D.new()
	hill.polygon = PackedVector2Array([Vector2(0, 0), Vector2(8, 4), Vector2(12, 4), Vector2(12, 0)])
	hill.depth = 8.0
	hill.position = Vector3(4, 0, -18)
	hill.rotation_degrees.y = 90.0
	hill.use_collision = true
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.68, 0.35)
	hill.material = material
	add_child(hill)
	Builder.label(self, "Puncak", Vector3(0, 6, -28))
	for side: float in [-1.0, 1.0]:
		Builder.box(self, Vector3(4.2 * side, 5, -24), Vector3(0.4, 10, 12))
		Builder.box(self, Vector3(14.5 * side, 0.75, -17.5), Vector3(21, 1.5, 0.6), Color(0.5, 0.38, 0.25))
	if GameState.gate_open:
		return
	var gate := Builder.box(self, Vector3(0, 1, -17.5), Vector3(8, 2, 0.4), Color(0.3, 0.2, 0.15))
	var door := Door.new()
	door.prompt = "E: buka gerbang (tes)"
	door.position = Vector3(0, 0, -16.6)
	door.action = func() -> void:
		GameState.gate_open = true
		gate.queue_free()
		door.queue_free()
	add_child(door)


func _build_place(id: String, data: Array) -> void:
	var pos: Vector2 = data[0]
	var size: Vector3 = data[1]
	var front := pos.y + size.z / 2.0
	Builder.box(self, Vector3(pos.x, size.y / 2.0, pos.y), size, data[2])
	var panel := Builder.mesh(Vector3(1, 2, 0.1), Color(0.2, 0.13, 0.1))
	panel.position = Vector3(pos.x, 1, front + 0.05)
	add_child(panel)
	Builder.label(self, id, Vector3(pos.x, size.y + 0.7, pos.y))
	var door := Door.new()
	door.position = Vector3(pos.x, 0, front + 0.7)
	door.action = _enter.bind(id, Vector3(pos.x, 0.1, front + 2.0))
	add_child(door)


func _enter(id: String, back: Vector3) -> void:
	GameState.place = id
	GameState.return_position = back
	if id not in GameState.visited:
		GameState.visited.append(id)
	get_tree().change_scene_to_file("res://scenes/places/interior.tscn")
