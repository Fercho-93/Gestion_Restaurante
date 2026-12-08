class_name BuildPanel
extends Control
## Interfaz del modo construcción: abajo, el catálogo por pestañas (tarjetas con una
## miniatura 3D, el precio y lo que aporta cada mueble); encima, una barra con lo que se
## puede hacer ahora (girar, comprar, mover, vender...) y el motivo si algo no se puede.

signal done

const TABS := [["mesas", "Mesas", "table"], ["decoracion", "Decoración", "plant"], ["luces", "Luces", "lamp"],
		["cocina", "Cocina", "chef"], ["suelos", "Suelos", "floor"], ["paredes", "Paredes", "roller"],
		["ventanas", "Ventanas", "window"], ["cuadros", "Cuadros", "frame"], ["habitaciones", "Habitaciones", "rooms"]]
const PAPER := UiStyle.PAPER
const INK := UiStyle.NAVY
const GREEN := UiStyle.GREEN
const GOLD := UiStyle.YELLOW
const RED := UiStyle.RED
const BLUE := UiStyle.BLUE

var build: BuildMode
var _tab := "mesas"
var _tab_buttons := {}
var _cards: HBoxContainer
var _card_buttons := {}
var _bottom: PanelContainer
var _actions: PanelContainer
var _message: Label
var _buttons: HBoxContainer
var _free_toggle: CheckButton
var _header: PanelContainer


func setup(build_mode: BuildMode) -> void:
	build = build_mode
	build.changed.connect(_refresh)
	_build_ui()
	_show_tab(_tab)
	_refresh()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_build_header()

	# Hoja blanca de abajo: asa, pestañas con icono y el catálogo.
	_bottom = PanelContainer.new()
	_bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom.offset_top = -356
	var sheet := UiStyle.box(PAPER, 0, 26, true, UiStyle.LINE, 2)
	sheet.corner_radius_top_left = 40
	sheet.corner_radius_top_right = 40
	sheet.border_width_bottom = 0
	sheet.content_margin_top = 12
	sheet.content_margin_bottom = 16
	sheet.shadow_size = 24
	sheet.shadow_offset = Vector2(0, -2)
	_bottom.add_theme_stylebox_override("panel", sheet)
	add_child(_bottom)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_bottom.add_child(column)
	var handle_row := CenterContainer.new()
	var handle := Panel.new()
	handle.custom_minimum_size = Vector2(90, 8)
	handle.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.LINE, 4, 0))
	handle_row.add_child(handle)
	column.add_child(handle_row)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	column.add_child(header)
	for t in TABS:
		var b := Button.new()
		b.text = t[1]
		b.icon = UiStyle.icon(t[2])
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 34)
		b.custom_minimum_size = Vector2(132, 92)
		b.add_theme_font_size_override("font_size", 19)
		UiStyle.style_tab(b, BLUE, Color.WHITE, UiStyle.SOFT, INK)
		b.pressed.connect(_show_tab.bind(t[0]))
		header.add_child(b)
		_tab_buttons[t[0]] = b
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var finish := UiStyle.button("Listo", "verde", func(): done.emit(), Vector2(190, 76), 28, "check")
	finish.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(finish)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 184)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_cards = HBoxContainer.new()
	_cards.add_theme_constant_override("separation", 14)
	scroll.add_child(_cards)

	_actions = PanelContainer.new()
	_actions.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_actions.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_actions.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_actions.offset_bottom = -400
	var bar := UiStyle.box(Color(1, 1, 1, 0.97), 30, 20, true, UiStyle.LINE, 2)
	bar.content_margin_top = 10
	bar.content_margin_bottom = 10
	_actions.add_theme_stylebox_override("panel", bar)
	add_child(_actions)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_actions.add_child(row)
	_message = UiStyle.label("", 25, INK, 800)
	_message.custom_minimum_size = Vector2(0, 66)
	row.add_child(_message)
	_buttons = HBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 10)
	row.add_child(_buttons)


