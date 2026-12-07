class_name Demand
extends RefCounted
## Cuántos clientes llegan y cómo son. La afluencia cambia con la hora, el día de la
## semana (comidas y cenas por separado) y el mes.

## Hasta esta hora se cuenta como comida; desde ella, cena.
const DINNER_FROM := 17

## Hora (0-23) -> grupos que llegan por hora con reputación media.
var groups_per_hour: Dictionary = {}
## [[tamaño, peso], ...]
var size_weights: Array = []
## Multiplicador por día de la semana (0 = lunes) para comidas y para cenas.
var lunch_by_weekday: Array = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
var dinner_by_weekday: Array = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
## Multiplicador por mes (0 = enero).
var by_month: Array = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]


func _init(d: Dictionary) -> void:
	for h in d["grupos_por_hora"]:
		groups_per_hour[int(h)] = float(d["grupos_por_hora"][h])
	size_weights = d["tamano_grupo"]
	var week: Dictionary = d.get("semana", {})
	if week.has("comida"):
		lunch_by_weekday = week["comida"]
	if week.has("cena"):
		dinner_by_weekday = week["cena"]
	if d.has("meses"):
		by_month = d["meses"]


## Lo que se anima la calle este día a esta hora respecto a lo normal.
func calendar_factor(day_index: int, hour: int) -> float:
	var week: Array = lunch_by_weekday if hour < DINNER_FROM else dinner_by_weekday
	return float(week[Calendar.weekday(day_index)]) * float(by_month[Calendar.month(day_index) - 1])


## Grupos que llegarían en un día entero con reputación media (para previsiones).
## Con `from_hour` y `to_hour`, solo los que llegan entre esas horas (la última, excluida).
func day_total(day_index: int, from_hour: int = 0, to_hour: int = 24) -> float:
	var total := 0.0
	for h in groups_per_hour:
		if h >= from_hour and h < to_hour:
			total += groups_per_hour[h] * calendar_factor(day_index, h)
	return total


## Grupos que llegan en un paso de `minutes` minutos (pasos cortos: 0 o 1).
func arrivals(hour: int, minutes: float, multiplier: float, rng: RandomNumberGenerator) -> int:
	var expected: float = groups_per_hour.get(hour, 0.0) / 60.0 * minutes * multiplier
	return 1 if rng.randf() < expected else 0


func random_size(rng: RandomNumberGenerator) -> int:
	var total := 0.0
	for entry in size_weights:
		total += float(entry[1])
	var roll := rng.randf() * total
	for entry in size_weights:
		roll -= float(entry[1])
		if roll <= 0.0:
			return int(entry[0])
	return int(size_weights[-1][0])
