extends Node2D
## Texte der Bildschirme: 4 x 6 Seiten, je eine Überschrift und fünf Zeilen (siehe screen.gdshader).
## Kleine Schirme zeigen nur die ersten drei Zeilen, dort steht deshalb das Wichtigste.
## Die Seiten erscheinen in allen Leveln und verraten nicht mehr als [constant Story.PROLOGUE].

const COLUMNS := 4
const ROWS := 6
const LINES := 6
const MAX_LETTERS := 19
const PAGES: Array[Array] = [
	["ERDKERN", "Drehung: zu langsam", "Seit: 9 Tagen", "Tendenz: fallend", "Ursache: unbekannt", "Bitte Ruhe bewahren"],
	["MAGNETFELD", "Stärke: 61 %", "Risse: 14", "Strahlung steigt", "Kompass: unbrauchbar", "Norden: vermisst"],
	["BEBENWARNUNG", "Stufe 7 von 9", "Nächstes: in Kürze", "Helm aufsetzen", "Regale meiden", "Nicht rennen"],
	["ZUGANG", "Ausweis: ungültig", "Taven Rhyl: fremd", "Wächter: informiert", "Tor: verriegelt", "Schönen Tag noch"],
	["DROHNEN", "Aktiv: 212", "Freunde: 0", "Feinde: alle", "Liste gelöscht von:", "Zugriff verweigert"],
	["PERSONAL", "Gemeldet: 0", "Vermisst: 400", "Suche: abgebrochen", "Schicht läuft weiter", "seit 9 Tagen"],
	["LETZTES SIGNAL", "Absender: unbekannt", "Inhalt: 1 Wort", "»Tiefer.«", "Antwort: keine", "Wiederholt: 3811 x"],
	["GEOKERN", "Status: läuft", "Zweck: gesperrt", "Abschalten: nein", "Zuständig: niemand", "Akte: geleert"],
	["ASTRAVORN", "Steuerung: aktiv", "Befehle heute: 9042", "Rückfragen: 0", "Bediener: keiner", "Ich höre zu."],
	["HELION TIEFBAU", "Energie von unten", "Tage ohne Unfall: 0", "Fragen: unerwünscht", "Wir graben weiter.", "Ihre Leitung"],
	["LUFT", "Sauerstoff: 17 %", "Staub: hoch", "Filter: überfällig", "Wartung war fällig", "vor 6 Jahren"],
	["STROMNETZ", "Last: 94 %", "Notstrom: bereit", "Sicherung 7: defekt", "Quelle: Erdkern", "Rechnung: offen"],
	["FÖRDERANLAGE", "Aufzug: gesperrt", "Seil: gerissen", "Bitte Treppe nehmen", "Stufen: 48 210", "Gute Reise"],
	["KÜHLUNG", "Pumpe 1: läuft", "Pumpe 2: steht", "Druck: zu hoch", "Ventil 4 klemmt", "Nicht anfassen"],
	["WÄCHTER", "Auftrag: schützen", "Wovor: gelöscht", "Handelt trotzdem", "Schwachstelle:", "nicht verraten"],
	["LAGER", "Schrauben: 80 114", "Sortiert: alle", "Ersatzteile: keine", "Kaffee: leer", "Notfall gemeldet"],
	["FUNK ZENIT", "Dr. Voss: auf Kanal", "Empfang: schwach", "Rauschen: stark", "Je tiefer, desto", "leiser"],
	["TAGEBUCH", "Ilva Brandt", "Einträge: gesperrt", "Kopien: Datenkerne", "Fundort: überall", "Bitte aufheben"],
	["WARTUNG", "Letzte Prüfung:", "vor 6 Jahren", "Ergebnis: gut", "Prüfer: vermisst", "Nächste: entfällt"],
	["BOHRUNG", "Tiefe: Soll erfüllt", "Neues Soll: tiefer", "Bohrer: heiß", "Gestein: singt", "Meldung ignoriert"],
	["STATIONEN", "Geschlossen: alle", "Grund: Wasser", "Wasser: keines", "Akte korrigiert", "Danke, Helion"],
	["EVAKUIERUNG", "Sammelpunkt: oben", "Weg nach oben: zu", "Plan B: fehlt", "Türen schließen", "Licht ausmachen"],
	["SENSOREN", "Bewegung erkannt", "Anzahl: 1", "Puls: erhöht", "Richtung: abwärts", "Interessant."],
	["SYSTEM", "Fehler: 1 207", "Behoben: 0", "Neustart: verboten", "Uhrzeit: unbekannt", "Alles in Ordnung"],
]

## Deckkraft und Farbe sind hier dasselbe Bild.
var mask := false
## Muss leben, bis gezeichnet ist, sonst bleiben von den Buchstaben nur Kästchen.
var _font := SystemFont.new()


func _draw() -> void:
	_font.font_names = ["Consolas", "DejaVu Sans Mono", "monospace"]
	_font.font_weight = 700
	_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	var cell := Vector2(4096.0 / COLUMNS, 4096.0 / ROWS)
	var line := cell.y / LINES
	for k in PAGES.size():
		var corner := Vector2(k % COLUMNS, k / COLUMNS) * cell
		for row in LINES:
			var text: String = PAGES[k][row]
			if text.length() > MAX_LETTERS + 1:
				push_error("Zu lang für den Bildschirm: " + text)
			draw_string(_font, corner + Vector2(8, line * (row + 0.76)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 90, Color.WHITE)
