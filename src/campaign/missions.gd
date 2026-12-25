class_name Missions
extends RefCounted
## Aufträge je Level: was in welcher Kampfzone zu tun ist und wie es angesagt wird.
##
## Ein Eintrag je Kampfzone, in der Reihenfolge des Wegs:
## "kind" Aufgabe, "way" Ziel auf dem Hinweg, "goal" Ziel während der Aufgabe,
## "prompt" Beschriftung der Terminals, "count" Anzahl der Terminals oder Gegenstände,
## "skin" Aussehen der Ziele bei Sabotage (siehe [FieldGenerator]), "airborne" nur fliegende
## Gegner, "done" Meldung nach dem Abschluss.
## Level ohne Eintrag wechseln ihre Aufgaben selbst ab (siehe [LevelDirector]).

const LEVELS: Dictionary[int, Array] = {
	5: [
		{"kind": Encounter.Kind.CLEAR, "way": "Betritt die zerstörte Bahntrasse", "done": "Wartungsroboter ausgeschaltet"},
		{"kind": Encounter.Kind.CLEAR, "way": "Klettere über die entgleisten Waggons", "done": "Bahnsteig gesichert"},
		{"kind": Encounter.Kind.RESTORE, "way": "Erreiche die Weichenanlage", "goal": "Stelle die Weichen", "prompt": "Weiche stellen", "count": 3, "done": "Weichenanlage läuft wieder"},
		{"kind": Encounter.Kind.HACK, "way": "Öffne die Zufahrt zur Kommunikationsstation", "goal": "Schütze das Terminal, bis die Zufahrt offen ist", "prompt": "Zufahrt öffnen", "done": "Zufahrt geöffnet"},
	],
	6: [
		{"kind": Encounter.Kind.RESTORE, "way": "Durchsuche die Kommunikationszentrale", "goal": "Aktiviere die Signalverstärker", "prompt": "Verstärker starten", "count": 3, "done": "Signalverstärker aktiv"},
		{"kind": Encounter.Kind.HOLD, "way": "Folge den Kabeln tiefer in die Zentrale", "goal": "Wehre die Sicherheitsdrohnen ab", "done": "Drohnen abgewehrt"},
		{"kind": Encounter.Kind.COLLECT, "way": "Suche den Speicherraum", "goal": "Setze die Nachricht zusammen", "count": 3, "item": &"signal_fragment", "done": "Nachricht zusammengesetzt"},
		{"kind": Encounter.Kind.HACK, "way": "Nimm den Sendemast in Betrieb", "goal": "Schütze den Sendemast", "prompt": "Sendemast starten", "done": "Sendemast in Betrieb"},
	],
	7: [
		{"kind": Encounter.Kind.CLEAR, "way": "Betritt das Schwarze Depot", "done": "Lagerroboter ausgeschaltet"},
		{"kind": Encounter.Kind.COLLECT, "way": "Suche nach Energiezellen", "goal": "Sammle die Energiezellen", "count": 3, "item": &"energy_cell", "done": "Drei Energiezellen geborgen"},
		{"kind": Encounter.Kind.COLLECT, "way": "Finde das tragbare Reparaturmodul", "goal": "Birg das Reparaturmodul", "count": 1, "item": &"repair_module", "done": "Reparaturmodul geborgen"},
		{"kind": Encounter.Kind.HACK, "way": "Öffne den Versorgungsschacht", "goal": "Schütze die Schachtsteuerung", "prompt": "Schacht öffnen", "done": "Versorgungsschacht offen"},
	],
	8: [
		{"kind": Encounter.Kind.CLEAR, "way": "Durchquere den ersten Sicherheitsbereich", "done": "Sicherheitsbereich durchquert"},
		{"kind": Encounter.Kind.RESTORE, "way": "Finde die Kontrollterminals", "goal": "Aktiviere die Kontrollterminals", "prompt": "Umschalten", "count": 3, "done": "Kontrollterminals aktiviert"},
		{"kind": Encounter.Kind.HACK, "way": "Beschaffe die Zugangsdaten der Transportanlage", "goal": "Schütze die Übertragung der Zugangsdaten", "prompt": "Daten abrufen", "done": "Zugangsdaten beschafft"},
		{"kind": Encounter.Kind.SABOTAGE, "way": "Dringe zum zentralen Sicherheitssystem vor", "goal": "Überwinde das Sicherheitssystem", "done": "Sicherheitssystem überwunden"},
	],
	9: [
		{"kind": Encounter.Kind.HACK, "way": "Starte den Tiefenexpress", "goal": "Halte durch, bis der Zug anfährt", "prompt": "Zug starten", "done": "Der Tiefenexpress fährt"},
		{"kind": Encounter.Kind.HOLD, "way": "Steige auf das Zugdach", "goal": "Wehre die Drohnen auf dem Dach ab", "done": "Zugdach gesichert"},
		{"kind": Encounter.Kind.RESTORE, "way": "Springe über die Wagen nach vorn", "goal": "Stabilisiere die Versorgung", "prompt": "Reparieren", "count": 3, "done": "Versorgung stabil"},
		{"kind": Encounter.Kind.HOLD, "way": "Erreiche die Lokomotive", "goal": "Verteidige die Lokomotive", "done": "Lokomotive verteidigt"},
	],
	10: [
		{"kind": Encounter.Kind.RESTORE, "way": "Betritt die äußere Druckkammer", "goal": "Repariere die Hydraulik", "prompt": "Reparieren", "count": 3, "done": "Hydraulik stabil"},
		{"kind": Encounter.Kind.RESTORE, "way": "Suche die Verriegelungen", "goal": "Löse die Verriegelungen", "prompt": "Entriegeln", "count": 3, "done": "Verriegelungen gelöst"},
		{"kind": Encounter.Kind.CLEAR, "way": "Geh weiter zum Tor", "done": "Verteidigung durchbrochen"},
		{"kind": Encounter.Kind.HACK, "way": "Öffne das Krustentor", "goal": "Schütze die Torsteuerung", "prompt": "Tor öffnen", "done": "Das Krustentor öffnet sich"},
	],
	15: [
		{"kind": Encounter.Kind.CLEAR, "way": "Erkunde das Archiv", "done": "Eingangshalle gesichert"},
		{"kind": Encounter.Kind.RESTORE, "way": "Finde die beschädigten Datenspeicher", "goal": "Untersuche die Datenspeicher", "prompt": "Untersuchen", "count": 3, "done": "Drei Datenspeicher lokalisiert"},
		{"kind": Encounter.Kind.HOLD, "way": "Bring den Speichern wieder Strom", "goal": "Halte durch, bis die Speicher laufen", "done": "Energieversorgung wiederhergestellt"},
		{"kind": Encounter.Kind.COLLECT, "way": "Suche die ursprünglichen Baupläne", "goal": "Sichere die Konstruktionsdaten", "count": 3, "item": &"blueprint", "done": "Konstruktionsdaten gesichert"},
		{"kind": Encounter.Kind.HACK, "way": "Schalte den zentralen Archivbereich frei", "goal": "Schütze die Freischaltung", "prompt": "Freischalten", "done": "Zentraler Archivbereich offen"},
	],
	16: [
		{"kind": Encounter.Kind.CLEAR, "way": "Finde den Weg durch die Hologramme", "done": "Projektionen überwunden"},
		{"kind": Encounter.Kind.IDENTIFY, "way": "Folge den Funksignalen", "goal": "Schalte die falschen Signale ab", "prompt": "Abschalten", "count": 3, "done": "Falsche Signale abgeschaltet"},
		{"kind": Encounter.Kind.SABOTAGE, "way": "Suche die Projektionsgeneratoren", "goal": "Zerstöre die Projektionsgeneratoren", "count": 3, "skin": &"projector", "done": "Projektionsgeneratoren zerstört"},
		{"kind": Encounter.Kind.HACK, "way": "Finde das Notfallprotokoll", "goal": "Schütze die Entschlüsselung", "prompt": "Entschlüsseln", "done": "Notfallprotokoll entschlüsselt"},
	],
	17: [
		{"kind": Encounter.Kind.CLEAR, "way": "Betritt die Energieverteilungsanlage", "done": "Zugang gesichert"},
		{"kind": Encounter.Kind.RESTORE, "way": "Überquere den geladenen Boden", "goal": "Schalte die Energieverteiler um", "prompt": "Umschalten", "count": 3, "done": "Energieverteiler umgeschaltet"},
		{"kind": Encounter.Kind.CLEAR, "way": "Folge den Leitungen zum Hauptverteiler", "airborne": true, "done": "Verteidigungsdrohnen ausgeschaltet"},
		{"kind": Encounter.Kind.HACK, "way": "Reaktiviere den Versorgungsweg", "goal": "Schütze die Schaltstelle", "prompt": "Strom zuschalten", "done": "Versorgungsweg zum Labor aktiv"},
	],
	18: [
		{"kind": Encounter.Kind.CLEAR, "way": "Untersuche die Laborbereiche", "done": "Laborbereich gesichert"},
		{"kind": Encounter.Kind.SABOTAGE, "way": "Suche die verschüttete Forschungskammer", "goal": "Räume das Geröll weg", "count": 3, "skin": &"rubble", "done": "Forschungskammer freigelegt"},
		{"kind": Encounter.Kind.RESTORE, "way": "Geh zu den Gesteinspressen", "goal": "Miss das Gestein", "prompt": "Messen", "count": 3, "done": "Gesteinsmessungen abgeschlossen"},
		{"kind": Encounter.Kind.HOLD, "way": "Bring die Messwerte zur Analyse", "goal": "Halte durch, bis die Analyse fertig ist", "done": "Thermische Anomalien ausgewertet"},
		{"kind": Encounter.Kind.HACK, "way": "Schalte den Zugang zur Kühlreserve frei", "goal": "Schütze die Zugangssteuerung", "prompt": "Freischalten", "done": "Zugang zur Kühlreserve offen"},
	],
	19: [
		{"kind": Encounter.Kind.CLEAR, "way": "Betritt die Kühlanlage", "done": "Kühlhalle gesichert"},
		{"kind": Encounter.Kind.SABOTAGE, "way": "Suche einen Weg durch das Eis", "goal": "Zerschlage das Eis in den Durchgängen", "count": 3, "skin": &"ice", "done": "Durchgänge offen"},
		{"kind": Encounter.Kind.RESTORE, "way": "Geh zu den Kühlmitteltanks", "goal": "Stabilisiere die Kühlmittelversorgung", "prompt": "Ventil stellen", "count": 3, "done": "Kühlmittelversorgung stabil"},
		{"kind": Encounter.Kind.COLLECT, "way": "Suche das Ausrüstungslager", "goal": "Birg das Hitzeschutzmodul", "count": 1, "item": &"heat_module", "done": "Hitzeschutzmodul eingebaut"},
		{"kind": Encounter.Kind.HACK, "way": "Entriegle die Schleuse zur Mantelpforte", "goal": "Schütze die Schleusensteuerung", "prompt": "Entriegeln", "done": "Sicherheitsschleuse entriegelt"},
	],
	20: [
		{"kind": Encounter.Kind.CLEAR, "way": "Betritt die temperaturgeschützte Schleuse", "done": "Schleuse gesichert"},
		{"kind": Encounter.Kind.HOLD, "way": "Geh weiter in die Hitze", "goal": "Halte der Hitze stand", "done": "Das Hitzeschutzmodul hält"},
		{"kind": Encounter.Kind.RESTORE, "way": "Finde die beschädigten Schutzfelder", "goal": "Stelle die Schutzfelder wieder her", "prompt": "Reparieren", "count": 2, "done": "Schutzfelder aktiv"},
		{"kind": Encounter.Kind.SABOTAGE, "way": "Dringe zur Verteidigungsanlage vor", "goal": "Schalte die Verteidigungsanlage aus", "count": 3, "skin": &"defense", "done": "Verteidigungsanlage ausgeschaltet"},
		{"kind": Encounter.Kind.HACK, "way": "Öffne den Zugang zum Erdmantel", "goal": "Schütze die Torsteuerung", "prompt": "Mantelpforte öffnen", "done": "Die Mantelpforte öffnet sich"},
	],
}

## Ziel zwischen der letzten Kampfzone und der Arena.
const LAST_WAY: Dictionary[int, String] = {
	5: "Folge den Gleisen zum Rangierhof",
	6: "Geh zum Sendemast hinaus",
	7: "Geh zum Versorgungsschacht",
	8: "Betritt die Kammer der Sperrkrone",
	9: "Vertreibe den Angreifer von der Zugspitze",
	10: "Tritt vor das Krustentor",
	15: "Betritt den zentralen Archivbereich",
	16: "Finde den Ausgang zur Energieverteilung",
	17: "Geh durch den Versorgungskorridor",
	18: "Geh zur Bohrhalle",
	19: "Geh durch die Sicherheitsschleuse",
	20: "Tritt vor die Mantelpforte",
}


static func get_step(number: int, index: int) -> Dictionary:
	var steps: Array = LEVELS.get(number, [])
	return steps[index] if index < steps.size() else {}
