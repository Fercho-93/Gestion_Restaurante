# CLAUDE.md — Reglas del proyecto

Juego de gestión de restaurantes para móvil (en horizontal), hecho con **Godot 4.5**
(GDScript, renderizador *GL Compatibility*). Se juega en el navegador gracias a GitHub
Pages: https://fercho-93.github.io/Gestion_Restaurante/

**Idioma:** todo en **español de España**: textos del juego, comentarios, documentación,
mensajes de commit, issues y pull requests. Los identificadores de código (funciones,
variables de motor) pueden ir en inglés; los datos del juego (`nombre`, `rol`...) ya están
en español y se siguen así.

## Equipo y responsabilidades

| Rol | Quién | Qué hace |
|---|---|---|
| Dirección, diseño, producción y QA | El dueño del repo | Decide qué se hace y su prioridad, prueba en el móvil y aprueba |
| Programación, arte técnico y documentación | Claude | Diseña la solución, la programa, la prueba y la documenta |

Claude propone; el dueño decide. Si una petición choca con el diseño ya acordado
(`docs/GDD.md`, `docs/MOBILIARIO.md`), se avisa antes de cambiarlo.

## Flujo de trabajo

1. **Tarea → Issue.** Cada petición es un issue de GitHub con su **área**, su **tipo** y,
   si toca, su **hito**. Si llega una petición por chat sin issue, se trabaja igual, pero
   se resume en el PR qué se pidió y por qué.
2. **Rama.** Nunca se trabaja directamente sobre `main`: `main` debe ser **siempre
   jugable**, porque cada push a `main` se publica en la web. Una rama por tarea (o por
   grupo pequeño de tareas relacionadas).
3. **Pruebas.** Antes de subir: se ejecutan las pruebas (ver abajo) y se añaden pruebas
   nuevas para la lógica nueva. Un cambio visual se comprueba con capturas.
4. **Pull Request** contra `main`, con la plantilla de `.github/pull_request_template.md`:
   qué cambia para el jugador, cómo probarlo en el móvil, capturas, issues que cierra
   (`Cierra #N`). Las pruebas se ejecutan solas en el PR.
5. **Aprobación.** El dueño lo prueba y fusiona. Al fusionar, se publica en la web.
6. **Hito cerrado.** Cuando se terminan los issues de un hito: etiqueta de versión
   (`v0.N`), entrada en `CHANGELOG.md` y partida de prueba completa en el móvil.

## Organización de GitHub

- **Etiquetas de área** (`área: …`): clientes, personal, cocina, economía, construcción,
  barrio, gestor, gráficos, interfaz, técnico.
- **Etiquetas de tipo** (`tipo: …`): función, error, equilibrio, arte, deuda técnica,
  documentación.
- **Prioridad** (`prioridad: …`): alta, media, baja.
- **Hitos** = los hitos de la hoja de ruta del GDD (apartado 9).
- **Plantillas de issue** en `.github/ISSUE_TEMPLATE/`: función nueva, error, ajuste de
  equilibrio.

## Comandos

```bash
# Pruebas (desde la raíz del repo). Deben pasar siempre antes de un push.
godot --headless --path game -s res://tests/run_tests.gd

# Primera vez en una máquina nueva: importar el proyecto
godot --headless --path game --import
```

Si `godot` no está instalado (sesiones en la nube), se descarga el binario de Linux de
`https://github.com/godotengine/godot/releases/download/4.5-stable/Godot_v4.5-stable_linux.x86_64.zip`,
igual que hace `.github/workflows/pages.yml`.

## Estructura del código

```
game/
  simulation/  lógica pura, sin gráficos (reloj, clientes, personal, cocina, economía...)
  data/        contenido en JSON (recetas, ingredientes, muebles, barrios, perfiles...)
  scenes/      escenas visuales: inicio, mundo 3D, personajes, modo construcción
  ui/          interfaz: HUD, ordenador del despacho, panel de construcción, diálogos
  tests/       pruebas automáticas (run_tests.gd)
docs/
  GDD.md         documento de diseño: la "biblia" del juego
  MOBILIARIO.md  diseño detallado de muebles, colecciones y ambiente
```

