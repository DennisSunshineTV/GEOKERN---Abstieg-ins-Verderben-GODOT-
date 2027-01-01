class_name LevelSongs
extends RefCounted
## Partituren der Level 2 bis 50, eigens für dieses Spiel geschrieben. [LevelMusic] spielt sie.
##
## root: Grundton als MIDI-Nummer, span: Takte je Akkord, chords: Stufen der Tonleiter.
## theme und answer: "Stufe:Schläge", zusammen so lang wie ein Akkord. pad, lead und voice
## sind Instrumente aus [LevelMusic], scene sind leise Geräusche des Schauplatzes.

const MINOR: Array[int] = [0, 2, 3, 5, 7, 8, 10]
const DORIAN: Array[int] = [0, 2, 3, 5, 7, 9, 10]
const PHRYGIAN: Array[int] = [0, 1, 3, 5, 7, 8, 10]
const LOCRIAN: Array[int] = [0, 1, 3, 5, 6, 8, 10]
const LYDIAN: Array[int] = [0, 2, 4, 6, 7, 9, 11]
const HARMONIC: Array[int] = [0, 2, 3, 5, 7, 8, 11]
## Phrygisch mit großer Terz.
const DOMINANT: Array[int] = [0, 1, 4, 5, 7, 8, 10]
const DOUBLE: Array[int] = [0, 1, 4, 5, 7, 8, 11]
const HUNGARIAN: Array[int] = [0, 2, 3, 6, 7, 8, 11]
## Fast nur Ganztöne, schwebt ohne Ziel.
const WHOLEISH: Array[int] = [0, 2, 4, 6, 8, 9, 10]

## Ein Takt je Figur, die Zahl der Schritte bestimmt ihr Tempo.
const FIGURES := {
	"pulse": "0 . 4 . 7 . 4 .",
	"wave": "0 2 4 7 9 7 4 2 0 2 4 7 9 7 4 2",
	"fall": "9 7 4 2 7 4 2 0 9 7 4 2 7 4 2 0",
	"climb": "0 2 4 . 2 4 7 . 4 7 9 . 7 4 2 .",
	"stutter": "0 0 . 0 4 . 0 . 7 7 . 7 4 . 2 .",
	"six": "0 2 4 7 4 2 0 2 4 9 7 4",
	"skip": "0 . . 4 . . 7 . . 4 . . 2 . 4 .",
	"octave": "0 7 0 7 2 7 4 7 0 7 0 7 4 7 2 7",
	"sparse": "0 . . . . . 4 . . . 7 . . . . .",
	"run": "0 1 2 4 2 1 0 2 4 2 1 2 4 7 4 2",
	"work": "0 . 0 . 4 . 0 . 0 . 0 . 2 . 4 .",
	"tick": "7 . 4 7 . 4 7 . 7 . 4 7 . 2 4 .",
}
const BASSES := {
	"drive": "0 0 0 0 0 0 0 0",
	"gallop": "0 . 0 0 0 . 0 0 0 . 0 0 0 . 7 0",
	"offbeat": "0 . . 0 . . 0 . 4 . . 4 . . 7 .",
	"walk": "0 . 4 . 7 . 4 2",
	"synco": "0 . . 0 . . 7 . 0 . . 0 . 4 . .",
	"heavy": "0 . . . . . 0 . 0 . . . . . 1 .",
	"low": "0 . . . 0 . . .",
	"machine": "0 . 0 . 0 0 . 0 . 0 0 . 0 . 7 .",
	"triple": "0 . 0 4 . 0 0 . 0 7 . 4",
	"hop": "0 . 7 . 0 0 7 .",
}
const STABS := {
	"two": "x.....x.........",
	"late": "......x.......x.",
	"push": "x..x..x.........",
	"three": "x.......x...x...",
}
const GROOVES := {
	"taiko": {"taiko": "x..x..x.x..o..o.", "snare": "....o.......x...", "shaker": "x.o.x.o.x.o.x.o."},
	"halftime": {"kick": "x.........o.....", "snare": "........x.......", "hat": "o...o...o...o..."},
	"machine": {"kick": "x...x...x...x...", "pipe": "..x.....o..x....", "snare": "....x.......x...", "hat": "..o...o...o...o."},
	"rail": {"kick": "x.....x.x.......", "snare": "....x.......x...", "hat": "xoxoxoxoxoxoxoxo", "open": "..............x."},
	"electro": {"kick": "x...x...x...x...", "clap": "....x.......x...", "hat": "..x...x...x...x.", "shaker": "xoooxoooxoooxooo"},
	"crates": {"kick": "x..x......x.....", "pipe": "....x.......x...", "snare": "....o.......x..o", "hat": "x.x.x.x.x.x.x.x."},
	"alarm": {"kick": "x...x...x...x.x.", "snare": "....x.......x...", "hat": "x.xxx.xxx.xxx.xx", "tom": "..............xx"},
	"shakers": {"kick": "x.......o.x.....", "shaker": "xoxoxoxoxoxoxoxo", "clap": "........o......."},
	"waltz": {"kick": "x.....o.....", "snare": "...o.....x..", "hat": "x.ox.ox.ox.o"},
	"industry": {"kick": "x..x..x.x..x..x.", "snare": "....x.......x...", "anvil": "..x.......o.....", "hat": "x.o.x.o.x.o.x.o."},
	"brush": {"kick": "x.....o...x.....", "shaker": "x.oox.oox.oox.oo", "snare": "....o.......o..o"},
	"broken": {"kick": "x..x......x..o..", "snare": "....x..o.o..x...", "hat": "x.x.x.xxx.x.x.x."},
	"tribal": {"tom": "x.xox.xox.xxo.xo", "kick": "x.......x.......", "clap": "....o.......x..."},
	"forge": {"kick": "x...x...x...x...", "anvil": "....x..o....x.o.", "snare": "....x.......x...", "hat": "xoxoxoxoxoxoxoxo"},
	"quake": {"taiko": "x.......x.o.....", "tom": "......oo......xx", "snare": "....x.......x...", "hat": "o.o.o.o.o.o.o.o."},
	"floating": {"kick": "x.........x.....", "shaker": "..o...o...o...o.", "clap": "............o..."},
	"march": {"kick": "x.......x.......", "snare": "..x.x.xxx.x.x.oo", "tom": "x.......x...x..."},
	"heartbeat": {"kick": "x.o.............", "tom": "..........o.....", "shaker": "o.......o......."},
	"epic": {"taiko": "x..x..x.x.x.x.oo", "snare": "....x.......x..o", "hat": "x.x.x.x.x.x.x.x.", "open": "x..............."},
}

