class_name TavenHeadForm
extends RefCounted
## Tavens Kopf als Ton: Schädel, Knochen und Weichteile sind einfache Körper, die weich
## ineinander übergehen. [method distance] sagt für jeden Punkt, wie weit er von der Haut
## entfernt ist, unter 0 liegt er im Kopf.
##
## Maße in Millimetern, gemessen von der Mitte zwischen den Augen: x zur Seite (Tavens
## linke Seite ist negativ), y nach oben, z nach vorn. [method to_model] rechnet um.

## Augenmitte und Halbmesser des Augapfels.
const EYE := Vector3(31.5, 0.0, 56.9)
const EYE_RADIUS := 13.8
## Dicke der Lider auf dem Augapfel.
const LID := 1.5
const EYE_HEIGHT := 1.740


static func to_model(p: Vector3) -> Vector3:
	return Vector3(p.x * 0.001, EYE_HEIGHT + p.y * 0.001, p.z * -0.001)


static func distance(at: Vector3) -> float:
	# Niemand ist ganz symmetrisch: Nase und Kinn stehen eine Spur schief.
	var p := Vector3(at.x + 0.8 * _bump(at.y, -28.0, 20.0) - 0.7 * _bump(at.y, -98.0, 25.0), at.y, at.z)
	var x := absf(p.x)
	# Über der Mitte abgerundet, damit dort keine Kante bleibt
	var s := Vector3(sqrt(x * x + 0.6), p.y + (0.7 if p.x < 0.0 else 0.0) * _bump(p.y, 14.0, 10.0), p.z)

	# --- Schädel ---
	var d := _egg(p, Vector3(0, 38, -14), Vector3(75, 69, 95))
	d = _join(d, _egg(s, Vector3(22, 30, 32), Vector3(35, 40, 45)), 16.0)
	if p.y < 20.0:
		d = _join(d, get_neck(p), 18.0)

	# Stirn und Hinterkopf sind damit fertig, der Rest liegt zu weit weg.
	if p.y > 62.0 or p.z < -60.0 and p.y > -30.0:
		return d

	# --- Knochen und Muskeln des Gesichts ---
	d = _join(d, _egg(p, Vector3(0, -30, 18), Vector3(55, 60, 57)), 18.0)
	d = _join(d, _egg(p, Vector3(0, -40, -8), Vector3(65, 62, 46)), 22.0)
	d = _join(d, _egg(p, Vector3(0, -80, 24), Vector3(48, 28, 44)), 16.0)
	# Unterkiefer: Winkel und Körper, darüber der Kaumuskel
	d = _join(d, _rod(s, Vector3(51, -70, 4), Vector3(19, -101, 60), 9.0, 11.0), 16.0)
	d = _join(d, _egg(s, Vector3(52, -48, 12), Vector3(11, 27, 19)), 16.0)
	# Breites Kinn mit zwei Höckern
	d = _join(d, _egg(p, Vector3(0, -99, 62), Vector3(24, 15, 21)), 10.0)
	d = _join(d, _egg(s, Vector3(12, -103, 66), Vector3(11, 9, 13)), 9.0)
	# Jochbein, Jochbogen, Rand der Augenhöhle, darunter die Wange
	d = _join(d, _egg(s, Vector3(46, -20, 45), Vector3(16, 10, 16)), 18.0)
	d = _join(d, _rod(s, Vector3(54, -15, 34), Vector3(62, -10, -4), 6.0, 5.0), 20.0)
	d = _join(d, _rod(s, Vector3(20, -19, 62), Vector3(44, -16, 53), 7.0, 7.0), 14.0)
	d = _join(d, _egg(s, Vector3(38, -54, 40), Vector3(19, 26, 25)), 20.0)
	# Zahnbogen
	d = _join(d, _egg(p, Vector3(0, -67, 48), Vector3(35, 26, 35)), 10.0)

	if p.z < 24.0:
		return d

	# --- Stirnwulst und Augenhöhlen ---
	d = _join(d, _rod(s, Vector3(9, 13, 74), Vector3(34, 16.5, 68), 7.5, 7.0), 10.0)
	d = _join(d, _rod(s, Vector3(34, 16.5, 68), Vector3(53, 8, 48), 7.0, 6.0), 12.0)
	d = _join(d, _egg(p, Vector3(0, 14, 74), Vector3(14, 11, 8)), 7.0)
	d = _join(d, _egg(s, Vector3(51, -3, 47), Vector3(9, 12, 10)), 10.0)
	d = _cut(d, _egg(s, Vector3(31, -1, 82), Vector3(16.5, 10.5, 15.0)), 9.0)
	d = _cut(d, _egg(s, Vector3(17.5, 0, 82), Vector3(5.5, 8.5, 13)), 7.0)

	# --- Nase ---
	d = _join(d, _rod(s, Vector3(5, -2, 66), Vector3(9.5, -30, 75), 6.6, 8.4), 10.0)
	d = _join(d, _rod(p, Vector3(0, 8, 73), Vector3(0, -25, 89.5), 5.2, 6.4), 7.0)
	d = _join(d, _egg(p, Vector3(0, -32.0, 90.5), Vector3(8.8, 7.4, 11.0)), 6.0)
	d = _join(d, _egg(p, Vector3(0, -38.0, 86.0), Vector3(6.4, 5.2, 11.0)), 5.0)
	d = _join(d, _egg(s, Vector3(11.8, -35.8, 81.5), Vector3(5.6, 6.0, 9.5)), 5.4)
	d = _cut(d, _egg(s, Vector3(7.3, -42.6, 87.5), Vector3(3.5, 3.6, 6.5)), 3.0)

	# --- Falten und Polster um den Mund ---
	d = _join(d, _egg(s, Vector3(34, -35, 55), Vector3(15, 18, 16)), 16.0)
	d = _cut(d, _rod(s, Vector3(20, -36, 83), Vector3(32, -62, 76.5), 1.6, 1.4), 8.0)

	# --- Mund ---
	d = _join(d, _rod(s, Vector3(0, -61.2, 83.0), Vector3(12.5, -62.2, 78.8), 5.2, 4.4), 4.0)
	d = _join(d, _rod(s, Vector3(12.5, -62.2, 78.8), Vector3(23.5, -66.4, 69.0), 4.4, 2.2), 5.0)
	d = _join(d, _rod(s, Vector3(0, -72.2, 82.0), Vector3(12, -71.6, 78.2), 6.0, 4.9), 4.0)
	d = _join(d, _rod(s, Vector3(12, -71.6, 78.2), Vector3(22.5, -67.8, 69.0), 4.9, 2.2), 5.0)
	d = _cut(d, _rod(p, Vector3(0, -46, 92.5), Vector3(0, -56, 92), 2.6, 3.0), 4.0)
	d = _cut(d, _rod(s, Vector3(0, -66.2, 90.0), Vector3(12.5, -66.3, 85.2), 1.5, 1.5), 2.2)
	d = _cut(d, _rod(s, Vector3(12.5, -66.3, 85.2), Vector3(25, -68.4, 73.0), 1.5, 1.6), 2.6)
	d = _cut(d, _rod(s, Vector3(0, -84.5, 90.5), Vector3(14, -84, 87), 6.0, 5.0), 9.0)

	# --- Geschlossene Lider über dem Augapfel, Lidfurche ---
	var lid := (s - EYE).length() - EYE_RADIUS - LID
	d = _join(d, lid, 7.0)
	d = _join(d, _rod(s, Vector3(20, 11.0, 69.0), Vector3(46, 8.5, 60.5), 4.0, 4.0), 6.0)
	d = _cut(d, _rod(s, Vector3(20, 5.5, 72.5), Vector3(32, 8.2, 72.6), 0.7, 0.8), 2.2)
	d = _cut(d, _rod(s, Vector3(32, 8.2, 72.6), Vector3(46, 3.6, 66.0), 0.8, 0.7), 2.2)
	return d


