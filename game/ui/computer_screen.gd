class_name ComputerScreen
extends PanelContainer
## Ordenador del despacho: se abre cuando el gestor se sienta a usarlo y reúne los
## módulos de gestión. El tiempo sigue corriendo mientras está abierto (se puede pausar).
##
## El Resumen dice qué queda por hacer y lleva a cada sitio con un botón; las pestañas
## avisan con un número cuando algo necesita atención. Teclas: 1-7 cambian de sección,
## Esc cierra.

signal closed
## Pide abrir el modo Construir en una pestaña del catálogo ("mesas", "cocina"...).
signal build_requested(tab: String)

## Secciones en el orden en que se suelen necesitar: id -> [título, para qué sirve].
const MODULES := {
	"resumen": ["Resumen", "Cómo va el día y qué te queda por hacer."],
	"carta": ["Carta y precios", "Qué platos ofreces y a qué precio."],
	"pedidos": ["Despensa y pedidos", "Lo que tienes en la despensa y el pedido a los proveedores."],
	"planificador": ["Horario", "Qué días abres y a qué horas."],
	"personal": ["Personal", "Tu equipo y la gente que busca trabajo."],
	"barrio": ["Barrio", "Licencia, competencia y clientela de la zona."],
	"finanzas": ["Finanzas", "Ingresos, gastos y cómo van los últimos días."],
}
## Secciones que cambian solas con el tiempo y se refrescan mientras se miran.
const LIVE_MODULES := ["resumen", "pedidos", "finanzas"]

const BG := Color("1f2430")
const CARD := Color("2a3140")
const CARD_HI := Color("343d50")
const TEXT := Color.WHITE
const MUTED := Color("cfd8dc")
const DIM := Color("90a4ae")
const FAINT := Color("607d8b")
const GOOD := Color("81c784")
const WARN := Color("ffb74d")
const BAD := Color("e57373")
const ACCENT := Color("ffd54f")
const BLUE := Color("3d7bd9")

var _tabs := {}
var _badges := {}
var _content: VBoxContainer
## Dónde se añaden las líneas: el contenido o la tarjeta abierta.
var _target: Container
var _scroll: ScrollContainer
var _title: Label
var _subtitle: Label
var _time_hint: Label
var _pause: Button
var _message: Label
var _message_tween: Tween
var _current := "resumen"
var _refresh_left := 0.0


func _ready() -> void:
	var style := _box(BG, 18, 0)
	style.border_color = Color("3b4a63")
	style.set_border_width_all(6)
	style.shadow_size = 24
	style.shadow_color = Color(0, 0, 0, 0.5)
	add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 26)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	margin.add_child(column)

	# Cabecera: título, si el tiempo corre y los botones de pausa y salir.
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	column.add_child(header)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_constant_override("separation", 0)
	header.add_child(heading)
	heading.add_child(_label("Ordenador del despacho", 36, TEXT, false))
	_time_hint = _label("", 20, DIM, false)
	heading.add_child(_time_hint)
	_pause = _button("Pausar", "secundario", func(): Game.clock.toggle_pause(), Vector2(200, 72), 26)
	header.add_child(_pause)
	header.add_child(_button("Levantarse", "primario", close, Vector2(220, 72), 28))

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 24)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)

	# Menú lateral: una pestaña por sección, con un aviso si algo necesita atención.
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 8)
	body.add_child(menu)
	var group := ButtonGroup.new()
	var n := 1
	for id in MODULES:
		var b := Button.new()
		b.text = "  %d   %s" % [n, MODULES[id][0]]
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(390, 76)
		b.add_theme_font_size_override("font_size", 26)
		b.add_theme_color_override("font_color", MUTED)
		b.add_theme_color_override("font_pressed_color", TEXT)
		b.add_theme_color_override("font_hover_color", TEXT)
		b.add_theme_color_override("font_hover_pressed_color", TEXT)
		b.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0), 12, 0))
		b.add_theme_stylebox_override("hover", _box(CARD, 12, 0))
		b.add_theme_stylebox_override("pressed", _box(BLUE.darkened(0.35), 12, 0))
		b.add_theme_stylebox_override("hover_pressed", _box(BLUE.darkened(0.25), 12, 0))
		b.pressed.connect(_show.bind(id))
		var badge := Label.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.anchor_left = 1.0
		badge.anchor_right = 1.0
		badge.anchor_top = 0.5
		badge.anchor_bottom = 0.5
		badge.offset_left = -52.0
		badge.offset_right = -12.0
		badge.offset_top = -20.0
		badge.offset_bottom = 20.0
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 22)
		badge.hide()
		b.add_child(badge)
		menu.add_child(b)
		_tabs[id] = b
		_badges[id] = badge
		n += 1

	# Contenido: título de la sección, para qué sirve y lo que tiene.
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	body.add_child(right)
	_title = _label("", 34, TEXT, false)
	right.add_child(_title)
	_subtitle = _label("", 22, DIM)
	right.add_child(_subtitle)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 8)
	right.add_child(gap)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 14)
	_scroll.add_child(_content)
	_target = _content

	# Pie: lo que acaba de pasar y los atajos.
	var footer := HBoxContainer.new()
	column.add_child(footer)
	_message = _label("", 22, GOOD, false)
	_message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_message.clip_text = true
	footer.add_child(_message)
	footer.add_child(_label("Teclas 1-7: secciones · Esc: levantarse", 18, FAINT, false))
	hide()


func open() -> void:
	show()
	_message.text = ""
	_show(_current)


func close() -> void:
	if visible:
		hide()
		closed.emit()


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
		return
	var index: int = event.keycode - KEY_1
	if index >= 0 and index < MODULES.size():
		_show(MODULES.keys()[index])
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_left -= delta
	if _refresh_left > 0.0:
		return
	_refresh_left = 1.0
	_update_header()
	_update_badges()
	# Lo que cambia solo con el tiempo se actualiza en directo (sin perder la posición).
	if LIVE_MODULES.has(_current) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_show(_current)


