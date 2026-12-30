extends Node2D

@export var bird: CharacterBody2D
@export var sheet: Texture2D
@export var sounds: Array[AudioStream] = []
@export var min_wait := 5.0
@export var max_wait := 11.0
@export var strength := 180.0
@export var duration := 1.5

var direction := Vector2.ZERO

func _ready() -> void:
	schedule()

func schedule() -> void:
	var tween := create_tween()
	tween.tween_interval(randf_range(min_wait, max_wait))
	tween.tween_callback(gust)

func gust() -> void:
	var base: Vector2 = [Vector2.UP, Vector2.DOWN, Vector2.LEFT].pick_random()
	direction = base.rotated(randf_range(-0.4, 0.4))

	for i in 10:
		add_streak()

	if not sounds.is_empty():
		var sound := AudioStreamPlayer.new()
		sound.stream = sounds.pick_random()
		sound.finished.connect(sound.queue_free)
		add_child(sound)
		sound.play()
	
	var tween := create_tween()
	tween.tween_interval(0.6)
	tween.tween_method(push, 0.0, strength, 0.4)
	tween.tween_interval(duration)
	tween.tween_method(push, strength, 0.0, 0.5)
	tween.tween_callback(schedule)

func push(amount: float) -> void:
	bird.wind = direction * amount

func add_streak() -> void:
	var screen := get_viewport_rect().size
	var streak := Sprite2D.new()
	streak.texture = sheet
	streak.hframes = 12
	streak.scale = Vector2(5,5)
	streak.rotation = direction.angle()
	streak.position = Vector2(randf() * screen.x, randf() * screen.y)
	streak.modulate.a = 0.0
	add_child(streak)

	var life := randf_range(1.0, 2.2)
	var tween := streak.create_tween().set_parallel()
	tween.tween_property(streak, "modulate:a", 0.8, 0.3)
	tween.tween_property(streak, "frame", 11, life).from(0)
	tween.tween_property(streak, "position", streak.position + direction * 400.0, life)
	tween.chain().tween_callback(streak.queue_free)
