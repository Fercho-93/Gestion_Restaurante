extends Node
## Autoload "Game": el reloj y la simulación del restaurante en marcha.
## Las escenas leen Game.sim y escuchan las señales de Game.clock y Game.sim.
## La partida empieza al elegir barrio (Game.start).

## Paso máximo de simulación en minutos de juego (para que x4 sea igual de preciso).
const MAX_STEP := 0.25
const MAIN_SCENE := "res://scenes/main/main.tscn"
const LOCAL_SCENE := "res://scenes/start/local_select.tscn"
## Barrio si se abre el restaurante directamente sin pasar por la pantalla de inicio.
const DEFAULT_BARRIO := "alternativo"

var clock := SimClock.new(1, 11, 30)
var sim: RestaurantSim:
	get:
		if _sim == null:
			_sim = RestaurantSim.new(GameData.sim_data(DEFAULT_BARRIO), clock.total_minutes)
		return _sim
var _sim: RestaurantSim
## Barrio elegido en la portada, a la espera de elegir local.
var pending_barrio := ""
## Al rehacer la escena tras una obra: volver al modo construcción en esta pestaña.
var resume_build: Dictionary = {}


## Paso 1: se elige barrio y se pasa a elegir el local.
func choose_barrio(barrio_id: String) -> void:
	pending_barrio = barrio_id
	get_tree().change_scene_to_file(LOCAL_SCENE)


## Empieza una partida nueva en el barrio elegido (y con el local comprado, si lo hay)
## y abre el restaurante.
func start(barrio_id: String, local_id: String = "") -> void:
	clock = SimClock.new(1, 11, 30)
	_sim = RestaurantSim.new(GameData.sim_data(barrio_id, local_id), clock.total_minutes)
	if _sim.layout.open_plan and _sim.layout.rooms.is_empty():
		# Local recién comprado y diáfano: se empieza en Construir, dibujando las habitaciones.
		resume_build = { "tab": "habitaciones", "message": "Tu local está vacío. Elige una habitación y arrástrala por el suelo: salen el suelo y las paredes. Los muebles, luego en Decorar." }
	if _sim.staff.is_empty():
		# Sin personal, el gestor empieza encargándose de todo (puede dejarlo cuando quiera).
		_sim.set_manager_covering("todo")
	get_tree().change_scene_to_file(MAIN_SCENE)


## ¿Hay una partida en marcha?
func has_game() -> bool:
	return _sim != null


## Menú de pruebas: adelanta la partida unos minutos de juego de golpe, simulándolos
## igual que si pasaran a velocidad normal (mismos pasos, mismas señales).
func fast_forward(game_minutes: float) -> void:
	if _sim == null:
		return
	var pending := game_minutes
	while pending > 0.0:
		var step := minf(pending, MAX_STEP)
		clock.skip(step)
		_sim.update(step)
		pending -= step


## Menú de pruebas: adelanta hasta la próxima vez que el reloj marque esa hora (0-24, con
## decimales: 13.25 = 13:15).
func fast_forward_to(hour: float) -> void:
	var now := fposmod(clock.total_minutes, SimClock.MINUTES_PER_DAY)
	var target := hour * 60.0
	var wait := fposmod(target - now, SimClock.MINUTES_PER_DAY)
	fast_forward(wait if wait > 0.0 else float(SimClock.MINUTES_PER_DAY))


## Menú de pruebas: empieza una partida preparada para probar algo concreto.
## "montado": restaurante ya montado, con personal y carta (el de siempre, sin comprar local);
## "vacio": local recién comprado, para construir; "comida" y "cena": el montado, ya en hora
## punta; "quiebra": el montado, casi sin dinero.
func start_scenario(scenario: String) -> void:
	var barrio_id: String = _sim.barrio.get("id", DEFAULT_BARRIO) if _sim != null else DEFAULT_BARRIO
	if scenario == "vacio":
		start(barrio_id, GameData.locales.keys()[0])
		return
	start(barrio_id)
	match scenario:
		"comida":
			fast_forward_to(14.5)
		"cena":
			fast_forward_to(21.5)
		"quiebra":
			DebugActions.set_money(_sim, 150.0)


## En el navegador, el primer toque pone el juego a pantalla completa (el navegador solo
## lo permite como respuesta a un toque). Si instalas la web como app, ya va a pantalla
## completa y esto no hace nada.
func _input(event: InputEvent) -> void:
	if _fullscreen_tried or not OS.has_feature("web"):
		return
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_fullscreen_tried = true
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		# En pantalla completa, Android deja bloquear la orientación en horizontal.
		get_tree().create_timer(0.4).timeout.connect(func():
			JavaScriptBridge.eval("try { screen.orientation.lock('landscape').catch(function(){}); } catch (e) {}"))


var _fullscreen_tried := false
var _rotate_layer: CanvasLayer


## Aviso a pantalla completa, en cualquier pantalla (portada incluida), mientras el móvil
## esté en vertical: el juego solo se juega en horizontal.
func _build_rotate_overlay() -> void:
	_rotate_layer = CanvasLayer.new()
	_rotate_layer.layer = 100
	_rotate_layer.visible = false
	add_child(_rotate_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.CREAM, 0, 0))
	_rotate_layer.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 30)
	panel.add_child(box)
	var icon := UiStyle.icon_rect("rotate", UiStyle.BLUE, 220)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var text := UiStyle.label("Gira el móvil\npara jugar en horizontal", 72, UiStyle.NAVY, 900, true)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.custom_minimum_size = Vector2(900, 0)
	text.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(text)


func _ready() -> void:
	_build_rotate_overlay()
	# La estética del juego (fuente, botones, tarjetas) para todas las pantallas.
	var theme := ThemeDB.get_project_theme()
	if theme != null:
		UiStyle.fill_theme(theme)


func _process(delta: float) -> void:
	var window := get_viewport().get_visible_rect().size
	_rotate_layer.visible = window.x < window.y
	if _sim == null:
		return
	var pending := clock.advance(delta)
	while pending > 0.0:
		var step := minf(pending, MAX_STEP)
		_sim.update(step)
		pending -= step