func _show(id: String) -> void:
	var saved := _scroll.scroll_vertical if id == _current else 0
	_current = id
	_tabs[id].button_pressed = true
	_title.text = MODULES[id][0]
	_subtitle.text = MODULES[id][1]
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_target = _content
	match id:
		"resumen": _summary()
		"carta": _menu_module()
		"pedidos": _orders_module()
		"planificador": _planner_module()
		"personal": _staff_module()
		"barrio": _district_module()
		"finanzas": _finances_module()
	_target = _content
	_update_header()
	_update_badges()
	if saved > 0:
		await get_tree().process_frame
		_scroll.scroll_vertical = saved


func _update_header() -> void:
	var paused := Game.clock.is_paused()
	_pause.text = "Reanudar" if paused else "Pausar"
	_time_hint.text = "%s · %02d:%02d · %s" % [Calendar.short_text(Game.clock.get_day() - 1), Game.clock.get_hour(), Game.clock.get_minute(),
			"tiempo en pausa" if paused else "el tiempo sigue corriendo mientras usas el ordenador"]
	_time_hint.add_theme_color_override("font_color", ACCENT if paused else DIM)


## Número en cada pestaña con lo que pide atención (rojo si es urgente).
func _update_badges() -> void:
	var counts := {}
	var urgent := {}
	for item in _todo_items():
		if item["nivel"] == "info" or item["modulo"] == "":
			continue
		counts[item["modulo"]] = counts.get(item["modulo"], 0) + 1
		if item["nivel"] == "urgente":
			urgent[item["modulo"]] = true
	for id in _badges:
		var badge: Label = _badges[id]
		badge.visible = counts.has(id)
		if badge.visible:
			badge.text = str(counts[id])
			badge.add_theme_stylebox_override("normal", _box(BAD if urgent.has(id) else WARN.darkened(0.15), 20, 0))
			badge.add_theme_color_override("font_color", Color.WHITE if urgent.has(id) else Color("1f2430"))


## Un mensaje abajo con lo que acaba de pasar; se desvanece solo.
func _notify(text: String, color: Color = GOOD) -> void:
	_message.text = text
	_message.add_theme_color_override("font_color", color)
	_message.modulate.a = 1.0
	if _message_tween != null:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(5.0)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 1.0)


func _go_build(tab: String) -> void:
	close()
	build_requested.emit(tab)


func _place_order() -> void:
	var problem := Game.sim.place_order()
	if problem == "":
		_notify("Pedido hecho: llega %s." % Game.sim.next_delivery_text())
	else:
		_notify(problem, WARN)
	_show(_current)


# --- Qué hacer ahora ------------------------------------------------------------

## Lo que necesita atención: {nivel: urgente|aviso|info, texto, detalle, modulo, boton, accion}.
func _todo_items() -> Array[Dictionary]:
	var sim := Game.sim
	var items: Array[Dictionary] = []
	if sim.finances.money < 0.0:
		items.append(_todo("urgente", "Estás en números rojos", "Revisa los gastos y los precios de la carta.", "finanzas", "Ver finanzas", _show.bind("finanzas")))
	if sim.menu.is_empty():
		items.append(_todo("urgente", "Haz la carta", "Sin ningún plato en la carta no puedes abrir.", "carta", "Elegir platos", _show.bind("carta")))
	if sim.layout.tables.is_empty():
		items.append(_todo("urgente", "Pon mesas en el comedor", "Sin mesas no se puede sentar nadie.", "", "Ir a Construir", _go_build.bind("mesas")))
	var blocked := sim.dishes_without_equipment()
	if not blocked.is_empty():
		var missing: Array[String] = []
		for entry in blocked:
			for tag in entry["falta"]:
				if not missing.has(tag):
					missing.append(tag)
		items.append(_todo("aviso", "Falta equipo de cocina para %d plato(s)" % blocked.size(), "Necesitas: %s." % ", ".join(missing),
				"carta", "Comprar equipo", _go_build.bind("cocina")))
	if sim.needs_order():
		var level := "urgente" if not sim.dishes_without_stock().is_empty() else "aviso"
		items.append(_todo(level, "Haz el pedido a los proveedores", "Unos %d €. Llega %s." % [roundi(sim.order_cost()), sim.next_delivery_text()],
				"pedidos", "Pedir ahora", _place_order))
	elif sim.order_placed and not sim.ordering_automatic():
		items.append(_todo("info", "Pedido en camino", "Llega %s." % sim.next_delivery_text(), "pedidos", "Ver despensa", _show.bind("pedidos")))
	if not sim.open_today:
		items.append(_todo("info", "Hoy no abres", "Los días y las horas se cambian en el Horario.", "planificador", "Ver horario", _show.bind("planificador")))
	elif sim.last_entry_hour > sim.legal_last_entry:
		items.append(_todo("aviso", "Hoy cierras más tarde de lo que permite la licencia", "Si pasa un inspector, te multará.",
				"planificador", "Ver horario", _show.bind("planificador")))
	if not sim.barrio.is_empty():
		var problems := sim.inspection_problems()
		if not problems.is_empty():
			items.append(_todo("aviso", "Un inspector encontraría problemas", ", ".join(problems) + ".", "barrio", "Ver barrio", _show.bind("barrio")))
	if sim.manager.energy < 30.0:
		items.append(_todo("aviso", "Estás muy cansado", "Tómate un café en la cafetera o contrata a alguien que te ayude.", "", "", Callable()))
	if sim.staff.is_empty() and not sim.candidates.is_empty() and not sim.menu.is_empty():
		items.append(_todo("info", "Lo haces todo tú", "Hoy buscan trabajo %d persona(s)." % sim.candidates.size(), "personal", "Ver candidatos", _show.bind("personal")))
	return items


