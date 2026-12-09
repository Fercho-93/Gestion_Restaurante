class_name UiStyle
extends RefCounted
## Estética del juego: colores, fuente (Nunito), iconos y piezas de interfaz reutilizables.
## Claro y cálido: tarjetas blancas muy redondeadas con sombra suave, texto azul marino,
## botón principal amarillo, selección en azul y verde para el dinero.
## El tema global (fill_theme) se aplica al arrancar desde el autoload Game.

const NAVY := Color("24324d")
const INK := Color("3c4a63")
const MUTED := Color("6b778c")
const FAINT := Color("9aa5b5")
const LINE := Color("e3e9f2")
const CREAM := Color("f5f9ff")
const PAPER := Color("ffffff")
const SOFT := Color("f3f6fb")
const SKY := Color("cfe2f4")
const BLUE := Color("4a8fe8")
const BLUE_DARK := Color("2f6fc4")
const YELLOW := Color("ffcf5c")
const YELLOW_DARK := Color("e9a82c")
const YELLOW_INK := Color("5a3b00")
const GREEN := Color("4cb860")
const GREEN_SOFT := Color("e3f5e6")
const RED := Color("e25b5b")
const ORANGE := Color("f39a3d")
const PURPLE := Color("8b7fd6")
const PINK := Color("e07ab0")
## Oficina: panel blanco azulado con tarjetas blancas (nombres DESK_* por historia).
const DESK := Color("f5f9ff")
const DESK_CARD := Color("ffffff")
const DESK_CARD_HI := Color("eaf2fd")
const DESK_TEXT := NAVY
const DESK_MUTED := Color("6b7a93")
const BLUE_SOFT := Color("e6f0fd")

static var _fonts := {}


## Nunito con el peso pedido (600, 700, 800 o 900).
static func font(weight: int = 700) -> Font:
	if not _fonts.has(weight):
		var f: FontFile = load("res://ui/fonts/nunito-%d.woff2" % weight)
		# Para los símbolos que no tiene Nunito, la fuente del sistema.
		var fallback := SystemFont.new()
		fallback.font_names = PackedStringArray(["sans-serif"])
		f.fallbacks = [fallback]
		_fonts[weight] = f
	return _fonts[weight]


static func icon(name: String) -> Texture2D:
	return load("res://ui/icons/%s.svg" % name)