## Arriba a la izquierda: «Modo Construir y Decorar» y, a la derecha, el modo libre.
func _build_header() -> void:
	_header = PanelContainer.new()
	_header.add_theme_stylebox_override("panel", UiStyle.box(Color(1, 1, 1, 0.96), 30, 22, true, UiStyle.LINE, 2))
	_header.position = Vector2(24, 112)
	add_child(_header)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	_header.add_child(row)
	row.add_child(UiStyle.icon_badge("hammer", Color("e6f0fd"), BLUE, 60))
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", -4)
	texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texts.add_child(UiStyle.label("Modo Construir y Decorar", 28, INK, 900))
	texts.add_child(UiStyle.label("Diseña, amuebla y personaliza tu restaurante · el tiempo está parado", 19, UiStyle.MUTED, 700))
	row.add_child(texts)
	var divider := ColorRect.new()
	divider.color = UiStyle.LINE
	divider.custom_minimum_size = Vector2(2, 50)
	divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(divider)
	_free_toggle = CheckButton.new()
	_free_toggle.text = "Modo libre (gratis)"
	_free_toggle.focus_mode = Control.FOCUS_NONE
	_free_toggle.add_theme_font_override("font", UiStyle.font(800))
	_free_toggle.add_theme_font_size_override("font_size", 22)
	for key in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color"]:
		_free_toggle.add_theme_color_override(key, INK)
	_free_toggle.toggled.connect(_on_free_toggled)
	row.add_child(_free_toggle)


func _on_free_toggled(on: bool) -> void:
	build.sim.free_build = on
	build.message = "Modo libre: los muebles no cuestan nada." if on else ""
	build.refresh()


## ¿Tapa la interfaz este punto de la pantalla?
func covers(screen_pos: Vector2) -> bool:
	return visible and (_bottom.get_global_rect().has_point(screen_pos) or _actions.get_global_rect().has_point(screen_pos)
			or _header.get_global_rect().has_point(screen_pos))


## Abre una pestaña del catálogo (por ejemplo, desde el ordenador del despacho).
func show_tab(tab: String) -> void:
	_show_tab(tab)


