class_name CoreScenery
extends Node3D
## Kulisse des Hauptmenüs: der aufbrechende Erdkern in seinen Eindämmungsringen, in einer
## Höhle mit Lavasee, Lavafällen, Stationen und schwebenden Brocken. Die Netze entstehen
## einmal beim Laden, danach drehen sich nur die Ringe, alles andere bewegt der Shader.

const CORE := Vector3(9.5, 6.0, -46.0)
const RADIUS := 9.2
const LAKE := -5.0
## Blickpunkt und Blickrichtung der Menükamera, die Höhle öffnet sich entlang dieser Achse.
const EYE := Vector3(-0.15, 1.12, 4.7)
const VIEW := Vector3(0.121, 0.013, -1.0)
const AMBER := Color(1.0, 0.58, 0.18)
const TEAL := Color(0.22, 0.92, 0.95)
const METAL := Color(0.34, 0.36, 0.40)
const TEXTURES := "res://src/levels/environment/textures/"
const FOLDER := "res://src/ui/main_menu/stage/"

var _materials: Array[ShaderMaterial] = []
var _core := MeshInstance3D.new()
var _rings: Array[Node3D] = []
var _random := RandomNumberGenerator.new()
var _noise: ImageTexture
var _bumps := FastNoiseLite.new()


func _ready() -> void:
	_random.seed = 11
	_noise = _create_noise()
	_bumps.seed = 7
	_bumps.frequency = 0.055
	_bumps.fractal_octaves = 4
	_add_core()
	_add_cavern()
	_add_lava()
	_add_rings()
	_add_stations()
	_add_debris()
	_add_mist()


## [param burst] Sekunden seit dem letzten Ausbruch.
func update(time: float, burst: float) -> void:
	var power := 0.94 + 0.05 * sin(time * 1.7) + 0.03 * sin(time * 4.3) + exp(-burst * 0.9) * 0.75
	for material in _materials:
		material.set_shader_parameter(&"burst", burst)
		material.set_shader_parameter(&"power", power)
	_core.rotation = Vector3(0.22, time * 0.022, 0.12)
	var kick := exp(-maxf(burst - 0.2, 0.0) * 0.8) * smoothstep(0.0, 0.3, burst)
	_core.scale = Vector3.ONE * (1.0 + kick * 0.035 + 0.004 * sin(time * 1.1))
	for k in _rings.size():
		var tilt: Vector3 = [Vector3(0.30, 0.0, 0.16), Vector3(-0.42, 0.0, -0.34), Vector3(1.32, 0.0, 0.30)][k]
		var turn: float = [0.055, -0.038, 0.030][k]
		_rings[k].basis = Basis.from_euler(tilt + Vector3(sin(time * 0.17 + k), 0.0, cos(time * 0.13 + k)) * 0.035) * Basis(Vector3.UP, time * turn)


# --- Material ------------------------------------------------------------------

func _create_material(shader: String, parameters := {}) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(FOLDER + shader + ".gdshader")
	material.set_shader_parameter(&"noise", _noise)
	for key: StringName in parameters:
		material.set_shader_parameter(key, parameters[key])
	_materials.append(material)
	return material


## Eigenes Rauschen: Die komprimierte Textur der Level zeigt so stark vergrößert ihr
## Blockmuster. Halbe Genauigkeit statt acht Bit, sonst entstehen Stufen in den Verläufen.
func _create_noise() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 21
	noise.frequency = 0.024
	noise.fractal_octaves = 5
	var image := noise.get_seamless_image(256, 256)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _add_mesh(mesh: Mesh, material: Material, at := Vector3.ZERO, parent: Node3D = self) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


# --- Erdkern -------------------------------------------------------------------

func _add_core() -> void:
	var ball := SphereMesh.new()
	ball.radius = RADIUS
	ball.height = RADIUS * 2.0
	ball.radial_segments = 72
	ball.rings = 36
	_core.mesh = ball
	_core.material_override = _create_material("core")
	_core.position = CORE
	_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_core)
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE * RADIUS * 7.0
	var corona := _add_mesh(plane, _create_material("corona", {&"extent": 7.0}), CORE)
	corona.look_at_from_position(CORE - VIEW * -0.5, EYE, Vector3.UP, true)


