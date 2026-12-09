class_name FurnitureModels
extends RefCounted
## Modelos 3D de los muebles del catálogo, hechos con piezas sencillas (como los
## personajes). Se usan en el local, en el "fantasma" del modo construcción y en las
## miniaturas del catálogo. El modelo se construye con el mueble en su celda (0, 0) y
## sin girar; el nodo raíz se gira según `rot`.

const WOOD := Color("c9955e")
const LIGHT_WOOD := Color("e2bc88")
const DARK_WOOD := Color("6e4628")
const CLOTH := Color("f4efe6")
const CUSHION := Color("e8d8c0")
const VELVET := Color("2f6b5e")
const BRASS := Color("c9a15a")
const IRON := Color("2f3236")
const POT := Color("c46a3c")
const CERAMIC := Color("f3efe7")
const LEAF := Color("5d9e4f")
const LEAF_DARK := Color("3f7d3f")
const LEAF_LIGHT := Color("8cc063")
const FLOWERS := [Color("f28b9b"), Color("ffd166"), Color("f4a6c6"), Color("ffffff"), Color("f4845f")]
const WARM_LIGHT := Color("ffd9a0")


## Nodo con el modelo del mueble `def` girado `rot` cuartos de vuelta. Con `ghost`, es
## semitransparente y sin luces (para colocarlo).
static func build(def: Dictionary, rot: int = 0, ghost: bool = false) -> Node3D:
	var root := Node3D.new()
	root.rotation.y = -rot * PI / 2.0
	match def.get("estilo", ""):
		"madera", "elegante":
			_table(root, def, ghost)
		"planta":
			_pot(root, Vector3.ZERO, 0.17, 0.3, CERAMIC, ghost)
			_bush(root, Vector3(0, 0.42, 0), 0.24, 7, ghost)
			_leaf_fan(root, Vector3(0, 0.32, 0), 6, 0.32, ghost)
		"ficus":
			# Árbol en jardinera de madera, con flores.
			_box(root, Vector3(0.7, 0.34, 0.7), Vector3(0, 0.17, 0), WOOD.darkened(0.1), ghost)
			_box(root, Vector3(0.76, 0.05, 0.76), Vector3(0, 0.355, 0), LIGHT_WOOD, ghost)
			_box(root, Vector3(0.62, 0.03, 0.62), Vector3(0, 0.37, 0), Color("6b4a30"), ghost)
			_flower_bed(root, Vector3(0, 0.4, 0), 0.28, 8, ghost)
			_cyl(root, 0.045, 0.06, 0.8, Vector3(0, 0.75, 0), DARK_WOOD, ghost)
			_cyl(root, 0.025, 0.03, 0.3, Vector3(0.1, 1.0, 0.0), DARK_WOOD, ghost).rotation.z = -0.6
			_canopy(root, Vector3(0, 1.3, 0), 0.42, ghost)
		"estanteria":
			var c := Vector3(0.5, 0, 0)
			_box(root, Vector3(1.9, 1.5, 0.42), c + Vector3(0, 0.75, 0), WOOD, ghost)
			for shelf in 3:
				var y := 0.35 + shelf * 0.45
				_box(root, Vector3(1.8, 0.04, 0.44), c + Vector3(0, y - 0.18, 0), DARK_WOOD, ghost)
				for i in 7:
					var colors := [Color("d1495b"), Color("edae49"), Color("00798c"), Color("30638e"), Color("66a182")]
					var h := 0.22 + float((i * 7 + shelf * 3) % 5) * 0.025
					_box(root, Vector3(0.11, h, 0.3), c + Vector3(-0.75 + i * 0.22, y - 0.16 + h / 2.0, 0.04), colors[(i + shelf) % colors.size()], ghost)
		"acuario":
			var c := Vector3(0.5, 0, 0)
			_box(root, Vector3(1.8, 0.5, 0.5), c + Vector3(0, 0.25, 0), DARK_WOOD, ghost)
			var glass := _box(root, Vector3(1.7, 0.6, 0.44), c + Vector3(0, 0.8, 0), Color(0.45, 0.75, 0.95, 0.45), true)
			if not ghost:
				var mat := glass.material_override as StandardMaterial3D
				mat.emission_enabled = true
				mat.emission = Color("3d8fd1")
				mat.emission_energy_multiplier = 0.4
			_box(root, Vector3(1.7, 0.06, 0.44), c + Vector3(0, 0.53, 0), Color("e8d8a8"), ghost)
			for i in 4:
				var fish := Vector3(-0.55 + i * 0.36, 0.72 + (i % 2) * 0.14, -0.05 + (i % 3) * 0.06)
				_box(root, Vector3(0.12, 0.07, 0.04), c + fish, [Color("ff8c42"), Color("ffd23f"), Color("ee4266")][i % 3], ghost)
			_box(root, Vector3(1.76, 0.05, 0.48), c + Vector3(0, 1.12, 0), Color("263238"), ghost)
		"lampara":
			_cyl(root, 0.16, 0.18, 0.04, Vector3(0, 0.02, 0), BRASS.darkened(0.2), ghost)
			_cyl(root, 0.02, 0.02, 1.3, Vector3(0, 0.67, 0), BRASS, ghost)
			_glow(_cyl(root, 0.13, 0.22, 0.28, Vector3(0, 1.4, 0), Color("fbe9c8"), ghost), ghost)
			_cyl(root, 0.135, 0.135, 0.02, Vector3(0, 1.54, 0), BRASS, ghost)
			if not ghost:
				_light(root, Vector3(0, 1.3, 0), 2.6, 0.9)
		"farolillo":
			# Mesita auxiliar redonda con un farol.
			_cyl(root, 0.24, 0.24, 0.04, Vector3(0, 0.5, 0), LIGHT_WOOD, ghost)
			_cyl(root, 0.03, 0.03, 0.48, Vector3(0, 0.25, 0), IRON, ghost)
			_cyl(root, 0.14, 0.16, 0.02, Vector3(0, 0.01, 0), IRON, ghost)
			_box(root, Vector3(0.16, 0.02, 0.16), Vector3(0, 0.53, 0), IRON, ghost)
			for c in [Vector3(-0.07, 0, -0.07), Vector3(0.07, 0, -0.07), Vector3(-0.07, 0, 0.07), Vector3(0.07, 0, 0.07)]:
				_box(root, Vector3(0.015, 0.2, 0.015), c + Vector3(0, 0.64, 0), IRON, ghost)
			_glow(_cyl(root, 0.035, 0.035, 0.08, Vector3(0, 0.6, 0), WARM_LIGHT, ghost), ghost)
			_cyl(root, 0.0, 0.11, 0.07, Vector3(0, 0.77, 0), IRON, ghost)
			if not ghost:
				_light(root, Vector3(0, 0.7, 0), 1.8, 0.6)
		"inodoro":
			var porcelain := Color("f4f6f7")
			_box(root, Vector3(0.4, 0.5, 0.2), Vector3(0, 0.25, -0.3), porcelain, ghost)
			_cyl(root, 0.2, 0.15, 0.3, Vector3(0, 0.2, -0.05), porcelain, ghost)
			_cyl(root, 0.22, 0.22, 0.04, Vector3(0, 0.37, -0.05), Color("dfe5e8"), ghost)
			_box(root, Vector3(0.1, 0.05, 0.05), Vector3(0, 0.53, -0.4), Color("b0bec5"), ghost)
		"lavabo":
			_box(root, Vector3(0.7, 0.55, 0.4), Vector3(0, 0.275, -0.25), Color("e9ecef"), ghost)
			_box(root, Vector3(0.6, 0.06, 0.34), Vector3(0, 0.58, -0.25), Color("fbfbfb"), ghost)
			_box(root, Vector3(0.05, 0.14, 0.05), Vector3(0, 0.68, -0.38), Color("b0bec5"), ghost)
			_box(root, Vector3(0.5, 0.45, 0.04), Vector3(0, 1.05, -0.46), Color(0.78, 0.9, 0.96, 0.9), true if ghost else false)
		"perchero":
			_cyl(root, 0.18, 0.2, 0.06, Vector3(0, 0.03, 0), DARK_WOOD, ghost)
			_cyl(root, 0.03, 0.03, 1.6, Vector3(0, 0.83, 0), DARK_WOOD, ghost)
			for i in 3:
				var coat: Color = [Color("37474f"), Color("8e3b46"), Color("5a7d9a")][i]
				var a := i * TAU / 3.0
				_box(root, Vector3(0.05, 0.05, 0.28), Vector3(sin(a) * 0.14, 1.5, cos(a) * 0.14), DARK_WOOD, ghost)
				_box(root, Vector3(0.16, 0.5, 0.1), Vector3(sin(a) * 0.26, 1.2, cos(a) * 0.26), coat, ghost)
		"barra_bar":
			_box(root, Vector3(0.98, 0.9, 0.98), Vector3(0, 0.45, 0), DARK_WOOD, ghost)
			_box(root, Vector3(1.0, 0.07, 1.0), Vector3(0, 0.93, 0), Color("c9a15a"), ghost)
			_box(root, Vector3(0.98, 0.04, 0.3), Vector3(0, 0.99, 0.25), Color("e9d9b0"), ghost)
		"taburete":
			_cyl(root, 0.2, 0.2, 0.07, Vector3(0, 0.62, 0), VELVET, ghost)
			for i in 4:
				var a := i * TAU / 4.0 + PI / 4.0
				_box(root, Vector3(0.04, 0.6, 0.04), Vector3(sin(a) * 0.14, 0.3, cos(a) * 0.14), Color("37474f"), ghost)
		"ordenador":
			# Mesa con ordenador mirando a la silla, que está en la casilla de uso (a la izquierda).
			_box(root, Vector3(0.8, 0.06, 0.8), Vector3(0, 0.46, 0), WOOD.lightened(0.15), ghost)
			for corner in [Vector3(-0.33, 0, -0.33), Vector3(0.33, 0, -0.33), Vector3(-0.33, 0, 0.33), Vector3(0.33, 0, 0.33)]:
				_box(root, Vector3(0.06, 0.44, 0.06), corner + Vector3(0, 0.22, 0), DARK_WOOD, ghost)
			_box(root, Vector3(0.05, 0.3, 0.46), Vector3(0.12, 0.68, 0), Color("2a2d34"), ghost)
			var screen := _box(root, Vector3(0.03, 0.25, 0.4), Vector3(0.095, 0.68, 0), Color("7fc8f0"), ghost)
			if not ghost:
				var mat := screen.material_override as StandardMaterial3D
				mat.emission_enabled = true
				mat.emission = Color("7fc8f0")
				mat.emission_energy_multiplier = 0.8
			_box(root, Vector3(0.08, 0.16, 0.08), Vector3(0.12, 0.55, 0), Color("2a2d34"), ghost)
			_box(root, Vector3(0.12, 0.02, 0.3), Vector3(-0.15, 0.5, 0), Color("dfe3e8"), ghost)
			_box(root, Vector3(0.38, 0.06, 0.38), Vector3(-1, 0.16, 0), Color("3b4a63"), ghost)
			_box(root, Vector3(0.06, 0.4, 0.38), Vector3(-1.19, 0.36, 0), Color("3b4a63"), ghost)
		"colgante":
			_cyl(root, 0.01, 0.01, 0.95, Vector3(0, 2.08, 0), IRON, ghost)
			_cyl(root, 0.03, 0.03, 0.06, Vector3(0, 1.62, 0), BRASS, ghost)
			var dome := _sphere(root, 0.22, Vector3(0, 1.45, 0), BRASS, ghost)
			dome.scale = Vector3(1, 0.62, 1)
			_glow(_sphere(root, 0.09, Vector3(0, 1.36, 0), WARM_LIGHT, ghost), ghost)
			if not ghost:
				_light(root, Vector3(0, 1.25, 0), 3.4, 1.0)
		"sofa":
			# Banco corrido tapizado, como los de los restaurantes.
			var c := Vector3(0.5, 0, 0)
			var fabric := Color("e2928c")
			_box(root, Vector3(1.86, 0.1, 0.78), c + Vector3(0, 0.05, 0), DARK_WOOD, ghost)
			_box(root, Vector3(1.8, 0.2, 0.74), c + Vector3(0, 0.2, 0.02), fabric.darkened(0.15), ghost)
			for i in 2:
				_box(root, Vector3(0.86, 0.1, 0.62), c + Vector3(-0.45 + i * 0.9, 0.34, 0.07), fabric, ghost)
			for i in 4:
				var tuft := _box(root, Vector3(0.42, 0.5, 0.14), c + Vector3(-0.67 + i * 0.446, 0.62, -0.3), fabric.lightened(0.04 * (i % 2)), ghost)
				tuft.rotation.x = -0.12
			_box(root, Vector3(1.86, 0.08, 0.2), c + Vector3(0, 0.9, -0.33), DARK_WOOD, ghost)
			for sign in [-1.0, 1.0]:
				_box(root, Vector3(0.1, 0.5, 0.78), c + Vector3(sign * 0.88, 0.3, 0), DARK_WOOD, ghost)
		"macetero":
			# Jardinera de madera con setos y flores.
			var c := Vector3(0.5, 0, 0)
			_box(root, Vector3(1.8, 0.36, 0.46), c + Vector3(0, 0.18, 0), WOOD.darkened(0.12), ghost)
			for i in 6:
				_box(root, Vector3(0.02, 0.32, 0.47), c + Vector3(-0.75 + i * 0.3, 0.18, 0), DARK_WOOD, ghost)
			_box(root, Vector3(1.86, 0.05, 0.52), c + Vector3(0, 0.38, 0), LIGHT_WOOD, ghost)
			for i in 4:
				_bush(root, c + Vector3(-0.66 + i * 0.44, 0.52, 0), 0.22, 5, ghost)
			_flower_bed(root, c + Vector3(0, 0.62, 0.05), 0.75, 14, ghost)
		"fogon", "fogon_4", "horno", "plancha", "nevera", "mesa_acero", "fregadero", "lavavajillas", "campana":
			_kitchen_item(root, def.get("estilo", ""), ghost)
		"pase":
			# Mostrador de acero con encimera de mármol: los platos salen hacia el frente (+z).
			_box(root, Vector3(0.96, 0.86, 0.7), Vector3(0, 0.43, -0.1), Color("c7ccd1"), ghost)
			_box(root, Vector3(0.9, 0.08, 0.04), Vector3(0, 0.12, 0.26), Color("8e979f"), ghost)
			_box(root, Vector3(1.0, 0.05, 0.84), Vector3(0, 0.885, -0.02), Color("f5f3ee"), ghost)
			# Lámparas que mantienen calientes los platos.
			for dx in [-0.25, 0.25]:
				_cyl(root, 0.012, 0.012, 0.5, Vector3(dx, 1.15, -0.25), Color("90a4ae"), ghost)
			_glow(_box(root, Vector3(0.8, 0.05, 0.16), Vector3(0, 1.4, -0.2), Color("ffb36b"), ghost), ghost)
			for k in 2:
				_cyl(root, 0.12, 0.1, 0.03, Vector3(-0.2 + k * 0.4, 0.925, -0.05), CERAMIC, ghost)
				_sphere(root, 0.06, Vector3(-0.2 + k * 0.4, 0.96, -0.05), [Color("e2a35a"), Color("7fb069")][k], ghost)
			if not ghost:
				_light(root, Vector3(0, 1.25, -0.1), 1.6, 0.5)
		"cafetera":
			# Mueble bajo de acero con la cafetera encima y unas tazas.
			_box(root, Vector3(0.9, 0.82, 0.8), Vector3(0, 0.41, -0.05), Color("dfe3e6"), ghost)
			_box(root, Vector3(0.94, 0.04, 0.84), Vector3(0, 0.84, -0.05), Color("f5f3ee"), ghost)
			_box(root, Vector3(0.46, 0.44, 0.36), Vector3(0.05, 1.08, -0.15), Color("37474f"), ghost)
			_box(root, Vector3(0.48, 0.06, 0.38), Vector3(0.05, 1.33, -0.15), Color("263238"), ghost)
			_box(root, Vector3(0.06, 0.12, 0.06), Vector3(0.05, 0.95, 0.06), Color("90a4ae"), ghost)
			_glow(_box(root, Vector3(0.05, 0.05, 0.02), Vector3(-0.12, 1.2, 0.04), Color("ef5350"), ghost), ghost)
			for k in 3:
				_cyl(root, 0.045, 0.04, 0.08, Vector3(-0.3 + k * 0.1, 0.9, 0.18), Color("fafafa"), ghost)
		"despensa":
			# Estantería metálica con cajas, sacos y botes, apoyada en la pared del fondo (-z).
			var metal := Color("9aa4ad")
			for corner in [Vector3(-0.44, 0, -0.38), Vector3(0.44, 0, -0.38), Vector3(-0.44, 0, 0.1), Vector3(0.44, 0, 0.1)]:
				_box(root, Vector3(0.04, 1.5, 0.04), corner + Vector3(0, 0.75, 0), metal, ghost)
			var goods := [Color("c49a6c"), Color("d8b386"), Color("e8d9c0"), Color("b5885a"), Color("d1495b"), Color("66a182")]
			for shelf in 4:
				var y := 0.08 + shelf * 0.44
				_box(root, Vector3(0.92, 0.03, 0.52), Vector3(0, y, -0.14), metal.lightened(0.15), ghost)
				if shelf == 3:
					continue
				for i in 3:
					var col: Color = goods[(i + shelf * 2) % goods.size()]
					var hgt := 0.18 + float((i + shelf) % 3) * 0.05
					if (i + shelf) % 3 == 1:
						_cyl(root, 0.08, 0.08, hgt, Vector3(-0.28 + i * 0.28, y + hgt / 2.0 + 0.015, -0.14), col, ghost)
					else:
						_box(root, Vector3(0.24, hgt, 0.34), Vector3(-0.28 + i * 0.28, y + hgt / 2.0 + 0.015, -0.14), col, ghost)
		_:
			_box(root, Vector3(0.8, 0.8, 0.8), Vector3(0, 0.4, 0), Color("b0bec5"), ghost)
	if not ghost and not def.get("techo", false):
		_contact_shadow(root, def)
	return root


