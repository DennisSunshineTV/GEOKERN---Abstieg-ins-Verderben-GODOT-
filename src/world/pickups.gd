class_name Pickups
extends Node3D
## Alle Sammelstücke eines Levels, je Art ein Draw Call. [constant Kind.CORE] sind die gelben
## Kernsplitter, die im Level liegen, und die orangen Energiekerne aus Kisten und Gegnern.

signal collected(kind: Kind, index: int)

enum Kind { CORE, HEALTH, DATA }

const MODELS: Dictionary[Kind, PackedScene] = {
	Kind.CORE: preload("res://src/world/models/core.scn"),
	Kind.HEALTH: preload("res://src/world/models/health.scn"),
	Kind.DATA: preload("res://src/world/models/data.scn"),
}
const COLORS: Dictionary[Kind, Color] = {
	Kind.CORE: Color(1.0, 0.6, 0.15),
	Kind.HEALTH: Color(0.15, 0.95, 0.9),
	Kind.DATA: Color(0.68, 0.38, 1.0),
}
## Energiekerne aus Kisten und Gegnern. Wirkt im Spiel so orange wie ihr Zeichen im HUD, weil
## Leuchtendes heller und gelber erscheint.
const LOOT_COLOR := Color(1.0, 0.22, 0.0)
const CAPACITY := 220
## Lebenspunkte je Heilpaket, ohne Feldmedizin.
const HEALING := 20.0
const MAGNET := 3.4
const REACH := 0.95
const GRAVITY := 18.0
## So oft wird nachgesehen, welche ruhenden Stücke in Reichweite kommen.
const SWEEP_TIME := 0.08
## Tonhöhe steigt, solange Kerne schnell hintereinander eingesammelt werden.
const COMBO_TIME := 0.9

class Item:
	var kind: Kind
	var index := -1
	var position: Vector3
	var velocity := Vector3.ZERO
	## Herausgeschleudert: fällt zu Boden, bevor es schwebt.
	var is_loose := false
	var is_drawn := false
	var age := 0.0
	var floor_height := 0.0

	## Beute hat im Gegensatz zu den Splittern im Level keine Nummer.
	func is_loot() -> bool:
		return kind == Kind.CORE and index < 0

var _items: Array[Item] = []
## Nur diese werden bewegt und eingesammelt. Die übrigen schweben weit weg.
var _awake: Array[Item] = []
var _next_sweep := 0.0
var _batches: Dictionary[Kind, InstanceBatch] = {}
var _loot_batch: InstanceBatch
var _time := 0.0
var _combo := 0
var _last_core := -10.0


func _ready() -> void:
	for kind in MODELS:
		var scene := MODELS[kind].instantiate()
		var source: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
		_batches[kind] = _add_batch(source, CAPACITY if kind == Kind.CORE else 24)
		if kind == Kind.CORE:
			_loot_batch = _add_batch(source, CAPACITY)
			_loot_batch.set_instance_shader_parameter(&"glow_tint", LOOT_COLOR)
		scene.free()


func _add_batch(source: MeshInstance3D, capacity: int) -> InstanceBatch:
	var batch := InstanceBatch.new(source.mesh, source.material_override, capacity)
	batch.layers = 2
	add_child(batch)
	return batch


func add(kind: Kind, at: Vector3, index := -1) -> void:
	var item := Item.new()
	item.kind = kind
	item.position = at
	item.index = index
	item.age = randf() * 5.0 + 1.0
	_items.append(item)


## Lässt [param count] Stücke aus einem Gegner oder einer Kiste springen.
func scatter(kind: Kind, at: Vector3, count: int) -> void:
	var ground := Battle.current.find_floor(at, 1.0, 12.0)
	for k in count:
		if _items.size() >= CAPACITY:
			return
		var item := Item.new()
		item.kind = kind
		item.position = at
		item.is_loose = true
		item.velocity = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).limit_length(1.0) * 3.2 + Vector3.UP * randf_range(4.0, 6.5)
		item.floor_height = ground + 0.5 if not is_nan(ground) else at.y
		_items.append(item)
		_awake.append(item)


