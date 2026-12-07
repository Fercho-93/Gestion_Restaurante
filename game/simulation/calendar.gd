class_name Calendar
extends RefCounted
## Calendario del juego: la partida empieza un lunes 1 de septiembre (inicio del curso)
## y cada día de juego es un día de verdad. Lógica pura y estática.
## Los días se cuentan desde 0 (el primer día de la partida es el día 0).

const WEEKDAYS := ["lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo"]
const WEEKDAYS_SHORT := ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"]
const MONTHS := ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
	"agosto", "septiembre", "octubre", "noviembre", "diciembre"]
const MONTH_DAYS := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
## Mes en que empieza la partida (1-12).
const START_MONTH := 9


## 0 = lunes ... 6 = domingo.
static func weekday(day_index: int) -> int:
	return posmod(day_index, 7)


static func is_weekend(day_index: int) -> bool:
	return weekday(day_index) >= 5


## [mes (1-12), día del mes (1-31)].
static func month_day(day_index: int) -> Array:
	var month := START_MONTH
	var left := posmod(day_index, 365)
	while left >= MONTH_DAYS[month - 1]:
		left -= MONTH_DAYS[month - 1]
		month = month % 12 + 1
	return [month, left + 1]


static func month(day_index: int) -> int:
	return month_day(day_index)[0]


## "Lun 1 sep"
static func short_text(day_index: int) -> String:
	var md := month_day(day_index)
	return "%s %d %s" % [WEEKDAYS_SHORT[weekday(day_index)], md[1], MONTHS[md[0] - 1].substr(0, 3)]


## "lunes 1 de septiembre"
static func long_text(day_index: int) -> String:
	var md := month_day(day_index)
	return "%s %d de %s" % [WEEKDAYS[weekday(day_index)], md[1], MONTHS[md[0] - 1]]
