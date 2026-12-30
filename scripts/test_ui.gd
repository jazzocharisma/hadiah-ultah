extends CanvasLayer

const VIDEO_PATH := "res://assets/video/test.ogv"

@onready var info: Label = $Info
@onready var video: VideoStreamPlayer = $Frame/Video


func _ready() -> void:
	video.finished.connect(video.hide)


func _process(_delta: float) -> void:
	info.text = "WASD: jalan | V: video | FPS: %d" % Engine.get_frames_per_second()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo or key.physical_keycode != KEY_V:
		return
	if video.is_playing():
		video.stop()
		video.hide()
	elif ResourceLoader.exists(VIDEO_PATH):
		video.stream = load(VIDEO_PATH)
		video.show()
		video.play()
	else:
		push_warning("Video belum ada: " + VIDEO_PATH)
