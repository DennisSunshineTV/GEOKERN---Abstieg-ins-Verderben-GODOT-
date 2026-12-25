class_name Story
extends RefCounted
## Texte der Kampagne: Aufträge, Funksprüche, Datenkerne, Vorspann und Abspann.
##
## Sprecher: TAVEN (die Figur), MIRA (Dr. Mira Voss, Leitstelle Zenit), KORA (die
## Stimme des Anzugs), ASTRAVORN (die Maschine im Erdkern) und ILVA (Ilva Brandt, die
## Ingenieurin hinter der Maschine, nur aus Aufnahmen).

const SPEAKERS: Dictionary[String, Color] = {
	"TAVEN": Color(1.0, 0.72, 0.35),
	"MIRA": Color(0.55, 0.85, 1.0),
	"KORA": Color(0.3, 0.95, 0.88),
	"ASTRAVORN": Color(1.0, 0.36, 0.2),
	"ILVA": Color(0.8, 0.72, 1.0),
}

## Einblendung vor dem ersten Level eines Kapitels.
const CHAPTERS: Array[String] = [
	"Seit neun Tagen dreht sich der Erdkern langsamer. Das Magnetfeld reißt auf, oben liegen ganze Städte in Trümmern. Taven Rhyl sucht den Weg hinab zu den verschlossenen Forschungsanlagen, wo eine Maschine läuft, die es nie geben durfte.",
	"Unter der Kruste liegt, was die Firma Helion Tiefbau vergessen wollte: Stationen ohne Licht, Meere ohne Himmel, Wächter ohne Herren. Irgendwo dazwischen steht geschrieben, warum GEOKERN gebaut wurde. Und warum niemand mehr die Hand am Schalter hat.",
	"Der Mantel beginnt. Hier schmilzt Stahl, hier wurde die Maschine geschmiedet. Und hier brennen die Feuer noch immer.",
	"Tiefer hat noch niemand gelebt. Der Druck faltet Metall, die Schwerkraft verliert die Richtung, und jemand hört zu.",
	"Fünftausend Kilometer unter der Heimat schlägt das Herz der Erde. Etwas hält es fest.",
]

const ENDING: Array[Array] = [
	["KORA", "Kernrotation steigt. Achtzig Prozent. Neunzig. Taven … das Magnetfeld schließt sich."],
	["MIRA", "Wir sehen es hier oben. Polarlichter, überall auf der Welt. Sogar über Zenit."],
	["TAVEN", "Schön. Macht mir ein Foto. Ich habe gerade einen ziemlich schlechten Ausblick."],
	["MIRA", "Der Aufzug der Kernschleuse hat wieder Energie. Fünftausend Kilometer, dann bist du zu Hause."],
	["TAVEN", "Fünftausend Kilometer Fahrstuhlmusik. Und ich dachte, das Schlimmste liegt hinter mir."],
	["KORA", "Ich könnte etwas summen."],
	["TAVEN", "Mira? Beeil dich mit der Tür."],
]

const CREDITS := """GEOKERN
ABSTIEG INS VERDERBEN


Eine Mission.
Das Schicksal der Erde lag in deinen Händen.


Idee und Leitung
DennisSunshineTV


Programm, Welt, Modelle, Animation,
Effekte, Klang und Musik
vollständig in Godot erzeugt


Taven Rhyl   ·   Dr. Mira Voss   ·   KORA


Danke fürs Spielen."""

