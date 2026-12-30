extends CharacterBody3D

const SPEED := 3.5
const WALK_FPS := 10.0
const KEYS := {"left": KEY_A, "right": KEY_D, "up": KEY_W, "down": KEY_S}
# Urutan baris lembar sprite (format LPC)
enum Row { UP, LEFT, DOWN, RIGHT }

@onready var sprite: Sprite3D = $Sprite3D

var row: int = Row.DOWN
var anim_time := 0.0
var spawn_point: Vector3


func _ready() -> void:
	spawn_point = global_position
	_setup_input()
	if sprite.texture == null:
		sprite.texture = _make_placeholder()
	sprite.hframes = 9
	sprite.vframes = 4


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	velocity.x = input.x * SPEED
	velocity.z = input.y * SPEED
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if global_position.y < -5.0:
		global_position = spawn_point
		velocity = Vector3.ZERO
	_animate(input, delta)


func _animate(input: Vector2, delta: float) -> void:
	var frame := 0
	if input != Vector2.ZERO:
		if absf(input.x) > absf(input.y):
			row = Row.RIGHT if input.x > 0.0 else Row.LEFT
		else:
			row = Row.DOWN if input.y > 0.0 else Row.UP
		anim_time += delta
		frame = 1 + int(anim_time * WALK_FPS) % 8
	else:
		anim_time = 0.0
	sprite.frame_coords = Vector2i(frame, row)


func _setup_input() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = KEYS[action]
		InputMap.action_add_event(action, event)


# Sprite sementara 576x256: badan, kepala, mata (penanda arah), dan kaki.
func _make_placeholder() -> ImageTexture:
	var img := Image.create_empty(576, 256, false, Image.FORMAT_RGBA8)
	var skin := Color(0.95, 0.76, 0.6)
	for r in 4:
		for f in 9:
			var o := Vector2i(f * 64, r * 64)
			var step := 0
			if f > 0:
				step = 3 if f <= 4 else -3
			img.fill_rect(Rect2i(o + Vector2i(24, 34), Vector2i(16, 18)), Color(0.8, 0.25, 0.4))
			img.fill_rect(Rect2i(o + Vector2i(22, 14), Vector2i(20, 20)), skin)
			img.fill_rect(Rect2i(o + Vector2i(22, 14), Vector2i(20, 6)), Color(0.25, 0.15, 0.1))
			img.fill_rect(Rect2i(o + Vector2i(25, 52), Vector2i(5, 10 - maxi(step, 0))), Color.BLACK)
			img.fill_rect(Rect2i(o + Vector2i(34, 52), Vector2i(5, 10 + mini(step, 0))), Color.BLACK)
			var eyes: Array = [[], [24], [26, 35], [37]][r]
			for x: int in eyes:
				img.fill_rect(Rect2i(o + Vector2i(x, 24), Vector2i(3, 3)), Color.BLACK)
			if r == Row.UP:
				img.fill_rect(Rect2i(o + Vector2i(22, 14), Vector2i(20, 16)), Color(0.25, 0.15, 0.1))
	return ImageTexture.create_from_image(img)
