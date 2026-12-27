class_name LevelRoute
extends RefCounted
## Baut den Laufweg eines Levels Stück für Stück. Jedes Stück schließt an das vorige an
## und trägt sich selbst in [LevelPath] ein. Dadurch passen Strecke, Rücksetzpunkte und
## Testlauf immer zusammen.

enum Support { TRESTLE, PIER, ROCK, FLOAT, NONE }

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const RUN := 0.34

var path := LevelPath.new()
var checkpoints: Array[Array] = []
## Anschlusspunkt und Blickrichtung des nächsten Stücks. Blick 0 = nach -Z.
var position := Vector3.ZERO
var yaw := 0.0
## Bis hier reichen Stützen hinab.
var base := -20.0
var support := Support.TRESTLE
var accent := AMBER
var rail := LevelKit.YELLOW
## Aus für Flächen in geschlossenen Räumen, dort halten die Wände.
var has_railing := true
var stone := Color.WHITE
var stone_surface := Surface.ROCK
## Farbe der Tunnelwände und Rahmen.
var wall := LIGHT

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var depths: LevelDepths
## Nur in Bauplänen gesetzt, die Güterwagen und Betonbrücken verwenden.
var crust: LevelCrust
var _tunnels: Array[Array] = []
var _count := 0


func _init(geometry: LevelGeometry, level_kit: LevelKit, industry: LevelIndustry, start := Vector3.ZERO) -> void:
	g = geometry
	kit = level_kit
	works = industry
	depths = LevelDepths.new(g)
	position = start


func forward() -> Vector3:
	return Vector3(-sin(yaw), 0, -cos(yaw))


func right() -> Vector3:
	return Vector3(cos(yaw), 0, -sin(yaw))


## Punkt relativ zum Anschluss: x nach rechts, z nach vorn.
func at(x: float, z: float, y := 0.0) -> Vector3:
	return position + right() * x + forward() * z + Vector3.UP * y


## Rücksetzpunkt auf dem zuletzt gebauten Stück, mit Blick auf das nächste.
func checkpoint(ahead := -2.4) -> void:
	checkpoints.append([position + forward() * ahead + Vector3.UP * 0.05, position + forward() * (ahead + 8.0)])


func _mark(point: Vector3) -> void:
	path.points.append(point)


# --- Stücke ------------------------------------------------------------------

## Fläche mit Geländer und Einrichtung. [param exit]: -1 = links hinaus, 0 = geradeaus,
## 1 = rechts hinaus. [param shift] verschiebt die Fläche quer zum Weg.
func platform(length: float, width: float, exit := 0, shift := 0.0, dressed := true, thickness := 0.8) -> Vector3:
	_count += 1
	var center := at(shift, length * 0.5)
	var h := Vector2(width, length) * 0.5
	var side_z := -h.y + 3.2
	g.push(center, yaw)
	works.platform(Vector3.ZERO, Vector2(width, length), thickness)
	# Geländer rundum, offen am Eingang und am Ausgang
	_edge(Vector3(-h.x, 0, h.y), Vector3(h.x, 0, h.y), h.x - shift)
	_edge(Vector3(h.x, 0, h.y), Vector3(h.x, 0, -h.y), h.y - side_z if exit == 1 else INF)
	_edge(Vector3(h.x, 0, -h.y), Vector3(-h.x, 0, -h.y), h.x + shift if exit == 0 else INF)
	_edge(Vector3(-h.x, 0, -h.y), Vector3(-h.x, 0, h.y), side_z + h.y if exit == -1 else INF)
	for side: float in [-1.0, 1.0]:
		for k in maxi(1, roundi(length / 6.0)):
			var z := h.y - length * (k + 0.5) / maxi(1, roundi(length / 6.0))
			kit.light_strip(Vector3(side * (h.x + 0.16), -thickness * 0.45, z - 0.8), Vector3(side * (h.x + 0.16), -thickness * 0.45, z + 0.8), Vector3(side, 0, 0), accent, 8.0, 0.18, 11.0)
	if dressed and width > 7.0 and length > 7.0:
		_dress(h, shift, exit)
	g.pop()
	_hold(center + Vector3.DOWN * thickness, Vector2(width, length))
	_mark(at(0, 1.0))
	if width >= 8.0 and length >= 8.0:
		path.fields.append(Vector4(center.x, center.y, center.z, minf(h.x, h.y) - 1.5))
	if exit == 0:
		if absf(shift) > 2.0:
			_mark(center)
		position = at(0, length)
	else:
		_mark(center + (at(0, h.y - side_z) - position) * 1.0 - forward() * h.y - right() * shift)
		var out := center + right() * h.x * exit - forward() * side_z
		position = out
		yaw -= exit * PI * 0.5
	_mark(position - forward() * 1.0)
	return center


