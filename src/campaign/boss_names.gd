class_name BossNames
extends RefCounted
## Name, Beiname und Bild jedes Bosses für Menüs, ohne dessen Skript und Modell zu laden.
## Gleicht den Angaben in src/bosses/types, ein Test vergleicht beide.

const PICTURE := "res://src/campaign/previews/boss_%02d.jpg"
const ENTRIES: Dictionary[int, Array] = {
	1: ["STAHLWÄCHTER", "Torhüter der Oberfläche"],
	2: ["GRABENKOLOSS", "Er gräbt, was andere begraben"],
	3: ["SCHACHTJÄGER", "Das Auge in der Dunkelheit"],
	4: ["FELSBRECHER", "Kein Stein bleibt auf dem anderen"],
	5: ["SCHIENENBRECHER", "Hinter ihm endet jede Strecke"],
	6: ["FUNKSPALTER", "Welche Stimme ist die echte?"],
	7: ["LASTENKRAKE", "Acht Hände, keine Pause"],
	8: ["SPERRKRONE", "Zutritt endgültig verweigert"],
	9: ["TRASSENHETZER", "Er fährt ohne Fahrkarte mit"],
	10: ["SCHLEUSENRIESE", "Er hält das Tor, seit niemand mehr klopft"],
	11: ["SENTINEL IX", "Letzter Befehl: niemand kommt vorbei"],
	12: ["KRISTALLWÄCHTER", "Älter als jede Stadt über ihm"],
	13: ["HYDROBESTIE", "Sie war vor der Flut hier"],
	14: ["TITAN ALPHA", "Prototyp einer vergessenen Armee"],
	15: ["ARCHIVAR-NULL", "Er vergisst nichts. Er verzeiht nichts."],
	16: ["ECHOZWILLING", "Zwei Schritte, nur ein Klang"],
	17: ["VOLTKRIECHER", "Er trinkt aus der Leitung"],
	18: ["SPALTZAHN", "Für ihn ist jede Wand nur eine Tür"],
	19: ["KÄLTEZANGE", "Was sie greift, taut nie wieder auf"],
	20: ["THERMALSPERRE", "Bis hierher reicht die Welt der Menschen"],
	21: ["GLUTJÄGER", "Geboren an der Feuergrenze"],
	22: ["MAGMAKOLOSS", "Der Strom trägt seinen Namen"],
	23: ["INFERNOTITAN", "Meister der Höllenschmiede"],
	24: ["PYROWÄCHTER", "Wächter über dem brennenden Abgrund"],
	25: ["RUSSSCHLEICHER", "Man sieht ihn erst, wenn er zubeißt"],
	26: ["DAMPFWEBER", "Sechs Beine, kein Feierabend"],
	27: ["SCHMELZSPIEGEL", "Was du ihm gibst, bekommst du wieder"],
	28: ["BEBENLÄUFER", "Wo er auftritt, gibt die Welt nach"],
	29: ["HITZEFRESSER", "Satt ist er nie"],
	30: ["TIEFENKLAMMER", "Der Druck hat jetzt Hände"],
	31: ["PANZERKOLOSS", "Zehntausend Tonnen Druck"],
	32: ["GRAVITON", "Oben und unten sind nur Vorschläge"],
	33: ["FESTUNGSTITAN", "Die Mauer, die laufen lernte"],
	34: ["TIEFENGIGANT", "Er hält den letzten Aufzug fest"],
	35: ["RINGKRAN", "Seit vierzig Jahren dieselbe Runde"],
	36: ["KOMPRESSIONSLÄUFER", "Er steht unter Druck"],
	37: ["FELDSPALTER", "Alles Eisen gehört ihm"],
	38: ["SCHATTENLINSE", "Sie hat dich längst gesehen"],
	39: ["SPERRARCHON", "Kein Zutritt. Für niemanden"],
	40: ["ABSTIEGSHÜTER", "Was hinabfährt, gehört ihm"],
	41: ["KERNWÄCHTER", "Die letzte Tür hat einen Willen"],
	42: ["PLASMATITAN", "Eine Sonne, die niemand gerufen hat"],
	43: ["OMEGA-WÄCHTER", "Drei Stimmen, ein Urteil"],
	44: ["KERNAVATAR", "Eine Hand von vielen"],
	45: ["RINGBRECHER", "Was lose ist, nimmt er mit"],
	46: ["VENTILREITER", "Er dreht an jeder Schraube"],
	47: ["SPANNUNGSHÜTER", "Er gibt nur, was er genommen hat"],
	48: ["PROTOKOLLWACHE", "Zugriff verweigert"],
	49: ["NULLRIEGEL", "Zu ist zu"],
	50: ["ASTRAVORN", "Der letzte Wächter von GEOKERN"],
}


static func get_title(level: int) -> String:
	return ENTRIES[level][0]


static func get_epithet(level: int) -> String:
	return ENTRIES[level][1]


## Bild des Bosses aus tools/bake_previews.gd, ersatzweise das seines Levels.
static func get_picture(level: int) -> Texture2D:
	var path := PICTURE % level
	return load(path) as Texture2D if ResourceLoader.exists(path) else GameSession.CAMPAIGN.get_level(level).get_preview()
