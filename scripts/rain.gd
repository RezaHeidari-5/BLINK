extends Node2D

@export var sheet: Texture2D
@export var frames := 16
@export var fps := 20.0
@export var zoom := 3.0

var time := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	if sheet == null:
		return

	var frame := int(time * fps) % frames
	var frame_size := Vector2(float(sheet.get_width()) / frames, sheet.get_height())
	var source := Rect2(Vector2(frame * frame_size.x, 0), frame_size)
	var tile := frame_size * zoom
	var screen := get_viewport_rect().size

	for x in range(ceili(screen.x / tile.x)):
		for y in range(ceili(screen.y / tile.y)):
			draw_texture_rect_region(sheet, Rect2(Vector2(x, y) * tile, tile), source)
