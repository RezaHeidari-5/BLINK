extends CanvasLayer

const SAVE_PATH := "user://save.cfg"

var score := 0.0
var best := 0
var over := false

var score_label: Label

func _ready() -> void:
	add_to_group("game")
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false

	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		best = save.get_value("score", "best", 0)

	score_label = make_label("0", 40)
	score_label.position = Vector2(600, 20)
	add_child(score_label)

func _process(delta: float) -> void:
	if not over:
		score += delta * 10.0
		score_label.text = str(int(score))

func game_over() -> void:
	if over:
		return
	over = true
	get_tree().paused = true

	if int(score) > best:
		best = int(score)
		var save := ConfigFile.new()
		save.set_value("score", "best", best)
		save.save(SAVE_PATH)

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.08, 0.8)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("seperation", 20)
	center.add_child(box)

	var title := make_label("THE STORM WON", 64)
	title.add_theme_color_override("font_color", Color("e03b3b"))
	box.add_child(title)

	box.add_child(make_label("Score: %d" % int(score), 32))
	box.add_child(make_label("Best: %d" % best, 32))

	var button := Button.new()
	button.text = "Fly again"
	button.add_theme_font_size_override("font_size", 32)
	button.disabled = true
	button.pressed.connect(restart)
	box.add_child(button)

	await get_tree().create_timer(0.6).timeout
	button.disabled = false
	button.grab_focus()

func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func make_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	return label