func _show_tab(tab: String) -> void:
	_tab = tab
	for t in TABS:
		_tab_buttons[t[0]].set_pressed_no_signal(t[0] == tab)
	for child in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	_card_buttons.clear()
	var layout := build.sim.layout
	match tab:
		"suelos":
			for id in layout.floor_catalog:
				var def: Dictionary = layout.floor_catalog[id]
				var info := "%d € · amb %+d · limp %+d" % [int(def["precio"]), int(def["ambiente"]), int(def["limpieza"])]
				_add_card("f:" + id, def["nombre"], info, _swatch(FinishTextures.floor_texture(id)), build.choose_floor.bind(id))
		"paredes":
			for id in layout.wall_catalog.get("estilos", {}):
				var def: Dictionary = layout.wall_catalog["estilos"][id]
				var texture := FinishTextures.wall_texture(id)
				var thumb := _swatch(texture) if texture != null else _color_swatch(Color(def["color"]))
				_add_card("p:estilo:" + id, def["nombre"], "%d € por tramo · amb. %+d" % [int(def["precio"]), int(def["ambiente"])], thumb, build.choose_wall.bind("estilo", id))
		"ventanas":
			for id in layout.wall_catalog.get("aberturas", {}):
				var def: Dictionary = layout.wall_catalog["aberturas"][id]
				_add_card("p:abertura:" + id, def["nombre"], "%d € · amb. +%s" % [int(def["precio"]), _num(def["ambiente"])], Icon.new("abertura", id), build.choose_wall.bind("abertura", id))
			_add_card("p:abertura:", "Tapiar ventana", "Cierra el hueco", Icon.new("quitar", ""), build.choose_wall.bind("abertura", ""))
		"habitaciones":
			for id in layout.room_types:
				var def: Dictionary = layout.room_types[id]
				_add_card("h:" + id, def["nombre"], "%d € por casilla" % int(def["precio_casilla"]), Icon.new("habitacion", id, Color(def["color"])), build.choose_room.bind(id))
			_add_card("h:", "Derribar", "Si está sin equipo", Icon.new("quitar", ""), build.choose_room.bind(""))
			_add_card("h:__equipar", "Equipar habitación", "Pone lo básico que falte", Icon.new("pared", "equipar"), build.choose_room.bind("__equipar"))
			_add_card("t:rodear", "Rodear con paredes", "%d €/casilla + puerta" % int(RestaurantSim.WALL_PRICE), Icon.new("pared", "rodear"), build.choose_inner.bind("rodear"))
			_add_card("t:pared", "Pared interior", "%d € por casilla" % int(RestaurantSim.WALL_PRICE), Icon.new("pared", "pared"), build.choose_inner.bind("pared"))
			_add_card("t:puerta", "Puerta", "%d € · en una pared" % int(RestaurantSim.DOOR_PRICE), Icon.new("pared", "puerta"), build.choose_inner.bind("puerta"))
			_add_card("t:quitar", "Tirar pared o puerta", "Recuperas la mitad", Icon.new("pared", "quitar"), build.choose_inner.bind("quitar"))
			for id in layout.catalog:
				var def: Dictionary = layout.catalog[id]
				if def.get("categoria", "") == "equipo":
					var where: String = layout.room_types.get(def["solo_en"], {}).get("nombre", "")
					_add_card("m:" + id, def["nombre"], "%d € · en %s" % [int(def["precio"]), where.to_lower()], _thumbnail(def), build.choose.bind(id))
		"cuadros", "luces":
			for id in layout.catalog:
				var def: Dictionary = layout.catalog[id]
				if def.get("categoria", "") == tab:
					_add_card("m:" + id, def["nombre"], "%d € · %s" % [int(def["precio"]), _benefit(def)], _thumbnail(def), build.choose.bind(id))
			for id in layout.wall_catalog.get("adornos", {}):
				var def: Dictionary = layout.wall_catalog["adornos"][id]
				if def["categoria"] == tab:
					_add_card("p:adorno:" + id, def["nombre"], "%d € · amb. +%d" % [int(def["precio"]), int(def["ambiente"])], Icon.new("adorno", id), build.choose_wall.bind("adorno", id))
			if tab == "cuadros":
				_add_card("p:adorno:", "Quitar adorno", "Descuelga lo de la pared", Icon.new("quitar", ""), build.choose_wall.bind("adorno", ""))
		_:
			for id in layout.catalog:
				var def: Dictionary = layout.catalog[id]
				if def.get("categoria", "") == tab:
					_add_card("m:" + id, def["nombre"], "%d € · %s" % [int(def["precio"]), _benefit(def)], _thumbnail(def), build.choose.bind(id))
	_refresh()


static func _num(value: Variant) -> String:
	var v := float(value)
	return str(int(v)) if is_equal_approx(v, roundf(v)) else "%.1f" % v


## Tarjeta del catálogo: miniatura, nombre, precio y lo que aporta.
func _add_card(key: String, name: String, info: String, thumb: Control, action: Callable) -> void:
	var card := Button.new()
	card.custom_minimum_size = Vector2(240, 184)
	card.focus_mode = Control.FOCUS_NONE
	card.pressed.connect(action)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 12
	box.offset_right = -12
	box.offset_top = 10
	box.offset_bottom = -8
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	box.add_child(thumb)
	for text in [name, info]:
		var is_title: bool = text == name
		var label := UiStyle.label(text, 21 if is_title else 17, INK if is_title else UiStyle.MUTED, 800 if is_title else 700)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		box.add_child(label)
	for child in box.get_children():
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards.add_child(card)
	_card_buttons[key] = card


## Muestra de un material: la textura repetida.
func _swatch(texture: Texture2D) -> Control:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.stretch_mode = TextureRect.STRETCH_TILE
	rect.custom_minimum_size = Vector2(216, 108)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _color_swatch(color: Color) -> Control:
	var rect := ColorRect.new()
	rect.color = color
	rect.custom_minimum_size = Vector2(220, 116)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## Dibujo de una ventana, un adorno de pared o el borrador, para las tarjetas.
