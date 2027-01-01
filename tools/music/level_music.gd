class_name LevelMusic
extends MusicSynth
## Spielt die Partituren aus [LevelSongs]: eine ruhige Spur und eine Kampfspur je Level.

## Schichten eines Instruments: Tabelle, Frequenzverhältnis, Anteil, Abklingzeit (0 = gehalten).
## attack und release in Sekunden, octave verschiebt das Instrument in seine Lage.
const INSTRUMENTS := {
	"pad": {"layers": [["pad", 1.003, 0.5, 0.0], ["pad", 0.997, 0.5, 0.0]], "attack": 0.7, "release": 0.9, "octave": 1},
	"strings": {"layers": [["saw", 1.004, 0.36, 0.0], ["saw", 0.996, 0.36, 0.0], ["saw", 2.001, 0.14, 0.0]], "attack": 0.35, "release": 0.6, "octave": 1},
	"choir": {"layers": [["choir", 1.005, 0.45, 0.0], ["choir", 0.995, 0.45, 0.0], ["choir", 1.999, 0.16, 0.0]], "attack": 0.5, "release": 0.9, "octave": 1},
	"organ": {"layers": [["organ", 1.0, 0.7, 0.0], ["organ", 1.002, 0.3, 0.0]], "attack": 0.06, "release": 0.25, "octave": 1},
	"hollow": {"layers": [["reed", 1.002, 0.45, 0.0], ["reed", 0.998, 0.45, 0.0]], "attack": 0.9, "release": 1.1, "octave": 1},
	"bell": {"layers": [["bell", 1.0, 1.0, 0.5]], "attack": 0.005, "release": 0.7, "octave": 3},
	"glass": {"layers": [["sub", 1.0, 0.8, 1.1], ["sub", 2.76, 0.3, 0.5], ["sub", 5.4, 0.12, 0.2]], "attack": 0.004, "release": 1.2, "octave": 3},
	"box": {"layers": [["sub", 1.0, 0.8, 0.35], ["sub", 4.0, 0.25, 0.12]], "attack": 0.002, "release": 0.4, "octave": 3},
	"horn": {"layers": [["horn", 1.0, 0.6, 0.0], ["horn", 1.003, 0.4, 0.0]], "attack": 0.09, "release": 0.35, "octave": 2},
	"brass": {"layers": [["brass", 1.0, 0.5, 1.6], ["brass", 1.004, 0.4, 1.6]], "attack": 0.03, "release": 0.25, "octave": 2},
	"flute": {"layers": [["flute", 1.0, 0.9, 0.0], ["flute", 1.006, 0.25, 0.0]], "attack": 0.08, "release": 0.3, "octave": 3},
	"reed": {"layers": [["reed", 1.0, 0.8, 0.0]], "attack": 0.05, "release": 0.2, "octave": 2},
	"cello": {"layers": [["saw", 1.0, 0.45, 0.0], ["saw", 1.003, 0.35, 0.0]], "attack": 0.12, "release": 0.35, "octave": 1},
	"violin": {"layers": [["saw", 1.0, 0.35, 0.0], ["saw", 1.005, 0.3, 0.0]], "attack": 0.1, "release": 0.3, "octave": 3},
	"pluck": {"layers": [["pluck", 1.0, 1.0, 0.16]], "attack": 0.003, "release": 0.08, "octave": 2},
	"harp": {"layers": [["pluck", 1.0, 0.8, 0.6], ["sub", 2.0, 0.2, 0.3]], "attack": 0.003, "release": 0.5, "octave": 2},
	"synth": {"layers": [["saw", 1.006, 0.4, 0.3], ["saw", 0.994, 0.4, 0.3]], "attack": 0.004, "release": 0.08, "octave": 2},
	"square": {"layers": [["reed", 1.0, 0.7, 0.14]], "attack": 0.002, "release": 0.05, "octave": 2},
	"metal": {"layers": [["sub", 1.0, 0.6, 0.3], ["sub", 1.47, 0.4, 0.24], ["sub", 2.09, 0.35, 0.16], ["sub", 3.56, 0.2, 0.1]], "attack": 0.002, "release": 0.3, "octave": 3},
}

var _song: Dictionary
var _beat := 0.0
var _bar := 0.0
## Dauer eines Akkords.
var _span := 0.0
var _chords: Array[int] = []


