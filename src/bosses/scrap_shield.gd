class_name ScrapShield
extends Node3D
## Metalltrümmer, die ein magnetischer Boss an sich zieht. Sie kreisen in zwei Ringen um
## ihn und fangen Schüsse ab. Ein umgepolter Generator reißt sie zu sich.

const SHAPES: Array[PackedScene] = [preload("res://src/bosses/models/scrap_plate.scn"), preload("res://src/bosses/models/scrap_beam.scn")]
const PER_RING := 7
const RADIUS := 4.1
const RETURN_TIME := 3.2

class Piece:
	var model: MachineModel
	var zone: HitZone
	var ring := 0
	var slot := 0
	var place := Vector3.ZERO
	var turn := Basis.IDENTITY
	## So lange ist das Teil fort, nachdem es geworfen wurde.
	var away := 0.0

class Blocker extends HitZone:
	var piece: Piece

	func take_hit(hit: Hit) -> bool:
		piece.model.flash(0.8)
		Sound.play(&"shield_hit", hit.position, -9.0, 0.2)
		if Battle.current:
			Battle.current.effects.sparks(hit.position, -hit.direction, Color(1.0, 0.7, 0.4), 0.5)
		return false

var spin_speed := 1.0
## Punkt, an dem die Teile gerade hängen. INF = sie kreisen um den Boss.
var magnet := Vector3.INF

var _boss: Boss
var _pieces: Array[Piece] = []
var _angle := 0.0
var _time := 0.0


func _init(boss: Boss) -> void:
	_boss = boss
	for ring in 2:
		for slot in PER_RING:
			var piece := Piece.new()
			piece.ring = ring
			piece.slot = slot
			piece.model = MachineModel.new(SHAPES[(slot + ring) % 2])
			piece.model.scene.scale = Vector3.ONE * randf_range(0.85, 1.15)
			piece.model.scene.rotation.z = randf() * TAU
			var zone := Blocker.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(1.9, 1.9, 0.5)
			zone.setup(boss, shape)
			zone.piece = piece
			piece.zone = zone
			piece.model.add_child(zone)
			add_child(piece.model)
			_pieces.append(piece)


func _ready() -> void:
	for piece in _pieces:
		piece.place = _get_center() + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(9.0, 15.0) + Vector3.DOWN * 3.0


## Löst das Teil, das der Figur am nächsten ist, und liefert seinen Ort.
## Vector3.INF = keins mehr da.
func throw_piece() -> Vector3:
	var best: Piece = null
	var player := _boss.get_player_position()
	for piece in _pieces:
		if piece.away <= 0.0 and (best == null or piece.place.distance_to(player) < best.place.distance_to(player)):
			best = piece
	if best == null:
		return Vector3.INF
	var from := best.place
	best.away = RETURN_TIME
	best.zone.set_active(false)
	best.model.visible = false
	# Später kommt es vom Boden der Arena zurück.
	best.place = _boss.arena + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(8.0, 18.0)
	return from


## Sprengt alle Teile fort, wenn der Boss fällt.
func scatter() -> void:
	for piece in _pieces:
		if piece.model.visible and Battle.current:
			Battle.current.effects.debris(piece.place, Color(0.3, 0.28, 0.26), 0.8)
	queue_free()


func _get_center() -> Vector3:
	return _boss.get_global_transform_interpolated().origin


func _process(delta: float) -> void:
	_time += delta
	_angle += spin_speed * delta
	var center := _get_center()
	for k in _pieces.size():
		var piece := _pieces[k]
		if piece.away > 0.0:
			piece.away -= delta
			if piece.away > 0.0:
				continue
			piece.model.visible = true
			piece.zone.set_active(true)
		var side := 1.0 if piece.ring == 0 else -1.0
		var a := side * _angle + TAU * (piece.slot + piece.ring * 0.5) / PER_RING
		var out := Vector3(cos(a), 0, sin(a))
		var goal := center + out * RADIUS + Vector3.UP * (side * 0.95 + 0.25 * sin(_time * 1.7 + k))
		var basis := Basis(Vector3.UP, atan2(-out.x, -out.z)) * Basis(Vector3.RIGHT, 0.18 * sin(_time * 1.3 + k * 2.0))
		var rate := 5.0
		if magnet != Vector3.INF:
			# Dicht gepackt am Pol, in jeder Richtung versetzt.
			var h := float(k) / _pieces.size() * 2.0 - 1.0
			goal = magnet + Vector3(cos(k * 2.4) * sqrt(1.0 - h * h), h, sin(k * 2.4) * sqrt(1.0 - h * h)) * 1.25
			basis = Basis(Vector3(cos(k), 0.4, sin(k)).normalized(), k * 1.3)
			rate = 7.0
		piece.place = piece.place.lerp(goal, 1.0 - exp(-rate * delta))
		piece.turn = piece.turn.slerp(basis, 1.0 - exp(-rate * delta)).orthonormalized()
		piece.model.global_transform = Transform3D(piece.turn, piece.place)
		piece.model.update(delta)