class Icon extends Control:
	const OPENINGS := { "ventana_pequena": [0.5, 0.95, 1.35], "ventana": [0.7, 0.7, 1.35], "ventanal": [0.9, 0.1, 1.45] }
	var kind := ""
	var id := ""
	var tint := Color.WHITE

	func _init(k: String, i: String, c: Color = Color.WHITE) -> void:
		kind = k
		id = i
		tint = c
		custom_minimum_size = Vector2(220, 116)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("f3e6d3"))
		var c := size / 2.0
		match kind:
			"abertura":
				var p: Array = OPENINGS[id]
				var wall := Rect2(Vector2(c.x - 50, 8), Vector2(100, 100))
				draw_rect(wall, Color("e6d7bf"))
				var px := 62.5
				var top_y := 8.0 + (1.6 - float(p[2])) * px
				var bottom_y := 8.0 + (1.6 - float(p[1])) * px
				var half := float(p[0]) * 50.0
				var glass := Rect2(Vector2(c.x - half, top_y), Vector2(half * 2.0, bottom_y - top_y))
				draw_rect(glass.grow(3.0), Color.WHITE)
				draw_rect(glass, Color("a9d3f0"))
				draw_line(Vector2(c.x, glass.position.y), Vector2(c.x, glass.end.y), Color.WHITE, 2.0)
			"habitacion":
				draw_rect(Rect2(Vector2.ZERO, size), Color("e9dfcb"))
				draw_rect(Rect2(c - Vector2(70, 40), Vector2(140, 80)), Color(tint, 0.55))
				draw_rect(Rect2(c - Vector2(70, 40), Vector2(140, 80)), tint.darkened(0.3), false, 3.0)
				draw_string(ThemeDB.fallback_font, c + Vector2(-44, 8), id.to_upper().substr(0, 7), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, tint.darkened(0.6))
			"pared":
				var brown := Color("8a5a35")
				var wall := Color("cdbf9f")
				match id:
					"quitar":
						draw_rect(Rect2(c + Vector2(-60, -8), Vector2(120, 16)), wall)
						draw_line(c + Vector2(-30, -30), c + Vector2(30, 30), Color("e57373"), 5.0)
						draw_line(c + Vector2(-30, 30), c + Vector2(30, -30), Color("e57373"), 5.0)
					"puerta":
						draw_rect(Rect2(c + Vector2(-60, -8), Vector2(40, 16)), wall)
						draw_rect(Rect2(c + Vector2(20, -8), Vector2(40, 16)), wall)
						draw_rect(Rect2(c + Vector2(-20, -34), Vector2(6, 52)), brown)
						draw_rect(Rect2(c + Vector2(14, -34), Vector2(6, 52)), brown)
						draw_rect(Rect2(c + Vector2(-20, -34), Vector2(40, 6)), brown)
					"equipar":
						draw_rect(Rect2(c + Vector2(-50, -30), Vector2(100, 60)), wall, false, 6.0)
						draw_circle(c + Vector2(-18, -4), 9.0, Color("8ec1ec"))
						draw_rect(Rect2(c + Vector2(4, -12), Vector2(28, 16)), brown)
						draw_rect(Rect2(c + Vector2(-34, 8), Vector2(26, 8)), Color("c98a96"))
					"rodear":
						draw_rect(Rect2(c + Vector2(-50, -32), Vector2(100, 64)), wall, false, 8.0)
						draw_rect(Rect2(c + Vector2(-10, 24), Vector2(20, 12)), Color("f3e6d3"))
					_:
						draw_rect(Rect2(c + Vector2(-60, -8), Vector2(120, 16)), wall)
			"quitar":
				draw_rect(Rect2(Vector2(c.x - 40, c.y - 30), Vector2(80, 60)), Color("e0d3bd"), false, 3.0)
				draw_line(c + Vector2(-34, -24), c + Vector2(34, 24), Color("e57373"), 5.0)
				draw_line(c + Vector2(-34, 24), c + Vector2(34, -24), Color("e57373"), 5.0)
			"adorno":
				_draw_ornament(c)

	func _draw_ornament(c: Vector2) -> void:
		match id:
			"aplique":
				draw_rect(Rect2(c + Vector2(-8, -6), Vector2(16, 30)), Color("37474f"))
				for r in [34.0, 24.0, 15.0]:
					draw_circle(c + Vector2(0, -14), r, Color(1.0, 0.85, 0.55, 0.22))
				draw_rect(Rect2(c + Vector2(-14, -28), Vector2(28, 26)), Color("ffd9a0"))
			"neon":
				draw_rect(Rect2(c + Vector2(-62, -22), Vector2(124, 44)), Color("2b2f3a"))
				draw_string(ThemeDB.fallback_font, c + Vector2(-50, 9), "ABIERTO", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("ff6fb5"))
			_:
				var tex := FinishTextures.art_texture(id)
				var rect := Rect2(c - Vector2(55, 41), Vector2(110, 82))
				match id:
					"fotos":
						rect = Rect2(c - Vector2(75, 56), Vector2(150, 112))
					"espejo":
						draw_rect(Rect2(c - Vector2(40, 52), Vector2(80, 104)), Color("c9a15a"))
						rect = Rect2(c - Vector2(34, 46), Vector2(68, 92))
					"reloj":
						rect = Rect2(c - Vector2(48, 36), Vector2(96, 72))
					_:
						draw_rect(Rect2(c - Vector2(62, 47), Vector2(124, 94)), Color("5e3a1c"))
				draw_texture_rect(tex, rect, false)