## Geländer von a nach b mit einer Öffnung im Abstand [param gate] (INF = keine).
func _edge(a: Vector3, b: Vector3, gate: float) -> void:
	if not has_railing:
		return
	var length := a.distance_to(b)
	var along := (b - a) / length
	var inward := Vector3(along.z, 0, -along.x) * -0.12
	inward = -inward if (a + inward).length() > a.length() + 0.001 else inward
	for part: Vector2 in [Vector2(0.12, minf(gate - 2.3, length - 0.12)), Vector2(gate + 2.3, length - 0.12)]:
		if part.y - part.x > 0.5:
			kit.railing([a + along * part.x + inward, a + along * part.y + inward], rail, part.y - part.x > 5.0)


func _dress(h: Vector2, shift: float, exit: int) -> void:
	var exit_point := Vector2(-shift, -h.y) if exit == 0 else Vector2(h.x * exit, -h.y + 3.2)
	var entry := Vector2(-shift, h.y)
	var placed := 0
	for corner: Vector2 in [Vector2(1, 1), Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1)]:
		var spot := corner * (h - Vector2(1.9, 1.9))
		var middle := Geometry2D.get_closest_point_to_segment(spot, entry, Vector2(-shift, exit_point.y))
		var other := Geometry2D.get_closest_point_to_segment(spot, Vector2(-shift, exit_point.y), exit_point)
		if minf(spot.distance_to(middle), spot.distance_to(other)) < 3.6:
			continue
		placed += 1
		match (placed + _count) % 3:
			0: kit.crate_stack(Vector3(spot.x - corner.x * 0.6, 0, spot.y), 0.0 if corner.y > 0 else PI, h.x > 6.0)
			1: kit.bollard(Vector3(spot.x + corner.x * 0.8, 0, spot.y + corner.y * 0.8), 2.2, accent)
			2: kit.console(Vector3(spot.x, 0, spot.y + corner.y * 0.6), 0.0 if corner.y < 0 else PI, 1.8, LevelKit.TEAL)
	works.grate(Vector3(-shift, 0, h.y * 0.3), Vector2(2.2, h.y * 0.7))
	kit.paint_line([Vector3(-shift - 1.7, 0, h.y - 0.4), Vector3(-shift - 1.7, 0, 0.6 - h.y)], 0.2, LevelKit.HAZARD if _count % 2 == 0 else Color(LevelKit.YELLOW, 1.0))


## Steg, bei Bedarf ansteigend oder fallend.
func deck(length: float, rise := 0.0, width := 4.0) -> void:
	var target := at(0, length, rise)
	works.deck(position, target, width)
	var count := floori(length / 13.0)
	for k in count:
		var t := (k + 0.5) / count
		_hold(position.lerp(target, t) + Vector3.DOWN * 1.4, Vector2(2.6, 2.6), true)
	position = target
	_mark(position - forward() * 0.7)


## Lücke zum Überspringen. Mehr als 2,4 m sind aus dem Lauf nur noch knapp zu schaffen.
func gap(distance := 2.2, rise := 0.0) -> void:
	position = at(0, distance, rise)
	_mark(at(0, 0.8))


## Steg mit [param breaks] Bruchstellen.
func broken_deck(length: float, breaks: int, rise := 0.0) -> void:
	var piece := (length - breaks * 2.2) / (breaks + 1)
	for k in breaks + 1:
		deck(piece, rise / (breaks + 1))
		if k < breaks:
			gap()


func stairs(height: float, width := 4.0) -> void:
	var length := roundi(absf(height) / 0.19) * RUN
	var target := at(0, length, height)
	if height > 0.0:
		kit.stairs(position, yaw, width, height, RUN, Surface.PLATES)
	else:
		kit.stairs(target, yaw + PI, width, -height, RUN, Surface.PLATES)
	position = target
	_mark(position)


