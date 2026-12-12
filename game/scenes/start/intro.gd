class_name Intro
extends Control
## Lo primero al abrir el juego: el logotipo de Gastrópolis sobre la ciudad. Pasa solo al
## menú principal en unos segundos; un toque lo salta.

const MENU_SCENE := "res://scenes/start/main_menu.tscn"
## Segundos que se queda el logotipo entero antes de pasar al menú.
const HOLD := 1.4

var _leaving := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	StartScreen.add_backdrop(self)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -60
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var logo := GameLogo.new(1.3)
	center.add_child(logo)
	var hint := UiStyle.label("Toca para empezar", 24, UiStyle.MUTED, 700)
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.offset_left = -300
	hint.offset_right = 300
	hint.offset_top = -120
	hint.offset_bottom = -80
	hint.modulate.a = 0.0
	add_child(hint)
	var t := logo.play_intro(0.25)
	t.tween_property(hint, "modulate:a", 1.0, 0.3)
	t.tween_interval(HOLD)
	t.tween_callback(_leave)


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		_leave()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_leave()


## Funde a blanco y pasa al menú principal.
func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var t := create_tween()
	t.tween_property(veil, "color:a", 1.0, 0.25)
	t.tween_callback(func(): get_tree().change_scene_to_file(MENU_SCENE))