## Lo que aporta un equipo de cocina, en pocas palabras.
static func _kitchen_benefit(def: Dictionary) -> String:
	var parts: PackedStringArray = []
	var tags: Array = def.get("equipo", [])
	if not tags.is_empty():
		parts.append(", ".join(tags))
	if int(def.get("capacidad", 0)) > 0:
		parts.append("+%d plato" % int(def["capacidad"]))
	if float(def.get("rapidez", 0.0)) > 0.0:
		parts.append("−%d %% tiempo" % roundi(float(def["rapidez"]) * 100.0))
	if float(def.get("limpieza", 0.0)) > 0.0:
		parts.append("limpieza +%d" % int(def["limpieza"]))
	return " · ".join(parts)


static func _benefit(def: Dictionary) -> String:
	if def.get("categoria", "") == "cocina":
		return _kitchen_benefit(def)
	if def.get("tipo", "") == "mesa":
		var text := "%d plazas" % int(def["plazas"])
		if float(def.get("ambiente", 0)) > 0.0:
			text += " · +%d amb." % int(def["ambiente"])
		return text
	return "Ambiente +%d" % int(def.get("ambiente", 0))


## Miniatura con el mueble en 3D, vista como en el juego.
func _thumbnail(def: Dictionary) -> Control:
	var container := SubViewportContainer.new()
	container.custom_minimum_size = Vector2(220, 116)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.size = Vector2i(220, 116)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	container.add_child(viewport)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -30, 0)
	viewport.add_child(light)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.9, 0.9, 0.95)
	env.environment.ambient_light_energy = 0.6
	viewport.add_child(env)
	var model := FurnitureModels.build(def)
	viewport.add_child(model)
	var wide: bool = def.get("huella", [[0, 0]]).size() > 1
	var center := Vector3(0.5 if wide else 0.0, 0.45, 0.0)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.3 if def.get("tipo", "") == "mesa" or wide else 1.6
	cam.rotation_degrees = Vector3(-35.264, 45, 0)
	cam.position = center + cam.basis.z * 10.0
	viewport.add_child(cam)
	return container


