class_name MusicSynth
extends RefCounted
## Klangerzeugung für die Musik: Töne aus Wellentabellen, Schlagzeug aus Rauschen und
## Sinus, Echo und Hall. Keine Aufnahmen, keine fremden Klänge.

const RATE := 32000
const FOLDER := "res://src/audio/music/"
const TABLE := 2048
const MINOR: Array[int] = [0, 2, 3, 5, 7, 8, 10]
const PHRYGIAN: Array[int] = [0, 1, 3, 5, 7, 8, 10]

var _left := PackedFloat32Array()
var _right := PackedFloat32Array()
var _size := 0
var _tables := {}
var _random := RandomNumberGenerator.new()


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_tables.pad = _make_table([1.0, 0.5, 0.34, 0.2, 0.12, 0.07, 0.04])
	_tables.bass = _make_table([1.0, 0.7, 0.5, 0.36, 0.25, 0.18, 0.13, 0.1, 0.07, 0.05])
	_tables.pluck = _make_table([1.0, 0.0, 0.4, 0.0, 0.22, 0.0, 0.12, 0.0, 0.06])
	_tables.bell = _make_table([1.0, 0.06, 0.0, 0.22, 0.0, 0.0, 0.08])
	_tables.brass = _make_table([0.8, 1.0, 0.85, 0.6, 0.42, 0.3, 0.2, 0.14, 0.1, 0.07, 0.05])
	_tables.sub = _make_table([1.0, 0.18])


# --- Bausteine ----------------------------------------------------------------

## Melodie als x = Schlag, y = Tonstufe, z = Länge in Schlägen. Form A A' B A'.
func _compose(song: Dictionary) -> Array[Vector3]:
	var phrases: Array = []
	for phrase in 2:
		var notes: Array[Vector3] = []
		var at := 0.0
		var degree := 4
		while at < 14.0:
			var length: float = [1.0, 1.5, 2.0, 3.0][_random.randi_range(0, 3)]
			notes.append(Vector3(at, degree, length))
			at += length
			degree = clampi(degree + _random.randi_range(-2, 2), 0, 8)
		phrases.append(notes)
	var result: Array[Vector3] = []
	var order := [0, 0, 1, 0]
	for part in 4:
		for note: Vector3 in phrases[order[part]]:
			var beat_at := part * 16.0 + note.x
			var chord: int = song.chords[int(beat_at / 8.0) % 8]
			# Betonte Töne auf den nächsten Akkordton ziehen.
			var degree := int(note.y)
			if fmod(note.x, 2.0) == 0.0:
				var best := degree
				for offset: int in [0, -1, 1]:
					if posmod(degree + offset - chord, 7) in [0, 2, 4]:
						best = degree + offset
						break
				degree = best
			if part == 3 and note.x > 11.0:
				degree = chord
			result.append(Vector3(beat_at, degree, note.z))
	return result


func _add_pads(song: Dictionary, length: float, gain: float, spread: float) -> void:
	for k in 8:
		for tone: int in [0, 2, 4]:
			var pitch := _pitch(song, song.chords[k] + tone, 1 if tone > 0 else 2)
			_add_note(pitch * 1.0025, length * k, length, "pad", 0.7, 0.9, gain, -0.7 * spread, 0.0)
			_add_note(pitch * 0.9975, length * k, length, "pad", 0.7, 0.9, gain, 0.7 * spread, 0.0)


func _add_drums(style: String, beats: int, beat: float, gain: float) -> void:
	for step in beats * 4:
		var at := step * beat * 0.25
		var place := step % 16
		var fill := step % 128 >= 120
		match style:
			"steady":
				if place in [0, 6, 8] or (place == 14 and step % 32 > 16):
					_add_kick(at, 0.5 * gain)
				if place in [4, 12]:
					_add_snare(at, 0.34 * gain)
			"broken":
				if place in [0, 3, 10]:
					_add_kick(at, 0.5 * gain)
				if place in [4, 12] or (place == 15 and step % 32 > 16):
					_add_snare(at, (0.32 if place != 15 else 0.16) * gain)
			"toms":
				if place in [0, 8]:
					_add_kick(at, 0.52 * gain)
				if place in [3, 6, 11, 14]:
					_add_tom(at, 110.0 if place < 8 else 82.0, 0.34 * gain)
				if place in [4, 12]:
					_add_snare(at, 0.28 * gain)
			"boss":
				if place % 4 == 0 or place == 10:
					_add_kick(at, 0.5 * gain)
				if place in [4, 12]:
					_add_snare(at, 0.38 * gain)
				if place in [7, 15]:
					_add_tom(at, 96.0, 0.22 * gain)
		if fill and step % 2 == 0:
			_add_tom(at, 150.0 - (step % 8) * 9.0, 0.34 * gain)
		if step % 2 == 0:
			_add_noise(at, 0.06, 0.016 if place % 4 != 2 else 0.04, 7000.0, (0.07 if place % 4 == 2 else 0.045) * gain, 0.35)