func clear_loose() -> void:
	_items = _items.filter(func(item: Item) -> bool: return item.index >= 0 or not item.is_loose)
	_awake.clear()
	_next_sweep = 0.0


func _physics_process(delta: float) -> void:
	if Battle.current == null:
		return
	_time += delta
	var player := Battle.current.player
	var body := player.global_position + Vector3.UP * 0.95
	if _time >= _next_sweep:
		_next_sweep = _time + SWEEP_TIME
		_wake_items(body, MAGNET + player.pickup_range + 2.0)
	var taken: Array[Item] = []
	for item in _awake:
		item.age += delta
		var offset := body - item.position
		if absf(offset.x) < 12.0 and absf(offset.z) < 12.0 and not player.is_down:
			var distance := offset.length()
			if distance < REACH:
				if item.kind != Kind.HEALTH or player.health.get_ratio() < 1.0:
					taken.append(item)
					continue
			elif distance < MAGNET + player.pickup_range and item.age > 0.45 and item.kind != Kind.HEALTH:
				item.is_drawn = true
		if item.is_drawn:
			# Einmal erfasst, folgt das Stück der Figur bis zum Ende.
			item.velocity = item.velocity.move_toward(offset.normalized() * 16.0, 60.0 * delta)
			item.position += item.velocity * delta
		elif item.is_loose:
			item.velocity.y -= GRAVITY * delta
			item.position += item.velocity * delta
			if item.position.y < item.floor_height and item.velocity.y < 0.0:
				item.position.y = item.floor_height
				item.velocity = Vector3(item.velocity.x * 0.4, -item.velocity.y * 0.35, item.velocity.z * 0.4)
				if item.velocity.length() < 0.8:
					item.velocity = Vector3.ZERO
					item.is_loose = false
	for item in taken:
		_awake.erase(item)
		_items.erase(item)
		_collect(item)


func _wake_items(body: Vector3, reach: float) -> void:
	_awake.clear()
	for item in _items:
		if item.is_loose or item.is_drawn or absf(item.position.x - body.x) < reach and absf(item.position.z - body.z) < reach:
			_awake.append(item)


func _process(_delta: float) -> void:
	var eye := get_viewport().get_camera_3d()
	if eye == null:
		return
	for kind in _batches:
		_batches[kind].begin()
	_loot_batch.begin()
	var from := eye.global_position
	for item in _items:
		var gap := item.position.distance_squared_to(from)
		if gap > 4900.0:
			continue
		var spin := Basis(Vector3.UP, _time * 2.4 + item.position.x)
		var size := 1.0
		if item.kind == Kind.DATA:
			spin = Basis.from_euler(Vector3(_time * 0.9, _time * 1.3, 0))
			size = 1.35
		# Direkt vor der Kamera würde das Stück das Bild füllen.
		size *= smoothstep(0.6, 2.6, sqrt(gap))
		var bob := Vector3.UP * sin(_time * 2.6 + item.position.z) * 0.08
		var batch := _loot_batch if item.is_loot() else _batches[item.kind]
		batch.add(Transform3D(spin.scaled(Vector3.ONE * size), item.position + bob), Color.WHITE)
	for kind in _batches:
		_batches[kind].finish()
	_loot_batch.finish()


func _collect(item: Item) -> void:
	Battle.current.effects.pickup(item.position, LOOT_COLOR if item.is_loot() else COLORS[item.kind])
	match item.kind:
		Kind.CORE:
			_combo = _combo + 1 if _time - _last_core < COMBO_TIME else 0
			_last_core = _time
			Sound.play_ui(&"pickup_core", -9.0, 0.0, 1.0 + minf(_combo, 12) * 0.045)
		Kind.HEALTH:
			Battle.current.player.health.heal(HEALING * Battle.current.player.healing_scale)
			Sound.play_ui(&"pickup_health", -4.0)
		Kind.DATA:
			Sound.play_ui(&"pickup_data", -2.0)
			GameInput.rumble(0.3, 0.3, 0.15)
	collected.emit(item.kind, item.index)
