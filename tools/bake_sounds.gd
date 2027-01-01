extends SceneTree
## Erzeugt alle Geräusche aus Wellenformen und Rauschen.
##
## godot --headless --path . --script res://tools/bake_sounds.gd [-- name name …]
##
## Jeder Klang ist eine Liste von Schichten. Felder einer Schicht (alle freiwillig):
##   wave   "sin", "tri", "saw", "sqr" oder "noise"
##   at     Beginn in Sekunden        len    Länge in Sekunden
##   f0, f1 Tonhöhe Anfang und Ende   glide  Zeitkonstante des Tonhöhenwechsels
##   a, d   Anstieg und Abklingen     gain   Lautstärke
##   lp0, lp1  Tiefpass Anfang/Ende   hp     Hochpass
##   fm, fmi   Frequenzmodulation: Verhältnis und Tiefe
##   trem   Zittern in Hertz          drive  Übersteuerung

const RATE := 44100
const FOLDER := "res://src/audio/sounds/"

const SOUNDS := {
	# Waffen
	"shot_pulse": [{"wave": "saw", "f0": 1500, "f1": 190, "glide": 0.035, "len": 0.2, "d": 0.05, "lp0": 7000, "lp1": 900, "gain": 0.6},
		{"wave": "sin", "f0": 260, "f1": 60, "glide": 0.03, "len": 0.16, "d": 0.045, "gain": 0.9},
		{"wave": "noise", "len": 0.06, "d": 0.014, "hp": 2500, "gain": 0.4}],
	"shot_scatter": [{"wave": "noise", "len": 0.42, "d": 0.085, "lp0": 9000, "lp1": 500, "gain": 1.0, "drive": 2.0},
		{"wave": "sin", "f0": 210, "f1": 38, "glide": 0.05, "len": 0.36, "d": 0.1, "gain": 1.1, "drive": 1.6},
		{"wave": "noise", "at": 0.2, "len": 0.06, "d": 0.012, "hp": 1800, "gain": 0.22}, {"wave": "noise", "at": 0.29, "len": 0.06, "d": 0.012, "hp": 1400, "gain": 0.28}],
	"shot_shotgun": [{"wave": "noise", "len": 0.55, "d": 0.11, "lp0": 7600, "lp1": 320, "gain": 1.1, "drive": 2.4},
		{"wave": "sin", "f0": 170, "f1": 30, "glide": 0.06, "len": 0.5, "d": 0.14, "gain": 1.25, "drive": 1.8},
		{"wave": "noise", "at": 0.36, "len": 0.09, "d": 0.018, "hp": 1300, "gain": 0.32}, {"wave": "sin", "at": 0.36, "f0": 310, "f1": 170, "glide": 0.02, "len": 0.08, "d": 0.02, "gain": 0.22},
		{"wave": "noise", "at": 0.63, "len": 0.09, "d": 0.016, "hp": 1700, "gain": 0.4}, {"wave": "sin", "at": 0.63, "f0": 420, "f1": 210, "glide": 0.02, "len": 0.08, "d": 0.022, "gain": 0.28}],
	"shot_lance": [{"wave": "sin", "f0": 3200, "f1": 420, "glide": 0.05, "len": 0.5, "d": 0.12, "fm": 1.41, "fmi": 2.5, "gain": 0.55},
		{"wave": "saw", "f0": 140, "f1": 46, "glide": 0.08, "len": 0.5, "d": 0.14, "lp0": 3000, "lp1": 200, "gain": 0.9, "drive": 2.0},
		{"wave": "noise", "len": 0.3, "d": 0.05, "hp": 3500, "gain": 0.4}],
	"shot_plasma": [{"wave": "sin", "f0": 420, "f1": 120, "glide": 0.09, "len": 0.34, "a": 0.008, "d": 0.1, "fm": 0.5, "fmi": 4.0, "gain": 0.8},
		{"wave": "noise", "len": 0.28, "a": 0.01, "d": 0.08, "lp0": 2600, "lp1": 400, "gain": 0.6}],
	"shot_arc": [{"wave": "sqr", "f0": 96, "f1": 88, "len": 0.13, "d": 0.06, "trem": 47, "lp0": 5200, "lp1": 2600, "gain": 0.4, "drive": 2.0},
		{"wave": "noise", "len": 0.13, "d": 0.05, "hp": 3000, "trem": 63, "gain": 0.5}],
	"weapon_switch": [{"wave": "noise", "len": 0.05, "d": 0.01, "hp": 2200, "gain": 0.6}, {"wave": "tri", "at": 0.05, "f0": 340, "f1": 720, "glide": 0.05, "len": 0.16, "d": 0.05, "gain": 0.6},
		{"wave": "noise", "at": 0.15, "len": 0.05, "d": 0.012, "hp": 1500, "gain": 0.7}],
	"reload": [{"wave": "noise", "len": 0.06, "d": 0.012, "hp": 1600, "gain": 0.7}, {"wave": "saw", "at": 0.12, "f0": 180, "f1": 620, "glide": 0.2, "len": 0.4, "a": 0.1, "d": 0.2, "lp0": 1400, "lp1": 3200, "gain": 0.3},
		{"wave": "noise", "at": 0.55, "len": 0.08, "d": 0.016, "hp": 1100, "gain": 0.8}, {"wave": "sin", "at": 0.55, "f0": 220, "f1": 110, "glide": 0.03, "len": 0.12, "d": 0.03, "gain": 0.7}],
	# Fähigkeiten
	"shockwave": [{"wave": "sin", "f0": 170, "f1": 30, "glide": 0.12, "len": 0.9, "d": 0.24, "gain": 1.2, "drive": 1.8},
		{"wave": "noise", "len": 0.8, "a": 0.015, "d": 0.2, "lp0": 6500, "lp1": 250, "gain": 0.8}, {"wave": "sin", "f0": 900, "f1": 240, "glide": 0.15, "len": 0.6, "d": 0.16, "fm": 2.01, "fmi": 1.6, "gain": 0.3}],
	"shield_on": [{"wave": "sin", "f0": 220, "f1": 660, "glide": 0.14, "len": 0.8, "a": 0.03, "d": 0.28, "fm": 2.0, "fmi": 1.2, "gain": 0.6}, {"wave": "tri", "f0": 330, "f1": 990, "glide": 0.14, "len": 0.8, "a": 0.05, "d": 0.24, "gain": 0.35}],
	"shield_hit": [{"wave": "sin", "f0": 1250, "f1": 820, "glide": 0.06, "len": 0.28, "d": 0.07, "fm": 1.73, "fmi": 2.2, "gain": 0.6}, {"wave": "noise", "len": 0.08, "d": 0.02, "hp": 2600, "gain": 0.3}],
	"shield_break": [{"wave": "noise", "len": 0.7, "d": 0.13, "hp": 2400, "gain": 0.7}, {"wave": "sin", "f0": 1500, "f1": 160, "glide": 0.16, "len": 0.7, "d": 0.2, "fm": 2.7, "fmi": 3.5, "gain": 0.6}, {"wave": "sin", "f0": 130, "f1": 45, "glide": 0.08, "len": 0.4, "d": 0.12, "gain": 0.8}],
	"hurt": [{"wave": "noise", "len": 0.18, "d": 0.04, "lp0": 2600, "lp1": 500, "gain": 0.9}, {"wave": "sin", "f0": 190, "f1": 70, "glide": 0.05, "len": 0.26, "d": 0.07, "gain": 1.0, "drive": 1.6}],
	"defeat": [{"wave": "saw", "f0": 220, "f1": 41, "glide": 0.7, "len": 2.4, "a": 0.02, "d": 0.8, "lp0": 2400, "lp1": 160, "gain": 0.8}, {"wave": "sin", "f0": 110, "f1": 27, "glide": 0.6, "len": 2.4, "d": 0.9, "gain": 0.9}],
	# Explosionen und Gegner
	"explosion": [{"wave": "noise", "len": 1.3, "d": 0.28, "lp0": 5200, "lp1": 140, "gain": 1.2, "drive": 2.4}, {"wave": "sin", "f0": 120, "f1": 26, "glide": 0.12, "len": 1.0, "d": 0.3, "gain": 1.1, "drive": 1.6},
		{"wave": "noise", "at": 0.12, "len": 0.9, "d": 0.2, "hp": 1800, "trem": 23, "gain": 0.16}],
	"blast": [{"wave": "noise", "len": 0.6, "d": 0.12, "lp0": 6000, "lp1": 260, "gain": 1.0, "drive": 2.0}, {"wave": "sin", "f0": 170, "f1": 42, "glide": 0.06, "len": 0.5, "d": 0.13, "gain": 1.0}],
	"destroyed": [{"wave": "noise", "len": 0.8, "d": 0.15, "lp0": 5600, "lp1": 300, "gain": 0.9, "drive": 1.8}, {"wave": "sin", "f0": 620, "f1": 90, "glide": 0.12, "len": 0.6, "d": 0.16, "fm": 1.37, "fmi": 4.0, "gain": 0.5}, {"wave": "sin", "f0": 140, "f1": 40, "glide": 0.08, "len": 0.5, "d": 0.14, "gain": 0.9}],
	"boss_down": [{"wave": "noise", "len": 3.0, "a": 0.01, "d": 0.75, "lp0": 4200, "lp1": 90, "gain": 1.2, "drive": 2.6}, {"wave": "sin", "f0": 95, "f1": 22, "glide": 0.5, "len": 3.0, "d": 0.8, "gain": 1.2, "drive": 1.8},
		{"wave": "saw", "f0": 440, "f1": 36, "glide": 0.7, "len": 2.6, "d": 0.7, "lp0": 2200, "lp1": 180, "gain": 0.45}, {"wave": "noise", "at": 0.5, "len": 1.2, "d": 0.25, "lp0": 5000, "lp1": 200, "gain": 0.8}, {"wave": "noise", "at": 0.95, "len": 1.6, "d": 0.4, "lp0": 3600, "lp1": 120, "gain": 0.9}],
	"enemy_shot": [{"wave": "sqr", "f0": 720, "f1": 210, "glide": 0.05, "len": 0.2, "d": 0.055, "lp0": 3600, "lp1": 900, "gain": 0.5}, {"wave": "sin", "f0": 300, "f1": 110, "glide": 0.04, "len": 0.16, "d": 0.05, "gain": 0.6}],
	"enemy_burst": [{"wave": "saw", "f0": 520, "f1": 130, "glide": 0.09, "len": 0.4, "d": 0.11, "lp0": 3000, "lp1": 500, "gain": 0.7, "drive": 1.6}, {"wave": "noise", "len": 0.22, "d": 0.05, "lp0": 5000, "lp1": 900, "gain": 0.5}],
	"charge": [{"wave": "saw", "f0": 90, "f1": 760, "glide": 0.5, "len": 0.75, "a": 0.5, "d": 0.12, "lp0": 700, "lp1": 4200, "gain": 0.5}, {"wave": "sin", "f0": 180, "f1": 1520, "glide": 0.5, "len": 0.75, "a": 0.55, "d": 0.1, "trem": 26, "gain": 0.35}],
	"beam": [{"wave": "saw", "f0": 118, "f1": 104, "glide": 0.4, "len": 1.2, "a": 0.03, "d": 0.6, "lp0": 3800, "lp1": 1500, "gain": 0.6, "drive": 2.4}, {"wave": "sin", "f0": 940, "f1": 860, "glide": 0.5, "len": 1.2, "a": 0.02, "d": 0.5, "fm": 0.11, "fmi": 3.0, "gain": 0.35}, {"wave": "noise", "len": 1.0, "a": 0.03, "d": 0.45, "hp": 2800, "gain": 0.2}],
	"missile": [{"wave": "noise", "len": 0.9, "a": 0.03, "d": 0.3, "lp0": 1200, "lp1": 4200, "gain": 0.8}, {"wave": "saw", "f0": 130, "f1": 260, "glide": 0.4, "len": 0.8, "a": 0.03, "d": 0.28, "lp0": 900, "lp1": 1500, "gain": 0.4}],
	"leap": [{"wave": "noise", "len": 0.35, "a": 0.05, "d": 0.09, "lp0": 900, "lp1": 3600, "gain": 0.6}, {"wave": "sin", "f0": 120, "f1": 320, "glide": 0.12, "len": 0.3, "a": 0.02, "d": 0.09, "gain": 0.6}],
	"slam": [{"wave": "sin", "f0": 120, "f1": 28, "glide": 0.07, "len": 0.9, "d": 0.22, "gain": 1.3, "drive": 2.0}, {"wave": "noise", "len": 0.7, "d": 0.12, "lp0": 3600, "lp1": 180, "gain": 0.9}, {"wave": "noise", "at": 0.07, "len": 0.6, "d": 0.16, "hp": 1500, "trem": 31, "gain": 0.12}],
	"swing": [{"wave": "noise", "len": 0.4, "a": 0.12, "d": 0.07, "lp0": 500, "lp1": 2600, "gain": 0.9}, {"wave": "saw", "f0": 70, "f1": 130, "glide": 0.2, "len": 0.4, "a": 0.12, "d": 0.08, "lp0": 400, "lp1": 900, "gain": 0.5}],
	"beep": [{"wave": "sqr", "f0": 1320, "f1": 1320, "len": 0.08, "d": 0.04, "lp0": 5000, "lp1": 5000, "gain": 0.4}],
	"roar": [{"wave": "saw", "f0": 105, "f1": 52, "glide": 0.7, "len": 1.7, "a": 0.12, "d": 0.6, "fm": 0.51, "fmi": 5.0, "lp0": 2400, "lp1": 380, "gain": 0.9, "drive": 2.8}, {"wave": "noise", "len": 1.5, "a": 0.1, "d": 0.45, "lp0": 1700, "lp1": 260, "trem": 29, "gain": 0.7}, {"wave": "sin", "f0": 58, "f1": 34, "glide": 0.6, "len": 1.7, "a": 0.06, "d": 0.6, "gain": 0.8}],
	"step_heavy": [{"wave": "sin", "f0": 92, "f1": 32, "glide": 0.05, "len": 0.5, "d": 0.12, "gain": 1.2, "drive": 1.6}, {"wave": "noise", "len": 0.3, "d": 0.05, "lp0": 1800, "lp1": 260, "gain": 0.6}, {"wave": "sin", "f0": 410, "f1": 330, "glide": 0.1, "len": 0.25, "d": 0.05, "fm": 1.62, "fmi": 2.0, "gain": 0.16}],
	"warp": [{"wave": "sin", "f0": 160, "f1": 1250, "glide": 0.16, "len": 0.55, "a": 0.04, "d": 0.17, "fm": 1.5, "fmi": 1.8, "gain": 0.5}, {"wave": "noise", "len": 0.45, "a": 0.1, "d": 0.1, "lp0": 1200, "lp1": 6000, "gain": 0.35}],
	# Welt
	"splash": [{"wave": "noise", "len": 0.9, "a": 0.01, "d": 0.2, "lp0": 4200, "lp1": 700, "gain": 0.9}, {"wave": "sin", "f0": 260, "f1": 620, "glide": 0.12, "len": 0.3, "a": 0.02, "d": 0.07, "gain": 0.3}],
	"flame": [{"wave": "noise", "len": 1.4, "a": 0.08, "d": 0.5, "lp0": 1500, "lp1": 700, "trem": 11, "gain": 1.0}, {"wave": "noise", "len": 1.2, "a": 0.03, "d": 0.4, "hp": 2600, "gain": 0.18}],
	"barrier_on": [{"wave": "saw", "f0": 60, "f1": 240, "glide": 0.2, "len": 0.9, "a": 0.04, "d": 0.3, "lp0": 700, "lp1": 2600, "gain": 0.6}, {"wave": "sin", "f0": 480, "f1": 960, "glide": 0.12, "len": 0.8, "a": 0.03, "d": 0.24, "fm": 1.01, "fmi": 2.0, "gain": 0.4}],
	"barrier_off": [{"wave": "saw", "f0": 260, "f1": 55, "glide": 0.25, "len": 0.8, "a": 0.01, "d": 0.24, "lp0": 2600, "lp1": 300, "gain": 0.6}, {"wave": "sin", "f0": 960, "f1": 300, "glide": 0.2, "len": 0.7, "d": 0.2, "gain": 0.35}],
	"crate_break": [{"wave": "noise", "len": 0.3, "d": 0.05, "lp0": 5200, "lp1": 900, "gain": 1.0}, {"wave": "sin", "f0": 240, "f1": 120, "glide": 0.03, "len": 0.2, "d": 0.045, "gain": 0.8}, {"wave": "noise", "at": 0.07, "len": 0.25, "d": 0.035, "hp": 1500, "gain": 0.45}, {"wave": "noise", "at": 0.15, "len": 0.2, "d": 0.03, "hp": 2300, "gain": 0.3}],
	"jump_pad": [{"wave": "sin", "f0": 130, "f1": 880, "glide": 0.16, "len": 0.55, "a": 0.008, "d": 0.17, "fm": 1.0, "fmi": 1.2, "gain": 0.8}, {"wave": "noise", "len": 0.4, "a": 0.02, "d": 0.1, "lp0": 900, "lp1": 4200, "gain": 0.4}],
	"pickup_core": [{"wave": "tri", "f0": 1175, "f1": 1175, "len": 0.09, "d": 0.05, "gain": 0.5}, {"wave": "tri", "at": 0.05, "f0": 1760, "f1": 1760, "len": 0.26, "d": 0.07, "gain": 0.55}, {"wave": "sin", "at": 0.05, "f0": 3520, "f1": 3520, "len": 0.2, "d": 0.05, "gain": 0.2}],
	"pickup_health": [{"wave": "sin", "f0": 523, "f1": 523, "len": 0.3, "a": 0.01, "d": 0.1, "gain": 0.5}, {"wave": "sin", "at": 0.08, "f0": 659, "f1": 659, "len": 0.3, "a": 0.01, "d": 0.1, "gain": 0.5}, {"wave": "sin", "at": 0.16, "f0": 1047, "f1": 1047, "len": 0.55, "a": 0.01, "d": 0.18, "gain": 0.5}],
	"pickup_data": [{"wave": "sin", "f0": 587, "f1": 587, "len": 1.0, "d": 0.3, "fm": 3.5, "fmi": 0.8, "gain": 0.4}, {"wave": "sin", "at": 0.12, "f0": 880, "f1": 880, "len": 1.0, "d": 0.3, "fm": 3.5, "fmi": 0.8, "gain": 0.4}, {"wave": "sin", "at": 0.24, "f0": 1319, "f1": 1319, "len": 1.3, "d": 0.4, "fm": 3.5, "fmi": 0.7, "gain": 0.4}],
	"checkpoint": [{"wave": "sin", "f0": 294, "f1": 294, "len": 1.2, "a": 0.02, "d": 0.4, "fm": 2.0, "fmi": 0.6, "gain": 0.5}, {"wave": "sin", "at": 0.13, "f0": 440, "f1": 440, "len": 1.3, "a": 0.02, "d": 0.45, "fm": 2.0, "fmi": 0.6, "gain": 0.5}, {"wave": "sin", "at": 0.26, "f0": 587, "f1": 587, "len": 1.6, "a": 0.02, "d": 0.5, "fm": 2.0, "fmi": 0.5, "gain": 0.45}],
	"hack_start": [{"wave": "sqr", "f0": 440, "f1": 440, "len": 0.07, "d": 0.05, "lp0": 3200, "lp1": 3200, "gain": 0.35}, {"wave": "sqr", "at": 0.1, "f0": 660, "f1": 660, "len": 0.07, "d": 0.05, "lp0": 3200, "lp1": 3200, "gain": 0.35}, {"wave": "saw", "at": 0.2, "f0": 110, "f1": 440, "glide": 0.3, "len": 0.7, "a": 0.05, "d": 0.24, "lp0": 700, "lp1": 2600, "gain": 0.4}],
	"hack_done": [{"wave": "tri", "f0": 660, "f1": 660, "len": 0.16, "d": 0.08, "gain": 0.5}, {"wave": "tri", "at": 0.12, "f0": 880, "f1": 880, "len": 0.16, "d": 0.08, "gain": 0.5}, {"wave": "tri", "at": 0.24, "f0": 1320, "f1": 1320, "len": 0.7, "d": 0.2, "gain": 0.55}],
	"zone_clear": [{"wave": "saw", "f0": 294, "f1": 294, "len": 1.4, "a": 0.02, "d": 0.4, "lp0": 2600, "lp1": 700, "gain": 0.3}, {"wave": "saw", "at": 0.0, "f0": 440, "f1": 440, "len": 1.4, "a": 0.02, "d": 0.4, "lp0": 2600, "lp1": 700, "gain": 0.3}, {"wave": "saw", "at": 0.18, "f0": 587, "f1": 587, "len": 1.6, "a": 0.02, "d": 0.5, "lp0": 3200, "lp1": 800, "gain": 0.35}],
	# Figur
	"step": [{"wave": "noise", "len": 0.09, "a": 0.002, "d": 0.018, "lp0": 1900, "lp1": 500, "gain": 0.8}, {"wave": "sin", "f0": 130, "f1": 70, "glide": 0.02, "len": 0.08, "d": 0.02, "gain": 0.7}],
	"rustle": [{"wave": "noise", "len": 0.36, "a": 0.05, "d": 0.09, "lp0": 7500, "lp1": 3000, "hp": 1500, "trem": 19, "gain": 0.7}, {"wave": "noise", "at": 0.07, "len": 0.2, "a": 0.015, "d": 0.035, "hp": 3200, "gain": 0.45},
		{"wave": "noise", "at": 0.17, "len": 0.2, "a": 0.02, "d": 0.04, "hp": 2400, "gain": 0.35}],
	"jump": [{"wave": "noise", "len": 0.2, "a": 0.02, "d": 0.05, "lp0": 900, "lp1": 2600, "gain": 0.6}, {"wave": "sin", "f0": 170, "f1": 290, "glide": 0.08, "len": 0.16, "a": 0.01, "d": 0.045, "gain": 0.35}],
	"land": [{"wave": "sin", "f0": 120, "f1": 48, "glide": 0.03, "len": 0.22, "d": 0.05, "gain": 1.0}, {"wave": "noise", "len": 0.16, "d": 0.03, "lp0": 2200, "lp1": 400, "gain": 0.7}],
	"dodge": [{"wave": "noise", "len": 0.36, "a": 0.06, "d": 0.08, "lp0": 700, "lp1": 3000, "gain": 0.8}],
	# Oberfläche
	"ui_move": [{"wave": "tri", "f0": 880, "f1": 940, "len": 0.05, "d": 0.018, "gain": 0.4}],
	"ui_accept": [{"wave": "tri", "f0": 660, "f1": 660, "len": 0.06, "d": 0.03, "gain": 0.5}, {"wave": "tri", "at": 0.05, "f0": 990, "f1": 990, "len": 0.16, "d": 0.05, "gain": 0.5}],
	"ui_back": [{"wave": "tri", "f0": 740, "f1": 740, "len": 0.06, "d": 0.03, "gain": 0.45}, {"wave": "tri", "at": 0.05, "f0": 494, "f1": 494, "len": 0.16, "d": 0.05, "gain": 0.45}],
	"ui_denied": [{"wave": "sqr", "f0": 175, "f1": 165, "len": 0.1, "d": 0.06, "lp0": 1600, "lp1": 1200, "gain": 0.5}, {"wave": "sqr", "at": 0.12, "f0": 147, "f1": 139, "len": 0.16, "d": 0.07, "lp0": 1600, "lp1": 1000, "gain": 0.5}],
	"upgrade": [{"wave": "saw", "f0": 220, "f1": 880, "glide": 0.18, "len": 0.5, "a": 0.05, "d": 0.16, "lp0": 900, "lp1": 4200, "gain": 0.35}, {"wave": "tri", "at": 0.3, "f0": 1175, "f1": 1175, "len": 0.6, "d": 0.18, "gain": 0.5}, {"wave": "tri", "at": 0.38, "f0": 1760, "f1": 1760, "len": 0.8, "d": 0.24, "gain": 0.45}],
	# Läuft als Schleife, siehe TrainRide.
	"train": [{"wave": "noise", "len": 1.8, "a": 0.004, "d": 1000.0, "lp0": 210, "gain": 1.6},
		{"wave": "sin", "f0": 46, "len": 1.8, "a": 0.004, "d": 1000.0, "fm": 0.5, "fmi": 0.4, "gain": 0.32},
		{"wave": "noise", "at": 0.05, "len": 0.2, "d": 0.03, "lp0": 1400, "lp1": 300, "gain": 0.8}, {"wave": "noise", "at": 0.21, "len": 0.2, "d": 0.03, "lp0": 1200, "lp1": 300, "gain": 0.65},
		{"wave": "noise", "at": 0.95, "len": 0.2, "d": 0.03, "lp0": 1400, "lp1": 300, "gain": 0.8}, {"wave": "noise", "at": 1.11, "len": 0.2, "d": 0.03, "lp0": 1200, "lp1": 300, "gain": 0.65}],
	"radio": [{"wave": "noise", "len": 0.09, "d": 0.03, "hp": 1800, "gain": 0.45}, {"wave": "sin", "at": 0.03, "f0": 1480, "f1": 1480, "len": 0.06, "d": 0.03, "gain": 0.35}],
	"radio_deep": [{"wave": "saw", "f0": 73, "f1": 69, "glide": 0.4, "len": 0.9, "a": 0.08, "d": 0.3, "fm": 1.007, "fmi": 2.0, "lp0": 900, "lp1": 260, "gain": 0.9}, {"wave": "noise", "len": 0.5, "a": 0.1, "d": 0.14, "lp0": 900, "lp1": 300, "gain": 0.4}],
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var wanted := OS.get_cmdline_user_args()
	for id: String in SOUNDS:
		if not wanted.is_empty() and not id in wanted:
			continue
		seed(id.hash())
		var samples := _render(SOUNDS[id])
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = RATE
		stream.data = _to_bytes(samples)
		var error := ResourceSaver.save(stream, FOLDER + id + ".res", ResourceSaver.FLAG_COMPRESS)
		var sum := 0.0
		for value in samples:
			sum += value * value
		print("%-14s %.2f s  mittlerer Pegel %.3f  %s" % [id, samples.size() / float(RATE), sqrt(sum / samples.size()), error_string(error)])
	quit()


func _render(layers: Array) -> PackedFloat32Array:
	var length := 0.0
	for layer: Dictionary in layers:
		length = maxf(length, layer.get("at", 0.0) + layer.len)
	var out := PackedFloat32Array()
	out.resize(int(length * RATE) + 1)
	for layer: Dictionary in layers:
		_add_layer(out, layer)
	# Auf gleiche Spitze bringen, die letzten Millisekunden ausblenden.
	var peak := 0.001
	for value in out:
		peak = maxf(peak, absf(value))
	var fade := mini(400, out.size())
	for k in out.size():
		out[k] *= 0.86 / peak * minf((out.size() - 1 - k) / float(fade), 1.0)
	return out


func _add_layer(out: PackedFloat32Array, layer: Dictionary) -> void:
	var wave: String = layer.wave
	var start := int(layer.get("at", 0.0) * RATE)
	var count := mini(int(layer.len * RATE), out.size() - start)
	var from: float = layer.get("f0", 440.0)
	var to: float = layer.get("f1", from)
	var glide: float = layer.get("glide", 0.1)
	var attack: float = maxf(layer.get("a", 0.001), 0.0005)
	var decay: float = layer.get("d", 0.1)
	var gain: float = layer.get("gain", 0.5)
	var low_from: float = layer.get("lp0", 18000.0)
	var low_to: float = layer.get("lp1", low_from)
	var high: float = layer.get("hp", 0.0)
	var ratio: float = layer.get("fm", 0.0)
	var depth: float = layer.get("fmi", 0.0)
	var tremolo: float = layer.get("trem", 0.0)
	var drive: float = layer.get("drive", 1.0)
	var phase := 0.0
	var side := 0.0
	var low := 0.0
	var low_2 := 0.0
	var rest := 0.0
	var high_mix := 1.0 - exp(-TAU * high / RATE)
	for k in count:
		var time := k / float(RATE)
		var frequency := to + (from - to) * exp(-time / glide)
		if ratio > 0.0:
			side += TAU * frequency * ratio / RATE
			phase += frequency * (1.0 + depth * sin(side) * 0.5) / RATE
		else:
			phase += frequency / RATE
		phase -= floorf(phase)
		var value := 0.0
		match wave:
			"sin":
				value = sin(TAU * phase)
			"tri":
				value = 4.0 * absf(phase - 0.5) - 1.0
			"saw":
				value = 2.0 * phase - 1.0
			"sqr":
				value = 1.0 if phase < 0.5 else -1.0
			"noise":
				value = randf() * 2.0 - 1.0
		var share := time / float(layer.len)
		var mix := 1.0 - exp(-TAU * low_from * pow(low_to / low_from, share) / RATE)
		low += (value - low) * mix
		low_2 += (low - low_2) * mix
		value = low_2
		if high > 0.0:
			rest += (value - rest) * high_mix
			value -= rest
		var volume := minf(time / attack, 1.0) * exp(-maxf(time - attack, 0.0) / decay)
		if tremolo > 0.0:
			volume *= 0.55 + 0.45 * sin(TAU * tremolo * time)
		if drive > 1.0:
			value = tanh(value * drive)
		out[start + k] += value * volume * gain


func _to_bytes(samples: PackedFloat32Array) -> PackedByteArray:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for k in samples.size():
		bytes.encode_s16(k * 2, int(clampf(samples[k], -1.0, 1.0) * 32767.0))
	return bytes