## Hals: Kopfnicker vom Ohr zur Brust, vorn der Kehlkopf.
static func get_neck(p: Vector3) -> float:
	var s := Vector3(absf(p.x), p.y, p.z)
	var middle := Vector2(p.x / 57.0, (p.z + 22.0 + 0.05 * (p.y + 120.0)) / 58.0)
	var d := maxf((middle.length() - 1.0) * 56.0, p.y - 5.0)
	d = _join(d, _rod(s, Vector3(52, -38, -26), Vector3(15, -182, 34), 9.0, 7.0), 9.0)
	d = _join(d, _rod(p, Vector3(0, -116, 20), Vector3(0, -185, 30), 13.0, 13.0), 10.0)
	return _join(d, _egg(p, Vector3(0, -137, 36), Vector3(7.5, 10, 6.5)), 7.0)


## Erster Punkt der Haut auf dem Weg von außen nach innen: Abstand von [param from] in
## Richtung [param way].
static func find_radius(from: Vector3, way: Vector3, outside := 135.0) -> float:
	var radius := outside
	for step in 60:
		var gap := distance(from + way * radius)
		radius -= gap * 0.9
		if absf(gap) < 0.004 or radius < 0.0:
			break
	return maxf(radius, 0.0)


## Erster Punkt der Haut auf dem Weg von innen nach außen, für die Lider.
static func find_exit(from: Vector3, way: Vector3, inside: float) -> float:
	var radius := inside
	for step in 40:
		var gap := distance(from + way * radius)
		radius -= gap * 0.9
		if absf(gap) < 0.004 or radius > 40.0:
			break
	return radius


