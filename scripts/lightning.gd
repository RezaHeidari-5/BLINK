extends Node2D

@export var sheet: Texture2D
@export var thunder: Array[AudioStream] = []
@export var min_wait := 2.0
@export var max_wait := 7.0
@export var front_chance := 0.3

var time_left := 2.0
var flash := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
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

	var s:= randf_range(7.0, 14.0)
	bolt.scale = Vector2(s, s)
	bolt.position = Vector2(randf() * screen.x, randf_range(0.0, screen.y * 0.5))
	bolt.flip_h = randf() < 0.5
	bolt.z_index = 2 if randf() < front_chance else 0
	add_child(bolt)

	var tween := bolt.create_tween()
	tween.tween_property(bolt, "frame", 8, 0.45).from(0)
	tween.tween_callback(bolt.queue_free)

	flash = 0.35