func _add_kick(at: float, gain: float) -> void:
	var start := int(at * RATE)
	var phase := 0.0
	for k in int(0.32 * RATE):
		var time := k / float(RATE)
		phase += (46.0 + 130.0 * exp(-time / 0.022)) / RATE
		var value := tanh(sin(TAU * phase) * 1.6) * exp(-time / 0.1) * gain
		_mix(start + k, value, value)


func _add_tom(at: float, pitch: float, gain: float) -> void:
	var start := int(at * RATE)
	var phase := 0.0
	for k in int(0.36 * RATE):
		var time := k / float(RATE)
		phase += pitch * (1.0 + 0.6 * exp(-time / 0.03)) / RATE
		var value := (sin(TAU * phase) + (_random.randf() - 0.5) * 0.4 * exp(-time / 0.01)) * exp(-time / 0.11) * gain
		_mix(start + k, value * 1.1, value * 0.8)


func _add_snare(at: float, gain: float) -> void:
	var start := int(at * RATE)
	var phase := 0.0
	var rest := 0.0
	for k in int(0.24 * RATE):
		var time := k / float(RATE)
		phase += (185.0 + 90.0 * exp(-time / 0.015)) / RATE
		var noise := _random.randf() * 2.0 - 1.0
		rest += (noise - rest) * 0.22
		var value := (sin(TAU * phase) * 0.7 * exp(-time / 0.05) + (noise - rest) * exp(-time / 0.065)) * gain
		_mix(start + k, value, value)


func _add_noise(at: float, length: float, decay: float, high: float, gain: float, pan: float) -> void:
	var start := int(at * RATE)
	var rest := 0.0
	var mix := 1.0 - exp(-TAU * high / RATE)
	for k in int(length * RATE):
		var noise := _random.randf() * 2.0 - 1.0
		rest += (noise - rest) * mix
		var value := (noise - rest) * exp(-k / (decay * RATE)) * gain
		_mix(start + k, value * (1.0 - pan), value * (1.0 + pan))


## Ein Ton aus einer Wellentabelle. [param decay] 0 = gehalten.
func _add_note(frequency: float, at: float, length: float, table_name: String, attack: float,
		release: float, gain: float, pan: float, decay: float) -> void:
	var table: PackedFloat32Array = _tables[table_name]
	var start := int(at * RATE)
	var phase := _random.randf() * TABLE
	var step := frequency * TABLE / RATE
	var volume_left := gain * (1.0 - pan * 0.6)
	var volume_right := gain * (1.0 + pan * 0.6)
	var fall := exp(-1.0 / (decay * RATE)) if decay > 0.0 else 1.0
	var level := 1.0
	var held := int(length * RATE)
	var rise := maxf(attack * RATE, 1.0)
	var fade := maxf(release * RATE, 1.0)
	var index := start % _size
	for k in held + int(fade):
		var value := table[int(phase) & (TABLE - 1)] * level
		phase += step
		level *= fall
		if k < rise:
			value *= k / rise
		if k > held:
			value *= 1.0 - (k - held) / fade
		_left[index] += value * volume_left
		_right[index] += value * volume_right
		index += 1
		if index == _size:
			index = 0


func _mix(index: int, left: float, right: float) -> void:
	index %= _size
	_left[index] += left
	_right[index] += right


## Echo, das zwischen den Seiten wechselt.
func _add_echo(delay: float, amount: float) -> void:
	var gap := int(delay * RATE)
	for k in _size:
		var before := posmod(k - gap, _size)
		var left := _left[k] + _right[before] * amount
		_right[k] += _left[before] * amount
		_left[k] = left