### Áreas del juego y dónde viven

| Área | Código principal | Datos | Diseño |
|---|---|---|---|
| Clientes (IA) | `simulation/restaurant_sim.gd`, `population.gd`, `neighbor.gd`, `person_sheet.gd`, `satisfaction.gd` | `perfiles.json`, `rasgos.json`, `demand.json` | GDD 5.1.1, 5.7 |
| Personal (IA) | `simulation/staff_member.gd`, `schedule.gd`, `restaurant_sim.gd` | — | GDD 5.4 |
| Cocina e inventario | `simulation/inventory.gd`, `recipe_costing.gd`, `restaurant_sim.gd` | `recipes.json`, `ingredients.json` | GDD 5.5, 5.6 |
| Economía y finanzas | `simulation/restaurant_sim.gd`, `ui/day_report.gd` | `restaurant_start.json`, `locales.json` | GDD 5.9 |
| Construcción y mobiliario | `simulation/restaurant_layout.gd`, `local_expansion.gd`, `scenes/build/`, `ui/build_panel.gd` | `muebles.json`, `colecciones.json`, `habitaciones.json`, `suelos.json`, `paredes.json` | GDD 5.3, MOBILIARIO.md |
| Barrio | `simulation/population.gd`, `restaurant_sim.gd` | `barrios.json` | GDD 5.1 |
| Gestor (avatar) | `simulation/manager.gd`, `mover.gd` | — | GDD 2, 5.4.1 |
| Gráficos y cámara | `scenes/world3d/`, `scenes/characters/` | — | GDD 6 |
| Interfaz | `ui/` | `ui/theme/` | GDD 7 |

## Reglas de arquitectura

1. **La simulación no conoce la parte visual.** Nada en `simulation/` usa nodos de
   escena ni interfaz. Las escenas leen el estado y escuchan señales.
2. **Todo el contenido es dato.** Recetas, muebles, perfiles, precios y parámetros de
   equilibrio van en `game/data/*.json`, no escritos a mano en el código. Si se añade un
   número "de diseño" (paciencia, precios, probabilidades), mejor en un JSON.
3. **La simulación se prueba sin pantalla.** Toda lógica nueva lleva su prueba en
   `game/tests/`.
4. **Archivos pequeños y con un solo tema.** `restaurant_sim.gd` (~2.900 líneas) y
   `restaurant_layout.gd` (~1.400) ya son demasiado grandes: un sistema nuevo va en su
   propio archivo (por ejemplo `simulation/customers.gd`), no se añade a ellos. Cuando se
   toque mucho una parte suya, se aprovecha para extraerla, sin cambiar el comportamiento.
5. **Pensado para el móvil.** Pantalla horizontal, controles táctiles (un dedo, pellizco,
   dos dedos para girar), rendimiento de navegador móvil (*GL Compatibility*, poca
   geometría).

## Estilo de código

- GDScript con tipos (`var x: int`, `-> void`), tabuladores, `class_name` en las clases.
- Comentarios de documentación con `##` en español, explicando el **porqué**.
- Constantes en MAYÚSCULAS; diccionarios de catálogo como `id -> [nombre, descripción]`.

## Commits y documentación

- Mensaje de commit en español, del tipo **`Área: qué cambia para el jugador`**
  (p. ej. `Mobiliario: ambiente por mesa, comodidad y colecciones`).
- Al terminar una función: actualizar `docs/GDD.md` → apartado **10. Estado actual**, y
  el documento de diseño del área si cambian reglas o fórmulas.
- Al cerrar un hito: entrada en `CHANGELOG.md`.
- El `README.md` se actualiza si cambian los controles o la forma de jugar.