func _todo(level: String, text: String, detail: String, module: String, button: String, action: Callable) -> Dictionary:
	return { "nivel": level, "texto": text, "detalle": detail, "modulo": module, "boton": button, "accion": action }


func _todo_row(item: Dictionary) -> void:
	var colors := { "urgente": BAD, "aviso": WARN, "info": Color("64b5f6") }
	var words := { "urgente": "Urgente", "aviso": "Aviso", "info": "Info" }
	var panel := _sub_panel()
	var row := panel.get_child(0) as HBoxContainer
	var chip := _chip(words[item["nivel"]], colors[item["nivel"]])
	chip.custom_minimum_size = Vector2(110, 0)
	row.add_child(chip)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	text.add_child(_label(item["texto"], 24, TEXT))
	text.add_child(_label(item["detalle"], 20, DIM))
	row.add_child(text)
	if item["boton"] != "":
		row.add_child(_button(item["boton"], "primario" if item["nivel"] == "urgente" else "secundario", item["accion"], Vector2(230, 56)))


# --- Resumen ------------------------------------------------------------------

func _summary() -> void:
	var sim := Game.sim
	var f := sim.finances
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 14)
	_content.add_child(stats)
	var today := f.total(f.income) - f.total(f.expenses)
	_stat(stats, "Caja", HUD.format_money(f.money) + " €", "", GOOD if f.money >= 0.0 else BAD)
	_stat(stats, "Hoy", ("+" if today >= 0.0 else "") + HUD.format_money(today) + " €",
			"entra %s € · sale %s €" % [HUD.format_money(f.total(f.income)), HUD.format_money(f.total(f.expenses))], GOOD if today >= 0.0 else BAD)
	_stat(stats, "Reputación", "%.1f / 5" % sim.average_stars(), "", ACCENT)
	_stat(stats, "Clientes hoy", str(sim.day_stats["clientes_servidos"]), "se fueron sin comer: %d grupo(s)" % sim.day_stats["grupos_perdidos"], TEXT)

	_card("Qué hacer ahora")
	var items := _todo_items()
	var order := { "urgente": 0, "aviso": 1, "info": 2 }
	items.sort_custom(func(a: Dictionary, b: Dictionary): return order[a["nivel"]] < order[b["nivel"]])
	if not items.any(func(i: Dictionary): return i["nivel"] != "info"):
		_line("Todo listo para el servicio.", 24, GOOD)
	for item in items:
		_todo_row(item)

	_card("Tu restaurante")
	var today_wd := Calendar.weekday(sim.day())
	var now := "abierto, entra gente" if sim.is_open_for_new_customers() else "cerrado a clientes nuevos"
	_line("Hoy: %s. Ahora mismo: %s." % [sim.schedule.describe(today_wd), now], 22, MUTED)
	if not sim.barrio.is_empty():
		var housing := "%s en propiedad (tasas %d €/día)" % [sim.property_local["nombre"], int(sim.fixed_costs["tasas"])] \
				if not sim.property_local.is_empty() else "local de alquiler (%d €/día)" % int(sim.fixed_costs["alquiler"])
		_line("%s · %s" % [sim.barrio["nombre"], housing], 22, MUTED)
	_line("Carta: %d plato(s) · Mesas: %d" % [sim.menu.size(), sim.layout.tables.size()], 22, MUTED)
	var by_role := []
	for rol in StaffMember.ROLES:
		var n := sim.staff.filter(func(s: StaffMember): return s.rol == rol).size()
		if n > 0:
			by_role.append("%d en %s" % [n, StaffMember.ROLES[rol][0].to_lower()])
	_line("Personal: " + (", ".join(by_role) if not by_role.is_empty() else "nadie; cocinas, atiendes, limpias y pides tú"), 22, MUTED)
	if sim.population != null:
		var known := 0
		var regulars := 0
		for nb in sim.population.neighbors:
			if nb.visits > 0:
				known += 1
			if nb.is_regular():
				regulars += 1
		_line("Vecinos que ya os conocen: %d de %d · Habituales: %d" % [known, sim.population.neighbors.size(), regulars], 22, MUTED)


func _stat(parent: Container, title: String, value: String, note: String, color: Color) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _box(CARD, 14, 16))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	panel.add_child(box)
	box.add_child(_label(title, 20, DIM, false))
	box.add_child(_label(value, 34, color, false))
	if note != "":
		box.add_child(_label(note, 17, FAINT))
	parent.add_child(panel)


# --- Carta --------------------------------------------------------------------

## La carta: qué platos ofreces y a qué precio. Lo que pones decide qué ingredientes compras.
func _menu_module() -> void:
	var sim := Game.sim
	var on_menu: Array = sim.recipes.keys().filter(func(id: String): return sim.menu.has(id))
	var others: Array = sim.recipes.keys().filter(func(id: String): return not sim.menu.has(id))

	_card("Tu carta · %d plato(s)" % on_menu.size(), "Cambia el precio con − y +. El margen es lo que te queda de cada plato después de pagar los ingredientes.")
	if on_menu.is_empty():
		_line("Aún no tienes platos: añade alguno de la lista de abajo. Sin carta no puedes abrir.", 22, WARN)
	else:
		var head := _row()
		for col in [["Plato", 320], ["Precio", 230], ["Coste", 100], ["Margen", 170], ["Estado", 0]]:
			head.add_child(_fixed_label(col[0], 18, FAINT, col[1]))
		for id in on_menu:
			_dish_row(id)

	_card("Añadir platos", "Al añadir un plato, sus ingredientes pasan solos a tu lista de la compra.")
	if others.is_empty():
		_line("Ya tienes todos los platos en la carta.", 22, GOOD)
	for id in others:
		_new_dish_row(id)

	_card("Equipo de cocina", "Cada plato necesita su equipo (fuego, horno, plancha, nevera). Más equipo = más platos a la vez y más rápido.")
	var tags: PackedStringArray = []
	for tag in sim.layout.kitchen_tags:
		tags.append("%s ×%d" % [tag, sim.layout.kitchen_tags[tag]])
	_line("Tienes: %s." % (", ".join(tags) if not tags.is_empty() else "nada"), 22, MUTED)
	_line("Más platos a la vez: +%d · Tiempo ahorrado: %d %% · Limpieza: +%d" % [sim.layout.kitchen_capacity,
			roundi(minf(sim.layout.kitchen_speed, RestaurantSim.MAX_KITCHEN_SPEED) * 100.0), roundi(sim.layout.kitchen_cleanliness)], 20, DIM)
	var actions := _row()
	actions.add_child(_button("Comprar equipo de cocina", "secundario", _go_build.bind("cocina"), Vector2(360, 56)))


