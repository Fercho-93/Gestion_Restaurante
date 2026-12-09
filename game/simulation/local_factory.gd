class_name LocalFactory
extends RefCounted
## Genera el plano de un local comprado: un espacio diáfano, sin cocina, despensa ni despacho.
## El jugador decide dónde va cada cosa construyendo habitaciones. Solo vienen hechas la puerta
## a la calle (con la recepción) y la cola de fuera; los puestos del personal se buscan solos.

## El local mide `comedor_w + BACK_WIDTH` de ancho: lo que antes era la columna de la cocina,
## el almacén y el despacho ahora es espacio libre.
const BACK_WIDTH := 4
const MIN_HEIGHT := 8


static func build(comedor_w: int, alto: int) -> Dictionary:
	var h := maxi(alto, MIN_HEIGHT)
	var w := comedor_w + BACK_WIDTH
	var queue: Array = []
	for i in 6:
		queue.append([-1, h - 2 - i])
	return {
		"diafano": true,
		"tamano": [w, h],
		"ambiente": 50,
		"limpieza": 70,
		"zonas": [
			{ "nombre": "Comedor", "rect": [0, 0, w, h], "color": "e9c79a", "construible": true },
		],
		"recepcion": [0, h - 2],
		"aparicion": [-2, h - 1],
		"cola": queue,
	}