func bake(number: int) -> void:
	_song = LevelSongs.SONGS[number]
	_random.seed = 7000 + number * 13
	_tables.saw = _make_table(range(1, 15).map(func(k: int) -> float: return 1.0 / k))
	_tables.saw_high = _make_table(range(1, 7).map(func(k: int) -> float: return 1.0 / k))
	_tables.choir = _make_table([1.0, 0.75, 0.5, 0.12, 0.28, 0.3, 0.1, 0.04])
	_tables.organ = _make_table([1.0, 0.7, 0.3, 0.5, 0.0, 0.2, 0.0, 0.3])
	_tables.horn = _make_table([1.0, 0.8, 0.45, 0.22, 0.1, 0.05])
	_tables.flute = _make_table([1.0, 0.22, 0.08, 0.02])
	_tables.reed = _make_table([1.0, 0.0, 0.5, 0.0, 0.3, 0.0, 0.16, 0.0, 0.08])
	_beat = 60.0 / float(_song.bpm)
	_bar = _beat * 4.0
	_span = _bar * int(_song.span)
	for symbol: String in str(_song.chords).split(" "):
		_chords.append(symbol.to_int())

	_start(_span * _chords.size())
	_play_calm()
	_add_echo(_beat * 0.75, 0.3)
	_add_reverb(_song.get("space", 0.3))
	_save("level_%02d_explore" % number, 0.5, true)

	_start(_span * _chords.size())
	_play_fight()
	_add_echo(_beat * 0.5, 0.14)
	_add_reverb(0.14)
	_save("level_%02d_combat" % number, 0.62, true)

	if _song.has("boss"):
		var calm := _song
		_song = calm.merged(calm.boss, true)
		_beat = 60.0 / float(_song.bpm)
		_bar = _beat * 4.0
		_span = _bar * int(_song.span)
		_start(_span * _chords.size())
		_play_fight()
		_play_chords(_song.pad, 0.09)
		_play_lead(_song.lead, 0.15, true)
		_play_lead(_song.second, 0.07, true)
		_add_reverb(0.2)
		_save("level_%02d_boss" % number, 0.68, true)


func _play_calm() -> void:
	_play_chords(_song.pad, 0.1)
	for k in _chords.size():
		_add_note(_pitch(_song, _chords[k], 0), k * _span, _span * 0.95, "sub", 0.3, 0.7, 0.2, 0.0, 0.0)
	_play_lead(_song.lead, 0.12, false)
	if _song.has("calm"):
		_play_figure(LevelSongs.FIGURES[_song.calm], _song.voice, 0.04)
	for effect: String in str(_song.scene).split(" "):
		_add_scene(effect)


func _play_fight() -> void:
	_play_figure(LevelSongs.BASSES[_song.bass], "", 0.2)
	_play_figure(LevelSongs.FIGURES[_song.figure], _song.voice, 0.075)
	if _song.has("stabs"):
		_play_stabs(LevelSongs.STABS[_song.stabs])
	_play_drums(LevelSongs.GROOVES[_song.groove])


func _play(instrument: String, degree: int, at: float, length: float, gain: float, pan: float, lift := 0) -> void:
	var voice: Dictionary = INSTRUMENTS[instrument]
	var frequency := _pitch(_song, degree, int(voice.octave) + lift)
	for k: int in voice.layers.size():
		var layer: Array = voice.layers[k]
		if frequency * layer[1] > 7000.0:
			continue
		# Hohe Töne brauchen weniger Obertöne, sonst klirren sie.
		var table: String = "saw_high" if layer[0] == "saw" and frequency * layer[1] > 1000.0 else layer[0]
		var side := (0.35 if k % 2 == 0 else -0.35) if voice.layers.size() > 1 else 0.0
		_add_note(frequency * layer[1], at, length, table, voice.attack, voice.release, gain * layer[2], clampf(pan + side, -1.0, 1.0), layer[3])


func _play_chords(instrument: String, gain: float) -> void:
	for k in _chords.size():
		for tone: int in [0, 2, 4]:
			_play(instrument, _chords[k] + tone, k * _span, _span, gain, (tone - 2) * 0.3)