func _dish_row(id: String) -> void:
	var sim := Game.sim
	var recipe: Dictionary = sim.recipes[id]
	var price: float = sim.menu[id]
	var cost := RecipeCosting.cost(recipe, sim.ingredients)
	var fair := _fair_price(id)
	var row := _row()
	var name := VBoxContainer.new()
	name.custom_minimum_size = Vector2(320, 0)
	name.add_theme_constant_override("separation", 0)
	name.add_child(_label(recipe["nombre"], 24, TEXT, false))
	var price_note := "precio normal" if absf(price - fair) < 0.6 else ("más barato de lo normal" if price < fair else "más caro de lo normal")
	name.add_child(_label("lo normal: %s € · %s" % [_euros(fair), price_note], 17, FAINT, false))
	row.add_child(name)
	row.add_child(_stepper(_euros(price) + " €", 230,
			func():
				sim.set_dish_price(id, price - 0.5)
				_show("carta"),
			func():
				sim.set_dish_price(id, price + 0.5)
				_show("carta")))
	row.add_child(_fixed_label(_euros(cost) + " €", 22, DIM, 100))
	var ratio := RecipeCosting.food_cost_ratio(cost, price)
	var margin_color := GOOD if ratio <= 0.3 else (ACCENT if ratio <= 0.4 else BAD)
	var margin := _fixed_label("%s € · %d %%" % [_euros(price - cost), roundi((1.0 - ratio) * 100.0)], 22, margin_color, 170)
	margin.tooltip_text = "Te queda un %d %% del precio" % roundi((1.0 - ratio) * 100.0)
	row.add_child(margin)
	var missing := sim.layout.missing_equipment(recipe.get("equipo", []))
	var status: Label
	if not missing.is_empty():
		status = _chip("Falta " + ", ".join(missing), WARN)
	elif not sim.inventory.can_make(recipe):
		status = _chip("Sin ingredientes", WARN)
	else:
		status = _chip("Listo", GOOD)
	var holder := HBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(status)
	row.add_child(holder)
	row.add_child(_button("Quitar", "plano", func():
		sim.remove_dish(id)
		_notify("Has quitado %s de la carta." % String(recipe["nombre"]).to_lower(), MUTED)
		_show("carta"), Vector2(120, 52)))


func _new_dish_row(id: String) -> void:
	var sim := Game.sim
	var recipe: Dictionary = sim.recipes[id]
	var row := _row()
	var name := VBoxContainer.new()
	name.custom_minimum_size = Vector2(320, 0)
	name.add_theme_constant_override("separation", 0)
	name.add_child(_label(recipe["nombre"], 24, MUTED, false))
	var needs: Array = recipe.get("equipo", [])
	name.add_child(_label("necesita: " + (", ".join(needs) if not needs.is_empty() else "nada especial"), 17, FAINT, false))
	row.add_child(name)
	row.add_child(_fixed_label("se suele cobrar %s €" % _euros(_fair_price(id)), 20, DIM, 230))
	row.add_child(_fixed_label("coste %s €" % _euros(RecipeCosting.cost(recipe, sim.ingredients)), 20, DIM, 170))
	var holder := HBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var missing := sim.layout.missing_equipment(needs)
	if not missing.is_empty():
		holder.add_child(_chip("Te falta " + ", ".join(missing), WARN))
	row.add_child(holder)
	row.add_child(_button("Añadir", "primario", func():
		sim.add_dish(id)
		_notify("%s, a la carta por %s €. Sus ingredientes ya están en la lista de la compra." % [recipe["nombre"], _euros(sim.menu[id])])
		_show("carta"), Vector2(120, 52)))


func _fair_price(id: String) -> float:
	return roundf(float(Game.sim.recipes[id]["precio_sugerido"]) * Game.sim.price_level * 2.0) / 2.0


# --- Despensa y pedidos -----------------------------------------------------------

