class_name Credits
extends RefCounted
## Wer GEOKERN gemacht hat und womit. Für die [CreditsPage] im Hauptmenü, der Abspann
## nach dem letzten Level steht in [constant Story.CREDITS].

const DEVELOPER := "DennisSunshineTV"
const COPYRIGHT := "© 2026 DennisSunshineTV"

## Aufgabe und womit sie entstanden ist.
const ROLES: Array[Array] = [
	["Idee und Spielleitung", "Konzept, Entscheidungen und Richtung des Spiels"],
	["Geschichte und Texte", "Handlung, Figuren, Funksprüche und Datenkerne, geschrieben mit KI"],
	["Spieldesign und Level", "50 Level, 50 Bosse, Waffen und Gegner, entworfen und gebaut mit KI"],
	["Programmierung", "GDScript in der Godot Engine, geschrieben mit KI"],
	["Grafik und 3D-Modelle", "Welt, Figuren, Maschinen und Oberflächen, mit KI erstellt und in Godot erzeugt"],
	["Animation und Effekte", "Bewegungen, Licht, Shader und Partikel, mit KI erstellt und in Godot erzeugt"],
	["Menüs und Anzeigen", "Benutzeroberfläche und HUD, gestaltet mit KI"],
	["Musik", "Mit KI komponiert und in Godot berechnet"],
	["Soundeffekte", "Mit KI erstellt und in Godot berechnet, ohne Aufnahmen"],
	["Spieltests", "Gespielt, geprüft und verbessert mit Tastatur, Maus und Controller"],
]

const MAKING: Array[Array] = [
	["Alles mit KI und Godot", "GEOKERN ist mit Hilfe künstlicher Intelligenz und der Godot Engine entstanden. Das gilt für alles, was du im Spiel siehst, hörst und liest: Programm, Level, Figuren, Bilder, Texte, Musik und Soundeffekte."],
	["Die Aufgabe des Menschen", "Die Idee stammt von DennisSunshineTV. Von dort kamen auch die Vorgaben, die Auswahl und die Entscheidung, was bleibt und was noch besser werden muss. Die KI hat danach geschrieben, gebaut und überarbeitet."],
	["Die Godot Engine", "Das Spiel läuft mit Godot %s, einer freien und quelloffenen Spiele-Engine. Modelle, Oberflächen, Musik und Klänge wurden mit eigenen Programmen direkt in Godot erzeugt."],
	["Frei erfunden", "Handlung, Personen und Firmen in diesem Spiel sind frei erfunden. Ähnlichkeiten mit echten Personen oder Firmen sind nicht beabsichtigt."],
	["Danke", "Danke an alle, die an Godot mitarbeiten. Und danke an dich fürs Spielen."],
]

const LICENSE_NOTE := "GEOKERN nutzt die Godot Engine. Ihre Lizenz und die Lizenzen der enthaltenen Bausteine und Schriften stehen hier im englischen Originaltext."


## Alle Bausteine der Engine mit Urheber und Lizenz, eine Zeile je Eintrag.
static func get_components() -> String:
	var lines := PackedStringArray()
	for component in Engine.get_copyright_info():
		for part: Dictionary in component.parts:
			lines.append("%s: © %s (%s)" % [component.name, ", ".join(PackedStringArray(part.copyright)), part.license])
	return "\n".join(lines)