## Icono de color a un tamaño.
static func icon_rect(name: String, color: Color, size: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = icon(name)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.modulate = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Icono dentro de un círculo de color (como los de las tarjetas de la maqueta).
static func icon_badge(name: String, bg: Color, fg: Color, size: float) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := box(bg, int(size / 2.0), 0)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(size, size)
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(center)
	center.add_child(icon_rect(name, fg, size * 0.56))
	return panel


static func box(color: Color, radius: int, padding: int, shadow: bool = false, border: Color = Color(0, 0, 0, 0), border_width: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.content_margin_left = padding
	s.content_margin_right = padding
	s.content_margin_top = padding * 0.6
	s.content_margin_bottom = padding * 0.6
	s.anti_aliasing = true
	if shadow:
		s.shadow_color = Color(0.13, 0.2, 0.33, 0.16)
		s.shadow_size = 14
		s.shadow_offset = Vector2(0, 5)
	if border_width > 0:
		s.border_color = border
		s.set_border_width_all(border_width)
	return s


## Tarjeta blanca redondeada con sombra.
static func card(padding: int = 22, radius: int = 26) -> StyleBoxFlat:
	return box(PAPER, radius, padding, true, LINE, 2)


static func label(text: String, size: int = 24, color: Color = NAVY, weight: int = 700, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(weight))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## Botón con estilo: amarillo (principal), azul, blanco, verde, rojo, oscuro o fantasma.
static func button(text: String, kind: String = "blanco", action: Callable = Callable(), min_size: Vector2 = Vector2(0, 64),
		font_size: int = 26, icon_name: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_font_override("font", font(800))
	if icon_name != "":
		b.icon = icon(icon_name)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", int(font_size * 1.15))
		b.add_theme_constant_override("h_separation", 10)
	style_button(b, kind)
	if action.is_valid():
		b.pressed.connect(action)
	return b


static func style_button(b: Button, kind: String) -> void:
	var bg: Color
	var fg: Color
	var border := Color(0, 0, 0, 0)
	match kind:
		"claro":
			bg = BLUE_SOFT
			fg = BLUE_DARK
			border = Color("cfe0f8")
		"amarillo", "azul":
			bg = BLUE
			fg = Color.WHITE
			border = BLUE_DARK
		"verde":
			bg = GREEN
			fg = Color.WHITE
			border = GREEN.darkened(0.2)
		"rojo":
			bg = RED
			fg = Color.WHITE
			border = RED.darkened(0.2)
		"oscuro":
			bg = BLUE_SOFT
			fg = BLUE_DARK
			border = Color("cfe0f8")
		"oscuro_plano":
			bg = Color("eaf2fd")
			fg = BLUE_DARK
		"fantasma":
			bg = Color(1, 1, 1, 0)
			fg = BLUE_DARK
		_:
			bg = PAPER
			fg = NAVY
			border = LINE
	var radius := 18
	var normal := box(bg, radius, 18, kind in ["amarillo", "azul", "verde", "blanco", "claro"], border, 2 if border.a > 0.0 else 0)
	normal.border_width_bottom = 4 if border.a > 0.0 else 0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.08) if kind != "fantasma" else Color(BLUE, 0.08)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.08) if kind != "fantasma" else Color(BLUE, 0.14)
	pressed.border_width_bottom = 2 if border.a > 0.0 else 0
	pressed.content_margin_top += 2
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(bg, 0.45) if kind != "blanco" else SOFT
	disabled.shadow_size = 0
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color",
			"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_focus_color"]:
		b.add_theme_color_override(state, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.5) if kind != "blanco" else FAINT)
	b.add_theme_color_override("icon_disabled_color", Color(fg, 0.5) if kind != "blanco" else FAINT)


## Botón de pestaña: blanco suave; seleccionado, azul (o amarillo en la Oficina).
static func style_tab(b: Button, selected_bg: Color = BLUE, selected_fg: Color = Color.WHITE, bg: Color = SOFT, fg: Color = INK) -> void:
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font(800))
	var normal := box(bg, 18, 16)
	var hover := box(bg.darkened(0.04) if bg.v > 0.5 else bg.lightened(0.08), 18, 16)
	var on := box(selected_bg, 18, 16, true)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", on)
	b.add_theme_stylebox_override("hover_pressed", on)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "icon_normal_color", "icon_hover_color"]:
		b.add_theme_color_override(state, fg)
	for state in ["font_pressed_color", "font_hover_pressed_color", "icon_pressed_color", "icon_hover_pressed_color"]:
		b.add_theme_color_override(state, selected_fg)


## Píldora blanca con icono y texto (los contadores de arriba de la pantalla).
static func pill(icon_name: String, icon_color: Color, text: String, font_size: int = 30) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", box(PAPER, 30, 22, true, LINE, 2))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(row)
	if icon_name != "":
		row.add_child(icon_rect(icon_name, icon_color, font_size * 1.15))
	var l := label(text, font_size, NAVY, 800)
	l.name = "Text"
	row.add_child(l)
	return panel


## Barra de progreso redondeada.
static func bar(value: float, max_value: float, color: Color, width: float, height: float = 16.0, track: Color = Color("e6ecf5")) -> ProgressBar:
	var b := ProgressBar.new()
	b.max_value = max_value
	b.value = clampf(value, 0.0, max_value)
	b.show_percentage = false
	b.custom_minimum_size = Vector2(width, height)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("background", box(track, int(height / 2.0), 0))
	b.add_theme_stylebox_override("fill", box(color, int(height / 2.0), 0))
	return b