func _orders_module() -> void:
	var sim := Game.sim
	_card("Pedido a los proveedores")
	if sim.ordering_automatic():
		var text := "Los pedidos llegan solos cada día a las %02d:00." % RestaurantSim.RESTOCK_HOUR
		if sim.purchase_discount() > 0.0:
			text += " Tu gente de Compras consigue un %d %% de descuento." % roundi(sim.purchase_discount() * 100.0)
		_line(text, 22, GOOD)
	else:
		var row := _row()
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		if sim.order_placed:
			info.add_child(_label("Pedido hecho: llega %s." % sim.next_delivery_text(), 24, GOOD))
			info.add_child(_label("Pagarás unos %d € al recibirlo." % roundi(sim.order_cost()), 20, DIM))
			row.add_child(_button("Anular el pedido", "plano", func():
				sim.cancel_order()
				_notify("Pedido anulado.", MUTED)
				_show("pedidos"), Vector2(260, 64)))
		elif sim.menu.is_empty():
			info.add_child(_label("Primero haz la carta: sin platos no hay nada que pedir.", 24, WARN))
			row.add_child(_button("Ir a la carta", "secundario", _show.bind("carta"), Vector2(240, 64)))
		elif sim.order_cost() < 0.5:
			info.add_child(_label("La despensa está llena: ahora no hace falta pedir nada.", 24, GOOD))
		else:
			var short := sim.needs_order()
			info.add_child(_label("Te falta género." if short else "Puedes pedir para reponer.", 24, WARN if short else MUTED))
			info.add_child(_label("Si pides ahora, llega %s. Si no pides, no llega nada." % sim.next_delivery_text(), 20, DIM))
			row.add_child(_button("Hacer el pedido · %d €" % roundi(sim.order_cost()), "primario", _place_order, Vector2(340, 64), 24))
		_line("Con alguien en Compras (en Personal) los pedidos se hacen solos y salen más baratos.", 18, FAINT)

	_card("Cuánto compras", "Se compra lo justo para estas raciones de cada plato de tu carta. Abajo puedes afinar cada ingrediente.")
	var portions := _row()
	portions.add_child(_fixed_label("Raciones por plato", 24, TEXT, 320))
	portions.add_child(_stepper("%d raciones" % sim.portions, 260,
			func():
				sim.set_portions(sim.portions - 5)
				_show("pedidos"),
			func():
				sim.set_portions(sim.portions + 5)
				_show("pedidos"), not sim.menu.is_empty()))

	_card("Despensa", "Lo que tienes ahora y lo que quieres tener después de cada pedido.")
	if sim.menu.is_empty():
		_line("Aún no hay carta: añade platos en «Carta y precios» y aquí saldrán los ingredientes que necesitas.", 22, WARN)
	var head := _row()
	for col in [["Ingrediente", 330], ["Tienes", 260], ["Quieres tener", 240], ["Precio", 0]]:
		head.add_child(_fixed_label(col[0], 18, FAINT, col[1]))
	for id in sim.stock_targets:
		_stock_row(id)


func _stock_row(id: String) -> void:
	var sim := Game.sim
	var ing: Dictionary = sim.ingredients[id]
	var target := float(sim.stock_targets[id])
	var have := sim.inventory.amount(id)
	var low := target > 0.0 and have < 0.4 * target
	var row := _row()
	var name := VBoxContainer.new()
	name.custom_minimum_size = Vector2(330, 0)
	name.add_theme_constant_override("separation", 0)
	name.add_child(_label(ing["nombre"], 22, TEXT, false))
	var users := sim.dishes_using(id)
	name.add_child(_label(("para: " + ", ".join(users)) if not users.is_empty() else ("para la barra" if id == "bebidas" else ""), 16, FAINT, false))
	row.add_child(name)
	var have_box := HBoxContainer.new()
	have_box.custom_minimum_size = Vector2(260, 0)
	have_box.add_child(_bar(have, maxf(target, 0.001), WARN if low else GOOD, 120))
	have_box.add_child(_fixed_label("%s %s" % [_amount(have), ing["unidad"]], 22, WARN if low else MUTED, 120))
	row.add_child(have_box)
	var step := sim.stock_step(id)
	if target >= 4.0 * step:
		step *= 2.0
	row.add_child(_stepper("%s %s" % [_amount(target), ing["unidad"]], 240,
			func():
				sim.set_stock_target(id, target - step)
				_show("pedidos"),
			func():
				sim.set_stock_target(id, target + step)
				_show("pedidos")))
	row.add_child(_fixed_label("%s €/%s" % [_euros(float(ing["precio_base"])), ing["unidad"]], 18, DIM, 0))


# --- Horario ------------------------------------------------------------------

func _planner_module() -> void:
	var sim := Game.sim
	var today := Calendar.weekday(sim.day())
	_card("Esta semana")
	_line("Abres %d día(s), %d horas en total. Hoy: %s." % [sim.schedule.open_days(), sim.schedule.weekly_hours(),
			sim.schedule.describe(today).to_lower()], 24, TEXT)
	_line("Un día cerrado no trae clientes, pero sigues pagando alquiler o tasas, suministros y sueldos.", 20, DIM)
	if sim.staff.is_empty():
		_line("Ahora lo haces todo tú: cuantas más horas abras, más te cansarás.", 20, ACCENT)
	var over := 0
	for wd in 7:
		var d := sim.schedule.day(wd)
		if d["abierto"] and int(d["hasta"]) > sim.legal_last_entry:
			over += 1
	if over > 0:
		_line("%d día(s) pasan de la hora que permite la licencia (las %02d:00): si viene un inspector, multa." % [over, sim.legal_last_entry % 24], 20, WARN)

	_card("Día a día", "Toca el interruptor para abrir o cerrar un día. «Abre» es la hora de apertura y «Hasta», la última hora a la que entra gente.")
	var normal := 0.0
	for h in sim.demand.groups_per_hour:
		normal += sim.demand.groups_per_hour[h]
	var head := _row()
	for col in [["Día", 250], ["Abre", 230], ["Hasta", 230], ["Gente esperada", 0]]:
		head.add_child(_fixed_label(col[0], 18, FAINT, col[1]))
	for wd in 7:
		_planner_row(wd, wd == today, normal)

	_card("Horarios rápidos", "Se aplican a todos los días que abres.")
	var presets := _row()
	for p in [["Mediodía · 13 a 16", 13, 16], ["Comidas y cenas · 13 a 23", 13, 23], ["Todo el día · 10 a 23", 10, 23]]:
		presets.add_child(_button(p[0], "secundario", _apply_preset.bind(p[1], p[2], p[0]), Vector2(0, 56), 20))
	var copy := _row()
	copy.add_child(_button("Copiar el horario de hoy a toda la semana", "plano", func():
		sim.schedule.copy_to_all(today)
		_refresh_today()
		_notify("Toda la semana tiene ahora el horario de hoy.")
		_show("planificador"), Vector2(0, 52), 20))


