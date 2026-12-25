class_name Hologram
extends MeshInstance3D
## Freistehende Projektion als Kulisse: Person, Schnitt durch Gesteinsschichten oder
## Erdmodell mit offenem Viertel. Die Netze entstehen beim ersten Gebrauch.

enum Kind { FIGURE, STRATA, GLOBE }

const TEAL := Color(0.2, 0.9, 0.95)
const SHELLS: Array[Color] = [Color(1.0, 0.92, 0.6), Color(1.0, 0.66, 0.2), Color(1.0, 0.36, 0.1), Color(0.7, 0.2, 0.1), Color(0.3, 0.7, 0.75)]
const SHELL_SIZES: Array[float] = [0.0, 0.19, 0.54, 0.86, 0.97, 1.0]

static var _meshes: Dictionary[Kind, Mesh] = {}


static func create(kind: Kind, at: Vector3, yaw := 0.0, size := 1.0) -> Hologram:
	var hologram := Hologram.new()
	hologram.position = at
	hologram.rotation.y = yaw
	hologram.scale = Vector3.ONE * size
	hologram.mesh = _get_mesh(kind)
	hologram.cast_shadow = SHADOW_CASTING_SETTING_OFF
	hologram.visibility_range_end = 130.0
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/hologram_model.gdshader")
	match kind:
		Kind.FIGURE:
			material.set_shader_parameter(&"rim", 0.85)
			material.set_shader_parameter(&"glitch", 0.35)
			material.set_shader_parameter(&"strength", 0.62)
		Kind.STRATA:
			material.set_shader_parameter(&"glitch", 0.02)
			material.set_shader_parameter(&"strength", 0.8)
		Kind.GLOBE:
			material.set_shader_parameter(&"spin", 0.03)
			material.set_shader_parameter(&"strength", 0.75)
	hologram.material_override = material
	return hologram


static func _get_mesh(kind: Kind) -> Mesh:
	if not _meshes.has(kind):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		match kind:
			Kind.FIGURE: _build_figure(tool)
			Kind.STRATA: _build_strata(tool)
			Kind.GLOBE: _build_globe(tool)
		_meshes[kind] = tool.commit()
	return _meshes[kind]


static func _quad(tool: SurfaceTool, p: Array[Vector3], c: Array[Color], n: Array[Vector3] = []) -> void:
	var flat := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
	for k: int in [0, 1, 2, 0, 2, 3]:
		tool.set_color(c[k % c.size()])
		tool.set_normal(n[k] if n else flat)
		tool.add_vertex(p[k])


