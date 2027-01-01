class_name ChapterMusic
extends MusicSynth
## Musik je Kapitel (Boss und Umgebung), dazu Level 1, Hauptmenü und Sieg.

## root: Grundton als MIDI-Nummer, chords: Stufen der Tonleiter, je zwei Takte.
const CHAPTERS := {
	1: {"root": 38, "scale": MINOR, "bpm": 104.0, "chords": [0, 5, 2, 6, 0, 5, 3, 4], "bell": 0.9, "seed": 11, "drums": "steady"},
	2: {"root": 35, "scale": MINOR, "bpm": 96.0, "chords": [0, 3, 5, 4, 0, 2, 5, 6], "bell": 1.3, "seed": 24, "drums": "broken"},
	3: {"root": 41, "scale": PHRYGIAN, "bpm": 112.0, "chords": [0, 1, 0, 5, 0, 1, 3, 6], "bell": 0.5, "seed": 35, "drums": "toms"},
	4: {"root": 37, "scale": MINOR, "bpm": 100.0, "chords": [0, 0, 5, 5, 3, 3, 1, 4], "bell": 1.0, "seed": 47, "drums": "broken"},
	5: {"root": 33, "scale": MINOR, "bpm": 116.0, "chords": [0, 5, 2, 6, 3, 0, 5, 4], "bell": 0.8, "seed": 58, "drums": "steady"},
}


# --- Stücke -------------------------------------------------------------------

func bake_chapter(number: int) -> void:
	var song: Dictionary = CHAPTERS[number]
	_random.seed = song.seed
	var melody := _compose(song)
	if number == 1:
		_bake_first_level(song, melody)
	_bake_boss(number, song, melody)
	_bake_ambience(number)


## Ruhige Spur und Kampfspur von Level 1. Alle anderen Level stehen in [LevelMusic].
func _bake_first_level(song: Dictionary, melody: Array[Vector3]) -> void:
	var beat: float = 60.0 / song.bpm
	var bar := beat * 4.0
	_start(bar * 16.0)
	_add_pads(song, bar * 2.0, 0.085, 1.0)
	for k in 8:
		_add_note(_pitch(song, song.chords[k], 0), bar * 2.0 * k, bar * 1.9, "sub", 0.3, 0.8, 0.2, 0.0, 0.0)
	for note: Vector3 in melody:
		_add_note(_pitch(song, int(note.y), 3), note.x * beat, 1.6, "bell", 0.005, 0.7, 0.075 * song.bell, sin(note.x) * 0.5, 0.45)
	for step in 64:
		if step % 4 == 2:
			_add_noise(step * beat, 0.05, 0.012, 6000.0, 0.03, 0.3)
	_add_echo(beat * 0.75, 0.34)
	_add_reverb(0.32)
	_save("level_01_explore", 0.5, true)

	_start(bar * 16.0)
	var line := [0, 0, 4, 0, 7, 0, 4, 2]
	for step in 128:
		var degree: int = song.chords[step / 16]
		var tone: int = line[step % 8]
		_add_note(_pitch(song, degree + (0 if tone == 7 else tone), 1 if tone == 7 else 0), step * beat * 0.5, beat * 0.42, "bass", 0.004, 0.05, 0.2, 0.0, 0.16)
	var figure := [0, 2, 4, 7, 4, 2, 4, 2]
	for step in 256:
		var degree: int = song.chords[step / 32] + figure[step % 8]
		_add_note(_pitch(song, degree, 2), step * beat * 0.25, beat * 0.3, "pluck", 0.003, 0.08, 0.055, 0.45 if step % 2 == 0 else -0.45, 0.09)
	_add_drums(song.drums, 64, beat, 1.0)
	_add_echo(beat * 0.5, 0.16)
	_add_reverb(0.13)
	_save("level_01_combat", 0.62, true)


## Schneller, tiefer, mit Bläserstößen. Ein Akkord je Takt.
func _bake_boss(number: int, song: Dictionary, melody: Array[Vector3]) -> void:
	var beat: float = 60.0 / (song.bpm + 32.0)
	var bar := beat * 4.0
	_start(bar * 16.0)
	for k in 16:
		var degree: int = song.chords[k % 8]
		for step in 16:
			var jump := 1 if step in [3, 6, 11, 14] else 0
			_add_note(_pitch(song, degree, jump), k * bar + step * beat * 0.25, beat * 0.22, "bass", 0.003, 0.03, 0.2, 0.0, 0.1)
		for hit: float in ([0.0, 1.5, 3.0] if k % 4 != 3 else [0.0, 0.75, 1.5, 2.5, 3.25]):
			for tone: int in [0, 2, 4]:
				_add_note(_pitch(song, degree + tone, 2), k * bar + hit * beat, beat * 0.5, "brass", 0.02, 0.16, 0.075, (tone - 2) * 0.25, 0.35)
	for note: Vector3 in melody:
		if note.x < 32.0:
			for turn in 2:
				_add_note(_pitch(song, int(note.y), 3), (note.x + turn * 32.0) * beat, beat * note.z, "brass", 0.03, 0.2, 0.06, 0.2, 0.7)
	_add_drums("boss", 64, beat, 1.0)
	_add_reverb(0.16)
	_save("boss_%d" % number, 0.66, true)