func _apply_preset(from_hour: int, last_entry: int, text: String) -> void:
	var sim := Game.sim
	for wd in 7:
		if sim.schedule.is_open(wd):
			sim.schedule.set_day(wd, true, from_hour, last_entry)
	_refresh_today()
	_notify("Horario «%s» puesto en todos los días que abres." % text.get_slice(" · ", 0).to_lower())
	_show("planificador")


func _refresh_today() -> void:
	var sim := Game.sim
	var today := Calendar.weekday(sim.day())
	var d := sim.schedule.day(today)
	sim.set_schedule_day(today, d["abierto"], int(d["desde"]), int(d["hasta"]))


func _planner_row(wd: int, is_today: bool, normal: float) -> void:
	var sim := Game.sim
	var d := sim.schedule.day(wd)
	var open: bool = d["abierto"]
	var row := _row()
	var name := CheckButton.new()
	name.text = Calendar.WEEKDAYS[wd].capitalize() + (" · hoy" if is_today else "")
	name.button_pressed = open
	name.focus_mode = Control.FOCUS_NONE
	name.custom_minimum_size = Vector2(250, 56)
	name.add_theme_font_size_override("font_size", 24)
	name.add_theme_color_override("font_color", TEXT if open else FAINT)
	name.toggled.connect(func(_on: bool):
		sim.schedule.toggle(wd)
		_refresh_today()
		_show("planificador"))
	row.add_child(name)
	for kind in ["open", "close"]:
		var value := int(d["desde"]) if kind == "open" else int(d["hasta"])
		row.add_child(_stepper("%02d:00" % (value % 24 if value < 24 else 0), 230,
				_shift.bind(wd, kind, -1), _shift.bind(wd, kind, 1), open))
	var index := sim.day() + posmod(wd - Calendar.weekday(sim.day()), 7)
	var expected := sim.expected_day_flow(index) / maxf(normal, 0.001)
	row.add_child(_bar(expected if open else 0.0, 1.6, Color("64b5f6"), 120))
	var over: bool = open and int(d["hasta"]) > sim.legal_last_entry
	var word := "Cerrado" if not open else _demand_word(expected)
	row.add_child(_fixed_label(word + (" · pasa de la licencia" if over else ""), 20, WARN if over else (FAINT if not open else MUTED), 0))


func _shift(wd: int, kind: String, delta: int) -> void:
	var sim := Game.sim
	if kind == "open":
		sim.schedule.shift_open(wd, delta)
	else:
		sim.schedule.shift_close(wd, delta)
	_refresh_today()
	_show("planificador")


# --- Personal -----------------------------------------------------------------

func _staff_module() -> void:
	var sim := Game.sim
	var total := sim.layout.cook_stations.size() + sim.layout.waiter_homes.size()
	_card("Tu equipo · %d de %d puestos" % [sim.staff.size(), total], "Elige a qué se dedica cada uno: la aptitud (0-100) sale de sus características.")
	if sim.staff.is_empty():
		_line("Aún no tienes a nadie: cocinas, atiendes, limpias y pides tú. Contrata a alguien de abajo para quitarte trabajo.", 22, ACCENT)
	for s in sim.staff:
		_staff_row(s)
	_card("Buscan trabajo hoy", "Cada día vienen candidatos nuevos.")
	if sim.candidates.is_empty():
		_line("Hoy no hay nadie. Mañana habrá candidatos nuevos.", 22, DIM)
	for i in sim.candidates.size():
		_candidate_row(i)


func _staff_row(s: StaffMember) -> void:
	var sim := Game.sim
	var row := _sub_panel().get_child(0) as HBoxContainer
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	row.add_child(info)
	info.add_child(_label("%s · %s" % [s.nombre, s.rol_name()], 26, TEXT))
	info.add_child(_label("Velocidad %d · Trato %d · Habilidad %d · Sueldo %d €/día" % [s.velocidad, s.trato, s.habilidad, int(s.salario_dia)], 20, DIM))
	info.add_child(_label("Ánimo: %s (%d)" % [s.moral_word(), roundi(s.moral)], 20, GOOD if s.moral >= 60.0 else (WARN if s.moral >= 40.0 else BAD)))
	var picker := OptionButton.new()
	picker.focus_mode = Control.FOCUS_NONE
	picker.custom_minimum_size = Vector2(380, 60)
	picker.add_theme_font_size_override("font_size", 22)
	var selected := 0
	var i := 0
	for rol in StaffMember.ROLES:
		picker.add_item("%s · aptitud %d" % [StaffMember.ROLES[rol][0], roundi(s.aptitude(rol))], i)
		picker.set_item_metadata(i, rol)
		if rol == s.rol:
			selected = i
		i += 1
	picker.select(selected)
	picker.item_selected.connect(func(index: int):
		var problem := sim.set_role(s, picker.get_item_metadata(index))
		if problem != "":
			_notify(problem, WARN)
		else:
			_notify("%s ahora está en %s." % [s.nombre, s.rol_name().to_lower()])
		_show("personal"))
	row.add_child(picker)
	var fire := _button("Despedir", "plano", Callable(), Vector2(170, 60))
	fire.pressed.connect(func():
		if fire.text == "Despedir":
			fire.text = "¿Seguro?"
			_style_button(fire, "peligro")
			return
		var problem := sim.fire(s)
		_notify(problem if problem != "" else "Has despedido a %s." % s.nombre, WARN if problem != "" else MUTED)
		_show("personal"))
	row.add_child(fire)


