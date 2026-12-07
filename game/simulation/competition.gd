class_name Competition
extends RefCounted
## Los restaurantes rivales del barrio. La gente que sale a comer se reparte entre ellos y
## tú según lo bien valorado que esté cada sitio, lo que cuesta y a quién se dirige.
## Lógica pura: no dibuja nada.
##
## Cada rival (de barrios.json): { nombre, tipo, precio, nota, publico: [perfiles], tamano }
##   precio: respecto a lo normal del barrio (0.8 = un 20 % más barato).
##   nota: estrellas de 1 a 5. tamano: lo grande que es (1 = como un local normal).
##   publico: perfiles a los que se dirige; al resto les atrae mucho menos.

## Lo que atrae un rival a quien no es su público.
const OFF_TARGET := 0.3
## Con un solo rival igual que tú te llevas la mitad de la gente: eso es la afluencia
## "normal" del barrio (grupos_por_hora). Sin rivales vendría más gente, hasta este tope.
const CAPTURE := 2.0
const MAX_FACTOR := 1.8

var rivals: Array = []
## perfil_id -> sensibilidad al precio.
var _sensitivity: Dictionary = {}


func _init(rival_data: Array, profiles: Dictionary) -> void:
	rivals = rival_data
	for profile_id in profiles:
		_sensitivity[profile_id] = float(profiles[profile_id].get("sensibilidad_precio", 1.0))


## Lo que atrae un sitio con estas estrellas y este precio a alguien así de sensible al precio.
static func appeal(stars: float, price_ratio: float, sensitivity: float) -> float:
	var price := clampf(1.0 - sensitivity * (price_ratio - 1.0) * 1.5, 0.1, 1.6)
	return pow(maxf(stars, 1.0) / 3.0, 1.5) * price


## Parte de la gente de este perfil que elige tu restaurante (0-1).
func share(profile_id: String, our_stars: float, our_price_ratio: float) -> float:
	var s: float = _sensitivity.get(profile_id, 1.0)
	var us := appeal(our_stars, our_price_ratio, s)
	return us / (us + pressure(profile_id, s))


## Lo que atraen los rivales en conjunto a la gente de este perfil.
func pressure(profile_id: String, sensitivity: float) -> float:
	var total := 0.0
	for r in rivals:
		var fit := 1.0 if (r.get("publico", []) as Array).has(profile_id) else OFF_TARGET
		total += appeal(float(r["nota"]), float(r["precio"]), sensitivity) * fit * float(r.get("tamano", 1.0))
	return total


## Cómo afecta la competencia a una clientela con esta mezcla de perfiles (perfil -> peso):
##   rate: por cuánto se multiplica la gente que llega.
##   accept: perfil -> probabilidad (0-1) de que un grupo de ese perfil venga de verdad
##           (para que lleguen más de quienes te prefieren). rate ya lo compensa.
##   share: parte media de la clientela que te llevas.
func plan(weights: Dictionary, our_stars: float, our_price_ratio: float) -> Dictionary:
	var total_w := 0.0
	var avg_share := 0.0
	var best := 0.0
	var shares := {}
	for p in weights:
		var w := float(weights[p])
		var sh := share(p, our_stars, our_price_ratio)
		shares[p] = sh
		total_w += w
		avg_share += w * sh
		best = maxf(best, sh)
	if total_w <= 0.0 or best <= 0.0:
		return { "rate": 1.0, "accept": {}, "share": 1.0 }
	avg_share /= total_w
	var accept := {}
	var avg_accept := 0.0
	for p in shares:
		accept[p] = shares[p] / best
		avg_accept += float(weights[p]) / total_w * accept[p]
	var factor := minf(CAPTURE * avg_share, MAX_FACTOR)
	return { "rate": factor / maxf(avg_accept, 0.05), "accept": accept, "share": avg_share, "factor": factor }


## Rivales que se dirigen a este perfil.
func rivals_for(profile_id: String) -> Array:
	return rivals.filter(func(r): return (r.get("publico", []) as Array).has(profile_id))
