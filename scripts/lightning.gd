extends Node2D

@export var sheet: Texture2D
@export var thunder: Array[AudioStream] = []
@export var min_wait := 2.0
@export var max_wait := 7.0
@export var close_chance := 0.3

@export var night: CanvasModulate
@export var night_color := Color("5a6a99")

@export var hit_width := 60.0

var time_left := 2.0
var flash := 0.0

func _ready() -> void:
	night.color = night_color

func _process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		strike()
		time_left = randf_range(min_wait, max_wait)

	flash = move_toward(flash, 0.0, delta * 1.5)
	queue_redraw()

func _draw() -> void:
	draw_rect(get_viewport_rect(), Color(0.8, 0.85, 1.0, flash))

func strike() -> void:
	var screen := get_viewport_rect().size
	var bolt := Sprite2D.new()
	bolt.texture = sheet
	bolt.hframes = 9

	var full := screen.y / sheet.get_height()
	var close := randf() < close_chance
	var s:= full if close else randf_range(full * 0.5, full * 0.7)

	bolt.scale = Vector2(s, s)
	bolt.flip_h = randf() < 0.5

	if close:
		bolt.position = Vector2(randf() * screen.x, screen.y / 2.0)
		bolt.z_index = 3
	else:
		var half := sheet.get_height() * s / 2.0
		bolt.position = Vector2(randf() * screen.x, half + randf_range(0.0, screen.y * 0.2))
		bolt.modulate.a = remap(s, full * 0.15, full * 0.7, 0.4, 0.9)

	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	bolt.material = mat

	add_child(bolt)

	var tween := bolt.create_tween()
	tween.tween_property(bolt, "frame", 8, 0.45).from(0)
	tween.tween_callback(bolt.queue_free)

	if close:
		daylight()

		for obstacle in get_tree().get_nodes_in_group("obstacles"):
			if absf(obstacle.position.x - bolt.position.x) < obstacle.half_width() + hit_width:
				obstacle.crumble()
	else:
		flash = 0.15

	if not thunder.is_empty():
		var sound := AudioStreamPlayer.new()
		sound.stream = thunder.pick_random()
		sound.volume_db = 0.0 if close else -12.0
		sound.finished.connect(sound.queue_free)
		add_child(sound)
		sound.play()

func daylight() -> void:
	var tween := create_tween()
	for i in 2:
		tween.tween_property(night, "color", Color.WHITE, 0.04)
		tween.tween_interval(0.45 if i == 0 else 0.06)
		tween.tween_property(night, "color", night_color, 0.1)
