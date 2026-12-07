class_name Schedule
extends RefCounted
## Planificador semanal: qué días abre el restaurante y de qué hora a qué hora (hora de
## apertura y última hora a la que entra gente). Lógica pura.

## Horas entre las que se puede elegir.
const MIN_OPEN := 8
const MAX_OPEN := 20
const MAX_LAST_ENTRY := 24

## Un elemento por día de la semana (0 = lunes): { abierto: bool, desde: int, hasta: int }
var days: Array[Dictionary] = []


func _init(from_hour: int = 12, last_entry: int = 23) -> void:
	for i in 7:
		days.append({ "abierto": true, "desde": from_hour, "hasta": last_entry })


func day(weekday: int) -> Dictionary:
	return days[posmod(weekday, 7)]


func is_open(weekday: int) -> bool:
	return day(weekday)["abierto"]


## Cambia un día. Mantiene las horas dentro de lo permitido y la entrada después de abrir.
func set_day(weekday: int, open: bool, from_hour: int, last_entry: int) -> void:
	var d := day(weekday)
	var from := clampi(from_hour, MIN_OPEN, MAX_OPEN)
	d["abierto"] = open
	d["desde"] = from
	d["hasta"] = clampi(last_entry, from + 1, MAX_LAST_ENTRY)


## Cambia solo la hora de abrir (la de cierre se ajusta si hace falta).
func shift_open(weekday: int, delta: int) -> void:
	var d := day(weekday)
	set_day(weekday, d["abierto"], int(d["desde"]) + delta, int(d["hasta"]))


## Cambia solo la última hora de entrada.
func shift_close(weekday: int, delta: int) -> void:
	var d := day(weekday)
	set_day(weekday, d["abierto"], int(d["desde"]), int(d["hasta"]) + delta)


func toggle(weekday: int) -> void:
	var d := day(weekday)
	d["abierto"] = not d["abierto"]


## Copia el horario de un día a toda la semana.
func copy_to_all(weekday: int) -> void:
	var d := day(weekday)
	for i in 7:
		days[i] = d.duplicate()


## Última hora de entrada de todos los días abiertos (para quien solo quiere alargar o acortar).
func set_all_last_entry(last_entry: int) -> void:
	for i in 7:
		var d: Dictionary = days[i]
		d["hasta"] = clampi(last_entry, int(d["desde"]) + 1, MAX_LAST_ENTRY)


## Horas a la semana con el local abierto a la entrada de clientes.
func weekly_hours() -> int:
	var total := 0
	for d in days:
		if d["abierto"]:
			total += int(d["hasta"]) - int(d["desde"])
	return total


func open_days() -> int:
	return days.filter(func(d: Dictionary): return d["abierto"]).size()


## "12:00 – 23:00" o "Cerrado".
func describe(weekday: int) -> String:
	var d := day(weekday)
	if not d["abierto"]:
		return "Cerrado"
	return "%02d:00 – %02d:00" % [d["desde"], int(d["hasta"]) % 24 if d["hasta"] < 24 else 24]