## Barra por segmentos (como «Alquiler ■■■□□□» de la maqueta).
static func segments(level: int, total: int, color: Color, seg_width: float = 26.0, height: float = 14.0) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in total:
		var seg := Panel.new()
		seg.custom_minimum_size = Vector2(seg_width, height)
		seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seg.add_theme_stylebox_override("panel", box(color if i < level else Color("e6ebf2"), int(height / 2.0), 0))
		row.add_child(seg)
	return row


## Etiqueta tipo chip (icono opcional + texto) sobre un fondo suave.
static func chip(text: String, color: Color, icon_name: String = "", font_size: int = 20, bg: Color = Color(0, 0, 0, 0)) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := box(bg if bg.a > 0.0 else Color(color, 0.14), 16, int(font_size * 0.6))
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	if icon_name != "":
		row.add_child(icon_rect(icon_name, color, font_size * 1.1))
	row.add_child(label(text, font_size, color.darkened(0.15) if color.v > 0.8 else color, 800))
	return panel


## Rellena el tema global del juego (se llama una vez al arrancar).
static func fill_theme(theme: Theme) -> void:
	theme.default_font = font(700)
	theme.default_font_size = 26
	ThemeDB.fallback_font = font(700)
	theme.set_color("font_color", "Label", NAVY)
	# Botones: blancos y redondeados.
	var probe := Button.new()
	style_button(probe, "blanco")
	for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		theme.set_stylebox(s, "Button", probe.get_theme_stylebox(s))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color",
			"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color"]:
		theme.set_color(c, "Button", probe.get_theme_color(c))
	probe.free()
	theme.set_stylebox("panel", "PanelContainer", card())
	theme.set_stylebox("panel", "Panel", card())
	theme.set_stylebox("panel", "TooltipPanel", box(NAVY, 12, 14))
	theme.set_color("font_color", "TooltipLabel", Color.WHITE)
	# Interruptores amarillos como los del planificador de la maqueta.
	theme.set_icon("checked", "CheckButton", icon("toggle_on"))
	theme.set_icon("unchecked", "CheckButton", icon("toggle_off"))
	theme.set_icon("checked_disabled", "CheckButton", icon("toggle_on"))
	theme.set_icon("unchecked_disabled", "CheckButton", icon("toggle_off"))
	for s in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		theme.set_stylebox(s, "CheckButton", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		theme.set_color(c, "CheckButton", NAVY)
	theme.set_stylebox("background", "ProgressBar", box(Color("e6ecf5"), 8, 0))
	theme.set_stylebox("fill", "ProgressBar", box(BLUE, 8, 0))
	# Listas desplegables y menús.
	theme.set_stylebox("panel", "PopupMenu", box(PAPER, 16, 10, true, LINE, 2))
	theme.set_stylebox("hover", "PopupMenu", box(SOFT, 10, 10))
	theme.set_color("font_color", "PopupMenu", NAVY)
	theme.set_color("font_hover_color", "PopupMenu", BLUE_DARK)
	# Barras de desplazamiento finas.
	theme.set_stylebox("scroll", "VScrollBar", box(Color(0, 0, 0, 0.06), 6, 0))
	theme.set_stylebox("grabber", "VScrollBar", box(Color(0.3, 0.38, 0.5, 0.45), 6, 0))
	theme.set_stylebox("grabber_highlight", "VScrollBar", box(Color(0.3, 0.38, 0.5, 0.6), 6, 0))
	theme.set_stylebox("grabber_pressed", "VScrollBar", box(Color(0.3, 0.38, 0.5, 0.75), 6, 0))
	theme.set_stylebox("normal", "LineEdit", box(SOFT, 14, 16, false, LINE, 2))
	theme.set_color("font_color", "LineEdit", NAVY)