static func _line(tool: SurfaceTool, a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var along := (b - a).normalized()
	var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized() * width
	for w: Vector3 in [side, side.rotated(along, PI * 0.5)]:
		_quad(tool, [a - w, b - w, b + w, a + w], [color])


# --- Person ------------------------------------------------------------------

## Schlauch aus Ellipsen: je Ring Mitte, halbe Breite und halbe Tiefe.
static func _loft(tool: SurfaceTool, rings: Array[Array], tone := TEAL) -> void:
	const SIDES := 10
	for k in rings.size() - 1:
		for s in SIDES:
			var p: Array[Vector3] = []
			var n: Array[Vector3] = []
			for corner: Vector2i in [Vector2i(k, s), Vector2i(k, s + 1), Vector2i(k + 1, s + 1), Vector2i(k + 1, s)]:
				var ring: Array = rings[corner.x]
				var angle := TAU * corner.y / SIDES
				p.append(ring[0] + Vector3(cos(angle) * ring[1], 0, sin(angle) * ring[2]))
				n.append(Vector3(cos(angle) / ring[1], 0, sin(angle) / ring[2]).normalized())
			_quad(tool, p, [tone], n)


static func _build_figure(tool: SurfaceTool) -> void:
	for side: float in [-1.0, 1.0]:
		_loft(tool, [[Vector3(side * 0.12, 0.0, -0.06), 0.05, 0.14], [Vector3(side * 0.12, 0.08, -0.02), 0.05, 0.09],
				[Vector3(side * 0.12, 0.3, 0.02), 0.06, 0.07], [Vector3(side * 0.11, 0.5, 0.0), 0.06, 0.065],
				[Vector3(side * 0.1, 0.72, 0.0), 0.08, 0.09], [Vector3(side * 0.09, 0.94, 0.0), 0.095, 0.11]])
		_loft(tool, [[Vector3(side * 0.31, 0.72, -0.08), 0.02, 0.04], [Vector3(side * 0.32, 0.86, -0.05), 0.035, 0.045],
				[Vector3(side * 0.30, 1.12, 0.0), 0.04, 0.045], [Vector3(side * 0.26, 1.3, 0.0), 0.05, 0.055],
				[Vector3(side * 0.22, 1.47, 0.0), 0.05, 0.05]])
	_loft(tool, [[Vector3(0, 0.88, 0), 0.17, 0.12], [Vector3(0, 1.08, 0), 0.145, 0.1], [Vector3(0, 1.32, 0), 0.19, 0.13],
			[Vector3(0, 1.46, 0), 0.19, 0.1], [Vector3(0, 1.53, 0), 0.07, 0.07], [Vector3(0, 1.6, 0), 0.05, 0.055]])
	_loft(tool, [[Vector3(0, 1.59, -0.02), 0.04, 0.06], [Vector3(0, 1.65, -0.01), 0.07, 0.09], [Vector3(0, 1.75, 0), 0.08, 0.1],
			[Vector3(0, 1.83, 0), 0.065, 0.085], [Vector3(0, 1.88, 0), 0.02, 0.03]])
	# Zeilen, die seitlich aus dem Bild laufen
	var random := RandomNumberGenerator.new()
	random.seed = 16
	for k in 22:
		var y := random.randf_range(0.05, 1.85)
		var low := random.randf_range(-1.1, -0.2)
		var high := random.randf_range(0.2, 1.1)
		var h := 0.008
		var bright := Color(TEAL, random.randf_range(0.15, 0.5))
		var tone := Color(1.0, 0.3, 0.2, 0.4) if k % 7 == 0 else bright
		var dark := Color(tone, 0.0)
		_quad(tool, [Vector3(low, y - h, 0), Vector3(0, y - h, 0), Vector3(0, y + h, 0), Vector3(low, y + h, 0)], [dark, tone, tone, dark], _facing())
		_quad(tool, [Vector3(0, y - h, 0), Vector3(high, y - h, 0), Vector3(high, y + h, 0), Vector3(0, y + h, 0)], [tone, dark, dark, tone], _facing())


## Normalen quer zum Blick, damit der Umrissfilter die Streifen stehen lässt.
static func _facing() -> Array[Vector3]:
	return [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]


# --- Gesteinsschichten -------------------------------------------------------

static func _build_strata(tool: SurfaceTool) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 15
	noise.frequency = 0.22
	noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	var h := Vector3(4.0, 2.3, 1.5)
	var surface := func(x: float, z: float) -> float:
		var peak := exp(-pow((x + 1.2) / 1.3, 2.0) - z * z * 0.25) * 1.5
		return 2.75 + peak + noise.get_noise_2d(x * 2.0, z * 2.0) * 0.55
	const COLUMNS := 44
	const ROWS := 12
	var at := func(i: int, j: int) -> Vector3:
		var x := (float(i) / COLUMNS * 2.0 - 1.0) * h.x * 0.96
		var z := (float(j) / ROWS * 2.0 - 1.0) * h.z * 0.94
		return Vector3(x, surface.call(x, z), z)
	for i in COLUMNS:
		for j in ROWS:
			var p: Array[Vector3] = [at.call(i, j + 1), at.call(i + 1, j + 1), at.call(i + 1, j), at.call(i, j)]
			var slope := absf((p[1] - p[0]).cross(p[3] - p[0]).normalized().dot(Vector3(0.6, 0.5, 0.62)))
			_quad(tool, p, [Color(TEAL, 0.04 + 0.34 * pow(1.0 - slope, 1.5))])
			if j % 2 == 0:
				_line(tool, p[3], p[2], 0.008, Color(TEAL, 0.5))
			if i % 3 == 0:
				_line(tool, p[3], p[0], 0.006, Color(TEAL, 0.35))
	# Schnittflächen mit den Schichten darunter
	var tones: Array[Color] = [Color(0.5, 0.8, 0.8, 0.45), Color(1.0, 0.62, 0.32, 0.55), Color(0.85, 0.42, 0.2, 0.3), Color(1.0, 0.72, 0.42, 0.6),
			Color(0.75, 0.34, 0.16, 0.25), Color(1.0, 0.5, 0.22, 0.5), Color(0.55, 0.2, 0.1, 0.25)]
	for z: float in [-0.94, 0.94]:
		for i in COLUMNS:
			for layer in tones.size():
				var p: Array[Vector3] = []
				for corner: Vector2i in [Vector2i(i, layer + 1), Vector2i(i + 1, layer + 1), Vector2i(i + 1, layer), Vector2i(i, layer)]:
					var x := (float(corner.x) / COLUMNS * 2.0 - 1.0) * h.x * 0.96
					var depth: float = float(corner.y) / tones.size()
					var top: float = surface.call(x, z * h.z)
					p.append(Vector3(x, lerpf(top, 0.5 + 0.25 * sin(x * 1.3), depth) + 0.12 * sin(x * 2.1 + corner.y) * depth, z * h.z))
				_quad(tool, p, [tones[layer]])
				_line(tool, p[3], p[2], 0.007, Color(1.0, 0.8, 0.55, 0.6) if layer else Color(TEAL, 1.0))
	# Glaskasten
	for x: float in [-1.0, 1.0]:
		for y: float in [0.0, 1.0]:
			_line(tool, Vector3(x * h.x, 0.2 + y * h.y * 2.0, -h.z), Vector3(x * h.x, 0.2 + y * h.y * 2.0, h.z), 0.014, Color(TEAL, 0.8))
		for z: float in [-1.0, 1.0]:
			_line(tool, Vector3(x * h.x, 0.2, z * h.z), Vector3(x * h.x, 0.2 + h.y * 2.0, z * h.z), 0.014, Color(TEAL, 0.8))
			_line(tool, Vector3(-h.x, 0.2 + (x + 1.0) * h.y, z * h.z), Vector3(h.x, 0.2 + (x + 1.0) * h.y, z * h.z), 0.014, Color(TEAL, 0.8))
	for z: float in [-1.0, 1.0]:
		_quad(tool, [Vector3(-h.x, 0.2, z * h.z), Vector3(h.x, 0.2, z * h.z), Vector3(h.x, 0.2 + h.y * 2.0, z * h.z), Vector3(-h.x, 0.2 + h.y * 2.0, z * h.z)], [Color(TEAL, 0.05)])


# --- Erdmodell ---------------------------------------------------------------

## Kugel mit Radius 1, ein Viertel ist bis zum Kern aufgeschnitten.
static func _build_globe(tool: SurfaceTool) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 8
	noise.frequency = 0.8
	const AROUND := 36
	const ROWS := 18
	var point := func(i: int, j: int, r := 1.0) -> Vector3:
		var turn := TAU * i / AROUND
		var tilt := PI * (float(j) / ROWS - 0.5)
		return Vector3(cos(turn) * cos(tilt), sin(tilt), sin(turn) * cos(tilt)) * r
	for i in AROUND:
		for j in ROWS:
			if i < AROUND / 4 and j >= ROWS / 2:
				continue
			var p: Array[Vector3] = [point.call(i, j), point.call(i + 1, j), point.call(i + 1, j + 1), point.call(i, j + 1)]
			var land := noise.get_noise_3dv(p[0] + p[2])
			_quad(tool, p, [Color(TEAL, 0.34) if land > 0.05 else Color(0.1, 0.4, 0.8, 0.09)])
			if i % 3 == 0:
				_line(tool, p[0], p[3], 0.003, Color(TEAL, 0.4))
			if j % 3 == 0:
				_line(tool, p[0], p[1], 0.003, Color(TEAL, 0.4))
	# Schalen in den drei Schnittflächen
	for face in 3:
		for shell in SHELLS.size():
			for k in 10:
				var p: Array[Vector3] = []
				for corner: Vector2 in [Vector2(SHELL_SIZES[shell], k), Vector2(SHELL_SIZES[shell + 1], k), Vector2(SHELL_SIZES[shell + 1], k + 1), Vector2(SHELL_SIZES[shell], k + 1)]:
					var a := corner.y / 10.0 * PI * 0.5
					var flat := Vector2(cos(a), sin(a)) * corner.x
					p.append([Vector3(flat.x, flat.y, 0), Vector3(0, flat.y, flat.x), Vector3(flat.x, 0, flat.y)][face])
				_quad(tool, p, [Color(SHELLS[shell], 0.75 - shell * 0.1)])
				_line(tool, p[1], p[2], 0.005, Color(1.0, 0.85, 0.6, 0.8))