## Pone al día la barra de acciones y la tarjeta elegida según lo que pasa en BuildMode.
func _refresh() -> void:
	if build == null or _buttons == null:
		return
	visible = build.active
	_free_toggle.set_pressed_no_signal(build.sim.free_build)
	for key in _card_buttons:
		var chosen := _is_chosen(key)
		_style_card(_card_buttons[key], chosen)
	for child in _buttons.get_children():
		_buttons.remove_child(child)
		child.queue_free()
	var text := build.message
	var color := INK
	match build.mode:
		BuildMode.Mode.COLOCANDO:
			var moving := build.uid != -1
			if build.problem != "":
				text = "%s: %s" % [build.display_name(), build.problem]
				color = UiStyle.RED
			elif text == "":
				text = "%s: toca el suelo para elegir el sitio." % build.display_name()
			_button("Girar", UiStyle.SOFT, INK, build.turn, "rotate")
			var price := 0.0 if build.sim.free_build or moving else build.sim.furniture_price(build.tipo)
			var label := "Dejar aquí" if moving else ("Comprar · %d €" % int(price) if price > 0.0 else "Colocar gratis")
			var confirm := _button(label, GOLD if not moving else GREEN, UiStyle.YELLOW_INK if not moving else Color.WHITE, build.confirm, "check")
			confirm.disabled = build.problem != ""
			_button("Cancelar", Color(0, 0, 0, 0), UiStyle.MUTED, build.cancel, "close")
		BuildMode.Mode.PINTANDO:
			if text == "":
				var def: Dictionary = build.sim.layout.floor_catalog.get(build.floor_material, {})
				text = "%s: toca el suelo para pintarlo." % def.get("nombre", "Suelo")
			for brush in [["casilla", "Casilla"], ["3x3", "3 × 3"], ["zona", "Zona entera"]]:
				_choice(brush[1], build.brush == brush[0], build.set_brush.bind(brush[0]))
			_button("Cerrar", Color(0, 0, 0, 0), UiStyle.MUTED, build.cancel, "close")
		BuildMode.Mode.PARED:
			if text == "":
				text = "Toca una pared para cambiarla."
			for scope in [["tramo", "Un tramo"], ["pared", "Pared entera"]]:
				_choice(scope[1], build.wall_scope == scope[0], build.set_wall_scope.bind(scope[0]))
			_button("Cerrar", Color(0, 0, 0, 0), UiStyle.MUTED, build.cancel, "close")
		BuildMode.Mode.TABIQUE:
			if text == "":
				text = "Toca el suelo para construir."
			_button("Cerrar", Color(0, 0, 0, 0), UiStyle.MUTED, build.cancel, "close")
		BuildMode.Mode.HABITACION:
			if text == "":
				if build.room_type == "__equipar":
					text = "Toca una habitación para equiparla con lo básico."
				elif build.room_type != "":
					text = "Arrastra para dibujar la habitación (o toca dos esquinas)."
				else:
					text = "Toca la habitación que quieras derribar."
			if build.room_type != "" and build.room_type != "__equipar":
				_toggle("Paredes", build.room_walls, func(on: bool): build.set_room_option("paredes", on))
				_toggle("Equipo", build.room_equip, func(on: bool): build.set_room_option("equipo", on))
				_toggle("Suelo", build.room_floor, func(on: bool): build.set_room_option("suelo", on))
			_button("Cerrar", Color(0, 0, 0, 0), UiStyle.MUTED, build.cancel, "close")
		BuildMode.Mode.ELEGIDO:
			if text == "":
				text = build.display_name()
			var locked := build.sim.furniture_locked(build.uid)
			if locked != "":
				text += " · " + locked
				color = UiStyle.RED
			_button("Mover", BLUE, Color.WHITE, build.start_move, "grid")
			_button("Girar", UiStyle.SOFT, INK, build.turn, "rotate")
			var value := build.sim.resale_value(build.uid)
			_button("Vender" + ("" if value <= 0.0 else " · +%d €" % int(value)), Color("fde8e8"), UiStyle.RED, build.sell, "trash")
			_button("Cerrar", Color(0, 0, 0, 0), UiStyle.MUTED, build.cancel, "close")
	if build.can_undo():
		_button("Deshacer", UiStyle.SOFT, INK, build.undo, "chevron_left")
	_message.text = text
	_message.add_theme_color_override("font_color", color)
	_actions.visible = text != "" or _buttons.get_child_count() > 0
	# La barra de acciones se recoloca centrada, justo encima del catálogo.
	_place_actions.call_deferred()