func _add_debris() -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = create_rock()
	batch.instance_count = 150
	for k in batch.instance_count:
		batch.set_instance_transform(k, Transform3D.IDENTITY)
		batch.set_instance_custom_data(k, Color(_random.randf(), _random.randf(), _random.randf(), pow(_random.randf(), 3.0) * 1.7 + 0.14))
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	node.material_override = _create_material("debris")
	# Die Bewegung entsteht erst im Shader, deshalb der große Rahmen.
	node.custom_aabb = AABB(Vector3.ONE * -40.0, Vector3.ONE * 80.0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = CORE
	add_child(node)


## Kantiger Brocken aus einer verbeulten Kugel.
static func create_rock() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 7
	ball.rings = 3
	var arrays := ball.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for k in points.size():
		var p := points[k]
		# Gleiche Stelle, gleiche Beule: sonst reißt die Naht auf.
		var bump := sin(p.x * 9.0 + 1.0) * 0.16 + cos(p.y * 11.0) * 0.14 + sin(p.z * 8.0 + 2.0) * 0.16
		points[k] = p * Vector3(1.25, 0.8, 1.0) * (1.0 + bump)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# --- Höhle ---------------------------------------------------------------------

func _add_cavern() -> void:
	var material := _create_material("scenery", {&"surface": load(TEXTURES + "rock_albedo.png"), &"core": CORE, &"lake": LAKE})
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	# Trichter knapp innerhalb des Bildrands: So rahmt der Fels den Blick bis zum Kern
	const AROUND := 84
	const DEEP := 40
	var rows: Array[PackedVector3Array] = []
	for j in DEEP + 1:
		var t := float(j) / DEEP
		var far := lerpf(13.0, 96.0, pow(t, 1.35))
		var close := smoothstep(62.0, 96.0, far)
		# Vorn weiter als der Bildrand, sonst blickt man an der Wand vorbei ins Freie.
		var open := lerpf(1.5, 1.0, smoothstep(13.0, 26.0, far))
		var middle := EYE + VIEW * far + Vector3(close * 2.0, close * 3.0, 0.0)
		var row := PackedVector3Array()
		for i in AROUND:
			var a := TAU * i / AROUND
			var wide := Vector2(cos(a), sin(a)) * Vector2(0.545, 0.310) * far * open * lerpf(1.0, 0.50, close)
			var spot := middle + Vector3(wide.x, wide.y, 0.0)
			var bump := _bumps.get_noise_3dv(spot * Vector3(1.0, 0.6, 1.0)) * 0.30 + absf(_bumps.get_noise_3dv(spot * 2.3)) * 0.16
			# Simse: waagerechte Stufen in der Wand
			bump += 0.05 * signf(sin(spot.y * 1.5 + spot.z * 0.12)) * absf(cos(a))
			row.append(spot + Vector3(wide.x, wide.y, 0.0) * bump)
		rows.append(row)
	for j in DEEP:
		for i in AROUND:
			var m := (i + 1) % AROUND
			var tone := Color(0.60, 0.58, 0.62).lerp(Color(0.72, 0.52, 0.42), 0.5 + 0.5 * _bumps.get_noise_2d(i * 3.0, j * 5.0))
			_add_quad(tool, rows[j + 1][i], rows[j + 1][m], rows[j][m], rows[j][i], Color(tone, 0.0))
	# Tropfsteine von der Decke und Nadeln aus dem See
	for k in 44:
		var hangs := k < 28
		var far := _random.randf_range(18.0, 74.0)
		var aside := _random.randf_range(-0.46, 0.46)
		var spot := EYE + VIEW * far + Vector3(aside * far, (0.27 - aside * aside * 0.55) * far, 0.0)
		var length := far * _random.randf_range(0.045, 0.13)
		# Vor dem Kern bleiben sie kurz, damit er frei steht.
		if hangs and absf(aside - 0.09) < 0.24:
			length *= 0.38
		if not hangs:
			far = _random.randf_range(40.0, 78.0)
			aside = _random.randf_range(0.20, 0.46) * (1.0 if k % 2 else -1.0)
			spot = EYE + VIEW * far + Vector3(aside * far, 0.0, 0.0)
			spot.y = LAKE - 0.5
			length = _random.randf_range(2.0, 8.0)
		_add_spike(tool, spot, length * (-1.0 if hangs else 1.0), length * _random.randf_range(0.14, 0.24))
	tool.generate_normals()
	_add_mesh(tool.commit(), material)

	# Glühender Dunst hinter allem
	var plane := QuadMesh.new()
	plane.size = Vector2(150, 100)
	_add_mesh(plane, _create_material("mist", {&"amount": 0.55, &"low": Color(1.0, 0.36, 0.10), &"high": Color(0.7, 0.22, 0.08)}), EYE + VIEW * 100.0)


func _add_quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	for p: Vector3 in [a, b, c, a, c, d]:
		tool.set_color(color)
		tool.add_vertex(p)


func _add_spike(tool: SurfaceTool, foot: Vector3, length: float, radius: float) -> void:
	const SIDES := 7
	const RINGS := 4
	var at := func(i: int, j: int) -> Vector3:
		var t := float(j) / RINGS
		var a := TAU * (i % SIDES) / SIDES
		var r := radius * pow(1.0 - t, 0.8) * (0.8 + 0.4 * absf(sin(i * 2.3 + j * 1.7 + foot.x)))
		return foot + Vector3(cos(a) * r + sin(t * 3.0 + foot.z) * radius * 0.25, (t - 0.12) * length, sin(a) * r)
	for i in SIDES:
		for j in RINGS:
			var p: Array[Vector3] = [at.call(i, j), at.call(i + 1, j), at.call(i + 1, j + 1), at.call(i, j + 1)]
			if length < 0.0:
				_add_quad(tool, p[3], p[2], p[1], p[0], Color(0.55, 0.52, 0.56, 0.0))
			else:
				_add_quad(tool, p[0], p[1], p[2], p[3], Color(0.60, 0.50, 0.48, 0.0))


func _add_lava() -> void:
	var lake := PlaneMesh.new()
	lake.size = Vector2(130, 90)
	_add_mesh(lake, _create_material("lava", {&"fall": 0.0, &"core": CORE}), Vector3(9.0, LAKE, -62.0))
	var material := _create_material("lava", {&"fall": 1.0, &"core": CORE})
	# Breite, Höhe des Rands; der Strahl löst sich oben vom Fels und fällt frei
	for item: Array in [[Vector3(27.5, LAKE, -50.0), 2.6, 15.0], [Vector3(31.5, LAKE, -66.0), 4.2, 22.0], [Vector3(-10.0, LAKE, -62.0), 3.4, 20.0],
			[Vector3(-3.5, LAKE, -76.0), 3.0, 17.0], [Vector3(-14.5, LAKE, -48.0), 2.2, 14.0], [Vector3(21.5, LAKE, -80.0), 2.4, 16.0]]:
		_add_mesh(_create_fall(item[1], item[2]), material, item[0])


func _create_fall(width: float, height: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const ROWS := 14
	for row in ROWS:
		for corner: Vector2 in [Vector2(0, row), Vector2(1, row), Vector2(1, row + 1), Vector2(0, row), Vector2(1, row + 1), Vector2(0, row + 1)]:
			var t := corner.y / ROWS
			var spread := lerpf(0.8, 1.15, t)
			tool.set_uv(Vector2(corner.x, t * height / width * 0.35))
			tool.add_vertex(Vector3((corner.x - 0.5) * width * spread, height * (1.0 - t * t * 0.6 - t * 0.4), 1.6 * (1.0 - pow(1.0 - t, 2.0))))
	return tool.commit()


func _add_mist() -> void:
	for item: Array in [[78.0, 0.42, 0.003], [58.0, 0.30, -0.004], [30.0, 0.13, 0.006]]:
		var plane := QuadMesh.new()
		plane.size = Vector2(1.5, 0.75) * item[0]
		_add_mesh(plane, _create_material("mist", {&"amount": item[1], &"drift": item[2]}), EYE + VIEW * item[0] + Vector3(0.0, item[0] * -0.03, 0.0))


# --- Bauwerke ------------------------------------------------------------------

func _add_box(tool: SurfaceTool, frame: Transform3D, size: Vector3, color := METAL, glow := 0.0) -> void:
	var h := size * 0.5
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = side
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = h[(axis + 1) % 3]
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = h[(axis + 2) % 3] * side
			var middle := n * h[axis]
			tool.set_normal(frame.basis * n)
			for p: Vector3 in [middle - u - v, middle + u + v, middle + u - v, middle - u - v, middle - u + v, middle + u + v]:
				tool.set_color(Color(color, glow))
				tool.add_vertex(frame * p)


## Drei gewaltige Ringe, die den Kern halten sollen. Der äußere ist geborsten.
func _add_rings() -> void:
	var material := _create_material("scenery", {&"surface": load(TEXTURES + "armor_albedo.png"), &"core": CORE, &"lake": LAKE, &"rock": 0.0, &"texture_scale": 0.22})
	for item: Array in [[11.4, 0.85, AMBER, 48, 0], [13.6, 1.15, TEAL, 56, 7], [16.4, 0.95, AMBER, 60, 0]]:
		var radius: float = item[0]
		var width: float = item[1]
		var count: int = item[3]
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var length := TAU * radius / count
		for k in count:
			if k < item[4]:
				continue
			var frame := Transform3D(Basis(Vector3.UP, TAU * k / count), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(radius, 0, 0))
			if item[4] > 0 and (k == item[4] or k == count - 1):
				frame *= Transform3D(Basis.from_euler(Vector3(0.2, 0.25, 0.3)), Vector3.ZERO)
			_add_box(tool, frame, Vector3(width * 0.6, width, length * 1.02), METAL * 0.9)
			_add_box(tool, frame.translated_local(Vector3(0, width * 0.46, 0)), Vector3(width, width * 0.22, length * 1.03), METAL * 1.25)
			_add_box(tool, frame.translated_local(Vector3(0, -width * 0.46, 0)), Vector3(width, width * 0.22, length * 1.03), METAL * 1.25)
			if k % 4 == 0:
				_add_box(tool, frame, Vector3(width * 1.35, width * 1.5, length * 0.7), METAL * 0.75)
				_add_box(tool, frame.translated_local(Vector3(width * 0.7, 0, 0)), Vector3(0.08, width * 0.8, length * 0.22), item[2], 1.0)
				_add_box(tool, frame.translated_local(Vector3(0, width * 0.78, 0)), Vector3(width * 0.8, 0.08, length * 0.22), item[2], 1.0)
				_add_box(tool, frame.translated_local(Vector3(0, -width * 0.78, 0)), Vector3(width * 0.8, 0.08, length * 0.22), item[2], 1.0)
			elif k % 2 == 1:
				_add_box(tool, frame.translated_local(Vector3(width * 0.32, 0, 0)), Vector3(0.06, width * 0.14, length * 0.8), item[2], 0.8)
		var node := Node3D.new()
		node.position = CORE
		add_child(node)
		_add_mesh(tool.commit(), material, Vector3.ZERO, node)
		_rings.append(node)


## Türme im Lavasee, Stationen am Fels und Brücken dazwischen, alle mit kleinen Lichtern.
func _add_stations() -> void:
	var material := _create_material("scenery", {&"surface": load(TEXTURES + "armor_albedo.png"), &"core": CORE, &"lake": LAKE, &"rock": 0.0, &"texture_scale": 0.16})
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_tower(tool, Vector3(28.5, LAKE, -43.0), 3.4, 17.0)
	_add_tower(tool, Vector3(-9.5, LAKE, -45.0), 3.4, 17.0)
	_add_tower(tool, Vector3(35.0, LAKE, -60.0), 4.0, 12.0)
	_add_tower(tool, Vector3(23.0, LAKE, -70.0), 3.0, 9.0)
	_add_tower(tool, Vector3(-2.0, LAKE, -70.0), 3.0, 11.0)
	_add_tower(tool, Vector3(-16.0, LAKE, -64.0), 4.0, 16.0)
	_add_bridge(tool, Vector3(28.5, 1.5, -43.0), Vector3(35.0, 1.0, -60.0))
	_add_bridge(tool, Vector3(35.0, -0.6, -60.0), Vector3(23.0, -0.6, -70.0))
	_add_bridge(tool, Vector3(23.0, -1.8, -70.0), Vector3(-2.0, -1.8, -70.0))
	_add_bridge(tool, Vector3(-9.5, 1.0, -45.0), Vector3(-16.0, 1.0, -64.0))
	_add_bridge(tool, Vector3(28.5, 7.5, -43.0), Vector3(44.0, 9.0, -44.0))
	_add_mesh(tool.commit(), material)


func _add_tower(tool: SurfaceTool, foot: Vector3, width: float, height: float) -> void:
	var stories := roundi(height / 2.6)
	for k in stories:
		var size := width * lerpf(1.25, 0.72, float(k) / stories) * (1.18 if k % 3 == 1 else 1.0)
		var middle := foot + Vector3.UP * (k + 0.5) * 2.6
		_add_box(tool, Transform3D(Basis.IDENTITY, middle), Vector3(size, 2.62, size))
		_add_box(tool, Transform3D(Basis.IDENTITY, middle + Vector3.UP * 1.24), Vector3(size * 1.16, 0.28, size * 1.16), METAL * 1.3)
		for side: float in [-1.0, 1.0]:
			_add_box(tool, Transform3D(Basis.IDENTITY, middle + Vector3(side * size * 0.5, 0, size * 0.5)), Vector3(0.34, 2.62, 0.34), METAL * 0.7)
		for column in 4:
			for row in 2:
				if _random.randf() < 0.42:
					continue
				var spot := middle + Vector3((column - 1.5) * size * 0.22, (row - 0.5) * 0.95, size * 0.5 + 0.03)
				var tone := TEAL if _random.randf() < 0.22 else AMBER
				_add_box(tool, Transform3D(Basis.IDENTITY, spot), Vector3(size * 0.13, 0.42, 0.05), tone * _random.randf_range(0.35, 0.9), 1.0)
	var top := foot + Vector3.UP * stories * 2.6
	_add_box(tool, Transform3D(Basis.IDENTITY, top + Vector3.UP * 1.6), Vector3(0.16, 3.2, 0.16))
	_add_box(tool, Transform3D(Basis.IDENTITY, top + Vector3.UP * 3.2), Vector3.ONE * 0.26, Color(1.0, 0.16, 0.08), 1.0)
	_add_box(tool, Transform3D(Basis.IDENTITY, top + Vector3(width * 0.2, 0.7, 0)), Vector3(width * 0.3, 1.4, width * 0.3))


func _add_bridge(tool: SurfaceTool, from: Vector3, to: Vector3) -> void:
	var way := to - from
	var length := way.length()
	var frame := Transform3D(Basis.looking_at(way / length, Vector3.UP), from)
	_add_box(tool, frame.translated_local(Vector3(0, 0, -length * 0.5)), Vector3(1.3, 0.24, length), METAL * 1.1)
	for side: float in [-0.6, 0.6]:
		_add_box(tool, frame.translated_local(Vector3(side, 0.75, -length * 0.5)), Vector3(0.09, 0.09, length))
		_add_box(tool, frame.translated_local(Vector3(side, -0.8, -length * 0.5)), Vector3(0.14, 0.14, length))
	for k in roundi(length / 1.5):
		var z := -(k + 0.5) * 1.5
		for side: float in [-0.6, 0.6]:
			_add_box(tool, frame.translated_local(Vector3(side, 0.0, z)) * Transform3D(Basis(Vector3.RIGHT, 0.7 if k % 2 else -0.7), Vector3.ZERO), Vector3(0.09, 1.9, 0.09))
		if k % 3 == 1:
			_add_box(tool, frame.translated_local(Vector3(0.66, 0.95, z)), Vector3.ONE * 0.2, AMBER, 1.0)
			_add_box(tool, frame.translated_local(Vector3(-0.66, 0.95, z)), Vector3.ONE * 0.2, AMBER, 1.0)
