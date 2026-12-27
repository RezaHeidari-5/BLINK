extends Node

@export var overlay: ColorRect
@export var bar: TextureProgressBar
@export var blue_bar: Texture2D
@export var red_bar: Texture2D

@export var decay_per_second := 80.0
@export var blink_time := 0.35
@export var forced_blink_time := 1.5
@export var cooldown_time := 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