## Einzelne Trittfläche, schwebend oder an Seilen. [param glass] legt eine Glasscheibe in den Rahmen.
func slab(size := 4.0, rise := 0.0, cable := 0.0, glass := false) -> void:
	position += Vector3.UP * rise
	var center := at(0, size * 0.5)
	g.push(center, yaw)
	if glass:
		_glass(size)
	else:
		works.platform(Vector3.ZERO, Vector2(size, size), 0.5)
	for side: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(side * (size * 0.5 + 0.16), -0.25, -size * 0.3), Vector3(side * (size * 0.5 + 0.16), -0.25, size * 0.3), Vector3(side, 0, 0), accent, 8.0, 0.2, 9.0)
		if cable > 0.0:
			for z: float in [-0.44, 0.44]:
				g.tube(Surface.STEEL, [Vector3(side * size * 0.44, 0, z * size), Vector3(side * size * 0.2, cable, z * size * 0.5)], 0.06, 5, Color(0.12, 0.12, 0.13))
	g.pop()
	if cable <= 0.0:
		_hover(center + Vector3.DOWN * 0.5, size)
	_mark(center)
	position = at(0, size)


func _glass(size: float) -> void:
	var h := size * 0.5
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(side * (h - 0.15), -0.25, 0), Vector3(0.3, 0.5, size), 0.04, true, DARK)
		g.box(Surface.STEEL, Vector3(0, -0.25, side * (h - 0.15)), Vector3(size - 0.6, 0.5, 0.3), 0.04, true, DARK)
	g.box(Surface.STEEL, Vector3(0, -0.3, 0), Vector3(0.16, 0.3, size - 0.6), 0.0, false, DARK)
	g.box(Surface.STEEL, Vector3(0, -0.3, 0), Vector3(size - 0.6, 0.3, 0.16), 0.0, false, DARK)
	var r := h - 0.3
	g.quad(Surface.PANE, Vector3(-r, -0.02, r), Vector3(r, -0.02, r), Vector3(r, -0.02, -r), Vector3(-r, -0.02, -r), Color(accent.lerp(LevelKit.TEAL, 0.8) * 0.6, 0.34), 9.0)
	g.add_box_solid(Vector3(0, -0.25, 0), Vector3(size, 0.5, size))


## Entgleister Güterwagen, über dessen Dach der Weg führt.
func wagon(length := 9.0, rise := 0.0, color := LevelCrust.RED_PAINT) -> void:
	position += Vector3.UP * rise
	var center := at(0, length * 0.5)
	crust.freight(center + Vector3.DOWN * LevelCrust.FREIGHT_HEIGHT, yaw, length, color)
	_count += 1
	if center.y - LevelCrust.FREIGHT_HEIGHT > base + 1.0:
		depths.mesa(center + Vector3.DOWN * (LevelCrust.FREIGHT_HEIGHT + 0.1), length * 0.42, center.y - LevelCrust.FREIGHT_HEIGHT - base, 260 + _count, stone, 1.35, stone_surface)
	_mark(at(0, 0.8))
	position = at(0, length)
	_mark(at(0, -0.8))


## Betonbrücke mit [param breaks] Bruchstellen zum Überspringen.
func bridge(length: float, breaks := 0, width := 5.0) -> void:
	var piece := (length - breaks * 2.1) / (breaks + 1)
	for k in breaks + 1:
		crust.concrete_deck(position, at(0, piece), width, base, k > 0, k < breaks)
		position = at(0, piece)
		_mark(at(0, -0.7))
		if k < breaks:
			gap(2.1)


## Container, über dessen Dach der Weg führt. Darunter stehen weitere bis zum Boden.
func cargo(length := 6.4, rise := 0.0, color := LevelCrust.RED_PAINT) -> void:
	position += Vector3.UP * rise
	var size := Vector3(3.4, 2.9, length)
	var center := at(0, length * 0.5)
	_count += 1
	var colors: Array[Color] = [LevelCrust.GREY_PAINT, LevelCrust.BLUE_PAINT, LevelCrust.RED_PAINT]
	var level := 0
	while center.y - size.y * (level + 1) > base - 1.0:
		var tone := color if level == 0 else colors[(_count + level) % 3]
		crust.container(center + Vector3.DOWN * size.y * (level + 1), yaw + (0.0 if level == 0 else 0.06 * sin(_count * 2.3 + level)), tone, size, level == 0)
		level += 1
	_mark(at(0, 0.8))
	position = at(0, length)
	_mark(at(0, -0.8))


## Laufendes Förderband. [param speed] in m/s, negativ läuft es dem Weg entgegen.
func belt(length: float, speed := 2.4, width := 3.8) -> void:
	var target := at(0, length)
	crust.roller_belt(position, target, width, base)
	path.belts.append_array([position, target])
	path.belt_motion.append(Vector2(width - 0.3, speed))
	_mark(at(0, 0.7))
	for k in range(1, floori(length / 6.0)):
		_mark(at(0, k * 6.0))
	position = target
	_mark(at(0, -0.7))