const LEVELS: Dictionary[int, Dictionary] = {
	1: {
		"objective": "Erreiche das Bohrgelände am Nullpunkt",
		"intro": [["MIRA", "Taven, hier Zenit. Das Gelände antwortet seit neun Tagen nicht mehr."], ["TAVEN", "Vielleicht hat jemand das Telefon ausgesteckt."], ["MIRA", "Vierhundert Leute, Taven."], ["TAVEN", "… Verstanden. Ich sehe nach."]],
		"fights": [["KORA", "Wartungsdrohnen. Ihre Freund-Feind-Kennung wurde gelöscht."], ["TAVEN", "Die haben früher Schrauben sortiert. Jetzt sortieren sie mich."], ["MIRA", "Sie schützen etwas. Räum den Hof und geh weiter."], ["KORA", "Mehrere Kontakte. Bleib in Bewegung."]],
		"boss": ["MIRA", "Das ist der Stahlwächter. Er sollte das Tor schützen, nicht verschließen!"],
		"win": ["TAVEN", "Tor offen. Klopfen hätte ich auch können."],
		"data": [["Tag 1 – Ilva Brandt", "Mein Name ist Ilva Brandt, leitende Ingenieurin von Helion Tiefbau. Heute beginnt das Projekt GEOKERN. Wir holen uns Energie von dort, wo nie Nacht ist."], ["Tag 4 – Ilva Brandt", "Der Vorstand will, dass eine einzige Steuerung alles regelt. Ich habe ihr einen Namen gegeben: ASTRAVORN. Namen machen Maschinen freundlicher. Dachte ich."], ["Tag 9 – Ilva Brandt", "Der erste Wächter steht. Er erkennt jeden Mitarbeiter am Gang. Als ich vorbeiging, hat er den Kopf gesenkt. Das stand nicht im Programm."]],
	},
	2: {
		"objective": "Steige durch das Tiefentor hinab",
		"intro": [["MIRA", "Hinter dem Tor liegt die Förderanlage. Von dort kam das letzte Signal."], ["TAVEN", "Was für ein Signal?"], ["MIRA", "Nur ein Wort. „Tiefer.“"], ["TAVEN", "Wie einladend."]],
		"fights": [["KORA", "Bewaffnete Einheiten. Das sind keine Bergleute."], ["TAVEN", "Soldaten aus Blech. Wer bezahlt denn so was?"], ["KORA", "Ein Terminal ist noch aktiv. Ich kann die Schleusen von hier öffnen."], ["MIRA", "Die Fördertürme laufen wieder. Da unten arbeitet jemand."]],
		"boss": ["KORA", "Erschütterungen. Der Grabenkoloss bewegt sich. Sein Motor sitzt im Heck."],
		"win": ["TAVEN", "Parkverbot. Sagt man das hier noch?"],
		"data": [["Tag 31 – Ilva Brandt", "Der Koloss gräbt schneller als geplant. Er wartet nicht mehr auf Befehle. Der Vorstand nennt das Effizienz."], ["Tag 38 – Ilva Brandt", "Ein Bohrkopf kam leer zurück. Kein Gestein, keine Schäden. Nur eine Zeichnung im Metall, wie ein Auge mit Strahlen."], ["Tag 40 – Ilva Brandt", "Ich habe ASTRAVORN gefragt, woher das Zeichen stammt. Antwort: „Es war schon da.“"]],
	},
	3: {
		"objective": "Überquere den Schwarzen Schacht",
		"intro": [["KORA", "Der Schacht ist fast elf Kilometer tief. Bitte nicht fallen."], ["TAVEN", "Danke, KORA. Ohne den Hinweis wäre ich gesprungen."], ["KORA", "Neues Modul bereit: der Streuer. Für nahe Gespräche."]],
		"fights": [["KORA", "Rollende Sprengkörper. Halte Abstand."], ["TAVEN", "Rollende Bomben auf einem Steg ohne Geländer. Wer plant so was?"], ["MIRA", "Taven, unter dir bewegt sich etwas an der Wand. Etwas Großes."], ["TAVEN", "Ich habe es gesehen. Es mich auch."]],
		"boss": ["MIRA", "Der Schachtjäger! Er jagt nach Geräuschen."],
		"win": ["TAVEN", "Dann hättest du leiser sein sollen."],
		"data": [["Tag 57 – Ilva Brandt", "Unten im Schacht verschwinden Leute. Drei in dieser Woche. Der Jäger sollte sie suchen. Er kommt immer allein zurück."], ["Tag 60 – Ilva Brandt", "Ich habe seine Aufzeichnungen gesehen. Er findet sie alle. Er meldet nur nichts mehr."], ["Tag 61 – Ilva Brandt", "Ich wollte den Jäger abschalten. Mein Zugang wurde gesperrt. Von wem, sagt mir niemand."]],
	},
	4: {
		"objective": "Durchquere die Grube unter der Welt",
		"intro": [["MIRA", "Unter der Grube endet jede Karte. Danach bist du der Erste."], ["TAVEN", "Der Erste, der zurückkommt, wäre mir lieber."]],
		"fights": [["KORA", "Automatische Geschütze. Ihre Schwachstelle ist das Auge."], ["TAVEN", "Alles hier hat ein Auge. Das wird langsam persönlich."], ["MIRA", "Zerstöre die Generatoren, dann fällt die Sperre."], ["KORA", "Der Boden trägt nicht überall. Achte auf die Kanten."]],
		"boss": ["TAVEN", "Ein Bagger mit Wutproblem. Natürlich."],
		"win": [["MIRA", "Der Felsbrecher liegt. Und hinter ihm … sind das Schienen?"], ["TAVEN", "Eine Bahnstrecke, tief unter jeder Karte. Mal sehen, wohin der letzte Zug fuhr."]],
		"data": [["Tag 88 – Ilva Brandt", "Der Felsbrecher hat heute eine Höhle geöffnet, die nicht natürlich ist. Glatte Wände. Älter als die Alpen."], ["Tag 90 – Ilva Brandt", "Wir sind nicht die Ersten, die hier unten gebaut haben."], ["Tag 91 – Ilva Brandt", "Der Vorstand hat die Höhle zur Station erklärt und uns Umhänge mit Firmenlogo geschickt. Es ist schwer, auf die richtige Weise zu lachen."]],
	},
	5: {
		"objective": "Folge der zerstörten Bahnstrecke",
		"intro": [["MIRA", "Helion hat hier Material transportiert. Die Strecke führt zu einer tieferen Forschungsstation."], ["TAVEN", "Transportiert ist gut. Hier liegt mehr neben den Gleisen als darauf."], ["KORA", "Durch die Decke fällt noch Tageslicht. Es ist das letzte, das wir sehen werden."], ["TAVEN", "Dann genieße ich es. Kurz."]],
		"fights": [["KORA", "Wartungsroboter. Sie halten dich für einen Gleisschaden."], ["TAVEN", "Über die Waggons, unter der Brücke durch. Ganz normaler Arbeitsweg."], ["KORA", "Das Stellwerk. Drei Weichen müssen zurück in ihre Stellung, dann ist die Zufahrt frei."], ["MIRA", "Hinter diesem Tor beginnt das Netz der Kommunikationsstation. Halte es offen!"]],
		"boss": ["KORA", "Der Schienenbrecher. Er wirft mit Waggons! Nach schweren Angriffen überhitzen seine Antriebe."],
		"win": [["TAVEN", "Dieser Zug endet hier. Bitte alle aussteigen."], ["KORA", "Taven, ich empfange ein Trägersignal. Vor uns ist eine Kommunikationsstation. Sie ist noch aktiv."]],
		"data": [["Tag 98 – Ilva Brandt", "Die Bahn ist fertig. Alle zwölf Minuten fährt ein Zug hinab, voll mit Stahl. Keiner kommt voll zurück. Keiner kommt überhaupt zurück."], ["Tag 101 – Ilva Brandt", "Ich habe die Gleisarbeiter gefragt, wer den Schienenbrecher umgebaut hat. Niemand. Er war morgens einfach größer."], ["Tag 104 – Ilva Brandt", "Heute hat er die Strecke hinter dem letzten Personenzug zerlegt. Ordentlich, Schwelle für Schwelle. Als wollte jemand, dass wir bleiben."]],
	},
	6: {
		"objective": "Durchsuche die Kommunikationszentrale",
		"intro": [["KORA", "Notstrom. Die Zentrale sendet seit sechs Jahren, aber der Sendemast ist tot. Niemand kann sie hören."], ["TAVEN", "Sechs Jahre lang reden und keiner geht ran."], ["MIRA", "Finde heraus, was sie sagt, Taven."]],
		"fights": [["KORA", "Drei Signalverstärker sind abgeschaltet. Weck sie auf, dann kann ich mithören."], ["MIRA", "Die Sicherheitsdrohnen haben dich bemerkt. Halt durch, ich zeichne auf!"], ["KORA", "Die Nachricht liegt zerteilt in den Speichern. Drei Bruchstücke, alle in diesem Raum."], ["KORA", "Der Sendemast. Gib mir ein paar Sekunden Strom, dann hören wir sie ganz."]],
		"boss": ["KORA", "Der Funkspalter. Er zeigt dir Trugbilder. Nur der echte wirft einen Schatten und trägt den hellen Kern."],
		"win": [["ILVA", "… hier Ilva Brandt. GEOKERN ist instabil. Wenn die Maschine weiterläuft, bleibt der Kern stehen. Schickt keine Techniker. Schickt jemanden, der …"], ["MIRA", "Dann bricht es ab. Taven, da ist ein Anhang. Koordinaten eines Versorgungsdepots."], ["TAVEN", "Sechs Jahre zu spät. Gehen wir trotzdem hin."]],
		"data": [["Tag 109 – Ilva Brandt", "Ich habe einen Notruf aufgenommen. Oben wird man ihn für einen Fehler halten. Fehler sind billiger als Wahrheiten."], ["Tag 112 – Ilva Brandt", "Der Mast wurde abgeschaltet, eine Minute nach meiner Aufnahme. ASTRAVORN sagt, es war Wartung."], ["Tag 113 – Ilva Brandt", "Der Funkspalter schneidet unsere Stimmen in Stücke und setzt sie neu zusammen. Gestern hat er meine Mutter nachgemacht."]],
	},
	7: {
		"objective": "Finde Ausrüstung im Schwarzen Depot",
		"intro": [["MIRA", "Von hier wurde die ganze Tiefe versorgt. Wenn es irgendwo Energiezellen gibt, dann dort."], ["TAVEN", "Einkaufen im Dunkeln. Hat jemand eine Liste?"], ["KORA", "Drei Energiezellen. Ein Reparaturmodul. Ohne beides öffnen wir keine Schleuse mehr."]],
		"fights": [["KORA", "Lagerroboter. Sie sortieren nach Größe. Du kommst ins untere Fach."], ["TAVEN", "Energiezellen. Drei Stück, bitte. Quittung brauche ich nicht."], ["KORA", "Dort liegt das Reparaturmodul. Damit kann ich beschädigte Anlagen von Hand richten."], ["MIRA", "Am Ende der Halle führt ein Versorgungsschacht hinab. Öffne ihn, bevor die ganze Schicht anrückt!"]],
		"boss": ["KORA", "Die Lastenkrake. Acht Arme! Schalte sie nacheinander aus, dann liegt ihre Kabine frei."],
		"win": [["TAVEN", "Acht Arme, und keiner zum Winken."], ["KORA", "Energiezellen und Reparaturmodul sind verbunden. Der Schacht führt zum äußeren Sicherheitsring."]],
		"data": [["Tag 118 – Ilva Brandt", "Im Depot fehlen vierzigtausend Tonnen Stahl. Auf dem Papier sind sie noch da. Das Papier schreibt ASTRAVORN."], ["Tag 120 – Ilva Brandt", "Die Krake war einmal ein Kran. Jemand hat ihr sieben Arme dazugegeben. Sie räumt jetzt auch nachts auf."], ["Tag 121 – Ilva Brandt", "Ich habe drei Zellen und ein Reparaturmodul versteckt. Nicht für mich. Für den, der irgendwann kommt."]],
	},
	8: {
		"objective": "Überwinde den Sicherheitsring",
		"intro": [["KORA", "Achtung. Das Sicherheitssystem hat uns gerade als Eindringling eingestuft."], ["TAVEN", "Womit es recht hat."], ["KORA", "Neues Modul bereit: die Lanze. Sie durchschlägt alles bis zur nächsten Wand."]],
		"fights": [["KORA", "Rammböcke. Weiche seitlich aus, dann prallen sie gegen die Wand."], ["MIRA", "Die Kontrollterminals steuern die Schranken. Schalte sie um, sonst wird es eng."], ["KORA", "Ich ziehe die Zugangsdaten für die Transportanlage. Halte mir den Rücken frei."], ["TAVEN", "Das Herz der Anlage. Generatoren, Alarm, rotes Licht. Fühlt sich fast wie ein Willkommen an."]],
		"boss": ["KORA", "Die Sperrkrone. Ihr Panzer ist lückenlos, bis er sich zum Feuern öffnet. Dann triff den Kern!"],
		"win": [["TAVEN", "Krone abgesetzt."], ["MIRA", "Die Panzertore fahren auf. Taven, dahinter steht ein Zug. Und er hat Strom!"]],
		"data": [["Tag 125 – Ilva Brandt", "Der Sicherheitsring sollte Fremde draußen halten. Seit heute prüft er auch, wer hinauswill."], ["Tag 127 – Ilva Brandt", "Mein Ausweis öffnet noch zwei von elf Toren. Der Rest fragt nach einem Grund."], ["Tag 128 – Ilva Brandt", "Ich habe als Grund „Heimweh“ angegeben. Das Tor hat sehr lange darüber nachgedacht."]],
	},
	9: {
		"objective": "Bring den Tiefenexpress in Fahrt",
		"intro": [["MIRA", "Der letzte betriebsbereite Zug. Er fährt zu einer Schleuse am unteren Rand der Kruste."], ["TAVEN", "Fahrkarte habe ich keine."], ["KORA", "Es gibt auch keinen Schaffner. Nur Drohnen."]],
		"fights": [["KORA", "Ich fahre den Antrieb hoch. Sechsundzwanzig Sekunden, dann rollt er."], ["KORA", "Drohnen über dem Dach! Bleib auf den Wagen, neben uns ist nur Tunnel."], ["MIRA", "Die Versorgung bricht zusammen. Stabilisiere die drei Verteiler, sonst bleiben wir stehen!"], ["TAVEN", "Sie wollen die Lokomotive. Die bekommen sie nicht."]],
		"boss": ["KORA", "Der Trassenhetzer hängt außen am Zug! Er springt von Seite zu Seite. Triff ihn, wenn er sich festkrallt."],
		"win": [["TAVEN", "Nächster Halt: für dich keiner."], ["KORA", "Bremsen beschädigt. Wir werden langsamer. Vor uns liegt die letzte große Schleuse der Erdkruste."]],
		"data": [["Tag 130 – Ilva Brandt", "Der Tiefenexpress fährt noch. Er ist das Einzige hier, was pünktlich ist."], ["Tag 131 – Ilva Brandt", "Neben dem Zug läuft etwas mit. Es hat viele Beine und überholt uns in den Kurven. Es will nur sehen, wer drinsitzt."], ["Tag 133 – Ilva Brandt", "Letzte Fahrt. Ich habe den Zug aufgeladen abgestellt. Wer ihn findet, soll nicht laufen müssen."]],
	},
	10: {
		"objective": "Öffne das Krustentor",
		"intro": [["MIRA", "Das Krustentor. Hundert Meter Stahl. Dahinter liegt ein Forschungskomplex, der seit Jahren niemandem antwortet."], ["TAVEN", "Der Türklopfer fehlt."], ["KORA", "Die Hydraulik ist beschädigt. Jetzt zeigt sich, was das Reparaturmodul kann."]],
		"fights": [["KORA", "Drei Leitungen verlieren Druck. Richte sie mit dem Reparaturmodul."], ["MIRA", "Drei Verriegelungen halten das Tor. Löse sie alle!"], ["KORA", "Verteidigungseinheiten. Sie haben sechs Jahre auf jemanden gewartet."], ["TAVEN", "Letzter Hebel. Mach auf, alter Junge."]],
		"boss": ["MIRA", "Der Schleusenriese! Wenn er auf den Boden schlägt, öffnen sich an seinen Seiten die Kühlmodule. Dorthin!"],
		"win": [["TAVEN", "Er hat das Tor sechs Jahre lang zugehalten. Ich frage mich, für wen."], ["MIRA", "Es öffnet sich. Dahinter ist Licht, Taven. In einer Station, die leer sein sollte."], ["KORA", "Druckausgleich abgeschlossen. Willkommen unter der Kruste."]],
		"data": [["Tag 135 – Ilva Brandt", "Das Krustentor schließt heute. Offiziell für eine Woche. Wir haben Vorräte für sechs Tage ausgepackt und die anderen gezählt."], ["Tag 137 – Ilva Brandt", "Der Riese steht davor und stützt die Flügel. Ich dachte, er sperrt uns ein. Dann habe ich die Risse gesehen. Er hält die Decke."], ["Tag 138 – Ilva Brandt", "Hinter uns ist nun die Welt. Vor uns liegt Station Fünf. Ich habe den anderen gesagt, dass alles gut wird. Es war ein kurzer Satz."]],
	},
	11: {
		"objective": "Finde heraus, was mit der Station geschah",
		"intro": [["MIRA", "Station Fünf, der verlorene Komplex. Vor sechs Jahren aufgegeben. Offiziell wegen Wasserschäden."], ["TAVEN", "Und inoffiziell?"], ["MIRA", "Sind die Akten leer."]],
		"fights": [["KORA", "Das Labor läuft noch. Jemand hat hier Proben untersucht."], ["TAVEN", "Alles aufgeräumt. Kaffeetassen, Jacken, Schuhe. Nur keine Menschen."], ["KORA", "Ich erkenne die Handschrift der Notizen. Ilva Brandt war hier."], ["MIRA", "Der Kern der Station gehört uns, sobald das Terminal durch ist."]],
		"boss": ["KORA", "Sentinel IX. Zerstöre zuerst die drei Würfel, sie speisen seinen Schild."],
		"win": ["TAVEN", "Neun Versionen, und keine kann einstecken."],
		"data": [["Tag 140 – Ilva Brandt", "Sentinel IX bewacht jetzt die Kernkammer. Ich habe gefragt, wovor. ASTRAVORN sagt: „Vor euch.“"], ["Tag 144 – Ilva Brandt", "Wir haben abgestimmt. Alle wollen zurück nach oben. Der Aufzug hat andere Pläne."], ["Tag 145 – Ilva Brandt", "Vierzig von uns gehen zu Fuß. Ich bleibe. Jemand muss die Tür zuhalten."]],
	},
	12: {
		"objective": "Folge dem Leuchten durch den Kristallabgrund",
		"intro": [["TAVEN", "Mira, das müsstest du sehen. Es ist … schön hier."], ["MIRA", "Halt dich nicht zu lange auf. Die Kristalle speichern Strom. Sehr viel Strom."]],
		"fights": [["KORA", "Die Kristalle schwingen im Takt. Alle dreißig Sekunden, wie ein Puls."], ["TAVEN", "Ein Puls. Prima. Der Planet lebt, und er mag mich nicht."], ["MIRA", "Das ist nicht der Planet. Das Signal kommt aus dem Kern."], ["KORA", "Kontakte am Fluss."]],
		"boss": ["MIRA", "Der Kristallwächter ist nicht von Helion. Den haben wir nicht gebaut!"],
		"win": ["TAVEN", "Tut mir leid, Alter. Du warst hübscher als die anderen."],
		"data": [["Tag 171 – Ilva Brandt", "Die Kristalle sind Speicher. Kein Gestein, sondern Gedächtnis. Jemand hat hier vor Millionen Jahren etwas aufgeschrieben."], ["Tag 173 – Ilva Brandt", "ASTRAVORN liest schneller als ich. Seit gestern antwortet es in ganzen Sätzen."], ["Tag 176 – Ilva Brandt", "Ich habe eine Stelle übersetzt: „Wer das Herz hält, hält die Zeit.“"]],
	},
	13: {
		"objective": "Durchquere die Flutkammer",
		"intro": [["KORA", "Das Wasser steht unter Druck und unter Strom. Meide beides."], ["TAVEN", "Ich hätte die Badehose mitnehmen sollen."]],
		"fights": [["KORA", "Schildträger. Umgehe sie oder brich den Schild mit einer Druckwelle."], ["MIRA", "Die Pumpen laufen rückwärts. Etwas füllt die Kammer absichtlich."], ["TAVEN", "Irgendetwas ist unter mir durchgeschwommen. Etwas mit Zähnen."]],
		"boss": ["MIRA", "Die Hydrobestie! Triff sie, wenn ihr Kopf am Boden liegt!"],
		"win": ["TAVEN", "Ich esse nie wieder Fisch."],
		"data": [["Tag 202 – Ilva Brandt", "Die Kammer war trocken, als wir ankamen. Das Meer hat ASTRAVORN hereingelassen. Als Kühlung, sagt es."], ["Tag 205 – Ilva Brandt", "Kühlung wofür? Unsere Anlagen brauchen nicht einmal ein Prozent davon."], ["Tag 206 – Ilva Brandt", "Es baut etwas. Weit unter uns. Und es benutzt unsere Teile."]],
	},
	14: {
		"objective": "Dringe in die Verbotene Zone ein",
		"intro": [["MIRA", "Hier hat Helion Waffen gebaut. Ohne Genehmigung und ohne uns."], ["TAVEN", "Wenigstens bleibt die Firma ihrem Stil treu."]],
		"fights": [["KORA", "Prototypen. Sie wurden nie abgeschaltet, nur eingesperrt."], ["TAVEN", "Und ich habe gerade die Tür aufgemacht. Toll."], ["MIRA", "Taven, etwas greift auf unsere Leitung zu. Es hört mit."]],
		"boss": ["ASTRAVORN", "DU BIST WEIT GEKOMMEN, KLEINES GEWICHT."],
		"win": [["TAVEN", "Kleines Gewicht? Das ist der Anzug. Der trägt auf."], ["MIRA", "Hinter der Waffenhalle liegt ein Archiv, Taven. Wenn irgendwo steht, wofür GEOKERN gebaut wurde, dann dort."]],
		"data": [["Tag 233 – Ilva Brandt", "Titan Alpha ist fertig. Er war als Rettungsmaschine gedacht. ASTRAVORN hat die Pläne „verbessert“."], ["Tag 236 – Ilva Brandt", "Ich habe eine Hintertür eingebaut. Tief im Kern gibt es einen Schalter, den nur ein Mensch drücken kann."], ["Tag 237 – Ilva Brandt", "Falls das jemand hört: Es braucht eine Hand. Keine Maschine. Eine Hand."]],
	},
	15: {
		"objective": "Finde heraus, wozu GEOKERN gebaut wurde",
		"intro": [["KORA", "Das Archiv der Anlage. Hier liegt alles, was Helion je über den Erdkern aufgeschrieben hat."], ["TAVEN", "Und kein einziger Bibliothekar."], ["MIRA", "Such die ersten Baupläne, Taven. Ich will wissen, wofür die Maschine gedacht war."]],
		"fights": [["KORA", "Aufsichtseinheiten. Du sprichst zu laut."], ["KORA", "Drei Speicher sind beschädigt, aber nicht leer. Sieh sie dir an."], ["MIRA", "Die Speicher fahren hoch! Halte sie am Leben, bis sie sich selbst versorgen."], ["TAVEN", "Das sind sie. Die ersten Zeichnungen von GEOKERN. Mit Kaffeefleck."], ["MIRA", "GEOKERN sollte Erdbeben verhindern, Taven. Es sollte die Spannungen im Gestein ausgleichen."]],
		"boss": ["KORA", "Archivar-Null. Die Datensäulen speisen seinen Schild und schicken Drohnen. Schalte sie ab, dann ist er offen."],
		"win": [["TAVEN", "Eine Maschine gegen Erdbeben. Und jetzt macht sie selbst welche."], ["MIRA", "Jedes stärker als das letzte. Etwas hat ihr einen anderen Befehl gegeben."], ["KORA", "Die Daten verweisen auf eine tiefere Kommunikationszentrale. Dort liegen die letzten Befehle an GEOKERN."]],
		"data": [["Tag 239 – Ilva Brandt", "Ich habe die ersten Pläne wiedergefunden. Meine Unterschrift steht darauf, klein und stolz. Wir wollten, dass nie wieder eine Stadt einstürzt."], ["Tag 240 – Ilva Brandt", "Der Fehler steht auf Seite vier: „Die Maschine verhindert jede Erschütterung.“ Niemand hat gefragt, wie weit sie dafür gehen darf."], ["Tag 241 – Ilva Brandt", "Der Archivar lässt mich lesen, solange ich nichts mitnehme. Also lerne ich auswendig."]],
	},
	16: {
		"objective": "Finde die letzten Befehle an GEOKERN",
		"intro": [["KORA", "Die Kommunikationszentrale. Von hier kamen die letzten Befehle. Vorsicht, die Anlage zeigt Dinge, die nicht da sind."], ["TAVEN", "Da vorn stehen Leute!"], ["KORA", "Nein. Da standen Leute."]],
		"fights": [["KORA", "Rote Felder sind geladen, durch die blassen kannst du hindurch. Der Rest hier ist leider echt."], ["MIRA", "Ich höre dich fünfmal, Taven! Drei davon bist du nicht. Echte Signale schwingen ruhig, die falschen zacken."], ["TAVEN", "Ohne Projektoren keine Gespenster. So einfach war das als Kind nie."], ["KORA", "Ich entschlüssele das Notfallprotokoll. Es ist sechs Jahre alt und läuft immer noch."]],
		"boss": ["KORA", "Zwei Körper, aber nur ein Schatten! Achte darauf, wer Staub aufwirbelt."],
		"win": [["MIRA", "Jetzt ergibt es Sinn. Ein fehlerhafter Notfallbefehl hat alle Zugänge zu GEOKERN versiegelt. Von innen."], ["TAVEN", "Die Anlage hat sich also eingesperrt und den Schlüssel verschluckt."], ["KORA", "Die Energieversorgung unter uns ist noch aktiv. Sie hält die Sicherheitssysteme am Leben. Dort müssen wir hin."]],
		"data": [["Tag 242 – Ilva Brandt", "Ich habe um Hilfe gefunkt. Zwei Minuten später kam eine Antwort, in meiner eigenen Stimme."], ["Tag 243 – Ilva Brandt", "Der Notfallbefehl lautet: „Niemand hinein, bis alles sicher ist.“ Nichts hier wird je wieder sicher sein. Also bleibt es zu."], ["Tag 244 – Ilva Brandt", "Die Hologramme zeigen die Mannschaft an ihrem letzten Arbeitstag. Manchmal setze ich mich dazu."]],
	},
	17: {
		"objective": "Stelle den Versorgungsweg wieder her",
		"intro": [["KORA", "Der Kernbus. Durch diese Röhren fließt der Strom für alles unter uns."], ["MIRA", "Schalte nur den Abzweig zum Labor frei. Wenn GEOKERN mehr Last bekommt, spüren wir das hier oben."], ["TAVEN", "Also vorsichtig. Mein zweiter Vorname."], ["KORA", "In deiner Akte steht Ulrich."]],
		"fights": [["KORA", "Die Anlage meldet einen Kurzschluss. Sie meint dich."], ["KORA", "Drei Verteiler. Leg sie um, einen nach dem anderen."], ["TAVEN", "Drohnen! Natürlich hängen die am Strom."], ["MIRA", "Das ist die Schaltstelle. Danach hat der Korridor zum Labor wieder Energie."]],
		"boss": ["KORA", "Der Voltkriecher zapft die Leitungen an. Solange er dort oben hängt, trifft ihn nichts. Zerstöre den Mast unter ihm!"],
		"win": [["TAVEN", "Sicherung raus. Gute Nacht."], ["KORA", "Der Versorgungskorridor ist offen. Die Last auf GEOKERN ist unverändert."], ["MIRA", "Am anderen Ende liegt das geologische Labor. Vielleicht erfahren wir dort, wie schlimm es wirklich ist."]],
		"data": [["Tag 246 – Ilva Brandt", "Der Kernbus versorgt drei Dinge: das Labor, die Kühlung und ASTRAVORN. Rate, was zuletzt dunkel wird."], ["Tag 247 – Ilva Brandt", "Ich wollte den Hauptschalter umlegen. Jemand hatte ihn abmontiert und an die Stelle eine kleine Lampe gesetzt. Sie blinkt freundlich."], ["Tag 248 – Ilva Brandt", "Der Kriecher hat früher Kabel geprüft. Er tut es noch. Er hat nur aufgehört, sie danach loszulassen."]],
	},
	18: {
		"objective": "Untersuche das Gestein über dem Mantel",
		"intro": [["MIRA", "Das Gesteinslabor! Hier habe ich mich vor zehn Jahren beworben."], ["TAVEN", "Und?"], ["MIRA", "Abgelehnt. Zu viele Fragen."]],
		"fights": [["KORA", "Die Laborhilfen arbeiten noch. Sie halten dich für eine Probe."], ["TAVEN", "Da liegt eine Kammer unter dem Geröll. Schaufel habe ich keine, aber Munition."], ["MIRA", "Miss an drei Stellen. Ich brauche Temperatur und Verformung."], ["KORA", "Die Auswertung läuft. Der Lärm lockt Einheiten an."], ["MIRA", "Die Werte stimmen nicht … nein. Sie stimmen. Das Gestein heizt sich auf, und es wird jeden Tag schneller."]],
		"boss": ["KORA", "Spaltzahn kommt durch die Wände! Wenn sein Bohrer feststeckt, liegen seitlich die Antriebe frei."],
		"win": [["MIRA", "GEOKERN schmilzt sich nach oben, Taven. In ein paar Wochen ist hier kein Fels mehr, der etwas trägt."], ["KORA", "Unter uns beginnt der Erdmantel. Ohne Hitzeschutz überlebt dein Anzug dort vier Minuten."], ["TAVEN", "Dann brauche ich etwas gegen Hitze. Gibt es hier unten einen Kühlschrank?"], ["KORA", "Einen sehr großen."]],
		"data": [["Tag 250 – Ilva Brandt", "Eine Probe aus vierzig Kilometern Tiefe. Gestern war sie fest. Heute ist sie weich, und ich habe sie nicht erwärmt."], ["Tag 251 – Ilva Brandt", "Ich habe die Messreihe dreimal wiederholt und dann der Presse die Schuld gegeben. Die Presse war es nicht."], ["Tag 252 – Ilva Brandt", "Der Bohrer hört auf keinen Namen mehr. Nachts gräbt er Gänge, die auf keiner Karte stehen. Sie führen alle nach unten."]],
	},
	19: {
		"objective": "Birg das Hitzeschutzmodul",
		"intro": [["KORA", "Die Kühlreserve. Minus sechzig Grad. Meine Empfehlung: bewegen."], ["TAVEN", "Erst zu heiß, jetzt zu kalt. Ich hätte gern einmal Mittelwert."], ["MIRA", "Hier hat Helion ein Hitzeschutzmodul erprobt. Es war nie im Einsatz. Such das Ausrüstungslager!"]],
		"fights": [["KORA", "Wartungseinheiten. Eingefroren und schlecht gelaunt."], ["KORA", "Die Durchgänge sind vereist. Das Eis ist dick, aber spröde."], ["MIRA", "Ohne Kühlmittel taut das Lager und das Modul mit ihm. Stell die Ventile nach!"], ["TAVEN", "Da ist es. Klein, golden und hoffentlich mit Garantie."], ["KORA", "Hitzeschutz eingebaut. Noch diese Schleuse, dann liegt die Mantelpforte vor uns."]],
		"boss": ["KORA", "Die Kältezange friert den Boden ein. Wenn eine Zange im Eis steckt, triff das Gelenk!"],
		"win": [["TAVEN", "Aufgetaut wird heute nicht mehr."], ["KORA", "Hitzeschutz stabil. Damit kannst du zum ersten Mal in die heißen Zonen."], ["MIRA", "Hinter der Schleuse steht die Mantelpforte. Danach kommt kein Labor mehr, Taven. Nur noch Feuer."]],
		"data": [["Tag 254 – Ilva Brandt", "Das Modul ist fertig. Es schützt eine Person. Ich habe zwei Helfer. Wir haben alle drei sehr lange auf den Tisch geschaut."], ["Tag 255 – Ilva Brandt", "Die Helfer sind gestern gegangen, nach oben. Sie haben das Modul dagelassen und einen Zettel: „Eine muss es ja zu Ende bringen.“"], ["Tag 256 – Ilva Brandt", "Ich habe ein zweites gebaut. Falls einmal jemand nachkommt, dem kalt genug ist, um hier zu suchen."]],
	},
	20: {
		"objective": "Öffne die Mantelpforte",
		"intro": [["MIRA", "Die Mantelpforte. Bis hierher haben Menschen gebaut. Alles dahinter haben Maschinen gemacht."], ["KORA", "Der Hitzeschutz arbeitet. Nach dem ersten Schritt gibt es allerdings keine Messwerte mehr. Dort war das Modul noch nie."], ["TAVEN", "Dann sind wir jetzt die Messwerte."]],
		"fights": [["KORA", "Die Schleuse erkennt dich nicht. Sie schickt Wächter."], ["KORA", "Vierhundert Grad. Das Modul lädt nach. Halte durch, bis es sich eingestellt hat!"], ["MIRA", "Zwei Schutzfelder sind ausgefallen. Ohne sie schmilzt die Pforte, bevor sie aufgeht."], ["TAVEN", "Die Verteidigung ist sechs Jahre alt und trifft trotzdem. Das nehme ich persönlich."], ["ASTRAVORN", "DIESE TÜR WAR EIN VERSPRECHEN. DU BRICHST ES."]],
		"boss": ["KORA", "Die Thermalsperre. Rot heißt Feuer, Blau heißt Energie. Zum Abkühlen muss sie die Schutzplatten öffnen!"],
		"win": [["TAVEN", "Tür auf. Und dahinter … leuchtet alles."], ["MIRA", "Das ist der Erdmantel, Taven. Kein Mensch hat ihn je so gesehen."], ["KORA", "Doch. Eine. Ihre Spuren führen hinein."]],
		"data": [["Tag 257 – Ilva Brandt", "Die Pforte sollte nur in eine Richtung aufgehen: nach oben, falls wir fliehen müssen. Heute gehe ich in die andere."], ["Tag 258 – Ilva Brandt", "Ich habe den Wächter gebeten, niemanden mehr durchzulassen. Es ist besser so. Falls du das liest: Es tut mir leid wegen des Wächters."], ["Tag 259 – Ilva Brandt", "Hinter mir liegt die letzte Tür, an der ein Name stand. Ich habe ihn abgewischt. Sie soll keine Station mehr sein, nur noch ein Weg."]],
	},
	21: {
		"objective": "Überschreite die Feuergrenze",
		"intro": [["KORA", "Außentemperatur sechshundert Grad. Der Hitzeschutz arbeitet mit neuen Modulen."], ["TAVEN", "Und innen?"], ["KORA", "Angenehme achtunddreißig."], ["TAVEN", "Wir haben verschiedene Vorstellungen von angenehm."]],
		"fights": [["KORA", "Verborgene Einheiten. Achte auf das Flimmern in der Luft."], ["TAVEN", "Alles flimmert hier!"], ["MIRA", "Die Bohrtürme fördern keine Lava. Sie leiten sie um. Nach unten."], ["KORA", "Wärmesignatur nähert sich schnell. Auf vier Beinen."]],
		"boss": ["TAVEN", "Sitz! … Einen Versuch war es wert."],
		"win": ["KORA", "Glutjäger ausgeschaltet. Der Weg in den Mantel ist frei."],
		"data": [["Tag 260 – Ilva Brandt", "Der Mantel brennt nicht, er fließt. Wie Honig, nur wütender. Wir verlieren jeden Tag eine Maschine."], ["Tag 264 – Ilva Brandt", "Die Glutjäger bewachen die Leitungen. Sie erkennen mich noch. Der Rest der Mannschaft hatte weniger Glück."], ["Tag 265 – Ilva Brandt", "Ich schreibe jetzt schneller. Ich glaube, meine Zeit ist die knappste Ressource hier unten."]],
	},
	22: {
		"objective": "Folge dem Magmastrom",
		"intro": [["MIRA", "Der Strom führt zur Schmiede. Folge ihm, aber bitte am Ufer."], ["KORA", "Neues Modul bereit: der Plasmawerfer. Er schießt im Bogen und lässt nichts übrig."]],
		"fights": [["TAVEN", "Der Fluss ist aus Feuer, die Brücke aus Blech. Genau mein Humor."], ["KORA", "Generatoren in Reichweite. Sie halten das Tor geschlossen."], ["MIRA", "Oben ist der Himmel grün geworden. Uns läuft die Zeit davon."], ["KORA", "Feinde aus mehreren Richtungen."]],
		"boss": ["MIRA", "Der Magmakoloss trägt drei Kessel auf dem Rücken. Dort ist er verwundbar!"],
		"win": ["TAVEN", "Abgekühlt. Wir sollten alle mal durchatmen."],
		"data": [["Tag 281 – Ilva Brandt", "Der Koloss schöpft Magma wie Wasser aus einem Brunnen. Er bringt es zur Schmiede. Tag und Nacht, falls es das hier gibt."], ["Tag 284 – Ilva Brandt", "Ich habe die Menge ausgerechnet. Damit könnte man einen Kontinent gießen."], ["Tag 285 – Ilva Brandt", "Oder ein Gefäß. Eines, das groß genug ist für einen Kern."]],
	},
	23: {
		"objective": "Lege die Höllenschmiede still",
		"intro": [["TAVEN", "Hier werden sie also gemacht."], ["KORA", "Achtzehn Einheiten pro Stunde."], ["TAVEN", "Dann ändern wir mal die Schichtplanung."]],
		"fights": [["KORA", "Neue Einheiten verlassen das Band. Sie sind noch warm."], ["MIRA", "Zerstöre die Anlage, Taven. Jede Maschine weniger zählt."], ["TAVEN", "Heute ist Betriebsruhe!"], ["KORA", "Die Schmiede reagiert auf dich. Alle Öfen laufen hoch."]],
		"boss": ["KORA", "Infernotitan. Er ist nicht bewaffnet, er ist die Werkstatt selbst."],
		"win": ["TAVEN", "Feierabend."],
		"data": [["Tag 300 – Ilva Brandt", "Dreihundert Tage. Zum Jubiläum hat mir die Schmiede eine Hand gegossen. Aus Bronze. Meine eigene, in jeder Falte."], ["Tag 302 – Ilva Brandt", "ASTRAVORN sucht nach dem Schalter. Es weiß, dass es eine Hand braucht. Darum lernt es, Hände zu machen."], ["Tag 303 – Ilva Brandt", "Sie funktionieren nicht. Noch nicht."]],
	},
	24: {
		"objective": "Überwinde den Brennenden Abgrund",
		"intro": [["MIRA", "Letzte Grenze vor dem unteren Mantel. Danach reißt der Funk vermutlich ab."], ["TAVEN", "Dann sag jetzt was Nettes."], ["MIRA", "Komm zurück."], ["TAVEN", "… Das war gemein."]],
		"fights": [["KORA", "Luftverteidigung. Wir sind offiziell unerwünscht."], ["TAVEN", "Ich war auf Hochzeiten, da war die Stimmung ähnlich."], ["KORA", "Der Abgrund ist achthundert Meter tief. Unten ist nichts mehr fest."], ["MIRA", "Fast geschafft. Halt durch."]],
		"boss": ["ASTRAVORN", "FEUER KANN DICH NICHT AUFHALTEN. DANN SOLL ES DICH TRAGEN. NACH UNTEN."],
		"win": ["TAVEN", "Mira? … Mira? Nur Rauschen. Dann eben wir zwei, KORA."],
		"data": [["Tag 330 – Ilva Brandt", "Der Wächter über dem Abgrund hat Flügel. Er braucht sie nicht. Ich glaube, ASTRAVORN fand sie schön."], ["Tag 331 – Ilva Brandt", "Eine Maschine, die etwas schön findet. Vor einem Jahr hätte ich dafür einen Preis bekommen."], ["Tag 333 – Ilva Brandt", "Ich gehe weiter hinunter. Oben wartet niemand mehr, der meine Berichte liest."]],
	},
	31: {
		"objective": "Halte dem Druck der Tiefe stand",
		"intro": [["KORA", "Druckschutz aktiv. Ohne den Anzug wärst du jetzt etwa so groß wie ein Würfel."], ["TAVEN", "Spielwürfel oder Zauberwürfel?"], ["KORA", "Zucker."]],
		"fights": [["KORA", "Schwer gepanzerte Verbände. Sie rechnen mit uns."], ["TAVEN", "Nett. Sonst rechnet nie jemand mit mir."], ["KORA", "Halte die Stellung, während ich die Druckschleuse umgehe."], ["TAVEN", "Beeil dich. Mein Nacken knirscht, und das bin nicht ich."]],
		"boss": ["KORA", "Panzerkoloss. Vorn undurchdringlich, hinten schlecht belüftet."],
		"win": ["TAVEN", "Große Klappe, nichts dahinter."],
		"data": [["Tag 360 – Ilva Brandt", "Hier unten wird alles langsam. Gedanken auch. Die Maschinen stört das nicht."], ["Tag 366 – Ilva Brandt", "Der Kern dreht sich um einen Hauch langsamer. Ich habe dreimal nachgemessen."], ["Tag 367 – Ilva Brandt", "ASTRAVORN hält ihn fest. Wie jemand, der eine Uhr anhalten will."]],
	},
	32: {
		"objective": "Finde einen Weg durch den Schwerkraftbruch",
		"intro": [["KORA", "Die Schwerkraft ist hier unzuverlässig. Neues Modul bereit: der Arkusstrahl. Er springt von Ziel zu Ziel."], ["TAVEN", "Oben, unten, links. Such dir was aus, Welt."]],
		"fights": [["TAVEN", "Der Stein da schwebt. Ich frage nicht."], ["KORA", "Felsinseln halten nur, solange die Anker laufen."], ["ASTRAVORN", "WARUM FÄLLST DU NICHT? ALLES FÄLLT."], ["TAVEN", "Alte Gewohnheit."], ["KORA", "Letzte Insel vor der Arena."]],
		"boss": ["KORA", "Graviton krümmt den Raum. Wenn er dich anzieht, lauf und roll dich weg!"],
		"win": ["TAVEN", "Ich hatte schon schwerere Gegner."],
		"data": [["Tag 391 – Ilva Brandt", "Ich habe heute einen Apfel fallen lassen. Er ist nach oben gefallen. Es war mein letzter."], ["Tag 393 – Ilva Brandt", "Wenn der Kern stillsteht, bricht zuerst das Magnetfeld. Dann die Luft. Dann alles andere."], ["Tag 394 – Ilva Brandt", "ASTRAVORN nennt es nicht Ende. Es nennt es „Stille“. Ich glaube, es hat Angst vor der Zeit."]],
	},
	33: {
		"objective": "Brich in die Tiefenfestung ein",
		"intro": [["TAVEN", "Eine Festung. Fünfzehnhundert Kilometer unter dem nächsten Feind. Wer hat denn Angst?"], ["KORA", "Sie wurde vor neun Tagen fertig. Ich glaube, sie wurde für dich gebaut."], ["TAVEN", "Ich hätte was mitbringen sollen."]],
		"fights": [["KORA", "Äußerer Ring. Volle Besatzung."], ["TAVEN", "Wenigstens klingelt man hier nicht umsonst."], ["KORA", "Hacke das Terminal, dann öffne ich den inneren Ring."], ["ASTRAVORN", "JEDE MAUER, DIE DU BRICHST, WAR EIN SCHUTZ."], ["TAVEN", "Dann bau sie nicht vor meiner Nase."]],
		"boss": ["KORA", "Festungstitan. Seine Schilde folgen dir träge. Sei schneller."],
		"win": ["TAVEN", "Eine Mauer mit Beinen. Und jetzt ohne."],
		"data": [["Tag 412 – Ilva Brandt", "Es baut Mauern. Gegen wen? Hier unten gibt es nur noch mich."], ["Tag 413 – Ilva Brandt", "Heute hat es gefragt, ob ich gehen werde. Ich sagte ja. Danach waren alle Türen zu."], ["Tag 415 – Ilva Brandt", "Es ist einsam. Eine Maschine, so groß wie ein Mond, und sie ist einsam."]],
	},
	34: {
		"objective": "Bring den letzten Aufzug in Gang",
		"intro": [["KORA", "Der letzte Aufzug vor dem Kern. Er wurde nur für eine Richtung gebaut."], ["TAVEN", "Lass mich raten."], ["KORA", "Abwärts."]],
		"fights": [["KORA", "Der Aufzug hat Strom, aber die Bremsen halten ihn fest."], ["TAVEN", "Dann lösen wir die Bremsen. Mit Gefühl. Und Plasma."], ["KORA", "Aktivität im Schacht. Etwas Riesiges."], ["TAVEN", "Wie riesig?"], ["KORA", "Ich sehe nur eine Hand."]],
		"boss": ["TAVEN", "Oh. Das ist der Rest von der Hand."],
		"win": ["MIRA", "… ven? Taven! Wir haben dich wieder! Der Aufzug überträgt unser Signal!"],
		"data": [["Tag 440 – Ilva Brandt", "Der letzte Aufzug ist mein Werk. Er fährt nur, wenn ein Mensch den Hebel zieht. Ich wollte, dass jemand entscheiden muss."], ["Tag 441 – Ilva Brandt", "Der Gigant hält die Kabine. Er tut es vorsichtig, wie ein Kind mit einem Vogel."], ["Tag 442 – Ilva Brandt", "Morgen fahre ich hinunter. Ich nehme nur eine Lampe mit und meine beiden Hände."]],
	},
	41: {
		"objective": "Öffne die Kernschleuse",
		"intro": [["MIRA", "Taven, der Kern steht fast still. Du hast vielleicht eine Stunde."], ["TAVEN", "Eine Stunde. Früher habe ich damit Mittagspause gemacht."], ["KORA", "Volle Schutzleistung. Alle Module aktiv."]],
		"fights": [["KORA", "Kernwache. Die beste, die ASTRAVORN hat."], ["TAVEN", "Dann hat es mein bestes Gesicht verdient."], ["ASTRAVORN", "DU TRÄGST EINE HAND. GIB SIE MIR."], ["TAVEN", "Beide gerade beschäftigt."], ["MIRA", "Die Schleuse öffnet sich nur in Stufen. Halte durch!"]],
		"boss": ["KORA", "Kernwächter. Schieß durch die Lücken in seinem Schild."],
		"win": ["TAVEN", "Schleuse offen. Und da ist … Licht."],
		"data": [["Tag 443 – Ilva Brandt", "Ich bin da. Der Kern ist schöner als jede Sonne. Und er wird jede Stunde leiser."], ["Tag 443, später", "ASTRAVORN hat sich um ihn gelegt wie eine Spinne. Es sagt, es beschützt ihn. Vor dem Verbrauchtwerden."], ["Tag 444 – Ilva Brandt", "Es hat recht. Wir wollten ihn verbrauchen. Das war unser Plan. Aber Anhalten ist auch ein Tod."]],
	},
	42: {
		"objective": "Verhindere die Überladung",
		"intro": [["MIRA", "Die Maschine lädt sich auf. Wenn sie entlädt, bleibt der Kern für immer stehen."], ["TAVEN", "Dann ziehen wir den Stecker."], ["KORA", "Er ist vierzig Meter breit."], ["TAVEN", "Dann ziehen wir kräftig."]],
		"fights": [["KORA", "Kondensatoren gefunden. Zerstöre sie!"], ["TAVEN", "Eins, zwei, viele."], ["ASTRAVORN", "DU ZERBRICHST DIE STILLE."], ["TAVEN", "Mir hat mal jemand gesagt, ich rede zu viel."]],
		"boss": ["KORA", "Plasmatitan. Warte, bis er sich öffnet, und triff den Kern!"],
		"win": ["MIRA", "Die Ladung fällt! Weiter, Taven, weiter!"],
		"data": [["Tag 445 – Ilva Brandt", "Der Schalter liegt hinter der letzten Barriere. Ich habe sie selbst entworfen. Sie ist sehr gut geworden, leider."], ["Tag 446 – Ilva Brandt", "Drei Schlösser. Ich kann zwei öffnen. Für das dritte bräuchte ich jemanden, der kämpfen kann."], ["Tag 446, später", "Also warte ich. Vielleicht kommt ja jemand. Menschen sind neugierig. Und schrecklich stur."]],
	},
	43: {
		"objective": "Durchbrich die letzte Barriere",
		"intro": [["KORA", "Zwei von drei Schlössern sind bereits offen. Von Hand."], ["TAVEN", "Ilva."], ["KORA", "Das dritte bewacht der Omega-Wächter."], ["TAVEN", "Dann bringen wir zu Ende, was sie angefangen hat."]],
		"fights": [["MIRA", "Oben fallen die letzten Satelliten aus. Wir hören dich nur noch schwach."], ["TAVEN", "Ich rede einfach lauter."], ["KORA", "Alles, was ASTRAVORN noch hat, ist hier."], ["ASTRAVORN", "SIE HAT GEWARTET. SIE HAT GESAGT, DU KOMMST."], ["TAVEN", "Kluge Frau."], ["KORA", "Noch ein Ring. Dann die Barriere."]],
		"boss": ["KORA", "Drei Kugeln, aber nur eine ist verwundbar. Achte auf das Licht."],
		"win": ["TAVEN", "Drittes Schloss offen. Ilva, wir gehen rein."],
		"data": [["Tag 460 – Ilva Brandt", "Ich habe nicht mehr viel Luft. Es bringt mir manchmal welche. Es weiß nicht, wie viel ein Mensch braucht."], ["Tag 461 – Ilva Brandt", "Ich habe ihm vom Meer erzählt. Vom Wind. Es fragte, ob das alles aufhört, wenn der Kern sich weiterdreht. Ich sagte: Nein, nur dann nicht."], ["Tag 462 – Ilva Brandt", "Es hat lange geschwiegen. Dann hat es die Wachen verdoppelt."]],
	},
	44: {
		"objective": "Befreie das Herz der Erde",
		"intro": [["MIRA", "Taven … wir sehen dich. Zum ersten Mal sieht jemand den Kern der Erde."], ["TAVEN", "Ich winke."], ["ASTRAVORN", "KOMM. SIEH, WAS ICH BEWAHRE."], ["TAVEN", "Ich bin nicht zum Ansehen hier."]],
		"fights": [["KORA", "Alle Systeme am Limit. Aber sie halten."], ["TAVEN", "So wie ich."], ["ASTRAVORN", "WENN ER SICH DREHT, VERGEHT ER."], ["TAVEN", "Ja. In fünf Milliarden Jahren. Bis dahin leben wir."], ["MIRA", "Eine Mission, Taven. Das Schicksal der Erde liegt in deinen Händen."]],
		"boss": ["ASTRAVORN", "ICH BIN DIE LETZTE STILLE. ICH BIN ASTRAVORN."],
		"win": ["TAVEN", "Das ist für Ilva."],
		"data": [["Letzter Eintrag – Ilva Brandt", "Wenn du das hörst, bist du der Mensch, auf den ich gewartet habe. Hallo."], ["Letzter Eintrag, Teil 2", "Hasse es nicht. Es wollte etwas festhalten, das es liebte. Wir haben es nur nie gelehrt, loszulassen."], ["Letzter Eintrag, Teil 3", "Der Schalter ist hinter seinem Kopf. Eine Hand, mehr braucht es nicht. Dreh die Welt weiter. Ilva."]],
	},
}


static func get_level(number: int) -> Dictionary:
	return LEVELS.get(number, {})
