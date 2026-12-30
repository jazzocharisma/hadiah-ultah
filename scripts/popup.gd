extends CanvasLayer

# Kotak dialog dan galeri. Tiap halaman: {"judul", "cerita", "foto"}
signal closed

var pages: Array = []
var top := 0.65          # 0.65 = kotak dialog di bawah, 0.05 = hampir penuh
var index := 0
var title := Label.new()
var photo := TextureRect.new()
var story := Label.new()


func _ready() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = top
	panel.anchor_bottom = 0.95
	add_child(panel)
	var list := VBoxContainer.new()
	panel.add_child(list)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var help := Label.new()
	help.text = "E/Spasi: lanjut | A: kembali | Esc: tutup"
	help.modulate.a = 0.6
	for node: Control in [title, photo, story, help]:
		list.add_child(node)
	_show_page()


func _show_page() -> void:
	var page: Dictionary = pages[index]
	title.text = page.get("judul", "")
	story.text = page.get("cerita", "")
	var path: String = page.get("foto", "")
	photo.visible = path != "" and ResourceLoader.exists(path)
	photo.texture = load(path) if photo.visible else null


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	get_viewport().set_input_as_handled()
	match key.physical_keycode:
		KEY_E, KEY_SPACE, KEY_D:
			index += 1
		KEY_A:
			index = maxi(index - 1, 0)
		KEY_ESCAPE:
			index = pages.size()
		_:
			return
	if index >= pages.size():
		closed.emit()
		queue_free()
	else:
		_show_page()
