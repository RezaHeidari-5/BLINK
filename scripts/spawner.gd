extends Node2D

@export var obstacle_scene: PackedScene
@export var textures: Array[Texture2D] = []
@export var spawn_every := 1.6
@export var speed := 250.0

var time_left := 1.0

func _process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		spawn()
		time_left = spawn_every

func spawn() -> void:
	var screen := get_viewport_rect().size
	var obstacle := obstacle_scene.instantiate()
	obstacle.texture = textures.pick_random()
	obstacle.speed = speed
	obstacle.position = Vector2(screen.x + 200.0, randf_range(80.0, screen.y - 80.0))
	add_child(obstacle)