const SONGS: Dictionary[int, Dictionary] = {
	# Tiefentor: Bergportal über der Schlucht: weite Hörner, schwere Trommeln.
	2: {"root": 38, "scale": DORIAN, "bpm": 96.0, "span": 2, "chords": "0 3 0 6 5 3 6 0",
		"pad": "strings", "lead": "horn", "voice": "pluck", "theme": "0:2 4:3 3:1 2:2", "answer": "4:2 5:2 4:4",
		"bass": "synco", "figure": "pulse", "groove": "taiko", "scene": "drums wind", "calm": "sparse"},
	# Schwarzer Schacht: blaues Licht in elf Kilometern Tiefe: Glas, Tropfen, Sonar.
	3: {"root": 40, "scale": PHRYGIAN, "bpm": 84.0, "span": 1, "chords": "0 0 1 0 5 5 1 0 3 1 0 0",
		"pad": "hollow", "lead": "glass", "voice": "box", "theme": "r:1 7:1.5 4:1.5", "answer": "5:1 4:3",
		"bass": "heavy", "figure": "skip", "groove": "halftime", "scene": "drip sonar", "space": 0.45},
	# Unter der Welt: Tagebau in der Riesenhöhle: stampfende Arbeit.
	4: {"root": 36, "scale": MINOR, "bpm": 92.0, "span": 2, "chords": "0 0 3 3 5 5 4 0",
		"pad": "organ", "lead": "reed", "voice": "square", "theme": "0:1 0:1 2:2 3:1 2:3", "answer": "2:2 1:2 0:4",
		"bass": "machine", "figure": "work", "groove": "machine", "scene": "pipes rumble", "stabs": "two"},
	# Trümmertrasse: zerstörte Bahnstrecke: rollender Takt ohne Zug.
	5: {"root": 43, "scale": MINOR, "bpm": 112.0, "span": 2, "chords": "0 5 3 6 0 5 1 4",
		"pad": "strings", "lead": "violin", "voice": "pluck", "theme": "4:1.5 3:0.5 2:2 0:3 r:1", "answer": "2:1.5 3:0.5 4:6",
		"bass": "gallop", "figure": "fall", "groove": "rail", "scene": "train wind"},
	# Signalbruch: tote Sendezentrale: Morsezeichen und Rauschen.
	6: {"root": 42, "scale": DORIAN, "bpm": 104.0, "span": 2, "chords": "0 0 6 6 3 3 5 6",
		"pad": "pad", "lead": "square", "voice": "synth", "theme": "7:0.5 7:0.5 r:1 7:0.5 4:1.5 r:4", "answer": "4:0.5 4:0.5 r:1 5:2 4:4",
		"bass": "hop", "figure": "stutter", "groove": "electro", "scene": "morse static", "calm": "pulse"},
	# Schwarzes Depot: Hochregallager über dem Abgrund: kaltes Uhrwerk.
	7: {"root": 35, "scale": HARMONIC, "bpm": 100.0, "span": 2, "chords": "0 3 0 4 5 3 1 4",
		"pad": "hollow", "lead": "cello", "voice": "pluck", "theme": "0:3 2:1 1:2 0:2", "answer": "4:2 3:2 1:4",
		"bass": "walk", "figure": "tick", "groove": "crates", "scene": "clock pipes", "calm": "sparse"},
	# Sicherheitsring: Alarm im Hochsicherheitstrakt: gespannt und mechanisch.
	8: {"root": 39, "scale": PHRYGIAN, "bpm": 120.0, "span": 2, "chords": "0 0 1 1 0 0 4 1",
		"pad": "pad", "lead": "synth", "voice": "square", "theme": "r:2 7:1 8:1 7:2 r:2", "answer": "4:1 5:1 4:2 1:4",
		"bass": "drive", "figure": "octave", "groove": "alarm", "scene": "heart static", "stabs": "late"},
	# Tiefenexpress: Panzerzug in voller Fahrt.
	9: {"root": 40, "scale": MINOR, "bpm": 138.0, "span": 2, "chords": "0 0 5 5 6 6 3 4",
		"pad": "strings", "lead": "brass", "voice": "pluck", "theme": "0:1.5 2:1.5 4:1 7:4", "answer": "6:1.5 5:1.5 4:5",
		"bass": "gallop", "figure": "run", "groove": "rail", "scene": "train steam", "stabs": "push"},
	# Krustentor: hundert Meter Stahl: Chor und Pauken.
	10: {"root": 38, "scale": HARMONIC, "bpm": 88.0, "span": 2, "chords": "0 5 3 4 0 5 1 4",
		"pad": "choir", "lead": "horn", "voice": "harp", "theme": "0:2 2:2 4:3 3:1", "answer": "6:2 7:2 4:4",
		"bass": "heavy", "figure": "wave", "groove": "taiko", "scene": "drums rumble", "stabs": "two"},
	# Verlorene Station: leere Büros, kalter Kaffee: eine Spieluhr.
	11: {"root": 45, "scale": MINOR, "bpm": 76.0, "span": 1, "chords": "0 0 5 5 2 2 6 6 3 3 4 4",
		"pad": "hollow", "lead": "box", "voice": "box", "theme": "4:1 2:1 5:1 4:1", "answer": "3:1 2:1 1:2",
		"bass": "low", "figure": "skip", "groove": "halftime", "scene": "clock static", "space": 0.4},
	# Kristallabgrund: singende Kristalle über dem Fluss.
	12: {"root": 41, "scale": LYDIAN, "bpm": 90.0, "span": 2, "chords": "0 1 0 4 5 1 4 0",
		"pad": "choir", "lead": "glass", "voice": "harp", "theme": "4:1 6:1 7:2 8:1 6:3", "answer": "4:2 3:2 2:4",
		"bass": "synco", "figure": "wave", "groove": "shakers", "scene": "shimmer drip", "calm": "climb", "space": 0.5},
	# Flutkammer: geflutete Labore unter der Mondkuppel: wiegender Sechsertakt.
	13: {"root": 38, "scale": DORIAN, "bpm": 80.0, "span": 2, "chords": "0 6 3 0 5 6 3 4",
		"pad": "pad", "lead": "flute", "voice": "harp", "theme": "4:2 5:0.67 4:1.33 2:4", "answer": "3:2 2:2 0:4",
		"bass": "triple", "figure": "six", "groove": "waltz", "scene": "drip sonar", "calm": "six", "space": 0.45},
	# Verbotene Zone: geheime Roboterfabrik: Maschinenmusik.
	14: {"root": 36, "scale": PHRYGIAN, "bpm": 126.0, "span": 2, "chords": "0 0 0 1 0 0 4 1",
		"pad": "organ", "lead": "synth", "voice": "square", "theme": "0:0.5 0:0.5 1:1 0:1 r:1 4:2 1:2", "answer": "7:1 5:1 4:2 1:4",
		"bass": "machine", "figure": "stutter", "groove": "industry", "scene": "anvil steam", "stabs": "two"},
	# Gedächtniskammer: Archiv der Wahrheit: nachdenkliches Klavierspiel.
	15: {"root": 40, "scale": MINOR, "bpm": 82.0, "span": 2, "chords": "0 2 5 3 0 2 3 4",
		"pad": "strings", "lead": "harp", "voice": "harp", "theme": "2:1 4:1 3:1 2:1 1:2 2:2", "answer": "4:2 2:2 1:4",
		"bass": "walk", "figure": "climb", "groove": "brush", "scene": "clock", "calm": "pulse"},
	# Falsches Echo: Projektionen und Stimmen: alles kommt doppelt zurück.
	16: {"root": 44, "scale": WHOLEISH, "bpm": 98.0, "span": 2, "chords": "0 2 1 0 4 2 1 0",
		"pad": "choir", "lead": "flute", "voice": "glass", "theme": "4:0.5 r:1.5 4:0.5 r:1.5 6:0.5 r:3.5", "answer": "3:0.5 r:1.5 3:0.5 r:1.5 1:4",
		"bass": "hop", "figure": "skip", "groove": "broken", "scene": "static morse", "space": 0.55},
	# Kernbus: Glasröhren voller Entladungen: Strom im Takt.
	17: {"root": 43, "scale": DORIAN, "bpm": 128.0, "span": 2, "chords": "0 0 3 3 6 6 5 3",
		"pad": "pad", "lead": "synth", "voice": "synth", "theme": "0:1 4:1 7:1 4:1 6:2 5:2", "answer": "4:1 5:1 6:2 7:4",
		"bass": "drive", "figure": "octave", "groove": "electro", "scene": "sparks", "calm": "pulse", "stabs": "late"},
	# Gesteinslabor: Proben, Pressen, schlechte Nachrichten.
	18: {"root": 37, "scale": DORIAN, "bpm": 94.0, "span": 2, "chords": "0 5 0 3 1 5 3 0",
		"pad": "hollow", "lead": "reed", "voice": "pluck", "theme": "0:1 2:1 4:1.5 3:2.5 r:2", "answer": "2:1.5 1:1.5 0:5",
		"bass": "synco", "figure": "tick", "groove": "crates", "scene": "pipes drip", "calm": "skip"},
	# Kühlreserve: minus sechzig Grad: gefrorene Töne.
	19: {"root": 47, "scale": MINOR, "bpm": 72.0, "span": 1, "chords": "0 5 3 0 6 5 3 4 0 5 2 4",
		"pad": "choir", "lead": "glass", "voice": "box", "theme": "7:1 9:1 8:2", "answer": "6:1.5 5:0.5 4:2",
		"bass": "low", "figure": "fall", "groove": "halftime", "scene": "wind shimmer", "space": 0.5},
	# Mantelpforte: das letzte Tor von Menschenhand: Abschied und Aufbruch.
	20: {"root": 38, "scale": DOMINANT, "bpm": 102.0, "span": 2, "chords": "0 1 0 6 3 1 6 0",
		"pad": "strings", "lead": "brass", "voice": "pluck", "theme": "0:1.5 1:0.5 2:2 4:4", "answer": "3:1 2:1 1:2 0:4",
		"bass": "gallop", "figure": "climb", "groove": "taiko", "scene": "drums fire", "stabs": "push"},
	# Feuergrenze: Lavaschlucht: Jagd der Glutjäger.
	21: {"root": 40, "scale": DOMINANT, "bpm": 124.0, "span": 2, "chords": "0 0 1 1 6 6 1 0",
		"pad": "organ", "lead": "reed", "voice": "pluck", "theme": "4:0.5 5:0.5 4:0.5 2:0.5 1:2 0:4", "answer": "2:1 1:1 0:6",
		"bass": "drive", "figure": "run", "groove": "tribal", "scene": "fire drums", "stabs": "two"},
	# Magmastrom: zäher Strom unter schwebenden Wagen.
	22: {"root": 35, "scale": PHRYGIAN, "bpm": 86.0, "span": 2, "chords": "0 1 3 1 0 6 1 0",
		"pad": "choir", "lead": "cello", "voice": "harp", "theme": "0:3 1:1 3:2 1:2", "answer": "4:3 3:1 1:4",
		"bass": "heavy", "figure": "wave", "groove": "shakers", "scene": "rumble fire", "calm": "wave"},
	# Höllenschmiede: Hämmer, Pressen, Funken.
	23: {"root": 33, "scale": HARMONIC, "bpm": 132.0, "span": 2, "chords": "0 0 5 5 3 3 4 4",
		"pad": "organ", "lead": "brass", "voice": "synth", "theme": "0:1 0:0.5 2:0.5 4:2 3:1 2:1 0:2", "answer": "6:1 4:1 3:2 0:4",
		"bass": "machine", "figure": "stutter", "groove": "forge", "scene": "anvil sparks", "stabs": "push"},
	# Brennender Abgrund: Flügel über brennenden Wolken.
	24: {"root": 38, "scale": DOUBLE, "bpm": 108.0, "span": 2, "chords": "0 1 0 3 5 1 4 0",
		"pad": "strings", "lead": "violin", "voice": "harp", "theme": "7:2 6:1 5:1 4:4", "answer": "3:1 2:1 1:2 0:4",
		"bass": "triple", "figure": "six", "groove": "waltz", "scene": "wind fire", "calm": "six", "stabs": "three"},
	# Aschestollen: kaum Sicht, eigene Fußspuren.
	25: {"root": 36, "scale": LOCRIAN, "bpm": 70.0, "span": 1, "chords": "0 0 1 0 3 3 1 0 4 4 1 0",
		"pad": "hollow", "lead": "reed", "voice": "pluck", "theme": "r:1 0:1.5 1:1.5", "answer": "2:1 1:3",
		"bass": "low", "figure": "sparse", "groove": "halftime", "scene": "wind heart", "space": 0.4},
	# Kühladern: türkises Wasser neben der Glut: hell gegen dunkel.
	26: {"root": 42, "scale": DORIAN, "bpm": 110.0, "span": 2, "chords": "0 3 6 3 0 3 5 6",
		"pad": "pad", "lead": "flute", "voice": "harp", "theme": "2:1 4:1 5:1 7:1 6:2 4:2", "answer": "5:1 4:1 2:2 3:4",
		"bass": "hop", "figure": "wave", "groove": "brush", "scene": "drip steam", "calm": "wave"},
	# Glasgrenze: Spiegelbilder im Obsidian.
	27: {"root": 44, "scale": HUNGARIAN, "bpm": 106.0, "span": 2, "chords": "0 4 0 1 5 4 1 0",
		"pad": "choir", "lead": "glass", "voice": "glass", "theme": "0:1 2:1 3:1 4:1 3:1 2:1 0:2", "answer": "4:1 3:1 2:1 3:1 0:4",
		"bass": "walk", "figure": "fall", "groove": "broken", "scene": "shimmer", "stabs": "late", "stab_voice": "metal", "space": 0.5},
	# Seismisches Feld: Beben auf die Minute genau: ein Puls in der Tiefe.
	28: {"root": 34, "scale": MINOR, "bpm": 116.0, "span": 2, "chords": "0 0 0 3 0 0 5 4",
		"pad": "organ", "lead": "horn", "voice": "square", "theme": "0:4 3:2 2:2", "answer": "4:4 1:4",
		"bass": "heavy", "figure": "pulse", "groove": "quake", "scene": "heart thunder", "stabs": "two"},
	# Thermischer Knoten: Ventile öffnen, Druck ablassen.
	29: {"root": 39, "scale": DORIAN, "bpm": 118.0, "span": 2, "chords": "0 6 5 6 0 6 3 4",
		"pad": "pad", "lead": "square", "voice": "synth", "theme": "4:0.5 r:0.5 4:0.5 r:0.5 5:1 4:1 2:4", "answer": "3:0.5 r:0.5 3:0.5 r:0.5 2:2 0:4",
		"bass": "machine", "figure": "tick", "groove": "industry", "scene": "steam pipes", "calm": "tick"},
	# Druckschwelle: die halbe Erde hinter dem Tor.
	30: {"root": 33, "scale": PHRYGIAN, "bpm": 90.0, "span": 2, "chords": "0 0 1 1 3 3 1 4",
		"pad": "choir", "lead": "brass", "voice": "cello", "theme": "0:4 1:2 0:2", "answer": "4:3 3:1 1:4",
		"bass": "heavy", "figure": "pulse", "groove": "taiko", "scene": "rumble drums", "stabs": "three"},
	# Druckzone: Kolben im Zeitlupentakt.
	31: {"root": 35, "scale": LOCRIAN, "bpm": 84.0, "span": 2, "chords": "0 3 1 0 5 3 1 0",
		"pad": "organ", "lead": "cello", "voice": "square", "theme": "0:2 0:1 1:1 3:4", "answer": "2:2 1:2 0:4",
		"bass": "machine", "figure": "work", "groove": "crates", "scene": "pipes steam rumble"},
	# Schwerkraftbruch: schwebende Felsen: oben und unten wechseln.
	32: {"root": 41, "scale": LYDIAN, "bpm": 78.0, "span": 1, "chords": "0 1 4 1 5 1 4 0 2 1 4 1",
		"pad": "choir", "lead": "flute", "voice": "glass", "theme": "0:1 4:1 8:2", "answer": "9:1 5:1 1:2",
		"bass": "low", "figure": "climb", "groove": "floating", "scene": "shimmer wind", "calm": "climb", "space": 0.55},
	# Tiefenfestung: Festung unter Gewitterwolken: ein Marsch.
	33: {"root": 38, "scale": HARMONIC, "bpm": 112.0, "span": 2, "chords": "0 0 3 3 4 4 5 4",
		"pad": "strings", "lead": "brass", "voice": "horn", "theme": "0:1 0:0.5 0:0.5 2:1 4:1 3:2 2:2", "answer": "4:1 4:0.5 4:0.5 6:2 7:4",
		"bass": "walk", "figure": "pulse", "groove": "march", "scene": "thunder drums", "stabs": "push"},
	# Letzter Aufzug: goldener Schacht, nur abwärts.
	34: {"root": 45, "scale": MINOR, "bpm": 96.0, "span": 2, "chords": "0 6 5 4 3 2 1 4",
		"pad": "strings", "lead": "violin", "voice": "harp", "theme": "7:1 6:1 5:1 4:1 3:2 2:2", "answer": "4:1 3:1 2:1 1:1 0:4",
		"bass": "offbeat", "figure": "fall", "groove": "brush", "scene": "clock pipes", "calm": "fall"},
	# Zerscherter Ring: Klettern über gerissene Stege.
	35: {"root": 40, "scale": HUNGARIAN, "bpm": 122.0, "span": 2, "chords": "0 0 4 1 0 5 4 1",
		"pad": "hollow", "lead": "violin", "voice": "pluck", "theme": "0:0.5 2:0.5 3:1 4:2 3:0.5 2:0.5 0:3", "answer": "7:1 6:1 4:2 3:4",
		"bass": "gallop", "figure": "stutter", "groove": "broken", "scene": "pipes wind", "stabs": "late"},
	# Druckschatten: Atem anhalten zwischen den Wellen.
	36: {"root": 37, "scale": PHRYGIAN, "bpm": 74.0, "span": 1, "chords": "0 0 0 1 3 3 3 1 5 5 4 1",
		"pad": "choir", "lead": "organ", "voice": "box", "theme": "0:3 1:1", "answer": "1:2 0:2",
		"bass": "heavy", "figure": "sparse", "groove": "halftime", "scene": "heart rumble", "space": 0.45},
	# Polarknoten: violette Entladungen, schlagendes Magnetfeld.
	37: {"root": 43, "scale": HUNGARIAN, "bpm": 130.0, "span": 2, "chords": "0 0 1 4 0 0 5 4",
		"pad": "pad", "lead": "synth", "voice": "synth", "theme": "4:1.5 3:1.5 2:1 0:2 r:2", "answer": "7:1.5 6:1.5 4:1 3:4",
		"bass": "drive", "figure": "wave", "groove": "electro", "scene": "sparks sonar", "stabs": "two"},
	# Die blinde Kammer: fast völlige Finsternis.
	38: {"root": 35, "scale": LOCRIAN, "bpm": 66.0, "span": 1, "chords": "0 0 0 0 1 1 0 0 4 1 0 0",
		"pad": "hollow", "lead": "glass", "voice": "glass", "theme": "r:2 4:0.5 3:1.5", "answer": "r:1 1:3",
		"bass": "low", "figure": "sparse", "groove": "heartbeat", "scene": "heart drip drone", "space": 0.6},
	# Sektor Null: vergessener Bunker, geheime Akten.
	39: {"root": 40, "scale": HARMONIC, "bpm": 104.0, "span": 2, "chords": "0 0 3 3 1 1 4 4",
		"pad": "strings", "lead": "reed", "voice": "pluck", "theme": "4:1 3:0.5 4:0.5 2:2 1:1 2:1 0:2", "answer": "3:1 2:0.5 3:0.5 1:2 0:4",
		"bass": "walk", "figure": "tick", "groove": "march", "scene": "clock morse", "calm": "tick"},
	# Kernabstieg: gepanzerte Kapsel im freien Fall.
	40: {"root": 38, "scale": MINOR, "bpm": 134.0, "span": 2, "chords": "0 6 5 4 0 6 3 4",
		"pad": "choir", "lead": "brass", "voice": "synth", "theme": "4:3 3:1 2:3 1:1", "answer": "0:2 2:2 4:4",
		"bass": "drive", "figure": "fall", "groove": "rail", "scene": "train rumble", "stabs": "push"},
	# Kernschleuse: falscher Abendhimmel über der Bernsteinsäule.
	41: {"root": 41, "scale": LYDIAN, "bpm": 92.0, "span": 2, "chords": "0 4 1 4 5 2 1 4",
		"pad": "strings", "lead": "horn", "voice": "harp", "theme": "0:1 4:3 6:1 5:1 4:2", "answer": "2:1 6:3 4:4",
		"bass": "synco", "figure": "climb", "groove": "taiko", "scene": "wind shimmer", "calm": "climb"},
	# Überladung: Kraftwerk kurz vor der Explosion.
	42: {"root": 39, "scale": HARMONIC, "bpm": 140.0, "span": 2, "chords": "0 0 5 5 3 3 4 4",
		"pad": "organ", "lead": "synth", "voice": "synth", "theme": "7:0.5 6:0.5 7:0.5 9:0.5 7:2 4:4", "answer": "6:0.5 5:0.5 6:0.5 7:0.5 6:6",
		"bass": "drive", "figure": "octave", "groove": "electro", "scene": "sparks thunder", "stabs": "two"},
	# Letzte Barriere: der dritte Riegel fällt.
	43: {"root": 37, "scale": DORIAN, "bpm": 120.0, "span": 2, "chords": "0 3 4 3 0 5 6 4",
		"pad": "choir", "lead": "horn", "voice": "pluck", "theme": "0:1 2:0.5 3:0.5 4:2 6:2 4:2", "answer": "7:2 6:1 5:1 4:4",
		"bass": "gallop", "figure": "run", "groove": "march", "scene": "drums sparks", "stabs": "push"},
	# Herz der Erde: der goldene Kernstrahl: Ehrfurcht.
	44: {"root": 43, "scale": LYDIAN, "bpm": 88.0, "span": 2, "chords": "0 1 5 4 0 1 2 4",
		"pad": "choir", "lead": "violin", "voice": "harp", "theme": "0:2 2:1 4:1 7:4", "answer": "8:2 7:1 6:1 4:4",
		"bass": "synco", "figure": "wave", "groove": "taiko", "scene": "heart shimmer", "calm": "wave", "stabs": "three", "stab_voice": "horn", "space": 0.5},
	# Zerfallener Reaktorring: Stege brechen, die Glut darunter.
	45: {"root": 36, "scale": DOUBLE, "bpm": 128.0, "span": 2, "chords": "0 1 0 4 5 1 4 0",
		"pad": "strings", "lead": "cello", "voice": "pluck", "theme": "4:1 5:1 4:0.5 2:0.5 1:1 0:4", "answer": "7:1 6:1 5:1 4:1 1:4",
		"bass": "gallop", "figure": "stutter", "groove": "tribal", "scene": "fire pipes", "stabs": "late"},
	# Notkühlung: noch eine Stunde, drei Aggregate.
	46: {"root": 42, "scale": MINOR, "bpm": 126.0, "span": 2, "chords": "0 5 0 6 0 5 3 4",
		"pad": "pad", "lead": "flute", "voice": "synth", "theme": "7:1 4:1 5:1 4:1 2:2 4:2", "answer": "3:1 2:1 1:1 2:1 0:4",
		"bass": "hop", "figure": "pulse", "groove": "industry", "scene": "steam clock", "calm": "pulse", "stabs": "two"},
	# Energiefalle: die Maschine füttert sich selbst: ein Kreis ohne Ende.
	47: {"root": 40, "scale": WHOLEISH, "bpm": 132.0, "span": 2, "chords": "0 1 2 1 0 1 4 1",
		"pad": "organ", "lead": "synth", "voice": "glass", "theme": "0:1 2:1 4:1 2:1 0:1 2:1 5:2", "answer": "4:1 2:1 1:1 2:1 0:4",
		"bass": "drive", "figure": "wave", "groove": "electro", "scene": "sparks drone", "stabs": "late"},
	# Befehlsarchiv: der Satz, der alles auslöste.
	48: {"root": 38, "scale": MINOR, "bpm": 94.0, "span": 2, "chords": "0 2 3 4 5 2 3 4",
		"pad": "choir", "lead": "organ", "voice": "harp", "theme": "4:1.5 4:0.5 5:1 4:1 2:4", "answer": "3:1.5 3:0.5 2:1 1:1 0:4",
		"bass": "walk", "figure": "climb", "groove": "march", "scene": "clock static", "calm": "sparse", "stabs": "two"},
	# Letzter Zugang: die Brücke vor dem Ende: kein Zurück.
	49: {"root": 36, "scale": MINOR, "bpm": 136.0, "span": 2, "chords": "0 5 2 6 3 5 6 4",
		"pad": "strings", "lead": "horn", "voice": "pluck", "theme": "0:1 2:1 4:3 5:1 4:2", "answer": "6:2 7:2 8:4",
		"bass": "gallop", "figure": "climb", "groove": "taiko", "scene": "drums fire", "stabs": "push"},
	# Die letzte Sekunde: das Finale: Chor, Hörner, Streicher und Pauken.
	50: {"root": 38, "scale": MINOR, "bpm": 112.0, "span": 2, "chords": "0 5 2 6 0 5 3 4 5 6 0 3 1 5 4 4",
		"pad": "choir", "lead": "horn", "voice": "violin", "theme": "0:1.5 2:0.5 4:2 7:3 6:1", "answer": "5:1 6:1 7:2 8:4",
		"bass": "gallop", "figure": "octave", "groove": "epic", "scene": "drums heart", "calm": "pulse", "stabs": "push", "rests": false,
		# Eigene Musik für den Kampf gegen ASTRAVORN: dasselbe Thema, schneller und in voller Besetzung.
		"boss": {"bpm": 144.0, "lead": "brass", "second": "violin", "voice": "pluck", "figure": "wave", "bass": "gallop", "stabs": "push"}},
}
