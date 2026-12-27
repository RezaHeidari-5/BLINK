extends Node2D

@export var obstacle_scene: PackedScene
@export var textures: Array[Texture2D] = []
@export var sink := 40.0
@export var opening := 220.0

@export var min_gap_same := 80.0
@export var min_gap_opposit := 300.0
@export var max_gap := 450.0

@export var speed := 250.0
@export var max_speed := 400.0
@export var acceleration := 30.0

@export var ruins_a: Dictionary[Texture2D, Texture2D] = {}
@export var ruins_b: Dictionary[Texture2D, Texture2D] = {}

var start_speed = 0.0
var last: Node2D
var last_half := 0.0
var gap := 0.0
var on_top := false
var big := false
var same_side := 0

func _ready() -> void:
	start_speed = speed

func _process(delta: float) -> void:
	speed = minf(speed + acceleration * delta, max_speed)
	var limit := get_viewport_rect().size.x + 50.0
	if is_instance_valid(last) and last.position.x + last_half + gap > limit:
		return
	spawn()

func spawn() -> void:
	var screen := get_viewport_rect().size
	var obstacle := obstacle_scene.instantiate()
	var sprite: Sprite2D = obstacle.get_node("Sprite2D")
	var texture: Texture2D = textures.pick_random()

	var width := texture.get_width() * sprite.scale.x
	var height := texture.get_height() * sprite.scale.y
	
	var size := randf_range(1.1, 1.5) if big else randf_range(0.6, 0.9)
	size = minf(size, (screen.y - opening) / maxf(height - sink, 0.1))
	size = minf(size, 350.0 / width)
	big = not big


	width *= size
	var y := (height / 2.0 - sink) * size
	if not on_top:
		y = screen.y - y

	obstacle.texture = texture
	obstacle.scale = Vector2(size, size)
	obstacle.position = Vector2(screen.x + 50.0 + width / 2.0, y)
	sprite.flip_v = on_top

	obstacle.ruins = [ruins_a.get(texture), ruins_b.get(texture)].filter(
		func(t): return t != null
	)

	add_child(obstacle)
	last = obstacle
	last_half = width / 2.0

	plan_next()

func plan_next() -> void:
	var switch_side := randf() < 0.6 or same_side >= 2

	if switch_side:
		on_top = not on_top
		same_side = 0
		gap = randf_range(min_gap_opposit, max_gap) * speed / start_speed
	else:
		same_side += 1
		gap = randf_range(min_gap_same, max_gap * 0.6)
