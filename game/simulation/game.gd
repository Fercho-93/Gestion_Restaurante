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


## Paso 1: se elige barrio y se pasa a elegir el local.
func choose_barrio(barrio_id: String) -> void:
	pending_barrio = barrio_id
	get_tree().change_scene_to_file(LOCAL_SCENE)


## Empieza una partida nueva en el barrio elegido (y con el local comprado, si lo hay)
## y abre el restaurante.
func start(barrio_id: String, local_id: String = "") -> void:
	clock = SimClock.new(1, 11, 30)
	_sim = RestaurantSim.new(GameData.sim_data(barrio_id, local_id), clock.total_minutes)
	if _sim.staff.is_empty():
		# Sin personal, el gestor empieza encargándose de todo (puede dejarlo cuando quiera).
		_sim.set_manager_covering("todo")
	get_tree().change_scene_to_file(MAIN_SCENE)


## En el navegador, el primer toque pone el juego a pantalla completa (el navegador solo
## lo permite como respuesta a un toque). Si instalas la web como app, ya va a pantalla
## completa y esto no hace nada.
func _input(event: InputEvent) -> void:
	if _fullscreen_tried or not OS.has_feature("web"):
		return
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_fullscreen_tried = true
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


var _fullscreen_tried := false


func _ready() -> void:
	# La estética del juego (fuente, botones, tarjetas) para todas las pantallas.
	var theme := ThemeDB.get_project_theme()
	if theme != null:
		UiStyle.fill_theme(theme)


func _process(delta: float) -> void:
	if _sim == null:
		return
	var pending := clock.advance(delta)
	while pending > 0.0:
		var step := minf(pending, MAX_STEP)
		_sim.update(step)
		pending -= step