## Das Thema besteht aus "Stufe:Schläge", bezogen auf den jeweiligen Akkord, "r" ist eine
## Pause. Jeder vierte Akkord bekommt die Antwort, in ruhigen Spuren schweigt der dritte.
func _play_lead(instrument: String, gain: float, is_full: bool) -> void:
	for k in _chords.size():
		if k % 4 == 2 and not is_full and _song.get("rests", true):
			continue
		var at := k * _span
		for item: String in str(_song.answer if k % 4 == 3 else _song.theme).split(" "):
			var parts := item.split(":")
			var length := parts[1].to_float() * _beat
			if parts[0] != "r":
				_play(instrument, _chords[k] % 5 + parts[0].to_int(), at, length * 0.94, gain, sin(at * 0.7) * 0.35)
			at += length


## Begleitfigur: Stufen je Schritt, "." ist eine Pause. Ohne Instrument spielt der Bass.
func _play_figure(figure: String, instrument: String, gain: float) -> void:
	var steps := figure.split(" ")
	var step := _bar / steps.size()
	for k in roundi(_size / (RATE * step)):
		var symbol := steps[k % steps.size()]
		if symbol == ".":
			continue
		var degree := _chords[mini(int((k + 0.01) * step / _span), _chords.size() - 1)] + symbol.to_int()
		if instrument.is_empty():
			_add_note(_pitch(_song, degree, 0), k * step, step * 0.85, "bass", 0.004, 0.05, gain, 0.0, 0.22)
		else:
			# Hohe Akkorde eine Oktave tiefer, damit die Figur in ihrer Lage bleibt.
			var chord := degree - symbol.to_int()
			_play(instrument, degree - (7 if chord > 3 else 0), k * step, step * 1.1, gain, 0.45 if k % 2 == 0 else -0.45)


func _play_stabs(pattern: String) -> void:
	var step := _bar / pattern.length()
	for k in roundi(_size / (RATE * step)):
		if pattern[k % pattern.length()] == "x":
			var chord := _chords[mini(int((k + 0.01) * step / _span), _chords.size() - 1)]
			for tone: int in [0, 2, 4]:
				_play(_song.get("stab_voice", "brass"), chord + tone, k * step, step * 1.6, 0.06, (tone - 2) * 0.25)


## Zeichen für Zeichen ein Schritt: x = Schlag, o = leiser Schlag.
func _play_drums(groove: Dictionary) -> void:
	for part: String in groove:
		var pattern: String = groove[part]
		var step := _bar / pattern.length()
		var count := roundi(_size / (RATE * step))
		for k in count:
			var symbol := pattern[k % pattern.length()]
			if symbol == ".":
				continue
			var gain := 1.0 if symbol == "x" else 0.5
			var at := k * step
			match part:
				"kick": _add_kick(at, 0.5 * gain)
				"snare": _add_snare(at, 0.34 * gain)
				"hat": _add_noise(at, 0.06, 0.018, 7000.0, 0.07 * gain, 0.35)
				"open": _add_noise(at, 0.3, 0.08, 6000.0, 0.06 * gain, -0.3)
				"tom": _add_tom(at, [82.0, 96.0, 118.0][k % 3], 0.34 * gain)
				"taiko":
					_add_tom(at, 58.0, 0.55 * gain)
					_add_kick(at, 0.25 * gain)
				"clap":
					for turn in 3:
						_add_noise(at + turn * 0.011, 0.14, 0.03, 1400.0, 0.12 * gain, -0.15)
				"anvil": _add_clang(at, 1150.0, 0.09 * gain)
				"pipe": _add_clang(at, 410.0, 0.12 * gain)
				"shaker": _add_noise(at, 0.09, 0.03, 4500.0, 0.05 * gain, -0.4)
		if part in ["kick", "taiko"]:
			# Überleitung am Ende jeder zweiten Hälfte.
			for half in 2:
				for k in 4:
					_add_tom((half + 1) * _size / (RATE * 2.0) - (4 - k) * _beat * 0.25, 140.0 - k * 16.0, 0.3)


func _add_clang(at: float, pitch: float, gain: float) -> void:
	for ratio: Array in [[1.0, 1.0, 0.22], [1.48, 0.7, 0.16], [2.13, 0.5, 0.1], [2.94, 0.35, 0.07]]:
		_add_note(pitch * ratio[0], at, 0.05, "sub", 0.001, 0.5, gain * ratio[1], 0.3, ratio[2])


