extends Area2D

@export var splash_sheet: Texture2D
@export var coverage := 2
@export var splash_fps := 14.0

var texture: Texture2D
var splashes: Array[Sprite2D] = []
var time := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D

@export var ruin_lift := 20.0
var ruins: Array = []
var ruined := false

func _ready() -> void:
	add_to_group("obstacles")

	sprite.texture = texture

	var box := RectangleShape2D.new()
	box.size = texture.get_size() * sprite.scale * Vector2(0.8, 0.96)
	shape.shape = box

	body_entered.connect(_on_body_entered)

	if not sprite.flip_v and splash_sheet:
		add_splash()

func add_splash() -> void:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()

	var width := texture.get_width() * sprite.scale.x

	var screen_width := width * scale.x

	var biggest := clampf(screen_width / 70.0, 2.5, 4.0)
	var base := randf_range(2.0, biggest)

	var count := clampi(roundi(screen_width * coverage / (32.0 * base)), 3, 16)

	for i in count:
		var s := minf(base * randf_range(0.8, 1.2) / scale.x, width * 0.5 / 32.0)
		var x := randf_range(-0.5, 0.5) * (width - 32.0 * s)

		var column := int(x / sprite.scale.x + texture.get_width() / 2.0)
		column = clampi(column, 0, image.get_width() - 1)

		for row in image.get_height():
			if image.get_pixel(column, row).a > 0.5:
				var splash := Sprite2D.new()
				splash.texture = splash_sheet
				splash.hframes = 8
				splash.offset.y = -9.0
				splash.scale = Vector2(s, s)
				splash.position = Vector2(x, (row - texture.get_height() / 2.0) * sprite.scale.y)
				add_child(splash)
				splashes.append(splash)
				break

func _process(delta: float) -> void:
	time += delta
	for i in splashes.size():
		splashes[i].frame = (int(time * splash_fps) + i *3) % 8

func _physics_process(delta: float) -> void:
	position.x -= get_parent().speed * delta
	if position.x < -300.0:
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	get_tree().reload_current_scene.call_deferred()

func half_width() -> float:
	return texture.get_width() * sprite.scale.x * scale.x / 2.0

func crumble() -> void:
	if ruined or ruins.is_empty():
		return
	ruined = true

	var old_height := texture.get_height()
	texture = ruins.pick_random()
	sprite.texture = texture

	var move := ((old_height - texture.get_height()) * sprite.scale.y / 2.0 - ruin_lift) * scale.y
	position.y += -move if sprite.flip_v else move

	shape.shape.size = texture.get_size() * sprite.scale * Vector2(0.8, 0.96)

	for splash in splashes:
		splash.queue_free()
	splashes.clear()
	if not sprite.flip_v and splash_sheet:
		add_splash()