## Steg, dessen Bodenfelder nacheinander im Takt schalten. [param beat] ist der Versatz
## von Feld zu Feld in Sekunden, dazwischen bleibt sicherer Boden.
func trap_deck(count: int, width := 5.0, beat := 0.9, length := 4.2, rest := 2.2) -> void:
	for k in count:
		traps(at(0, rest + length * 0.5 + k * (length + rest)), Vector2(width - 0.7, length), k * beat)
	deck(rest + count * (length + rest), 0.0, width)


## Einzelnes Bodenfeld in Blickrichtung des Wegs.
func traps(center: Vector3, size: Vector2, phase: float) -> void:
	path.plates.append(Vector4(center.x, center.y, center.z, phase))
	path.plate_sizes.append(Vector3(size.x, size.y, yaw))


## Holowand quer über den Weg, [param ahead] Meter vor dem Anschluss.
func holo(ahead: float, width := 5.2, height := 3.2) -> void:
	var spot := at(0, ahead)
	path.holo_gates.append(Vector4(spot.x, spot.y, spot.z, path.holo_gates.size() * 1.1))
	path.holo_sizes.append(Vector3(width, height, yaw))


## Gebogener Steg um einen Abgrund. [param turn] im Bogenmaß, positiv = nach links.
func arc(radius: float, turn: float, width := 6.0) -> Vector3:
	var center := position - right() * radius * signf(turn)
	var start := atan2(position.z - center.z, position.x - center.x)
	var end := start - turn
	var low := minf(start, end)
	var high := maxf(start, end)
	var parts := maxi(3, roundi(absf(turn) * radius / 2.4))
	var h := width * 0.5
	g.push(center)
	g.ring(Surface.PLATES, radius - h, radius + h, -0.5, 0.0, low, high, parts, true)
	for edge: float in [radius - h, radius + h]:
		g.ring(Surface.STEEL, edge - 0.16, edge + 0.16, -0.9, 0.05, low, high, parts, false, DARK)
		var rail_points := PackedVector3Array()
		var inside := 0.2 if edge < radius else -0.2
		for k in parts + 1:
			rail_points.append(LevelGeometry.polar(edge + inside, lerpf(low, high, float(k) / parts)))
		kit.railing(rail_points, rail)
	kit.paint_ring(Vector3.ZERO, radius - h + 0.7, 0.5, low, high, LevelKit.HAZARD)
	for k in parts:
		var a := lerpf(low, high, (k + 0.5) / parts)
		if k % 3 == 1:
			var spot := LevelGeometry.polar(radius - h + 0.4, a, 0.2)
			var side := LevelGeometry.polar(0.5, a + PI * 0.5)
			kit.light_strip(spot - side, spot + side, LevelGeometry.polar(1.0, a), accent, 9.0, 0.16, 12.0)
			g.push(LevelGeometry.polar(radius + h * 0.35, a), -a)
			works.grate(Vector3.ZERO, Vector2(1.6, 3.4))
			g.pop()
	g.pop()
	for k in maxi(1, roundi(absf(turn) * radius / 15.0)):
		var a := lerpf(start, end, (k + 0.5) / maxi(1, roundi(absf(turn) * radius / 15.0)))
		_hold(center + LevelGeometry.polar(radius, a) + Vector3.DOWN * 0.5, Vector2(3, 3), true)
	for k in range(1, parts + 1):
		_mark(center + LevelGeometry.polar(radius, lerpf(start, end, float(k) / parts)))
	position = center + LevelGeometry.polar(radius, end)
	yaw += turn
	return center


## Zone mit dichtem Dunst um den Punkt [param ahead] Meter vor dem Anschluss.
func haze(ahead: float, radius: float) -> void:
	var spot := at(0, ahead)
	path.haze.append(Vector4(spot.x, spot.y, spot.z, radius))


## Zone, in der Druckwellen auftreten, um den Punkt [param ahead] Meter vor dem Anschluss.
func pressure(ahead: float, radius: float) -> void:
	var spot := at(0, ahead)
	path.pressure.append(Vector4(spot.x, spot.y, spot.z, radius))


## Zone mit herabstürzenden Trümmern um den Punkt [param ahead] Meter vor dem Anschluss.
func debris(ahead: float, radius: float) -> void:
	var spot := at(0, ahead)
	path.debris.append(Vector4(spot.x, spot.y, spot.z, radius))