# --- Kulisse ------------------------------------------------------------------

## Leise Geräusche des Schauplatzes, fest im Takt oder frei verstreut.
func _add_scene(effect: String) -> void:
	var length := _size / float(RATE)
	match effect:
		"heart":
			for k in int(length / _bar):
				_add_kick(k * _bar, 0.3)
				_add_kick(k * _bar + _beat * 0.6, 0.2)
		"drums":
			for k in int(length / _bar):
				_add_tom(k * _bar, 55.0, 0.34)
				_add_tom(k * _bar + _beat * 2.5, 62.0, 0.2)
		"train":
			for k in roundi(length / _beat * 4.0):
				_add_noise(k * _beat * 0.25, 0.08, 0.03, 900.0, [0.16, 0.05, 0.1, 0.05][k % 4], 0.2)
		"drip":
			for k in int(length * 1.2):
				_add_note(_random.randf_range(900.0, 2000.0), _random.randf() * length, 0.05, "sub", 0.002, 0.12, _random.randf_range(0.02, 0.06), _random.randf_range(-1, 1), 0.05)
		"sonar":
			for k in int(length / (_bar * 2.0)):
				_add_note(_pitch(_song, 4, 4), k * _bar * 2.0 + _beat, 0.1, "sub", 0.004, 1.6, 0.11, 0.4, 0.6)
		"wind":
			_add_wind(420.0, 0.35, 3)
		"rumble":
			_add_wind(110.0, 0.9, 2)
		"steam":
			for k in int(length / (_bar * 2.0)):
				for turn in 5:
					_add_noise((k * 2.0 + 1.5) * _bar + turn * 0.07, 0.5, 0.16, 2600.0, 0.02 + turn * 0.008, -0.5)
		"anvil":
			for k in int(length / _bar):
				_add_clang(k * _bar + _beat, 1150.0, 0.035)
				if k % 2 == 1:
					_add_clang(k * _bar + _beat * 2.5, 980.0, 0.025)
		"pipes":
			for k in int(length / _bar):
				_add_clang(k * _bar + _beat * [3.0, 1.5, 2.0, 3.5][k % 4], [310.0, 410.0, 275.0, 365.0][k % 4], 0.05)
		"clock":
			for k in roundi(length / _beat):
				_add_noise(k * _beat, 0.03, 0.006, 3500.0, 0.11 if k % 2 == 0 else 0.07, 0.3 if k % 2 == 0 else -0.3)
		"static":
			for k in int(length * 2.5):
				_add_noise(_random.randf() * length, _random.randf_range(0.02, 0.18), 0.06, 4800.0, _random.randf_range(0.01, 0.045), _random.randf_range(-0.8, 0.8))
		"morse":
			for k in int(length / (_bar * 2.0)):
				for mark: Array in [[0.0, 0.05], [0.25, 0.05], [0.5, 0.2], [1.0, 0.05], [1.25, 0.2]]:
					_add_note(_pitch(_song, 0, 4), (k * 2.0 + 1.0) * _bar + mark[0] * _beat, mark[1], "sub", 0.004, 0.03, 0.06, -0.5, 0.0)
		"fire":
			for k in int(length * 7.0):
				_add_noise(_random.randf() * length, 0.03, 0.006, 1800.0, _random.randf_range(0.02, 0.11), _random.randf_range(-0.8, 0.8))
		"sparks":
			for k in int(length * 0.7):
				var at := _random.randf() * length
				for turn in 5:
					_add_noise(at + turn * 0.024, 0.03, 0.008, 3000.0, 0.08, _random.randf_range(-0.7, 0.7))
		"shimmer":
			for k in int(length * 1.6):
				_play("glass", _random.randi_range(0, 4) * 2, snappedf(_random.randf() * length, _beat * 0.5), 0.3, 0.025, _random.randf_range(-0.8, 0.8), 1)
		"thunder":
			for k in 3:
				var at := (k + 0.35) * length / 3.0
				for turn in 6:
					_add_tom(at + turn * _random.randf_range(0.08, 0.16), _random.randf_range(34.0, 52.0), 0.3 - turn * 0.04)
		"drone":
			_add_note(_pitch(_song, 0, 0), 0.0, length, "reed", 0.01, 0.01, 0.06, 0.0, 0.0)
		_:
			push_error("Unbekannte Kulisse: " + effect)
