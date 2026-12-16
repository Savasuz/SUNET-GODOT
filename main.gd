extends Control

const GREEN = Color("#99FF00")
const NAVY = Color("#0B1426")
const GAMES = ["Apple", "Thimbles", "Kamikaze", "Swamp Land"]
var menu: VBoxContainer
var audio: AudioStreamPlayer
var lang = 0
var player_id = ""
var words = {
	"status": ["ID saqlangan", "ID сохранён", "ID saved"],
	"offline": ["Offline", "Offline", "Offline"],
	"id": ["BetWinner ID", "BetWinner ID", "BetWinner ID"],
	"save": ["Saqlash", "Сохранить", "Save"],
	"help": ["YORDAM", "ПОМОЩЬ", "SUPPORT"],
	"back": ["Orqaga", "Назад", "Back"],
	"rules": ["Shartlar", "Условия", "Terms"],
	"notice": ["Tasodifiy simulyatsiya. Haqiqiy natijani bashorat qilmaydi.", "Случайная симуляция. Не предсказывает реальные результаты.", "Random simulation. Does not predict real outcomes."],
	"format": ["ID formati tekshiriladi, hisob tasdiqlanmaydi.", "Проверяется формат ID, не аккаунт.", "ID format only; account is not verified."]
}

func tr_ui(key: String) -> String:
	return words[key][lang]

func _ready() -> void:
	audio = AudioStreamPlayer.new()
	add_child(audio)
	var bg = ColorRect.new()
	bg.color = Color.BLACK
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin = MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	var scroll = ScrollContainer.new()
	margin.add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	menu = VBoxContainer.new()
	scroll.add_child(menu)
	menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.add_theme_constant_override("separation", 12)
	var config = ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		player_id = str(config.get_value("profile", "id", ""))
		lang = clampi(int(config.get_value("profile", "language", 0)), 0, 2)
	show_menu()

func persist() -> void:
	var config = ConfigFile.new()
	config.set_value("profile", "id", player_id)
	config.set_value("profile", "language", lang)
	config.save("user://settings.cfg")

func clear_menu() -> void:
	audio.stop()
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()

func label_ui(value: String, size: int = 18, color: Color = Color.WHITE) -> Label:
	var label = Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	menu.add_child(label)
	return label

func action(value: String, callback: Callable, accent: bool = true, height: int = 56) -> void:
	var button = Button.new()
	button.text = value
	button.custom_minimum_size.y = height
	button.add_theme_font_size_override("font_size", 20)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = GREEN if accent else NAVY
		if state == "pressed":
			style.bg_color = style.bg_color.darkened(0.2)
		style.set_corner_radius_all(16)
		style.set_border_width_all(1)
		style.border_color = GREEN.darkened(0.5) if accent else Color("#25354C")
		button.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color.BLACK if accent else Color.WHITE)
	button.pressed.connect(callback)
	menu.add_child(button)

func show_menu() -> void:
	clear_menu()
	label_ui("SUNET 2.0", 34, GREEN)
	label_ui("● " + tr_ui("status" if player_id != "" else "offline"), 16, GREEN if player_id != "" else Color.GRAY)
	action(tr_ui("id"), show_id, false, 44)
	for game in GAMES:
		game_card(game)
	action(tr_ui("help"), show_help)
	action(tr_ui("rules"), show_rules, false, 44)
	action(["UZ  •  RU  •  EN", "RU  •  EN  •  UZ", "EN  •  UZ  •  RU"][lang], change_language, false, 44)

func game_card(game: String) -> void:
	var paths = {"Apple":"apple.webp", "Thimbles":"thimbles.webp", "Kamikaze":"kamikaze.webp", "Swamp Land":"swamp.webp"}
	var button = Button.new()
	button.text = game
	button.custom_minimum_size.y = 88
	button.add_theme_font_size_override("font_size", 22)
	var path = "res://assets/" + paths[game]
	if ResourceLoader.exists(path):
		button.icon = load(path)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 110)
	var style = StyleBoxFlat.new()
	style.bg_color = NAVY
	style.set_corner_radius_all(16)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(show_game.bind(game))
	menu.add_child(button)

func change_language() -> void:
	lang = (lang + 1) % 3
	persist()
	show_menu()

func show_id() -> void:
	clear_menu()
	label_ui(tr_ui("id"), 28, GREEN)
	label_ui(tr_ui("format"), 16)
	var field = LineEdit.new()
	field.placeholder_text = "19xxxxxxxx"
	field.text = player_id
	field.max_length = 10
	field.custom_minimum_size.y = 58
	menu.add_child(field)
	var message = label_ui("", 16)
	action(tr_ui("save"), func():
		var regex = RegEx.new()
		regex.compile("^(19|20)[0-9]{8}$")
		if field.text.is_empty() or regex.search(field.text) != null:
			player_id = field.text
			persist()
			show_menu()
		else:
			message.text = tr_ui("format")
	)
	action(tr_ui("back"), show_menu, false)

func show_help() -> void:
	clear_menu()
	label_ui("TELEGRAM", 30, GREEN)
	action("@sunet", func(): OS.shell_open("https://t.me/sunet"))
	action(tr_ui("back"), show_menu, false)

func show_rules() -> void:
	clear_menu()
	label_ui(tr_ui("rules"), 28, GREEN)
	label_ui(tr_ui("notice"))
	label_ui(tr_ui("format"))
	action("▶ / ■", toggle_rules_audio)
	action(tr_ui("back"), show_menu)

func toggle_rules_audio() -> void:
	if audio.playing:
		audio.stop()
		return
	var paths = ["Assalomu Aleykum!.mp3", "Ruscha shartlar.mp3", "Ingilizcha shartlar.mp3"]
	var path = "res://assets/" + paths[lang]
	if ResourceLoader.exists(path):
		audio.stream = load(path)
		audio.play()

func show_game(game: String) -> void:
	clear_menu()
	label_ui(game, 32, GREEN)
	label_ui(tr_ui("notice"), 15)
	var result = label_ui("—", 72, GREEN)
	var track = HBoxContainer.new()
	menu.add_child(track)
	var cells: Array[Label] = []
	var count = 3 if game == "Thimbles" else 5
	for i in range(count):
		var cell = Label.new()
		cell.text = str(i + 1)
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_font_size_override("font_size", 26)
		track.add_child(cell)
		cells.append(cell)
	action("SCAN", func():
		var value = randi_range(1, count)
		result.text = str(value)
		for i in range(cells.size()):
			cells[i].add_theme_color_override("font_color", GREEN if i == value - 1 else Color.WHITE)
	)
	action("Restart", func():
		result.text = "—"
		for cell in cells:
			cell.add_theme_color_override("font_color", Color.WHITE)
	, false)
	action(tr_ui("back"), show_menu, false)
