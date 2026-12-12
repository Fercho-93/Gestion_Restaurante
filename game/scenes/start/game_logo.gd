class_name GameLogo
extends VBoxContainer
## El logotipo del juego: la campana de servir en un círculo amarillo, «Gastrópolis» en
## grande y el lema debajo. Lo usan la intro y el menú principal.

const TITLE := "Gastrópolis"
const TAGLINE := "Tu restaurante, tu barrio"

var badge: Control
var title: Label
var tagline: Label


func _init(scale_factor: float = 1.0) -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", int(10 * scale_factor))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge = UiStyle.icon_badge("cloche", UiStyle.YELLOW, UiStyle.YELLOW_INK, 150.0 * scale_factor)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.resized.connect(func(): badge.pivot_offset = badge.size / 2.0)
	add_child(badge)
	title = UiStyle.label(TITLE, int(128 * scale_factor), UiStyle.NAVY, 900)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_constant_override("outline_size", int(18 * scale_factor))
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	title.resized.connect(func(): title.pivot_offset = title.size / 2.0)
	add_child(title)
	tagline = UiStyle.label(TAGLINE, int(34 * scale_factor), UiStyle.BLUE_DARK, 800)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(tagline)


## Entrada animada: la campana cae con rebote, el título crece y el lema aparece.
## Devuelve el tween por si se quiere esperar a que acabe.
func play_intro(delay: float = 0.0) -> Tween:
	badge.scale = Vector2.ZERO
	title.modulate.a = 0.0
	title.scale = Vector2.ONE * 0.8
	tagline.modulate.a = 0.0
	var t := create_tween()
	t.tween_interval(delay)
	t.tween_property(badge, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(badge, "rotation", 0.0, 0.55).from(-0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(title, "modulate:a", 1.0, 0.35)
	t.parallel().tween_property(title, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(tagline, "modulate:a", 1.0, 0.4)
	return t
