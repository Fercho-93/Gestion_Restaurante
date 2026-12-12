class_name MainMenu
extends Control
## Menú principal, tras la intro: el logotipo y tres botones.
##  - Continuar: sigue por el guardado más reciente (solo si hay alguno).
##  - Nueva partida: a elegir barrio y local.
##  - Cargar partida: la lista de partidas y sus guardados (SaveBrowser).

const NEW_GAME_SCENE := "res://scenes/start/start_screen.tscn"

var _browser: SaveBrowser


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	StartScreen.add_backdrop(self)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 90
	row.offset_right = -90
	row.offset_bottom = -40
	row.add_theme_constant_override("separation", 60)
	add_child(row)

	var logo := GameLogo.new(1.0)
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(logo)
	logo.play_intro()

	var buttons := VBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.custom_minimum_size = Vector2(720, 0)
	buttons.add_theme_constant_override("separation", 22)
	row.add_child(buttons)
	var latest := Game.latest_save()
	if not latest.is_empty():
		buttons.add_child(_continue_card(latest))
	var new_game := UiStyle.button("Nueva partida", "blanco" if not latest.is_empty() else "azul",
			func(): get_tree().change_scene_to_file(NEW_GAME_SCENE), Vector2(0, 104), 36, "plus")
	buttons.add_child(new_game)
	var load_game := UiStyle.button("Cargar partida", "blanco", _open_browser, Vector2(0, 104), 36, "save")
	load_game.disabled = latest.is_empty()
	buttons.add_child(load_game)
	var i := 0
	for b in buttons.get_children():
		b.modulate.a = 0.0
		var t := b.create_tween()
		t.tween_interval(0.5 + 0.1 * i)
		t.tween_property(b, "modulate:a", 1.0, 0.35)
		i += 1


## «Continuar» con lo que se va a cargar: el restaurante, el día y la hora, el dinero.
func _continue_card(meta: Dictionary) -> Control:
	var b := UiStyle.button("", "azul", func(): Game.load_save(meta["ruta"]), Vector2(0, 150))
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 30
	row.offset_right = -30
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	row.add_child(UiStyle.icon_rect("play", Color.WHITE, 64))
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texts.add_theme_constant_override("separation", 0)
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(texts)
	var title := UiStyle.label("Continuar", 42, Color.WHITE, 900)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(title)
	var detail := UiStyle.label("%s\nDía %d · %s · %s €" % [meta["nombre"], meta["dia"], meta["hora"], HUD.format_money(meta["dinero"])],
			22, Color(1, 1, 1, 0.9), 700)
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(detail)
	return b


func _open_browser() -> void:
	if is_instance_valid(_browser):
		return
	_browser = SaveBrowser.new()
	add_child(_browser)