## ¿Es esta tarjeta la herramienta elegida ahora?
func _is_chosen(key: String) -> bool:
	if key.begins_with("m:"):
		return build.mode == BuildMode.Mode.COLOCANDO and build.uid == -1 and build.tipo == key.substr(2)
	if key.begins_with("f:"):
		return build.mode == BuildMode.Mode.PINTANDO and build.floor_material == key.substr(2)
	if key.begins_with("t:"):
		return build.mode == BuildMode.Mode.TABIQUE and build.inner_tool == key.substr(2)
	if key.begins_with("h:"):
		return build.mode == BuildMode.Mode.HABITACION and build.room_type == key.substr(2)
	if key.begins_with("p:"):
		var parts := key.split(":")
		return build.mode == BuildMode.Mode.PARED and build.wall_part == parts[1] and build.wall_id == parts[2]
	return false


## Interruptor: se enciende y se apaga con cada toque.
func _toggle(text: String, on: bool, action: Callable) -> void:
	var b := _button(text, BLUE if on else UiStyle.SOFT, Color.WHITE if on else INK, func(): action.call(not on), "check" if on else "")
	b.custom_minimum_size = Vector2(150, 66)


func _choice(text: String, on: bool, action: Callable) -> void:
	var b := _button(text, BLUE if on else UiStyle.SOFT, Color.WHITE if on else INK, action)
	b.custom_minimum_size = Vector2(140, 66)


func _place_actions() -> void:
	_actions.reset_size()
	var width := _actions.get_combined_minimum_size().x
	_actions.offset_left = -width / 2.0
	_actions.offset_right = width / 2.0
	_actions.offset_bottom = -_bottom.size.y - 14.0
	_actions.offset_top = _actions.offset_bottom - _actions.get_combined_minimum_size().y


func _button(text: String, bg: Color, fg: Color, action: Callable, icon_name: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 66)
	b.add_theme_font_override("font", UiStyle.font(800))
	b.add_theme_font_size_override("font_size", 24)
	if icon_name != "":
		b.icon = UiStyle.icon(icon_name)
		b.add_theme_constant_override("icon_max_width", 28)
		b.add_theme_constant_override("h_separation", 10)
	_style(b, bg, fg)
	b.pressed.connect(action)
	_buttons.add_child(b)
	return b


## Tarjeta del catálogo: blanca; la elegida, con borde verde.
func _style_card(b: Button, chosen: bool) -> void:
	var normal := UiStyle.box(PAPER, 24, 0, false, UiStyle.LINE, 2)
	if chosen:
		normal = UiStyle.box(Color("f2fbf3"), 24, 0, true, GREEN, 4)
		normal.shadow_color = Color(GREEN, 0.3)
	var hover := normal.duplicate() as StyleBoxFlat
	if not chosen:
		hover.bg_color = UiStyle.SOFT
	for state in ["normal", "focus", "disabled"]:
		b.add_theme_stylebox_override(state, normal)
	for state in ["hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, hover)


func _style(b: Button, bg: Color, fg: Color, radius: int = 22, border: Color = Color(0, 0, 0, 0)) -> void:
	for state in ["normal", "focus", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = bg
		if state == "hover" and bg.a > 0.0:
			style.bg_color = bg.lightened(0.08)
		elif state == "pressed" and bg.a > 0.0:
			style.bg_color = bg.darkened(0.1)
		elif state == "disabled":
			style.bg_color = Color(bg, bg.a * 0.45)
		style.set_corner_radius_all(radius)
		style.content_margin_left = 18
		style.content_margin_right = 18
		if border.a > 0.0:
			style.border_color = border
			style.set_border_width_all(4)
		b.add_theme_stylebox_override(state, style)
	for name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		b.add_theme_color_override(name, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.45))
	b.add_theme_color_override("icon_disabled_color", Color(fg, 0.45))


static func _rounded(color: Color, radius: int, padding: int, shadow: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = padding + 8
	style.content_margin_right = padding + 8
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	if shadow:
		style.shadow_color = Color(0, 0, 0, 0.25)
		style.shadow_size = 12
	return style
