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
		ghost.position = Vector2(randf_range(-reach, reach), randf_range(-reach, reach) * 0.3)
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

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.06, 0.75)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_box(Color("0d1026"), RED))
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("seperation", 24)
	center.add_child(box)

	title = make_label(TITLE, 56)
	title.add_theme_color_override("font_color", RED)
	box.add_child(title)

	for color in [Color("00e5ff"), Color("ff00aa")]:
		var ghost := make_label(TITLE, 56)
		ghost.add_theme_color_override("font_color", color)
		ghost.show_behind_parent = true
		title.add_child(ghost)
		ghost.size = title.get_minimum_size()
		ghosts.append(ghost)

	box.add_child(make_label(QUIPS.pick_random(), 18))
	var score_line := make_label("SCORE 0", 32)
	box.add_child(score_line)

	var best_line := make_label("BEST %d" % best, 24)
	if new_best:
		best_line.text = "* NEW BEST! *"
		best_line.add_theme_color_override("font_color", GOLD)
	box.add_child(best_line)

	var button := Button.new()
	button.text = "FLY AGAIN"
	button.add_theme_font_size_override("font_size", 28)
	button.add_theme_stylebox_override("normal", make_box(Color("1c2250"), Color("5a6a99")))
	button.add_theme_stylebox_override("hover", make_box(Color("263478"), GOLD))
	button.add_theme_stylebox_override("focus", make_box(Color(0, 0, 0, 0), GOLD))
	button.disabled = true
	button.pressed.connect(restart)
	box.add_child(button)

	center.pivot_offset = Vector2(640, 360)
	center.scale = Vector2(1.6, 1.6)
	center.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(center, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(center, "modulate:a", 1.0, 0.2)
	tween.tween_method(
		func(v: float): score_line.text = "SCORE %d" % int(v), 0.0, float(final), 0.8
	)

	await get_tree().create_timer(0.8).timeout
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
	return label
