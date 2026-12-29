extends CanvasLayer

const SETTINGS := "user://settings.cfg"
const GAME_SCENE := "res://scenes/main/main.tscn"
const GOLD := Color("ffd166")
const CREDITS := """<<<ART>>>

BLINK text ---> Me

Bird ---> inmenus (itch.io)

Obstacles ---> Asset Alchemist (itch.io)

Background ---> Pixel-boy (tyrbo.ai)

Bar --> adwitr (itch.io)

Rain / Thunder ---> spritepilot.com

----------------------------------------

<<<SOUND>>>

Rain ---> gingerleegalaxy_1 (pixaboy.com)

Rain Splash --->  bobkingg (itch.io)

Rubble ---> freeeverythingxx / dragon-studio (pixaboy.com)

Thunder ---> hiqeui / pwlpl / universfield / chrysalyn / freesound_community (pixaboy.com)

----------------------------------------

<<<FONT>>>

Press Start 2P (font.google.com)

----------------------------------------

Made with Godot (also blood and sweat)"""

@export var logo_open: Texture2D
@export var logo_close: Texture2D

var config := ConfigFile.new()
var main_box: VBoxContainer
var panel: CenterContainer
var credits_overlay: Control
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
	logo.scale = Vector2(0.15, 0.15)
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
	button.custom_minimum_size = Vector2(360, 64)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 32)

	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())

	button.add_theme_color_override("font_outline_color", Color("070a1c"))
	button.add_theme_constant_override("outline_size", 8)
	button.add_theme_color_override("font_focus_color", GOLD)
	button.add_theme_color_override("font_hover_color", GOLD)
	var shaodw := Label.new()
	shaodw.text = text
	shaodw.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shaodw.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shaodw.add_theme_font_size_override("font_size", 32)
	shaodw.add_theme_color_override("font_color", Color("5a6a99"))
	shaodw.show_behind_parent = true
	button.add_child(shaodw)

	button.resized.connect(func():
		button.pivot_offset = button.size / 2.0
		shaodw.size = button.size
		shaodw.position = Vector2(5, 6))
	
	button.focus_entered.connect(func():
		button.create_tween().tween_property(button, "scale", Vector2(1.3, 1.3), 0.1))
	button.focus_exited.connect(func():
		button.create_tween().tween_property(button, "scale", Vector2.ONE, 0.1))
	button.mouse_entered.connect(button.grab_focus)
	button.mouse_exited.connect(button.release_focus)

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
	if is_instance_valid(credits_overlay):
		credits_overlay.queue_free()
		credits_overlay = null
	if is_instance_valid(panel):
		panel.queue_free()
		panel = null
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
	main_box.hide()

	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	credits_overlay = overlay

	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.modulate.a = 0.0
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.modulate.a = 0.0
	overlay.add_child(center)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 20)
	center.add_child(box)

	var credits_label := make_label(CREDITS, 14)
	credits_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(credits_label)

	var back := make_button("BACK", box)
	back.custom_minimum_size.y = 56
	back.pressed.connect(close_panel)
	back.grab_focus()

	var tween := create_tween()
	tween.tween_property(bg, "modulate:a", 1.0, 0.45)
	tween.tween_property(center, "modulate:a", 1.0, 0.35)

func make_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	return label