func _candidate_row(index: int) -> void:
	var sim := Game.sim
	var c: Dictionary = sim.candidates[index]
	var row := _sub_panel().get_child(0) as HBoxContainer
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	row.add_child(info)
	var best := "sala"
	var probe := StaffMember.new({ "nombre": c["nombre"], "puesto": StaffMember.ROLE_WAITER, "velocidad": c["velocidad"], "trato": c["trato"],
			"habilidad": c["habilidad"], "salario_dia": c["salario_dia"] }, 0, Vector2i.ZERO)
	for rol in StaffMember.ROLES:
		if probe.aptitude(rol) > probe.aptitude(best):
			best = rol
	info.add_child(_label("%s · le iría bien en %s" % [c["nombre"], StaffMember.ROLES[best][0].to_lower()], 26, TEXT))
	info.add_child(_label("Velocidad %d · Trato %d · Habilidad %d · Sueldo %d €/día" % [c["velocidad"], c["trato"], c["habilidad"], int(c["salario_dia"])], 20, DIM))
	var problem := sim.hire_problem(index)
	if problem != "":
		info.add_child(_label(problem, 18, WARN))
	var hire := _button("Contratar", "primario", func():
		var result := sim.hire(index)
		_notify(result if result != "" else "%s se incorpora al equipo." % c["nombre"], WARN if result != "" else GOOD)
		_show("personal"), Vector2(190, 60))
	hire.disabled = problem != ""
	row.add_child(hire)


# --- Barrio -------------------------------------------------------------------

func _district_module() -> void:
	var sim := Game.sim
	if sim.barrio.is_empty():
		_card()
		_line("Esta partida no tiene barrio.", 22, DIM)
		return
	var rules := sim.rules
	var mix := sim.clientele_mix()  # También pone al día el reparto frente a los rivales.
	_card("Licencia y vecinos")
	_line("Hoy: %s. Los días y las horas se cambian en el Horario." % sim.schedule.describe(Calendar.weekday(sim.day())).to_lower(), 22, MUTED)
	_line(String(rules.get("texto", "")), 22, MUTED)
	if sim.open_today and sim.last_entry_hour > sim.legal_last_entry:
		_line("Hoy abres más tarde de lo que permite la licencia: si pasa un inspector, te multará.", 22, WARN)
	_line("Silencio desde las %02d:00: el ruido de los clientes a partir de esa hora puede acabar en quejas. Multas de %d €." % [sim.silence_hour() % 24, int(rules.get("multa", 0))], 22, MUTED)
	if sim.noise_strikes > 0:
		_line("Quejas recientes por ruido: %d" % sim.noise_strikes, 22, WARN)
	var problems := sim.inspection_problems()
	if not problems.is_empty():
		_line("Si hoy viniera un inspector vería: %s." % ", ".join(problems).to_lower(), 22, WARN)
	else:
		_line("Si hoy viniera un inspector, no encontraría nada.", 22, GOOD)

	_card("Competencia")
	for r in sim.competition.rivals:
		var row := _row()
		row.add_child(_fixed_label(r["nombre"], 22, TEXT, 330))
		row.add_child(_fixed_label(r["tipo"], 20, DIM, 260))
		row.add_child(_fixed_label("precios " + _price_word(float(r["precio"])), 20, DIM, 200))
		row.add_child(_fixed_label("%.1f ★" % float(r["nota"]), 22, ACCENT, 0))
	_line("Tú: %.1f ★ y precios %s. Te eligen un %d %% de los vecinos que salen a comer." % [
			sim.average_stars(), _price_word(sim.menu_price_ratio()), roundi(float(sim.market["vecinos"]["share"]) * 100.0)], 22, MUTED)

	_card("Clientela")
	var place := "Local en %s" % sim.property_local.get("calle", "").to_lower() if not sim.property_local.is_empty() else "Tu local"
	_line("%s · visibilidad %d %% · %s." % [place, roundi(sim.visibility * 100.0), sim.barrio.get("transporte", {}).get("texto", "")], 22, MUTED)
	_line("Más o menos %d de cada 10 clientes vienen de fuera del barrio: no repiten, pero su opinión cuenta para la reputación." % roundi(float(mix["parte_de_paso"]) * 10.0), 22, MUTED)

	_card("Próximos días")
	var normal := 0.0
	for h in sim.demand.groups_per_hour:
		normal += sim.demand.groups_per_hour[h]
	for i in 7:
		var d := sim.day() + i
		var row := _row()
		row.add_child(_fixed_label(Calendar.short_text(d) + (" · hoy" if i == 0 else ""), 22, TEXT, 230))
		var value := sim.expected_day_flow(d) / maxf(normal, 0.001)
		row.add_child(_bar(value, 1.6, Color("64b5f6"), 300))
		row.add_child(_fixed_label("Cerrado" if not sim.schedule.is_open(Calendar.weekday(d)) else _demand_word(value), 22, MUTED, 0))


static func _price_word(ratio: float) -> String:
	if ratio < 0.85:
		return "bajos"
	if ratio > 1.15:
		return "altos"
	return "normales"


static func _demand_word(ratio: float) -> String:
	if ratio < 0.5:
		return "Muy flojo"
	if ratio < 0.85:
		return "Flojo"
	if ratio < 1.15:
		return "Normal"
	return "Fuerte" if ratio < 1.4 else "Muy fuerte"


# --- Finanzas -----------------------------------------------------------------