## Vier Kammfilter je Seite. Der erste Durchgang füllt den Hall für einen sauberen Übergang.
func _add_reverb(amount: float) -> void:
	for side in 2:
		var source := _left if side == 0 else _right
		var wet := PackedFloat32Array()
		wet.resize(_size)
		for gap: int in ([1187, 1423, 1601, 1789] if side == 0 else [1213, 1399, 1657, 1823]):
			var line := PackedFloat32Array()
			line.resize(gap)
			var at := 0
			var damp := 0.0
			for turn in 2:
				var first := maxi(_size - RATE * 2, 0) if turn == 0 else 0
				for k in range(first, _size):
					var value := line[at]
					damp += (value - damp) * 0.45
					line[at] = source[k] + damp * 0.8
					at += 1
					if at == gap:
						at = 0
					if turn == 1:
						wet[k] += value
		for k in _size:
			source[k] += wet[k] * amount * 0.35
		if side == 0:
			_left = source
		else:
			_right = source


## Tiefpassgefiltertes Rauschen, dessen Stärke langsam schwankt. Schließt nahtlos.
func _add_wind(cutoff: float, gain: float, waves: int) -> void:
	var overlap := RATE * 2
	for side in 2:
		var noise := PackedFloat32Array()
		noise.resize(_size + overlap)
		var low := 0.0
		var low_2 := 0.0
		var mix := 1.0 - exp(-TAU * cutoff / RATE)
		for k in noise.size():
			low += (_random.randf() * 2.0 - 1.0 - low) * mix
			low_2 += (low - low_2) * mix
			noise[k] = low_2
		var shift := _random.randf() * TAU
		for k in _size:
			var value := noise[k]
			if k < overlap:
				var share := k / float(overlap)
				value = value * sqrt(share) + noise[_size + k] * sqrt(1.0 - share)
			value *= gain * (0.65 + 0.35 * sin(TAU * waves * k / float(_size) + shift))
			if side == 0:
				_left[k] += value
			else:
				_right[k] += value


# --- Werkzeug -----------------------------------------------------------------

func _start(seconds: float) -> void:
	_size = int(seconds * RATE)
	_left = PackedFloat32Array()
	_left.resize(_size)
	_right = PackedFloat32Array()
	_right.resize(_size)


func _make_table(partials: Array) -> PackedFloat32Array:
	var table := PackedFloat32Array()
	table.resize(TABLE)
	for k in TABLE:
		for index in partials.size():
			table[k] += sin(TAU * k * (index + 1) / float(TABLE)) * float(partials[index])
	return table


func _midi(note: float) -> float:
	return 440.0 * pow(2.0, (note - 69.0) / 12.0)


## Tonstufe der Tonleiter als Frequenz.
func _pitch(song: Dictionary, degree: int, octave: int) -> float:
	var steps: Array = song.scale
	return _midi(song.root + steps[posmod(degree, 7)] + 12 * (octave + floori(degree / 7.0)))


func _save(id: String, level: float, loops: bool) -> void:
	# Auf gleichen mittleren Pegel bringen, Spitzen weich begrenzen.
	var sum := 0.0
	for k in _size:
		sum += _left[k] * _left[k] + _right[k] * _right[k]
	var gain := level * 0.3 / maxf(sqrt(sum / (_size * 2.0)), 0.0001)
	var bytes := PackedByteArray()
	bytes.resize(44 + _size * 4)
	bytes.encode_u32(0, 0x46464952)
	bytes.encode_u32(4, 36 + _size * 4)
	bytes.encode_u32(8, 0x45564157)
	bytes.encode_u32(12, 0x20746d66)
	bytes.encode_u32(16, 16)
	bytes.encode_u16(20, 1)
	bytes.encode_u16(22, 2)
	bytes.encode_u32(24, RATE)
	bytes.encode_u32(28, RATE * 4)
	bytes.encode_u16(32, 4)
	bytes.encode_u16(34, 16)
	bytes.encode_u32(36, 0x61746164)
	bytes.encode_u32(40, _size * 4)
	var peak := 0.0
	for k in _size:
		var left := tanh(_left[k] * gain)
		var right := tanh(_right[k] * gain)
		peak = maxf(peak, maxf(absf(left), absf(right)))
		bytes.encode_s16(44 + k * 4, int(left * 32000.0))
		bytes.encode_s16(46 + k * 4, int(right * 32000.0))
	# Verdichtet mit QOA, das kann Godot selbst.
	var stream := AudioStreamWAV.load_from_buffer(bytes, {"compress/mode": 2})
	if loops:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = _size
	var path := FOLDER + id + ".res"
	print("%-12s %.1f s  Spitze %.2f  %s  %d KB" % [id, _size / float(RATE), peak, error_string(ResourceSaver.save(stream, path)), FileAccess.get_file_as_bytes(path).size() / 1024])