func bake_menu() -> void:
	var song := {"root": 38, "scale": MINOR, "bpm": 66.0, "chords": [0, 5, 2, 6, 0, 3, 5, 4], "seed": 5}
	var bar := 4.0 * 60.0 / 66.0
	_random.seed = song.seed
	_start(bar * 8.0)
	_add_pads(song, bar, 0.1, 1.0)
	for k in 8:
		_add_note(_pitch(song, song.chords[k], 0), bar * k, bar * 0.95, "sub", 0.2, 0.7, 0.22, 0.0, 0.0)
		for step in 8:
			_add_note(_pitch(song, song.chords[k] + [0, 4, 2, 7, 4, 2, 9, 4][step], 2), bar * k + step * bar / 8.0, 1.2, "bell", 0.005, 0.5, 0.045, sin(step * 1.7) * 0.6, 0.4)
	for note in _compose(song):
		if note.x < 32.0 and fmod(note.x, 2.0) == 0.0:
			_add_note(_pitch(song, int(note.y), 3), note.x * bar / 4.0, 2.4, "bell", 0.01, 1.0, 0.08, 0.0, 0.8)
	_add_echo(bar * 0.1875, 0.4)
	_add_reverb(0.4)
	_save("menu", 0.55, true)


func bake_victory() -> void:
	_start(8.0)
	# D-Dur, das bewusst aufhellt: Alle Kapitel stehen sonst in Moll.
	for item: Array in [[0.0, [50, 57, 62], 0.42], [0.45, [50, 59, 62], 0.42], [0.9, [52, 57, 64], 0.42], [1.35, [50, 57, 62, 66, 69, 74], 3.4]]:
		for note: int in item[1]:
			_add_note(_midi(note), item[0], item[2], "brass", 0.025, 0.7, 0.1, (note % 5 - 2) * 0.2, 2.4)
			_add_note(_midi(note + 12), item[0], item[2], "bell", 0.005, 0.8, 0.05, (note % 3 - 1) * 0.5, 0.9)
	_add_kick(0.0, 0.7)
	_add_kick(1.35, 0.9)
	_add_noise(1.35, 1.8, 0.6, 4000.0, 0.12, 0.0)
	_add_reverb(0.3)
	_save("victory", 0.6, false)


# --- Umgebung -----------------------------------------------------------------

func _bake_ambience(number: int) -> void:
	_start(14.0)
	match number:
		1:
			_add_wind(520.0, 0.5, 3)
			_add_wind(4200.0, 0.22, 7)
		2:
			_add_wind(180.0, 0.8, 2)
			for k in 26:
				var pitch := _random.randf_range(900.0, 2100.0)
				_add_note(pitch, _random.randf() * 14.0, 0.05, "sub", 0.002, 0.12, _random.randf_range(0.03, 0.12), _random.randf_range(-1, 1), 0.05)
		3:
			_add_wind(130.0, 1.2, 3)
			for k in 90:
				_add_noise(_random.randf() * 14.0, 0.03, 0.005, 1800.0, _random.randf_range(0.03, 0.16), _random.randf_range(-0.8, 0.8))
		4:
			_add_wind(240.0, 0.8, 2)
			_add_note(55.0, 0.0, 14.0, "sub", 0.01, 0.01, 0.12, 0.0, 0.0)
			for k in 5:
				_add_note(_random.randf_range(300.0, 520.0), k * 2.8, 1.6, "sub", 1.2, 1.4, 0.035, _random.randf_range(-1, 1), 0.0)
		5:
			_add_wind(320.0, 0.5, 4)
			_add_note(50.0, 0.0, 14.0, "bass", 0.01, 0.01, 0.07, -0.3, 0.0)
			for k in 24:
				_add_noise(_random.randf() * 14.0, 0.16, 0.05, 3000.0, _random.randf_range(0.02, 0.08), _random.randf_range(-0.8, 0.8))
	_add_reverb(0.25)
	_save("ambience_%d" % number, 0.4, true)
