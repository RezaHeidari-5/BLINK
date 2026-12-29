extends CanvasLayer

const SETTINGS := "user://settings.cfg"
const GAME_SCENE := "res://scenes/main/main.tscn"
const GOLD := Color("ffd166")
const CREDITS := "Game: Reza \n \nArt: (ima insert the links or idk refrences later) \n \nSound: (again, i'll add later mate) \n \nFont: (ts was google fonts i think) \n \nMade with Godot"

@export var logo_open: Texture2D
@export var logo_close: Texture2D

var config := ConfigFile.new()
var main_box: VBoxContainer
var panel: CenterContainer
var play_button: Button

func _ready() -> void:
	get_tree().paused = false
	config.load(SETTINGS)
	AudioServer.set_bus_volume_linear(0, config.get_value("settings", "volume", 1.0))

	add_logo()

	main_box = VBoxContainer.new()
	main_box.position = Vector2(460, 370)
	main_box.size = Vector2(360, 300)
	main_box.add_theme_constant_override("separation", 28)
	add_child(main_box)

	play_button = make_button("PLAY", main_box)
	play_button.pressed.connect(func(): get_tree().change_scene_to_file(GAME_SCENE))
	make_button("OPTION", main_box).pressed.connect(show_options)
	make_button("CREDITS", main_box).pressed.connect(show_credits)
	play_button.grab_focus()

func add_logo() -> void:
	var logo := Sprite2D.new()
	logo.texture = logo_open
	logo.scale = Vector2(8, 8)
	logo.position = Vector2(640, 190)
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(logo)

	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(logo, "position:y", 205.0, 1.5)
	bob.tween_property(logo, "position:y", 190.0, 1.5)

	var wink := create_tween().set_loops()
	wink.tween_interval(2.5)
	wink.tween_callback(func(): logo.texture = logo_close)
	wink.tween_interval(0.15)
	wink.tween_callback(func(): logo.texture = logo_open)

func make_button(text: String, parent: Control) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(360, 72)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 26)

	var normal := make_box(Color("1c2250"), Color("7a8cc8"))
	normal.shadow_color = Color("070a1c")
	normal.shadow_size = 1
	normal.shadow_offset = Vector2(0, 8)
	var hover := make_box(Color("b3202e"), GOLD)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", make_box(Color(0, 0, 0, 0), GOLD))
	button.mouse_entered.connect(button.grab_focus)
	parent.add_child(button)
	return button

func make_box(fill: Color, border: Color)-> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(5)
	style.set_content_margin_all(16)
	return style
 
func open_panel(title: String) -> VBoxContainer:
	main_box.hide()
	panel = CenterContainer.new()
	panel.position = Vector2(0, 320)
	panel.size = Vector2(1280, 390)
	add_child(panel)

	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", make_box(Color("0d1026"), Color("7a8cc8")))
	panel.add_child(frame)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("seperation", 16)
	frame.add_child(box)
	box.add_child(make_label(title, 28))
	return box

func add_back(box: VBoxContainer) -> void:
	var back := make_button("BACK", box)
	back.custom_minimum_size.y = 56
	back.pressed.connect(close_panel)
	back.grab_focus()

func close_panel() -> void:
	config.save(SETTINGS)
	panel.queue_free()
	main_box.show()
	play_button.grab_focus()

func show_options() -> void:
	var box := open_panel("OPTIONS")

	box.add_child(make_label("VOLUME", 16))
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.1
	slider.custom_minimum_size = Vector2(360, 24)
	slider.value = config.get_value("settings", "volume", 1.0)
	slider.value_changed.connect(func(v: float):
		config.set_value("settings", "volume", v)
		AudioServer.set_bus_volume_linear(0, v))
	box.add_child(slider)

	var calm := CheckButton.new()
	calm.text = "Reduce flashing"
	calm.add_theme_font_size_override("font_size", 14)
	calm.button_pressed = config.get_value("settings", "reduce_flashing", false)
	calm.toggled.connect(func(on: bool):
		config.set_value("settings", "reduce_flashing", on))
	box.add_child(calm)

	add_back(box)

func show_credits() -> void:
	var box := open_panel("CREDITS")
	box.add_child(make_label(CREDITS, 14))
	add_back(box)

func make_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	return label
