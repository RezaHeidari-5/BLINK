extends CanvasLayer

const SAVE_PATH := "user://save.cfg"
const TITLE := "THE STORM WON"
const RED := Color("e03b3b")
const GOLD := Color("ffd166")
const QUIPS := [
	"Should've blinked",
	"Pillar: 1 Bird: 0",
	"Eyes wide shut",
	"That was a wall",
	"The rain sends regards",
]

@export var points_per_second := 4.0

var score := 0.0
var best := 0
var over := false
var milestone := 50

var score_label: Label
var title: Label
var ghosts: Array[Label] = []
var faces: Array[Font] = []

func _ready() -> void:
	add_to_group("game")
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false

	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		best = save.get_value("score", "best", 0)

	score_label = make_label("0", 40)
	score_label.size = Vector2(1280, 50)
	score_label.position = Vector2(0, 24)
	score_label.pivot_offset = Vector2(640, 25)

	score_label.add_theme_color_override("font_shadow_color", Color("5a6a99"))
	score_label.add_theme_constant_override("shadow_offset_x", 5)
	score_label.add_theme_constant_override("shadow_offset_y", 5)

	add_child(score_label)

func _process(delta: float) -> void:
	if over:
		glitch()
		return

	score += delta * points_per_second
	score_label.text = str(int(score))

	if score >= milestone:
		milestone += 50
		score_label.scale = Vector2(1.8, 1.8)
		score_label.modulate = GOLD
		var tween := create_tween().set_parallel()
		tween.tween_property(score_label, "scale", Vector2.ONE, 0.5)
		tween.tween_property(score_label, "modulate", Color.WHITE, 0.8)

func glitch() -> void:
	if title == null or randf() < 0.4:
		return
	var burst := randf() < 0.3

	var text := TITLE
	for i in (4 if burst else 1):
		var at := randi() % text.length()
		text[at] = "#%&@!?X/"[randi() % 8]
	
	title.text = text if burst else TITLE
	title.add_theme_font_override("font", faces.pick_random() if burst else faces[0])

	for ghost in ghosts:
		var reach := 60.0 if burst else 10.0
		var reach_y = 90.0 if burst else 16.0
		ghost.position = Vector2(randf_range(-reach, reach), randf_range(-reach_y, reach_y))
		ghost.pivot_offset = ghost.size / 2.0
		ghost.scale.y = randf_range(0.4, 2.2) if burst else 1.0
		ghost.text = text
		ghost.add_theme_font_override("font", faces.pick_random())
		var color := Color.from_hsv(randf(), 0.9, 1.0)
		ghost.add_theme_color_override("font_color", color)
	
func game_over() -> void:
	if over:
		return
	over = true
	get_tree().paused = true
	score_label.hide()

	var final := int(score)
	var new_best := final > best
	if new_best:
		best = final
		var save := ConfigFile.new()
		save.set_value("score", "best", best)
		save.save(SAVE_PATH)

	var main_font: Font = score_label.get_theme_font("font")
	faces = [main_font, ThemeDB.fallback_font]
	for slant in [-0.5, 0.5]:
		var variation := FontVariation.new()
		variation.base_font = main_font
		variation.variation_transform = Transform2D(Vector2(1, slant), Vector2(0, 1), Vector2.ZERO)
		variation.variation_embolden = 1.0
		faces.append(variation)

	var shade := ColorRect.new()
	shade.color = Color.BLACK
	shade.modulate.a = 0.0
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("seperation", 44)
	center.add_child(box)

	title = make_label(TITLE, 64)
	title.add_theme_color_override("font_color", Color.BLACK)
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 8)
	title.custom_minimum_size = Vector2(1100, 220)
	title.add_theme_color_override("font_color", Color.BLACK)
	box.add_child(title)

	ghosts.clear()
	for i in 4:
		var ghost := make_label(TITLE, 64)
		ghost.show_behind_parent = true
		title.add_child(ghost)
		ghost.size = title.custom_minimum_size
		ghosts.append(ghost)

	for color in [Color("00e5ff"), Color("ff00aa")]:
		var ghost := make_label(TITLE, 56)
		ghost.add_theme_color_override("font_color", color)
		ghost.show_behind_parent = true
		title.add_child(ghost)
		ghost.size = title.get_minimum_size()
		ghosts.append(ghost)

	var quip := make_label(QUIPS.pick_random(), 20)
	var score_line := make_label("SCORE %d" % final, 36)
	var best_line := make_label("BEST %d" % best, 28)
	if new_best:
		best_line.text = "* NEW BEST! *"
		best_line.add_theme_color_override("font_color", GOLD)

	var button := Button.new()
	button.text = "> FLY AGAIN <"
	button.custom_minimum_size = Vector2(460, 90)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 28)
	button.add_theme_color_override("font_disables_color", Color.WHITE)

	var normal := make_box(Color("b3202e"), GOLD)
	normal.shadow_color = Color("4a0a14")
	normal.shadow_size = 1
	normal.shadow_offset = Vector2(0, 10)
	var hover := normal.duplicate()
	hover.bg_color = Color("e03b3b")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("disabled", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var glow = create_tween().set_loops()
	glow.tween_property(normal, "border_color", Color.WHITE, 0.5)
	glow.tween_property(normal, "border_color", GOLD, 0.5)

	button.disabled = true
	button.pressed.connect(restart)

	for item in [quip, score_line, best_line, button]:
		box.add_child(item)

	var tween := create_tween()
	for item in [title, quip, score_line, best_line, button]:
		item.modulate.a = 0.0
	tween.tween_property(shade, "modulate:a", 1.0, 0.8)
	tween.tween_property(title, "modulate:a", 1.0, 0.1)
	tween.tween_interval(0.5)
	for item in [quip, score_line, best_line, button]:
		tween.tween_property(item, "modulate:a", 1.0, 0.4)

	await tween.finished
	button.disabled = false
	button.grab_focus()

func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func make_box(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(6)
	style.set_content_margin_all(28)
	return style

func make_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label