## Mancha de sombra suave bajo el mueble, para que "pise" el suelo.
static func _contact_shadow(root: Node3D, def: Dictionary) -> void:
	var cells: Array = def.get("huella", [[0, 0]])
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for c in cells:
		lo = Vector2(minf(lo.x, c[0]), minf(lo.y, c[1]))
		hi = Vector2(maxf(hi.x, c[0]), maxf(hi.y, c[1]))
	var size := hi - lo + Vector2.ONE
	var grow := 1.0
	if def.get("tipo", "") == "mesa":
		size = Vector2(1.8, 1.8) if int(def.get("plazas", 2)) == 4 else Vector2(2.6, 1.3)
		grow = 1.0
	var m := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size * 1.25 * grow
	m.mesh = plane
	m.material_override = _blob_material()
	m.position = Vector3((lo.x + hi.x) / 2.0, 0.006, (lo.y + hi.y) / 2.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(m)


static var _blob_mat: StandardMaterial3D


static func _blob_material() -> StandardMaterial3D:
	if _blob_mat == null:
		_blob_mat = StandardMaterial3D.new()
		_blob_mat.albedo_texture = FinishTextures.blob_texture()
		_blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_blob_mat.render_priority = -1
	return _blob_mat


## Equipos de cocina de acero. Sin girar, el frente mira hacia la cámara del juego.
static func _kitchen_item(parent: Node3D, style: String, ghost: bool) -> void:
	# Se modela con el frente hacia -x y se gira para que mire hacia la cámara (+z).
	var root := Node3D.new()
	root.rotation.y = PI / 2.0
	parent.add_child(root)
	var steel := Color("c7ccd1")
	var dark := Color("3d4248")
	match style:
		"fogon":
			_box(root, Vector3(0.92, 0.78, 0.92), Vector3(0, 0.39, 0), dark, ghost)
			_box(root, Vector3(0.94, 0.03, 0.94), Vector3(0, 0.795, 0), steel, ghost)
			for dz in [-0.2, 0.2]:
				_glow(_box(root, Vector3(0.26, 0.02, 0.26), Vector3(0, 0.82, dz), Color("e2553b"), ghost), ghost)
			_cyl(root, 0.13, 0.12, 0.16, Vector3(0, 0.91, -0.2), Color("b8bec4"), ghost)
			_cyl(root, 0.14, 0.12, 0.05, Vector3(0, 0.85, 0.2), Color("2a2d34"), ghost)
			for dz in [-0.2, 0.2]:
				_box(root, Vector3(0.04, 0.05, 0.05), Vector3(-0.46, 0.62, dz), Color("b0bec5"), ghost)
			# Campana encima.
			_box(root, Vector3(0.8, 0.16, 0.8), Vector3(0.05, 1.55, 0), steel, ghost)
			_box(root, Vector3(0.26, 0.5, 0.26), Vector3(0.15, 1.85, 0), Color("aab1b7"), ghost)
		"fogon_4":
			_box(root, Vector3(0.92, 0.78, 0.92), Vector3(0, 0.39, 0), dark, ghost)
			for dx in [-0.2, 0.2]:
				for dz in [-0.2, 0.2]:
					_glow(_box(root, Vector3(0.24, 0.02, 0.24), Vector3(dx, 0.79, dz), Color("e2553b"), ghost), ghost)
			_cyl(root, 0.13, 0.12, 0.16, Vector3(0.2, 0.88, -0.2), Color("b8bec4"), ghost)
			_cyl(root, 0.14, 0.14, 0.02, Vector3(0.2, 0.97, -0.2), Color("9aa2a9"), ghost)
			_cyl(root, 0.14, 0.12, 0.05, Vector3(-0.2, 0.82, 0.2), Color("2a2d34"), ghost)
			_box(root, Vector3(0.24, 0.02, 0.03), Vector3(-0.2, 0.84, 0.42), Color("2a2d34"), ghost)
			for dz in [-0.3, -0.1, 0.1, 0.3]:
				_box(root, Vector3(0.04, 0.05, 0.05), Vector3(-0.46, 0.62, dz), Color("b0bec5"), ghost)
		"horno":
			_box(root, Vector3(0.92, 0.95, 0.92), Vector3(0, 0.475, 0), steel, ghost)
			_box(root, Vector3(0.03, 0.4, 0.7), Vector3(-0.47, 0.42, 0), Color("2a2d34"), ghost)
			_box(root, Vector3(0.05, 0.04, 0.6), Vector3(-0.5, 0.68, 0), Color("90a4ae"), ghost)
			_box(root, Vector3(0.04, 0.06, 0.04), Vector3(-0.47, 0.85, -0.25), Color("37474f"), ghost)
			_box(root, Vector3(0.04, 0.06, 0.04), Vector3(-0.47, 0.85, 0.25), Color("37474f"), ghost)
			_glow(_box(root, Vector3(0.02, 0.04, 0.1), Vector3(-0.47, 0.85, 0.0), Color("ffb74d"), ghost), ghost)
		"plancha":
			_box(root, Vector3(0.92, 0.78, 0.92), Vector3(0, 0.39, 0), dark, ghost)
			_box(root, Vector3(0.86, 0.04, 0.86), Vector3(0, 0.8, 0), Color("22262b"), ghost)
			for i in 5:
				_box(root, Vector3(0.84, 0.015, 0.03), Vector3(0, 0.83, -0.32 + i * 0.16), Color("5b6168"), ghost)
			for dz in [-0.25, 0.0, 0.25]:
				_box(root, Vector3(0.04, 0.06, 0.06), Vector3(-0.46, 0.6, dz), Color("b0bec5"), ghost)
		"nevera":
			_box(root, Vector3(0.9, 1.7, 0.86), Vector3(0, 0.85, 0), Color("e9ecef"), ghost)
			_box(root, Vector3(0.02, 0.02, 0.84), Vector3(-0.46, 0.95, 0), Color("90a4ae"), ghost)
			_box(root, Vector3(0.04, 0.36, 0.04), Vector3(-0.47, 1.25, 0.32), Color("78909c"), ghost)
			_box(root, Vector3(0.04, 0.36, 0.04), Vector3(-0.47, 0.65, 0.32), Color("78909c"), ghost)
			_glow(_box(root, Vector3(0.02, 0.04, 0.04), Vector3(-0.47, 1.6, -0.3), Color("81d4fa"), ghost), ghost)
		"mesa_acero":
			_box(root, Vector3(0.92, 0.05, 0.92), Vector3(0, 0.85, 0), Color("dfe3e6"), ghost)
			_box(root, Vector3(0.88, 0.03, 0.88), Vector3(0, 0.3, 0), steel, ghost)
			for corner in [Vector3(-0.42, 0, -0.42), Vector3(0.42, 0, -0.42), Vector3(-0.42, 0, 0.42), Vector3(0.42, 0, 0.42)]:
				_box(root, Vector3(0.05, 0.84, 0.05), corner + Vector3(0, 0.42, 0), Color("90a4ae"), ghost)
			_box(root, Vector3(0.3, 0.04, 0.2), Vector3(0.1, 0.9, 0.1), Color("a0673a"), ghost)
		"fregadero":
			_box(root, Vector3(0.92, 0.8, 0.92), Vector3(0, 0.4, 0), steel, ghost)
			_box(root, Vector3(0.7, 0.05, 0.7), Vector3(0, 0.82, 0), Color("dfe3e6"), ghost)
			_box(root, Vector3(0.5, 0.02, 0.5), Vector3(0, 0.84, 0), Color("78909c"), ghost)
			_cyl(root, 0.03, 0.03, 0.4, Vector3(0.3, 1.0, 0), Color("b0bec5"), ghost)
			_box(root, Vector3(0.22, 0.03, 0.03), Vector3(0.2, 1.19, 0), Color("b0bec5"), ghost)
		"lavavajillas":
			_box(root, Vector3(0.92, 0.9, 0.92), Vector3(0, 0.45, 0), Color("dfe3e6"), ghost)
			_box(root, Vector3(0.03, 0.6, 0.8), Vector3(-0.47, 0.42, 0), steel, ghost)
			_box(root, Vector3(0.03, 0.12, 0.8), Vector3(-0.47, 0.8, 0), Color("2a2d34"), ghost)
			_glow(_box(root, Vector3(0.02, 0.04, 0.04), Vector3(-0.49, 0.8, 0.28), Color("81c784"), ghost), ghost)
			_box(root, Vector3(0.05, 0.04, 0.5), Vector3(-0.5, 0.68, 0), Color("90a4ae"), ghost)
		"campana":
			# Cuelga del techo sobre los fogones; la gente pasa por debajo.
			_box(root, Vector3(0.95, 0.22, 0.95), Vector3(0, 1.52, 0), steel, ghost)
			_box(root, Vector3(0.7, 0.14, 0.7), Vector3(0, 1.67, 0), Color("b0bec5"), ghost)
			_box(root, Vector3(0.3, 0.7, 0.3), Vector3(0, 2.1, 0), Color("90a4ae"), ghost)


## Mesa de pie central con sus sillas tapizadas alrededor (respaldo hacia fuera).
static func _table(root: Node3D, def: Dictionary, ghost: bool) -> void:
	var elegant: bool = def.get("estilo", "") == "elegante"
	_cyl(root, 0.2, 0.22, 0.03, Vector3(0, 0.015, 0), IRON, ghost)
	_cyl(root, 0.035, 0.035, 0.38, Vector3(0, 0.21, 0), IRON, ghost)
	if elegant:
		# Mesa con mantel blanco que cae por los lados, vela y flores.
		_box(root, Vector3(0.74, 0.04, 0.74), Vector3(0, 0.42, 0), DARK_WOOD, ghost)
		_box(root, Vector3(0.82, 0.02, 0.82), Vector3(0, 0.45, 0), Color.WHITE, ghost)
		_box(root, Vector3(0.83, 0.2, 0.83), Vector3(0, 0.35, 0), Color("f7f5ef"), ghost)
		_cyl(root, 0.025, 0.03, 0.03, Vector3(0.14, 0.475, 0.1), BRASS, ghost)
		_glow(_cyl(root, 0.018, 0.018, 0.09, Vector3(0.14, 0.53, 0.1), Color("fff4dc"), ghost), ghost)
	else:
		_box(root, Vector3(0.76, 0.02, 0.76), Vector3(0, 0.4, 0), WOOD.darkened(0.1), ghost)
		_box(root, Vector3(0.74, 0.04, 0.74), Vector3(0, 0.43, 0), LIGHT_WOOD, ghost)
	_vase(root, Vector3(0, 0.45, 0), ghost)
	var fabric := VELVET if elegant else CUSHION
	var legs := BRASS if elegant else DARK_WOOD
	for offset in RestaurantLayout.SEAT_OFFSETS[int(def.get("plazas", 2))]:
		var s := Vector3(offset.x, 0, offset.y)
		var away := s.normalized()
		var side := Vector3(away.z, 0, away.x)
		for a in [-1.0, 1.0]:
			for b in [-1.0, 1.0]:
				_box(root, Vector3(0.035, 0.12, 0.035), s + side * a * 0.14 + away * b * 0.14 + Vector3(0, 0.06, 0), legs, ghost)
		_box(root, Vector3(0.38, 0.03, 0.38), s + Vector3(0, 0.125, 0), legs, ghost)
		_box(root, Vector3(0.36, 0.06, 0.36), s + Vector3(0, 0.16, 0), fabric, ghost)
		# Respaldo: dos postes, travesaño arriba y cojín tapizado.
		for a2 in [-1.0, 1.0]:
			_box(root, Vector3(0.035, 0.46, 0.035), s + side * a2 * 0.16 + away * 0.17 + Vector3(0, 0.37, 0), legs, ghost)
		var rail := Vector3(0.035, 0.04, 0.36) if absf(away.x) > 0.5 else Vector3(0.36, 0.04, 0.035)
		_box(root, rail, s + away * 0.17 + Vector3(0, 0.6, 0), legs, ghost)
		var pad := Vector3(0.07, 0.3, 0.3) if absf(away.x) > 0.5 else Vector3(0.3, 0.3, 0.07)
		_box(root, pad, s + away * 0.16 + Vector3(0, 0.4, 0), fabric, ghost)


## Florero pequeño con una flor (sobre las mesas).
static func _vase(root: Node3D, at: Vector3, ghost: bool) -> void:
	_cyl(root, 0.035, 0.03, 0.09, at + Vector3(0, 0.045, 0), Color("e8f1f8", 0.95), ghost)
	_cyl(root, 0.006, 0.006, 0.1, at + Vector3(0, 0.12, 0), LEAF_DARK, ghost)
	_sphere(root, 0.04, at + Vector3(0, 0.18, 0), FLOWERS[0], ghost)
	_sphere(root, 0.03, at + Vector3(0.04, 0.15, 0.01), FLOWERS[3], ghost)
	var leaf := _sphere(root, 0.03, at + Vector3(-0.03, 0.13, 0), LEAF, ghost)
	leaf.scale = Vector3(1.4, 0.5, 0.8)


## Maceta con borde y tierra.
static func _pot(root: Node3D, at: Vector3, radius: float, height: float, color: Color, ghost: bool) -> void:
	_cyl(root, radius, radius * 0.75, height, at + Vector3(0, height / 2.0, 0), color, ghost)
	_cyl(root, radius * 1.08, radius * 1.08, 0.05, at + Vector3(0, height - 0.02, 0), color.darkened(0.06), ghost)
	_cyl(root, radius * 0.95, radius * 0.95, 0.02, at + Vector3(0, height, 0), Color("5b3d26"), ghost)


## Mata de hojas: varias bolas en tres verdes.
static func _bush(root: Node3D, at: Vector3, radius: float, count: int, ghost: bool) -> void:
	var greens := [LEAF, LEAF_DARK, LEAF_LIGHT]
	_sphere(root, radius, at, LEAF, ghost)
	for i in count:
		var a := i * TAU / count + 0.4
		var r := radius * (0.55 + 0.1 * (i % 3))
		var p := at + Vector3(cos(a) * radius * 0.7, (i % 2) * radius * 0.35 - 0.05, sin(a) * radius * 0.7)
		_sphere(root, r, p, greens[i % 3], ghost)


## Hojas alargadas que salen de la maceta en abanico.
static func _leaf_fan(root: Node3D, at: Vector3, count: int, length: float, ghost: bool) -> void:
	for i in count:
		var a := i * TAU / count
		var leaf := _sphere(root, 0.08, at + Vector3(cos(a) * length * 0.55, 0.12, sin(a) * length * 0.55), LEAF_DARK if i % 2 == 0 else LEAF, ghost)
		leaf.scale = Vector3(length / 0.16, 0.25, 0.5)
		leaf.rotation = Vector3(0, -a, 0.5)


## Copa de árbol: bolas grandes en tres verdes.
static func _canopy(root: Node3D, at: Vector3, radius: float, ghost: bool) -> void:
	var spots := [Vector3(0, 0, 0), Vector3(0.26, -0.08, 0.1), Vector3(-0.24, -0.04, 0.12), Vector3(0.05, 0.22, -0.08),
			Vector3(-0.1, -0.12, -0.24), Vector3(0.16, 0.08, 0.26), Vector3(-0.2, 0.16, 0.0)]
	var greens := [LEAF, LEAF_DARK, LEAF_LIGHT]
	for i in spots.size():
		_sphere(root, radius * (0.82 - 0.06 * (i % 3)), at + spots[i] * (radius / 0.42), greens[i % 3], ghost)


## Flores de colores repartidas por encima.
static func _flower_bed(root: Node3D, at: Vector3, spread: float, count: int, ghost: bool) -> void:
	for i in count:
		var h := float((i * 37) % 17) / 17.0
		var p := at + Vector3((h * 2.0 - 1.0) * spread, ((i * 13) % 5) * 0.02, (float((i * 53) % 11) / 11.0 - 0.5) * 0.25)
		_sphere(root, 0.04 + 0.01 * (i % 2), p, FLOWERS[i % FLOWERS.size()], ghost)


static func _material(color: Color, ghost: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.7
	if ghost or color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if ghost:
			mat.albedo_color = Color(color, minf(color.a, 0.6))
	return mat


static func _box(root: Node3D, size: Vector3, pos: Vector3, color: Color, ghost: bool) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(root, mesh, pos, color, ghost)


static func _cyl(root: Node3D, top: float, bottom: float, height: float, pos: Vector3, color: Color, ghost: bool) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 16
	return _add(root, mesh, pos, color, ghost)


static func _sphere(root: Node3D, radius: float, pos: Vector3, color: Color, ghost: bool) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	return _add(root, mesh, pos, color, ghost)


static func _add(root: Node3D, mesh: Mesh, pos: Vector3, color: Color, ghost: bool) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = _material(color, ghost)
	m.position = pos
	root.add_child(m)
	return m


## Hace que una pieza brille (pantallas de lámpara, velas...).
static func _glow(m: MeshInstance3D, ghost: bool) -> void:
	if ghost:
		return
	var mat := m.material_override as StandardMaterial3D
	mat.emission_enabled = true
	mat.emission = WARM_LIGHT
	mat.emission_energy_multiplier = 1.2


static func _light(root: Node3D, pos: Vector3, reach: float, energy: float) -> void:
	var light := OmniLight3D.new()
	light.light_color = WARM_LIGHT
	light.omni_range = reach
	light.light_energy = energy
	light.position = pos
	light.set_meta("base", energy)
	light.add_to_group("luz_ambiente")
	root.add_child(light)