## Schutzfeld gegen Druckwellen. Mit [param shifts] wechselt es sich mit anderen ab.
func shelter(center: Vector3, radius := 3.4, shifts := false) -> void:
	path.shelters.append(Vector4(center.x, center.y, center.z, radius))
	path.shelter_shifts.append(1 if shifts else 0)


## Metallblock, der quer zum Weg pendelt. Neben ihm müssen auf einer Seite 1,3 m frei bleiben.
func magnet(ahead: float, swing: float, phase := 0.0) -> void:
	var spot := at(0, ahead)
	path.magnets.append(Vector4(spot.x, spot.y, spot.z, yaw))
	path.magnet_motion.append(Vector2(swing, phase))


## Platte, die kurz nach dem Betreten wegbricht. [param rise] hebt sie an.
func crumble(kind := CrumblingPlate.Kind.GLASS, rise := 0.0) -> void:
	position += Vector3.UP * rise
	var center := at(0, CrumblingPlate.SIZE * 0.5)
	path.crumbles.append(Vector4(center.x, center.y, center.z, yaw))
	path.crumble_kinds.append(kind)
	_mark(center)
	position = at(0, CrumblingPlate.SIZE)


## Dach eines Zugwagens. Davor bleibt die Kupplung als Lücke.
func car(length := 18.0, gear := 0, engine := false) -> void:
	var center := at(0, length * 0.5)
	g.push(center, yaw)
	crust.express_car(Vector3.ZERO, length, engine)
	for k in gear:
		crust.roof_gear(Vector3((1.15 if k % 2 else -1.15), 0, length * (0.32 - 0.64 * (k + 0.5) / gear)), k)
	g.pop()
	_mark(at(0, 0.8))
	position = at(0, length)
	_mark(at(0, -0.8))


## Felsblock im Weg, oben eben.
func rock(radius := 2.7, rise := 0.0) -> void:
	position += Vector3.UP * rise
	var center := at(0, radius)
	_count += 1
	depths.mesa(center, radius, center.y - base, 200 + _count, stone, 1.4, stone_surface)
	_mark(center)
	position = at(0, radius * 2.0 - 0.3)


## Großes natürliches Plateau. Der Ausgang liegt [param turn] (Bogenmaß) nach links gedreht.
func plateau(radius: float, turn := 0.0) -> Vector3:
	var center := at(0, radius - 0.6)
	_count += 1
	depths.mesa(center, radius, center.y - base, 200 + _count, stone, 1.3, stone_surface)
	_mark(at(0, 2.0))
	_mark(center)
	path.fields.append(Vector4(center.x, center.y, center.z, radius - 2.5))
	yaw += turn
	position = center + forward() * (radius - 0.9)
	_mark(position - forward() * 1.5)
	return center


## Röhre samt Boden und Portalen an beiden Enden.
func tunnel(length: float, profile := PackedVector2Array(), portal_depth := 5.0, lamp := AMBER, surface := Surface.ARMOR) -> void:
	if profile.is_empty():
		profile = LevelIndustry.chamfer(8, 6.4, 1.9)
	var width := profile[0].x * 2.0
	g.push(position, yaw)
	g.box(Surface.PLATES, Vector3(0, -0.5, -length * 0.5), Vector3(width + 1.6, 1.0, length + 0.4), 0.0, true)
	works.tunnel(profile, length, 5.4, 0.45, wall, lamp, surface)
	works.shell(profile, 1.3, length, wall, surface)
	works.frame(profile, 2.6, 0.8, portal_depth, wall, surface)
	g.push(Vector3(0, 0, -length), PI)
	works.frame(profile, 2.6, 0.8, portal_depth, wall, surface)
	g.pop()
	var top := 0.0
	for p in profile:
		top = maxf(top, p.y)
	kit.light_strip(Vector3(-1.6, top + 1.2, 0.84), Vector3(1.6, top + 1.2, 0.84), Vector3.BACK, lamp, 14.0, 0.34, 16.0)
	for k in floori(length / 11.0):
		works.grate(Vector3(0, 0, -6.0 - k * 11.0), Vector2(2.4, 6.0))
	g.pop()
	for k in floori(length / 14.0) + 1:
		_hold(at(0, length * (k + 0.5) / (floori(length / 14.0) + 1)) + Vector3.DOWN, Vector2(3, 3), true)
	_tunnels.append([position, yaw, length, width * 0.5 + 1.8, top + 1.8])
	_mark(at(0, 1.5))
	position = at(0, length)
	_mark(position)


