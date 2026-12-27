extends Node2D

@export var sheet: Texture2D
@export var thunder: Array[AudioStream] = []
@export var min_wait := 2.0
@export var max_wait := 7.0
@export var close_chance := 0.3

var time_left := 2.0
var flash := 0.011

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

	add_child(bolt)

	var tween := bolt.create_tween()
	tween.tween_property(bolt, "frame", 8, 0.45).from(0)
	tween.tween_callback(bolt.queue_free)

	flash = 0.5 if close else 0.25
