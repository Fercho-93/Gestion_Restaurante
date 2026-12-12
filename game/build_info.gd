class_name BuildInfo
extends RefCounted
## Qué versión del juego es esta. La publicación automática (GitHub Actions) reescribe este
## archivo antes de exportar; el que está en el repositorio es el de Godot en local.

## "estable" (rama main, la web principal), "prueba" (cualquier otra rama) o "local" (Godot).
const CHANNEL := "local"
const BRANCH := ""
const COMMIT := ""
const DATE := ""


## La versión estable no enseña herramientas de prueba.
static func is_stable() -> bool:
	return CHANNEL == "estable"


## Texto corto para la esquina de la pantalla, p. ej. «prueba · guardar-partida · a3f9c21».
static func short_text() -> String:
	var parts: Array[String] = [CHANNEL]
	if BRANCH != "" and BRANCH != "main":
		parts.append(BRANCH)
	if COMMIT != "":
		parts.append(COMMIT)
	if DATE != "":
		parts.append(DATE)
	return " · ".join(parts)
