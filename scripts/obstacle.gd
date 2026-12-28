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

@export var rubble_sounds: Array[AudioStream] = []

func _ready() -> void:
	add_to_group("obstacles")

	sprite.texture = texture

	var box := RectangleShape2D.new()
	box.size = texture.get_size() * sprite.scale * Vector2(0.8, 0.96)
	shape.shape = box

	body_entered.connect(_on_body_entered)

	if not sprite.flip_v and splash_sheet:
		add_splashes(texture, sprite.scale.x, Vector2.ZERO)

func add_splashes(tex: Texture2D, k: float, center: Vector2) -> void:
	var image := tex.get_image()
	if image.is_compressed():
		image.decompress()

	var width := tex.get_width() * k

	var screen_width := width * scale.x

	var biggest := clampf(screen_width / 70.0, 2.5, 4.0)
	var base := randf_range(2.0, biggest)

	var count := clampi(roundi(screen_width * coverage / (32.0 * base)), 3, 16)

	for i in count:
		var s := minf(base * randf_range(0.8, 1.2) / scale.x, width * 0.5 / 32.0)
		var x := randf_range(-0.5, 0.5) * (width - 32.0 * s)

		var column := int(x / k + texture.get_width() / 2.0)
		column = clampi(column, 0, image.get_width() - 1)

		for row in image.get_height():
			if image.get_pixel(column, row).a > 0.5:
				var splash := Sprite2D.new()
				splash.texture = splash_sheet
				splash.hframes = 8
				splash.offset.y = -9.0
				splash.scale = Vector2(s, s)
				var top: float = (row - tex.get_height() / 2.0) * k
				splash.position = center + Vector2(x, top)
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
	get_tree().call_group.call_deferred("game", "game_over")

func half_width() -> float:
	return texture.get_width() * sprite.scale.x * scale.x / 2.0

func crumble() -> void:
	if ruined or ruins.is_empty():
		return
	ruined = true

	if not rubble_sounds.is_empty():
		var sound := AudioStreamPlayer.new()
		sound.stream = rubble_sounds.pick_random()
		sound.finished.connect(sound.queue_free)
		add_child(sound)
		sound.play()

	var full_size := texture.get_size() * sprite.scale
	var widths := [full_size.x]

	if ruins.size() == 2:
		var total := full_size.x * randf_range(0.85, 1.0)
		var first := total * randf_range(0.35, 0.65)
		widths = [first, total - first]
		ruins.shuffle()

	sprite.hide()
	shape.set_deferred("disabled", true)
	for splash in splashes:
		splash.queue_free()
	splashes.clear()

	var left: float = -(full_size.x if ruins.size() == 1 else widths[0] + widths[1]) / 2.0

	for i in ruins.size():
		var tex: Texture2D = ruins[i]
		var k: float = widths[i] / tex.get_width()

		var piece = Sprite2D.new()
		piece.texture = tex
		piece.scale = Vector2(k,k)
		var falls := ruins.size() == 2
		piece.flip_v = sprite.flip_v and not falls
		var floor_y: float = (get_viewport_rect().size.y - position.y) / scale.y
		var y: float = floor_y + get_parent().sink - ruin_lift - tex.get_height() * k / 2.0

		if sprite.flip_v and not falls:
			y = -(full_size.y / 2.0 - ruin_lift - tex.get_height() * k / 2.0)

		piece.position = Vector2(left + widths[i] / 2.0, y)
		add_child(piece)

		var box := CollisionShape2D.new()
		box.shape = RectangleShape2D.new()
		box.shape.size = tex.get_size() * k * Vector2(0.8, 0.96)
		box.position = piece.position
		add_child(box)

		if splash_sheet and not piece.flip_v1:
			add_splashes(tex, k, piece.position)
		
		left += widths[i]
