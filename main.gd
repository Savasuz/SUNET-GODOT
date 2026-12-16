extends Control

const GREEN = Color("#99FF00")
var menu: VBoxContainer

func _ready() -> void:
	var margin = MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	menu = VBoxContainer.new()
	margin.add_child(menu)
	menu.add_theme_constant_override("separation", 16)
	show_menu()

func clear_menu() -> void:
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()

func heading(value: String) -> void:
	var label = Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", GREEN)
	menu.add_child(label)

func action(value: String, callback: Callable) -> void:
	var button = Button.new()
	button.text = value
	button.custom_minimum_size.y = 64
	button.add_theme_font_size_override("font_size", 20)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = GREEN.darkened(0.15) if state == "pressed" else GREEN
		style.set_corner_radius_all(14)
		button.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color.BLACK)
	button.pressed.connect(callback)
	menu.add_child(button)

func show_menu() -> void:
	clear_menu()
	heading("SUNET 2.0")
	for game in ["Apple", "Thimbles", "Kamikaze", "Swamp Land"]:
		action(game, show_demo.bind(game))

func show_demo(game: String) -> void:
	clear_menu()
	heading(game)
	var result = Label.new()
	result.text = "Demo — tasodifiy natija"
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(result)
	action("SCAN", func(): result.text = "Demo: " + str(randi_range(1, 3 if game == "Thimbles" else 5)))
	action("Restart", func(): result.text = "Demo — tasodifiy natija")
	action("Orqaga", show_menu)