static func get_normal(p: Vector3, reach := 0.35) -> Vector3:
	var a := Vector3(1, -1, -1)
	var b := Vector3(-1, -1, 1)
	var c := Vector3(-1, 1, -1)
	return (a * distance(p + a * reach) + b * distance(p + b * reach) + c * distance(p + c * reach)
			+ Vector3.ONE * distance(p + Vector3.ONE * reach)).normalized()


## Wie frei die Stelle liegt: 1 = offen, gegen 0 = tief in einer Falte.
static func get_openness(p: Vector3, normal: Vector3) -> float:
	const REACH: PackedFloat32Array = [1.5, 4.0, 9.0, 18.0, 32.0]
	const SHARE: PackedFloat32Array = [0.22, 0.24, 0.24, 0.18, 0.12]
	var open := 0.0
	for k in 5:
		open += SHARE[k] * clampf(distance(p + normal * REACH[k]) / REACH[k], 0.0, 1.0)
	return open


# --- Körper --------------------------------------------------------------------

static func _egg(p: Vector3, center: Vector3, radii: Vector3) -> float:
	var q := (p - center) / radii
	var a := q.length()
	return a * (a - 1.0) / maxf((q / radii).length(), 0.0001)


## Stab von [param a] nach [param b] mit Halbmessern an beiden Enden.
static func _rod(p: Vector3, a: Vector3, b: Vector3, from: float, to: float) -> float:
	var way := b - a
	var t := clampf((p - a).dot(way) / way.length_squared(), 0.0, 1.0)
	return (p - a - way * t).length() - lerpf(from, to, t)


static func _join(a: float, b: float, soft: float) -> float:
	var h := maxf(soft - absf(a - b), 0.0) / soft
	return minf(a, b) - h * h * soft * 0.25


static func _cut(a: float, b: float, soft: float) -> float:
	return -_join(-a, b, soft)


static func _bump(value: float, center: float, width: float) -> float:
	var offset := (value - center) / width
	return exp(-offset * offset)