func _finances_module() -> void:
	var sim := Game.sim
	var f := sim.finances
	_card("Hoy, hasta ahora")
	var columns := _row(40)
	for side in [[f.income, "Entra", GOOD], [f.expenses, "Sale", BAD]]:
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		columns.add_child(box)
		var entries: Dictionary = side[0]
		box.add_child(_label("%s: %s €" % [side[1], _euros(f.total(entries))], 24, side[2], false))
		if entries.is_empty():
			box.add_child(_label("nada todavía", 20, FAINT, false))
		for k in entries:
			var line := HBoxContainer.new()
			line.add_child(_fixed_label(DayReport.CATEGORY_NAMES.get(k, String(k).capitalize()), 20, MUTED, 300))
			line.add_child(_fixed_label(_euros(entries[k]) + " €", 20, MUTED, 0))
			box.add_child(line)
	var balance := f.total(f.income) - f.total(f.expenses)
	_line("Balance del día: %s%s €" % ["+" if balance >= 0.0 else "", _euros(balance)], 26, GOOD if balance >= 0.0 else BAD)

	_card("Gastos fijos de cada día", "Se pagan al cerrar el día, abras o no.")
	var fixed := 0.0
	for k in sim.fixed_costs:
		fixed += float(sim.fixed_costs[k])
		var row := _row()
		row.add_child(_fixed_label(DayReport.CATEGORY_NAMES.get(k, String(k).capitalize()), 22, MUTED, 330))
		row.add_child(_fixed_label(_euros(float(sim.fixed_costs[k])) + " €", 22, MUTED, 0))
	var wages := 0.0
	for s in sim.staff:
		wages += s.salario_dia
	var wages_row := _row()
	wages_row.add_child(_fixed_label("Sueldos" if sim.staff.is_empty() else "Sueldos (%d)" % sim.staff.size(), 22, MUTED, 330))
	wages_row.add_child(_fixed_label(_euros(wages) + " €", 22, MUTED, 0))
	_line("Total: %s € al día, sin contar la comida que compras." % _euros(fixed + wages), 22, TEXT)

	_card("Últimos días")
	if sim.history.is_empty():
		_line("Aún no se ha cerrado ningún día. Aquí verás cómo va cada uno.", 22, DIM)
		return
	var head := _row()
	for col in [["Día", 230], ["Entra", 150], ["Sale", 150], ["Beneficio", 170], ["Clientes", 130], ["Reputación", 0]]:
		head.add_child(_fixed_label(col[0], 18, FAINT, col[1]))
	var shown := sim.history.slice(maxi(0, sim.history.size() - 10))
	shown.reverse()
	for h in shown:
		var row := _row()
		row.add_child(_fixed_label(Calendar.short_text(int(h["dia"]) - 1), 22, TEXT, 230))
		row.add_child(_fixed_label(_euros(h["ingresos"]) + " €", 22, MUTED, 150))
		row.add_child(_fixed_label(_euros(h["gastos"]) + " €", 22, MUTED, 150))
		var profit := float(h["beneficio"])
		row.add_child(_fixed_label(("+" if profit >= 0.0 else "") + _euros(profit) + " €", 22, GOOD if profit >= 0.0 else BAD, 170))
		row.add_child(_fixed_label(str(h["clientes"]), 22, MUTED, 130))
		row.add_child(_fixed_label("%.1f ★" % float(h["reputacion"]), 22, ACCENT, 0))


# --- Piezas de la interfaz ----------------------------------------------------------

func _box(color: Color, radius: int, padding: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding * 0.7
	style.content_margin_bottom = padding * 0.7
	return style


## Abre una tarjeta (con título y nota opcionales): las líneas siguientes van dentro.
func _card(title: String = "", note: String = "") -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(CARD, 14, 20))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	_content.add_child(panel)
	_target = box
	if title != "":
		box.add_child(_label(title, 26, TEXT, false))
	if note != "":
		box.add_child(_label(note, 19, DIM))
	return box


## Fila con fondo dentro de la tarjeta (para personas y tareas).
func _sub_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(CARD_HI, 12, 14))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)
	_target.add_child(panel)
	return panel


func _row(separation: int = 12) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	_target.add_child(row)
	return row


func _line(text: String, font_size: int = 24, color: Color = TEXT) -> void:
	_target.add_child(_label(text, font_size, color))


func _label(text: String, font_size: int, color: Color, wrap: bool = true) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## Texto de una sola línea con ancho fijo (para filas de varias columnas).
func _fixed_label(text: String, font_size: int, color: Color, width: float) -> Label:
	var label := _label(text, font_size, color, false)
	label.custom_minimum_size = Vector2(width, 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


## Etiqueta de color (estado de un plato, nivel de un aviso...).
func _chip(text: String, color: Color) -> Label:
	var chip := _label(text, 18, color, false)
	chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := _box(Color(color, 0.16), 10, 12)
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	chip.add_theme_stylebox_override("normal", style)
	return chip


## Botón con estilo: primario (azul), secundario, plano o peligro.
func _button(text: String, kind: String, action: Callable, min_size: Vector2 = Vector2(0, 52), font_size: int = 22) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	_style_button(b, kind)
	if action.is_valid():
		b.pressed.connect(action)
	return b


func _style_button(b: Button, kind: String) -> void:
	var bg: Color = { "primario": BLUE, "secundario": Color("4b5875"), "plano": Color("3a4356"), "peligro": Color("c0504d") }.get(kind, CARD_HI)
	b.add_theme_stylebox_override("normal", _box(bg, 10, 16))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.12), 10, 16))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.15), 10, 16))
	b.add_theme_stylebox_override("disabled", _box(Color(bg, 0.35), 10, 16))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, TEXT)
	b.add_theme_color_override("font_disabled_color", FAINT)


## Valor con − y + a los lados.
func _stepper(text: String, width: float, on_minus: Callable, on_plus: Callable, enabled: bool = true) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.custom_minimum_size = Vector2(width, 0)
	box.add_theme_constant_override("separation", 6)
	var minus := _button("−", "plano", on_minus, Vector2(52, 52), 26)
	minus.disabled = not enabled
	box.add_child(minus)
	var value := _fixed_label(text, 22, TEXT if enabled else FAINT, width - 128.0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(value)
	var plus := _button("+", "plano", on_plus, Vector2(52, 52), 26)
	plus.disabled = not enabled
	box.add_child(plus)
	return box


func _bar(value: float, max_value: float, color: Color, width: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = max_value
	bar.value = clampf(value, 0.0, max_value)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, 18)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", _box(Color("1b202b"), 9, 0))
	bar.add_theme_stylebox_override("fill", _box(color, 9, 0))
	return bar


static func _euros(value: float) -> String:
	return ("%.2f" % value).replace(".", ",")


static func _amount(value: float) -> String:
	return str(int(value)) if is_equal_approx(value, roundf(value)) else ("%.1f" % value).replace(".", ",")