## Für Felswände: true, wo ein Tunnel hindurchführt.
func is_tunnel(point: Vector3) -> bool:
	for item in _tunnels:
		var local: Vector3 = (point - item[0]).rotated(Vector3.UP, -item[1])
		if absf(local.x) < item[3] and local.y > -3.0 and local.y < item[4] and local.z < 5.0 and local.z > -item[2] - 5.0:
			return true
	return false


## Wie [method is_tunnel], aber für Punkte relativ zu [param origin] in Blickrichtung.
func is_tunnel_from(point: Vector3, origin: Vector3) -> bool:
	return is_tunnel(origin + point.rotated(Vector3.UP, yaw))


## Ringsteg um ein Bauwerk. Führt links ([param side] = 1) oder rechts (-1) herum und
## verlässt den Ring [param turn] nach links gedreht. Liefert die Mitte des Rings.
func ring(inner: float, outer: float, turn := 0.0, side := 1.0) -> Vector3:
	var center := at(0, outer - 0.1)
	var entry := atan2(-forward().z, -forward().x)
	yaw += turn
	var exit := atan2(forward().z, forward().x)
	works.ring_walk(center, inner, outer, [entry, exit])
	var way := wrapf(exit - entry, 0.0, TAU)
	if side < 0.0:
		way -= TAU
	var middle := (inner + outer) * 0.5 + 0.4
	var steps := maxi(3, ceili(absf(way) / 0.5))
	for k in steps + 1:
		_mark(center + LevelGeometry.polar(middle, entry + way * k / steps))
	position = center + forward() * (outer - 0.1)
	_mark(position - forward() * 0.6)
	path.fields.append(Vector4(center.x, center.y, center.z, 0.0))
	return center


## Legt die Bossarena an und liefert ihre Mitte.
func arena(radius: float) -> Vector3:
	path.arena = at(0, radius)
	path.arena_radius = radius
	path.arena_yaw = yaw
	_mark(at(0, 6.0))
	_mark(at(0, radius * 0.45))
	return path.arena


# --- Stützen -----------------------------------------------------------------

func _hold(top: Vector3, size: Vector2, slim := false) -> void:
	var height := top.y - base
	match support:
		Support.TRESTLE:
			if slim or minf(size.x, size.y) < 7.0:
				works.trestle(top, height, Vector2(2.6, 2.6), yaw)
			else:
				for x: float in [-0.36, 0.36]:
					for z: float in [-0.36, 0.36]:
						works.trestle(top + right() * x * size.x + forward() * z * size.y, height, Vector2(2.4, 2.4), yaw)
		Support.PIER:
			var width := 2.4 if slim else minf(size.x * 0.5, 7.0)
			kit.pier(top + Vector3.DOWN * height, yaw, height, Vector2(width * 0.8, width * 0.7), Vector2(width * 1.3, width), false, DARK * 1.2)
			if not slim:
				for side: float in [-1.0, 1.0]:
					var face := right() * side * (width * 0.56)
					kit.light_strip(top + face + Vector3.DOWN * 5.0, top + face + Vector3.DOWN * 2.4, right() * side, accent, 14.0, 0.36, 16.0)
		Support.ROCK:
			if slim:
				depths.mesa(top + Vector3.DOWN * 0.2, 1.7, height, 300 + _count * 3 + path.points.size(), stone, 1.7, stone_surface)
			else:
				depths.mesa(top + Vector3.DOWN * 0.1, minf(size.x, size.y) * 0.46, height, 300 + _count, stone, 1.35, stone_surface)
		Support.FLOAT:
			if not slim:
				_hover(top, minf(size.x, size.y))


## Schwebetriebwerke unter einer Fläche.
func _hover(top: Vector3, size: float) -> void:
	g.push(top, yaw)
	g.cylinder(Surface.ARMOR, Vector3(0, -0.7, 0), size * 0.2, size * 0.36, 0.7, 12, false, DARK)
	g.push(Vector3(0, -0.72, 0), 0.0, PI)
	g.cylinder(Surface.GLOW, Vector3.ZERO, size * 0.17, size * 0.17, 0.03, 12, false, Color(accent, 1.0))
	g.pop()
	works.light_shaft(Vector3(0, -4.5, 0), 3.8, size * 0.5, Color.BLACK, Color(accent * 0.35, 0.5))
	g.add_lamp(Vector3(0, -1.6, 0), accent, 24.0, 12.0)
	g.pop()
