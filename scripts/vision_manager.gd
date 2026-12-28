extends Node

@export var overlay: ColorRect
@export var bar: TextureProgressBar
@export var blue_bar: Texture2D
@export var red_bar: Texture2D

@export var fill_per_second := 4.0
@export var drain_per_second := 30.0
@export var forced_drain := 25.0
@export var shake := 4.0

var water := 0.0
var forced := false
var eyelid := 0.0
var home := Vector2.ZERO

func _ready() -> void:
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home = bar.position

func _process(delta: float) -> void:
	var closed := forced or Input.is_action_pressed("blink")

	if forced:
		water -= forced_drain * delta
	elif closed:
		water -= drain_per_second * delta
	else:
		water += fill_per_second * delta
	water = clampf(water, 0.0, 100.0)

	if water >= 100.0:
		forced = true
	elif water <= 0.0:
		forced = false
	
	eyelid = move_toward(eyelid, 1.0 if closed else 0.0, delta * 10.0)

	bar.value = water
	bar.texture_progress = red_bar if forced else blue_bar
	var offset := Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	bar.position = home + (offset if forced else Vector2.ZERO)

	overlay.material.set_shader_parameter("water", water / 100.0)
	overlay.material.set_shader_parameter("eyelid", eyelid)
