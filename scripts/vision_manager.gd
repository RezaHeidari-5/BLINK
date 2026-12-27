extends Node

@export var overlay: ColorRect
@export var bar: TextureProgressBar
@export var blue_bar: Texture2D
@export var red_bar: Texture2D

@export var decay_per_second := 80.0
@export var blink_time := 0.35
@export var forced_blink_time := 1.5
@export var cooldown_time := 1.0

var vision := 100.0
var cooldown := 0.0
var blinking := false

func _ready() -> void:
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_eyelid(0.0)

func _process(delta: float) -> void:
	cooldown = max(cooldown - delta, 0.0)

	if not blinking:
		vision = max(vision - decay_per_second * delta, 0.0)
		if vision <= 0.0:
			blink(forced_blink_time)

	bar.value = vision
	bar.texture_progress = red_bar if vision < 30.0 else blue_bar
	overlay.material.set_shader_parameter("dirt", 1.0 - vision / 100.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("blink") and not blinking and cooldown == 0.0:
		blink(blink_time)

func blink(shut_time: float) -> void:
	blinking = true

	var tween := create_tween()
	tween.tween_method(_set_eyelid, 0.0, 1.0, 0.08)
	tween.tween_interval(shut_time)
	tween.tween_callback(func(): vision = 100.0)
	tween.tween_method(_set_eyelid, 1.0, 0.0, 0.12)
	await tween.finished

	cooldown = cooldown_time
	blinking = false

func _set_eyelid(amount: float) -> void:
	overlay.material.set_shader_parameter("eyelid", amount)
