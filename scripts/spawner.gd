extends Node2D

@export var obstacle_scene: PackedScene
@export var textures: Array[Texture2D] = []
@export var spawn_every := 1.6
@export var speed := 250.0
@export var sink := 40.0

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
	var size := randf_range(0.5, 1.5)
	obstacle.scale = Vector2(size, size)
	add_child(obstacle)

	var half: float = obstacle.texture.get_height() * obstacle.sprite.scale.y * size / 2.0

	if randf() < 0.5:
		obstacle.position = Vector2(screen.x + 200.0, half - sink * size)
		obstacle.sprite.flip_v = true
	else:
		obstacle.position = Vector2(screen.x + 200.0, screen.y - half + sink * size)
