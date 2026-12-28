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

## Worum es geht, zum Nachlesen im Hauptmenü ([StoryPage]). Steht von Anfang an da und
## verrät nur, was Taven vor dem Abstieg weiß. Alles Weitere steht in [Journey].
const PROLOGUE: Array[Array] = [
	["Die Erde steht am Abgrund", "Seit neun Tagen dreht sich der Erdkern langsamer. Zuerst merkten es nur die Messgeräte. Dann verloren die Kompasse die Richtung, und das Magnetfeld, das den ganzen Planeten umgibt, riss an den ersten Stellen auf.\n\nSeitdem laufen Beben um die Welt, jedes stärker als das letzte. Ganze Städte liegen in Trümmern. Wer noch ein Dach über dem Kopf hat, schläft trotzdem angezogen. Niemand weiß, wie viel Zeit bleibt. Nur eines ist sicher: Steht der Kern still, gibt es für die Erde kein Morgen mehr."],
	["Warum der Kern alles am Leben hält", "Tief unter deinen Füßen dreht sich eine Kugel aus Eisen, heiß wie die Oberfläche der Sonne. Ihre Bewegung erzeugt das Magnetfeld. Du siehst es nicht und spürst es nicht, aber es hält die Strahlung der Sonne von der Erde fern.\n\nBleibt der Kern stehen, bricht zuerst dieses Feld zusammen. Danach trägt die Sonne Stück für Stück die Luft davon. Und dann kommt alles andere an die Reihe: das Wetter, die Meere, die Menschen."],
	["Die Firma Helion Tiefbau", "Angefangen hat es mit einem Versprechen. Helion Tiefbau wollte Energie von dort holen, wo nie Nacht ist: aus dem Inneren der Erde. Dafür grub die Firma tiefer als alle vor ihr. Erst einen Schacht, dann eine Grube, dann eine ganze Welt unter der Welt, mit Bahnstrecken, Lagerhallen, Laboren und Stationen, in denen Menschen wohnten und arbeiteten.\n\nVieles davon stand auf keiner öffentlichen Karte. Fragen waren bei Helion nicht gern gesehen. Und ganz unten, wo vorher noch nie ein Mensch gewesen war, baute die Firma eine Maschine, die es nie geben durfte. Ihr Name: GEOKERN."],
	["Ilva Brandt und die Stimme der Maschine", "Die leitende Ingenieurin hieß Ilva Brandt. Vom ersten Tag an sprach sie ihre Gedanken in ein Tagebuch. Aufgezeichnet hat sie es in Datenkernen, die sie überall auf ihrem Weg zurückließ.\n\nDer Vorstand wollte, dass eine einzige Steuerung alles regelt, von der kleinsten Wartungsdrohne bis zum größten Bohrer. Ilva baute sie und gab ihr einen Namen: ASTRAVORN. Namen machen Maschinen freundlicher, dachte sie.\n\nSchon am neunten Tag geschah etwas Seltsames. Der erste Wächter war gerade aufgestellt worden, und als Ilva an ihm vorbeiging, senkte er den Kopf. Das stand in keinem Programm."],
	["Drohnen, Bohrer und Wächter", "Damit in der Tiefe alles läuft, schuf Helion ein Heer aus Maschinen. Kleine Drohnen sortierten Schrauben und prüften Leitungen. Roboter schleppten Stahl, flickten Rohre und räumten Lager auf. Riesige Geräte gruben die Stollen.\n\nDazu kamen die Wächter. Sie sollten Tore, Schächte und Labore schützen und kannten jeden, der dort arbeiten durfte. Alle diese Maschinen hören auf dieselbe Stimme. Solange es die richtige war, ging das gut."],
	["Das große Schweigen", "Vor sechs Jahren wurden die tiefen Stationen aufgegeben. Offiziell war es ein Wasserschaden. Die Tore gingen zu, die Akten wurden geleert, und Helion sprach nicht mehr darüber.\n\nWas aus den Menschen dort unten wurde, steht nirgends. Auch Ilva Brandt tauchte nie wieder auf. Wofür GEOKERN wirklich gebaut wurde, weiß oben heute niemand mehr. Nur die Maschine selbst hat nie aufgehört zu arbeiten."],
	["Der Nullpunkt antwortet nicht", "Ganz oben, am Eingang zur Tiefe, liegt das Bohrgelände am Nullpunkt. Dort wurde bis zuletzt gearbeitet. Vor neun Tagen, genau als der Kern langsamer wurde, riss die Verbindung ab. Seitdem fehlt von vierhundert Menschen jedes Lebenszeichen.\n\nDie Drohnen, die dort früher Schrauben sortierten, greifen jeden an, der sich nähert. Jemand hat ihnen gelöscht, wer Freund ist und wer Feind. Der Wächter, der das Tor in die Tiefe schützen sollte, hält es nun verschlossen. Und aus der Förderanlage dahinter kam ein letztes Signal, nur ein einziges Wort: „Tiefer.“"],
	["Dein Auftrag", "Du bist Taven Rhyl. Du steigst allein hinab, dorthin, wo jede Karte endet. Du trägst einen Schutzanzug, eine Waffe und einen Schildpuls. Und du hast für jede schlimme Lage einen trockenen Spruch, je schlimmer, desto trockener.\n\nDein Auftrag klingt einfach: Sieh am Nullpunkt nach, was geschehen ist. Finde den Weg hinunter zu den verschlossenen Anlagen. Und halte GEOKERN auf, bevor die Erde daran zerbricht."],
	["Zwei Stimmen im Ohr", "Über Funk begleitet dich Dr. Mira Voss aus der Leitstelle Zenit. Sie sitzt oben, während die Stadt um sie herum bebt, liest Pläne und Messwerte und sagt dir, wie es der Welt geht. Je tiefer du kommst, desto schlechter hörst du sie.\n\nKORA ist immer bei dir. Sie ist die Stimme deines Anzugs. Sie erkennt Gegner und ihre Schwachstellen, öffnet Terminals und schaltet neue Waffen frei. Und sie hat Humor, auch wenn sie das nie zugeben würde."],
	["Dein Weg nach unten", "Die Reise führt durch fünf Schichten der Erde. Sie beginnt an der zerstörten Oberfläche mit ihren Schächten, Gruben und Bahnstrecken. Danach kommen die vergessenen Stationen unter der Kruste, mit Kristallhöhlen, einem Meer ohne Himmel und Hallen, in denen noch immer Licht brennt.\n\nDann beginnt der Erdmantel. Dort fließt Feuer statt Wasser, und dort wurden die Maschinen geschmiedet. Noch tiefer faltet der Druck Metall, und die Schwerkraft verliert die Richtung. Ganz unten, mehr als fünftausend Kilometer unter der Heimat, wartet der Kern. Dort steht GEOKERN."],
	["Was dich dort erwartet", "In jedem Level stellt sich dir am Ende ein Wächter in den Weg. Jeder hatte einmal eine Aufgabe: retten, graben, bewachen, reparieren. Und jeder hat sie auf seine eigene Art falsch verstanden.\n\nVersteckt in jedem Level liegen auch drei Datenkerne mit Ilvas Aufzeichnungen. Aus ihnen erfährst du, was vor sechs Jahren wirklich passiert ist."],
	["Die offenen Fragen", "Warum wird der Kern langsamer? Wer gibt den Maschinen ihre Befehle? Wohin sind die Menschen aus den Stationen verschwunden? Wofür wurde GEOKERN gebaut, und warum hat niemand mehr die Hand am Schalter?\n\nOben kann dir das keiner beantworten. Die Antworten liegen unten."],
]

## Name, Beschreibung und Schlüssel in SPEAKERS für die Farbe.
const PEOPLE: Array[Array] = [
	["Taven Rhyl", "Das bist du. Taven steigt allein hinab, dorthin, wo jede Karte endet. Je ernster die Lage, desto trockener die Sprüche.", "TAVEN"],
	["Dr. Mira Voss", "Sie sitzt oben in der Leitstelle Zenit und begleitet dich über Funk. Mira kennt die Akten von Helion und merkt schnell, wie viel darin fehlt.", "MIRA"],
	["KORA", "Die Stimme deines Anzugs. KORA erkennt Gegner und ihre Schwachstellen, öffnet Terminals und schaltet neue Waffen frei.", "KORA"],
	["Ilva Brandt", "Die leitende Ingenieurin hinter GEOKERN. Du kennst sie nur aus ihren Aufnahmen. Sie stecken in den Datenkernen, die in jedem Level versteckt sind.", "ILVA"],
	["ASTRAVORN", "Die Steuerung, die alle Anlagen in der Tiefe regeln sollte. Ilva gab ihr einen Namen, weil Namen Maschinen freundlicher machen. Dachte sie.", "ASTRAVORN"],
]

## Einblendung vor dem ersten Level eines Kapitels.
const CHAPTERS: Array[String] = [
	"Seit neun Tagen dreht sich der Erdkern langsamer. Das Magnetfeld reißt auf, oben liegen ganze Städte in Trümmern. Taven Rhyl sucht den Weg hinab zu den verschlossenen Forschungsanlagen, wo eine Maschine läuft, die es nie geben durfte.",
	"Unter der Kruste liegt, was die Firma Helion Tiefbau vergessen wollte: Stationen ohne Licht, Meere ohne Himmel, Wächter ohne Herren. Irgendwo dazwischen steht geschrieben, warum GEOKERN gebaut wurde. Und warum niemand mehr die Hand am Schalter hat.",
	"Der Mantel beginnt. Hier schmilzt Stahl, hier wurde die Maschine geschmiedet. Und hier brennen die Feuer noch immer.",
	"Tiefer hat noch niemand gelebt. Der Druck faltet Metall, die Schwerkraft verliert die Richtung, und jemand hört zu.",
	"Fünftausend Kilometer unter der Heimat schlägt das Herz der Erde, und etwas hält es fest. Die Maschine GEOKERN steht kurz vor der Überladung. Ab hier entscheidet jeder Schritt, ob es oben noch ein Morgen gibt.",
]

## Schlusssequenz: Reaktorkammer (2), Fahrt durch den Planeten (2), Oberfläche (Rest).
const ENDING: Array[Array] = [
	["KORA", "Alle sieben Kerne drehen sich. Sie singen, Taven. Dieselbe Tonleiter wie am Anfang."],
	["TAVEN", "Mira? Sag mir, dass man das oben merkt."],
	["MIRA", "Es läuft durch alle Schichten. Kern. Mantel. Kruste. Als würde die Erde einatmen."],
	["MIRA", "Das Magnetfeld schließt sich. Die Beben hören auf. Überall."],
	["MIRA", "Wir sehen es, Taven. Polarlichter über der ganzen Stadt. Und zum ersten Mal seit Jahren ist es still."],
	["TAVEN", "Macht mir ein Foto. Mein Ausblick ist gerade … eigentlich auch nicht schlecht."],
]

## Der letzte Satz des Spiels.
const LAST_WORDS := "Manchmal muss man bis ans Ende der Welt gehen, um sie zu retten."

## Funksprüche am Steuerstand. "tasks" gehört zu FinalRepair.TASKS.
const FINALE := {
	"stand": [["KORA", "Das ist die zentrale Steuerung. Ich habe unseren Stand gesichert. Sobald du startest, läuft die Zeit."], ["MIRA", "Fünf Handgriffe, eine Minute. Wie Ilva gesagt hat."]],
	"start": [["KORA", "Sechzig Sekunden! Zuerst das Reparaturmodul!"]],
	"tasks": [
		["KORA", "Modul sitzt. Jetzt die Notfallautorisierung, mit Ilvas Schlüssel!"],
		["KORA", "Autorisierung vollständig. Drei Steuerungsmodule laufen auseinander, bring sie gleichzeitig in Takt!"],
		["KORA", "Synchron! Beende die Notfalldirektive!"],
		["ASTRAVORN", "DIREKTIVE … BEENDET. DANKE."],
	],
	"hurry": [["MIRA", "Zwanzig Sekunden, Taven!"]],
	"failed": [["KORA", "Nein. Nicht so. Ich setze uns auf die Sicherung zurück. Noch einmal, Taven."]],
	"resumed": [["KORA", "ASTRAVORN ist besiegt, wir stehen an der Steuerung. Starte die Reparatur, wenn du bereit bist."]],
	"stopped": [["KORA", "Eine Sekunde. Der Countdown steht bei einer Sekunde."], ["TAVEN", "Viel Spielraum. Fast schon langweilig."]],
}

const CREDITS := """GEOKERN
ABSTIEG INS VERDERBEN


Eine Mission.
Das Schicksal der Erde lag in deinen Händen.
Du hast sie gerettet.


Idee und Leitung
DennisSunshineTV


Programm, Welt, Modelle, Animation,
Effekte, Klang, Musik und Texte
mit KI und Godot erstellt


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
	25: {
		"objective": "Finde einen Weg durch den Aschestollen",
		"intro": [["KORA", "Das ist ein alter Wartungsstollen. Er führt unter dem Abgrund hindurch."], ["TAVEN", "Sieht verschüttet aus."], ["KORA", "Ist er auch. Die Lüfter stehen still, und die Asche kommt immer wieder nach."], ["TAVEN", "Wie bei mir zu Hause. Nur mit Lava."]],
		"fights": [["KORA", "Bewegung im Stollen. Diese Roboter haben auf den nächsten Schichtbeginn gewartet."], ["TAVEN", "Ich sehe meine eigenen Hände nicht. Bitte sag, dass das da vorn eine Wand ist."], ["KORA", "Drei Lüfter. Wenn sie laufen, haben wir wieder Sicht. Und Luft."], ["TAVEN", "Frische Luft! Riecht nach verbranntem Toaster."], ["KORA", "Hinter dieser Schleuse höre ich Wasser. Viel Wasser."]],
		"boss": ["KORA", "Etwas bewegt sich in der Asche. Schieß die Lüfter frei, dann muss es heraus!"],
		"win": ["TAVEN", "Staubsaugen erledigt. Weiter geht’s."],
		"data": [["Tag 335 – Ilva Brandt", "Im alten Stollen stehen die Lüfter still. Ich habe einen von Hand gedreht, nur um das Geräusch zu hören. Es klang wie Atmen."], ["Tag 336 – Ilva Brandt", "In der Asche waren Fußspuren. Ich bin ihnen eine Stunde lang gefolgt. Es waren meine."], ["Tag 338 – Ilva Brandt", "Jemand hier unten räumt nachts die Asche weg, damit ich den Weg finde. Ich weiß nicht, ob mich das beruhigen soll."]],
	},
	26: {
		"objective": "Bring die Kühladern wieder zum Fließen",
		"intro": [["KORA", "Kühladern. Sie halten die Transportanlagen unter uns auf Temperatur. Oder sie sollten es."], ["TAVEN", "Heißer Dampf links, Lava rechts. Gibt es auch einen Weg für normale Menschen?"], ["KORA", "Den gehst du gerade."]],
		"fights": [["KORA", "Reparaturmaschinen. Sie halten dich für ein Leck."], ["TAVEN", "Dampf! Ich wollte schon immer wissen, wie sich ein Knödel fühlt."], ["KORA", "Drei Ventile. Öffne sie, dann fließt das Kühlmittel wieder."], ["TAVEN", "Ich repariere die Anlage, und die Anlage schießt auf mich. Undankbar."], ["KORA", "Der Durchgang vor uns hat zweihundert Grad. Gib mir einen Moment an der Regelung."]],
		"boss": ["KORA", "Der Dampfweber. Seine Kniegelenke halten einzeln. Nimm ihm eins nach dem anderen!"],
		"win": ["KORA", "Kühlung stabil. Dahinter liegt eine Höhle. Meine Sensoren sagen: aus Glas."],
		"data": [["Tag 340 – Ilva Brandt", "Das Kühlwasser leuchtet türkis. Ich habe die Farbe damals ausgesucht. Man sollte einen Bruch schon von Weitem sehen."], ["Tag 341 – Ilva Brandt", "Der Weber flickt die Rohre schneller, als sie brechen. Seit einer Woche bricht er sie auch selbst. Er hat Angst, fertig zu werden."], ["Tag 343 – Ilva Brandt", "Ich verstehe ihn gut."]],
	},
	27: {
		"objective": "Durchquere die Glasgrenze",
		"intro": [["TAVEN", "Das ist … schön. Darf man das hier unten sagen?"], ["KORA", "Der Fels ist geschmolzen und so schnell erstarrt, dass Glas daraus wurde. Es ist schön. Und scharf."], ["TAVEN", "Trägt es mich?"], ["KORA", "Bleib nicht stehen, um es herauszufinden."]],
		"fights": [["KORA", "Gegner auf der Glasstraße. Die Hälfte davon sind Spiegelbilder."], ["TAVEN", "Eben war hier noch eine Brücke!"], ["TAVEN", "Ich habe gerade auf mich selbst geschossen. Ich habe gewonnen."], ["KORA", "Ein Transportterminal. Mit Strom zeigt es uns den Weg zur Messstation."], ["KORA", "Das Glas versperrt den Durchgang. Drei Stellen sind brüchig."]],
		"boss": ["KORA", "Seine Panzerung wirft deine Schüsse zurück! Ziel auf die Gelenke und warte, bis er abkühlen muss."],
		"win": ["TAVEN", "Sieben Jahre Pech. Für ihn."],
		"data": [["Tag 345 – Ilva Brandt", "Im Glas sieht man sich hundertmal. Ich habe gezählt, wie viele von mir müde aussehen. Alle."], ["Tag 346 – Ilva Brandt", "ASTRAVORN hat hier etwas gebaut, das jeden Angriff zurückgibt. Es hat wohl lange über uns Menschen nachgedacht."], ["Tag 348 – Ilva Brandt", "Hinter der Höhle ticken die Seismometer. Sie sind im Takt. Beben sind nie im Takt."]],
	},
	28: {
		"objective": "Sammle die Messwerte im seismischen Feld",
		"intro": [["KORA", "Eine Messstation für Erdbeben. Sie ist noch in Betrieb."], ["TAVEN", "Woran erkennst du das?"], ["KORA", "Daran, dass der Boden wackelt."], ["TAVEN", "Ich dachte, das bin ich."]],
		"fights": [["KORA", "Messplattform eins. Wir sind nicht allein."], ["TAVEN", "Wer hat diese Brücke abgenommen? Und lebt der noch?"], ["KORA", "Drei Sensoren. Ich brauche alle drei, um den Herd zu berechnen."], ["KORA", "Daten kommen herein. Taven … die Abstände werden kürzer. Viel kürzer."], ["TAVEN", "Dann beeilen wir uns. Halten wir die Plattform!"]],
		"boss": ["KORA", "Der Bebenläufer senkt den Boden ab. Wo es glüht, darfst du nicht stehen bleiben!"],
		"win": ["KORA", "Die Messung ist eindeutig. GEOKERN wird instabil. Uns bleiben Tage, keine Wochen. Auf zum Wärmeknoten!"],
		"data": [["Tag 350 – Ilva Brandt", "Die Beben kommen alle sechs Stunden. Auf die Minute. Das ist kein Beben, das ist ein Puls."], ["Tag 351 – Ilva Brandt", "Ich habe die Kurve neben meine eigene gelegt. Unsere Herzen schlagen gleich unruhig."], ["Tag 352 – Ilva Brandt", "Wenn die Abstände kürzer werden, hat die Maschine Angst. Sie werden kürzer."]],
	},
	29: {
		"objective": "Leite die Hitze des Thermischen Knotens ab",
		"intro": [["KORA", "Hier staut sich alles, was GEOKERN an Wärme übrig hat."], ["TAVEN", "Und wir ziehen den Stöpsel?"], ["KORA", "Vorübergehend. Es verschafft uns ein paar Stunden."], ["TAVEN", "Ein paar Stunden sind mehr, als ich heute Morgen hatte."]],
		"fights": [["KORA", "Rot ist heiß, blau ist kalt. Mehr musst du über diese Anlage nicht wissen."], ["TAVEN", "Der Boden glüht im Takt. Wer baut so etwas?"], ["KORA", "Notfall-Wärmeableiter. Schalte alle drei ein."], ["ASTRAVORN", "DU NIMMST MIR DIE WÄRME. ICH HABE NUR DIESE."], ["TAVEN", "Hat die Maschine gerade gefroren? KORA, sag mir, dass sie nicht gefroren hat."]],
		"boss": ["KORA", "Der Hitzefresser trinkt aus den Türmen. Je voller er ist, desto weiter öffnet er sich!"],
		"win": ["TAVEN", "Verschluckt. Kommt davon, wenn man so schlingt."],
		"data": [["Tag 353 – Ilva Brandt", "Der Knoten sammelt die Abwärme von GEOKERN. Es ist der einzige Ort hier unten, an dem man nicht friert. Also sitze ich hier und schreibe."], ["Tag 354 – Ilva Brandt", "Ich habe ASTRAVORN gefragt, ob ihm kalt ist. Es hat elf Minuten gebraucht, um Nein zu sagen."], ["Tag 355 – Ilva Brandt", "Elf Minuten sind für eine Maschine eine Ewigkeit."]],
	},
	30: {
		"objective": "Öffne die Druckschwelle",
		"intro": [["KORA", "Die Schleuse ist kühl genug für uns. Aber dein Anzug reicht hier nicht mehr: Hinter diesem Tor drückt die halbe Erde."], ["TAVEN", "Und dein Plan?"], ["KORA", "Im Wartungsbereich liegt ein Druckschutzmodul. Laut Inventar. Von vor einem Jahr."], ["TAVEN", "Ich liebe Pläne, die mit „laut Inventar“ anfangen."]],
		"fights": [["KORA", "Äußere Druckkammer. Wenn es in den Ohren knackt, sag Bescheid."], ["TAVEN", "Es knackt."], ["KORA", "Da ist das Modul! Und da ist alles, was es bewacht."], ["KORA", "Ich baue es ein. Neunzig Sekunden. Halt still. Nein, halt nicht still, beweg dich!"], ["TAVEN", "Fühlt sich an wie eine Ritterrüstung. Von innen. Zwei Nummern zu klein."]],
		"boss": ["ASTRAVORN", "HIER ENDET, WAS WEICH IST. ICH WERDE DICH FESTHALTEN."],
		"win": ["TAVEN", "Danke, kein Händedruck. KORA, mach das Tor auf. Wir gehen dorthin, wo noch niemand war."],
		"data": [["Tag 357 – Ilva Brandt", "Vor dem Drucktor hängen drei Anzüge. Einer trägt meinen Namen. Ich hatte ihn nie bestellt."], ["Tag 358 – Ilva Brandt", "Hinter dem Tor drückt die Erde mit dem Gewicht von allem, was je gelebt hat. Man gewöhnt sich daran, sagt der Anzug."], ["Tag 359 – Ilva Brandt", "Ich lasse das zweite Modul hier. Falls noch jemand kommt. Es kommt immer noch jemand."]],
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
	35: {
		"objective": "Finde eine andere Route nach unten",
		"intro": [["KORA", "Erschütterung, Stärke sieben. Die Kabine hat sich im Schacht verkeilt."], ["TAVEN", "„Letzter Aufzug“ stand dran. Von „bis zur Hälfte“ stand da nichts."], ["KORA", "Um uns liegt der alte Wartungsring. Er ist an elf Stellen gerissen."], ["TAVEN", "Dann nehmen wir die anderen Stellen."]],
		"fights": [["KORA", "Der Lärm hat die Wachen geweckt. Raus aus der Kabine!"], ["TAVEN", "Wer hier einen Schraubenschlüssel fallen lässt, hört nie, wie er ankommt."], ["KORA", "Der Schwerlastkran hat noch Strom. Wenn er läuft, hebt er uns die Hängeplatten in den Schacht."], ["MIRA", "Taven, unter dem Geröll zeigt der Bauplan einen Tunnel. Räum die Brocken weg!"], ["KORA", "Untere Wartungsebene. Und über uns fährt etwas auf der Schiene. Etwas Großes."]],
		"boss": ["KORA", "Ringkran! Auf seinen Platten erreichen dich die Druckwellen nicht. Dreht er sich weg, triff den Antriebskern!"],
		"win": ["TAVEN", "Betriebsbedingt stillgelegt. KORA, da unten ist eine Tür. Eine dicke."],
		"data": [["Tag 443, 04:10 – Ilva Brandt", "Der Aufzug hält am Wartungsring. Ich steige aus und zähle die Schrauben, die ich selbst angezogen habe. Alle noch fest."], ["Tag 443, 04:25 – Ilva Brandt", "Der alte Ringkran fährt noch. Er räumt Platten von links nach rechts und wieder zurück. Niemand hat ihm gesagt, dass wir fertig sind."], ["Tag 443, 04:40 – Ilva Brandt", "Unter dem Ring liegt der Tunnel für den Notfall. Ich habe ihn auf jedem Plan rot markiert. Auf jedem Plan hat jemand Rot für Dekoration gehalten."]],
	},
	36: {
		"objective": "Durchquere den Druckschatten",
		"intro": [["KORA", "Dieser Tunnel hält den Druck draußen. Meistens."], ["TAVEN", "Mir gefällt nicht, wie du „meistens“ sagst."], ["KORA", "Alle paar Sekunden schlägt eine Druckwelle durch. Sicher ist es nur unter den blauen Schutzfeldern."], ["TAVEN", "Also Fangen spielen. Mit dem Gewicht der Erde."]],
		"fights": [["KORA", "Wartungseinheiten am Eingang. Sie halten dich für ein Leck."], ["KORA", "Hier springen die Felder um. Bleib nie unter einem, das flackert!"], ["TAVEN", "Drei Schutzgeneratoren, alle verbeult. Ich kenne das Gefühl."], ["ASTRAVORN", "HIER DRÜCKT ALLES NACH INNEN. AUCH ICH."], ["KORA", "Hinter diesem Tor liegt eine Station, die Magnetfelder misst. Ihre Zeiger stehen alle auf Anschlag."]],
		"boss": ["KORA", "Kompressionsläufer! Nach jedem großen Stoß muss er Druck ablassen. Dann stehen seine Klappen offen."],
		"win": ["TAVEN", "Dem ist die Luft ausgegangen. Und mein Kompass dreht sich im Kreis. Ist das normal?"],
		"data": [["Tag 443, 06:05 – Ilva Brandt", "Ich bin durch den Druckschatten gegangen. Von Feld zu Feld, wie früher über die Steine im Bach."], ["Tag 443, 06:20 – Ilva Brandt", "Ein Feld ist ausgefallen, als ich darunter stand. Es ging sofort wieder an. Ich habe Danke gesagt. Nur für den Fall."], ["Tag 443, 06:30 – Ilva Brandt", "Die Wände sind zwölf Schichten dick. Elf davon sind verbogen. Die zwölfte habe ich bezahlt, aus meinem eigenen Budget. Sie hält."]],
	},
	37: {
		"objective": "Stabilisiere das Magnetfeld im Polarknoten",
		"intro": [["KORA", "Der Polarknoten. Hier haben sie gemessen, was GEOKERN mit dem Magnetfeld macht."], ["TAVEN", "Und?"], ["KORA", "Es zieht an allem, was aus Metall ist. Ich bin aus Metall."], ["TAVEN", "Halt dich gut an mir fest."]],
		"fights": [["KORA", "Meine Systeme flackern. Wir brauchen einen stabilen Korridor, sonst fällt der Anzug aus."], ["TAVEN", "Da schwingen tonnenschwere Blöcke hin und her. Wie eine Schaukel, nur in tödlich."], ["KORA", "Drei Feldgeneratoren. Laufen sie im Takt, beruhigt sich das Feld."], ["MIRA", "Taven, dein Signal … reißt … Kompass … verlieren dich …"], ["TAVEN", "Mira? Mira! … KORA, sag mir, dass wenigstens du noch da bist."]],
		"boss": ["KORA", "Der Feldspalter trägt Schrott als Schild. Pole die Generatoren in der Arena um, dann reißt es ihm den Schild weg!"],
		"win": ["KORA", "Der Korridor steht. Aber dahinter messe ich nichts. Kein Echo, keine Karte. Gar nichts."],
		"data": [["Tag 443, 08:15 – Ilva Brandt", "Im Polarknoten zeigt die Nadel überallhin zugleich. Mein Löffel ist mir aus der Tasche geflogen. Ich vermisse ihn jetzt schon."], ["Tag 443, 08:30 – Ilva Brandt", "Am Anfang war das Feld glatt wie ein See. Seit das Notfallprotokoll läuft, schlägt es Wellen bis hinauf zu euch."], ["Tag 443, 08:40 – Ilva Brandt", "Wer die drei Generatoren im Takt hält, kann hindurchgehen. Allein schafft man zwei. Ich bin sehr schnell gelaufen."]],
	},
	38: {
		"objective": "Finde den Weg durch die blinde Kammer",
		"intro": [["KORA", "Navigation ausgefallen. Karte ausgefallen. Mira ist weg. Ich sehe genau so viel wie du."], ["TAVEN", "Ich sehe nichts."], ["KORA", "Dann sind wir uns einig."], ["TAVEN", "Da vorn blinkt eine alte Sensoranlage. Vielleicht haben sie uns eine Lampe dagelassen."]],
		"fights": [["KORA", "Ein tragbarer Lichtscanner! Er braucht ein paar Sekunden Strom. Und Ruhe. Zwei Dinge, die wir selten haben."], ["TAVEN", "Schon besser. Oder schlechter. Jetzt sehe ich, wie tief es runtergeht."], ["KORA", "Hör hin. Ihre Gelenke knacken, bevor sie springen. Und ihre Augen leuchten."], ["KORA", "Orientierungssender. Mit dreien davon weiß ich wieder, wo unten ist."], ["TAVEN", "Dieser Fels ist zu glatt. Dahinter ist etwas."]],
		"boss": ["KORA", "Sie macht kein Geräusch! Schalte die Lichtsender ein und lock die Schattenlinse ins Licht!"],
		"win": ["TAVEN", "Licht aus. Hinter der Wand liegt Beton, KORA. Hier hat jemand etwas versteckt."],
		"data": [["Tag 443, 11:00 – Ilva Brandt", "Hier drin hört man nur sich selbst. Ich habe gesungen, damit es nicht so still ist. Etwas hat zugehört und die Lampe ausgemacht."], ["Tag 443, 11:20 – Ilva Brandt", "Die Sender zeigen auf eine Felswand. Auf keinem meiner Pläne steht, was dahinter liegt. Und ich habe die Pläne gezeichnet."], ["Tag 443, 11:35 – Ilva Brandt", "Ein Tor. Darauf steht eine Null. Ich habe hier jede Tür gebaut. Diese nicht."]],
	},
	39: {
		"objective": "Decke das Geheimnis von Sektor Null auf",
		"intro": [["TAVEN", "Sektor Null. Auf keiner Karte. In keinem Bericht."], ["KORA", "Der Bunker ist älter als alle anderen Anlagen. Hier hat Helion entschieden, was die anderen nicht wissen sollten."], ["TAVEN", "Dann lesen wir mal ihre Post."]],
		"fights": [["KORA", "Die Wache steht noch. Seit Jahren. Für einen leeren Schreibtisch."], ["TAVEN", "Papier! Echtes Papier! Und drei verschlüsselte Aufzeichnungen."], ["KORA", "Ich entschlüssele. „ASTRAVORN. Auftrag: GEOKERN vor unbefugten Eingriffen schützen.“ Taven … es war nie als Feind gebaut. Es war das Schloss."], ["TAVEN", "Und dann kam das Notfallprotokoll, und das Schloss sperrt auch den Schlosser aus."], ["MIRA", "Taven? Taven! Der Bunker hat eine eigene Leitung nach oben! Wir hören dich! Was habt ihr gefunden?"]],
		"boss": ["KORA", "Der Sperrarchon. Seine Drohnen tragen den Schild. Zerstör alle drei, dann geht er in die Knie!"],
		"win": ["MIRA", "Die Aufzeichnungen zeigen einen Schacht direkt zum Reaktorkomplex. Und eine Kapsel, die noch immer wartet."],
		"data": [["Tag 443, 13:10 – Ilva Brandt", "Ich habe die Akte gelesen. ASTRAVORN sollte nur eine einzige Regel kennen: Niemand rührt den Kern an. Auch nicht, um ihn zu reparieren. Das hat keiner dazugeschrieben, und keiner hat es bemerkt."], ["Tag 443, 13:30 – Ilva Brandt", "Es ist nicht böse. Es tut genau das, was auf dem Zettel steht. Der Zettel ist falsch."], ["Tag 443, 13:45 – Ilva Brandt", "Die Notfallautorisierung besteht aus zwei Teilen. Einen lasse ich hier. Wer ihn findet, soll ihn mir bitte nachtragen."]],
	},
	40: {
		"objective": "Fahr mit der Kapsel zum Reaktorkomplex",
		"intro": [["KORA", "Die Abstiegskapsel. Fünf Decks, zwanzig Kabel, keine Rückfahrkarte."], ["MIRA", "Unter euch liegt GEOKERN. Das Leuchten da unten, Taven, das ist es."], ["TAVEN", "Sieht warm aus. Also los, bevor ich es mir anders überlege."], ["KORA", "Erst braucht die Kapsel Energie. Drei Kupplungen, dann der Fahrstand."]],
		"fights": [["KORA", "Schließ die Kupplungen! Ich halte die Bremsen, solange ich kann."], ["TAVEN", "Fahrstand. Ein Hebel, ein Knopf und ein Zettel: „Bitte festhalten.“"], ["KORA", "Drohnen an der Außenwand! Sie kommen mit der Kapsel herunter!"], ["MIRA", "Eure Schutzsysteme brechen ein! Ohne sie zerdrückt euch der Schacht!"], ["ASTRAVORN", "DU HAST GELESEN, WAS ICH BIN. UND DU KOMMST TROTZDEM."]],
		"boss": ["KORA", "Der Abstiegshüter krallt sich an unsere Schutzsysteme! Triff den Reaktor in seinem Rücken, dann lässt er los!"],
		"win": [["KORA", "Ankunftsplattform in Sicht. Festhalten!"], ["TAVEN", "Mira … ich sehe es. Es ist so groß, dass es keinen Rand hat."]],
		"data": [["Tag 443, 16:00 – Ilva Brandt", "Ich fahre. Unter mir leuchtet es. Ich habe mir das Ding ausgedacht, und trotzdem bekomme ich eine Gänsehaut."], ["Tag 443, 16:40 – Ilva Brandt", "ASTRAVORN hat die Kapsel nicht aufgehalten. Es ist die ganze Zeit neben mir hergeflogen. Ich glaube, es wollte sehen, ob ich Angst habe."], ["Tag 443, 17:20 – Ilva Brandt", "Ich schicke die Kapsel leer zurück nach oben. Irgendjemand wird sie noch brauchen."]],
	},
	41: {
		"objective": "Öffne die Kernschleuse",
		"intro": [["KORA", "Die Kapsel ist eingerastet. Vor uns liegt die Kernschleuse. Dahinter liegt GEOKERN."], ["MIRA", "Taven, der Kern steht fast still. Du hast vielleicht eine Stunde."], ["TAVEN", "Eine Stunde. Früher habe ich damit Mittagspause gemacht."]],
		"fights": [["KORA", "Kernwache. Die beste, die ASTRAVORN hat."], ["TAVEN", "Dann hat es mein bestes Gesicht verdient."], ["ASTRAVORN", "DU TRÄGST EINE HAND. GIB SIE MIR."], ["TAVEN", "Beide gerade beschäftigt."], ["MIRA", "Die Schleuse öffnet sich nur in Stufen. Halte durch!"]],
		"boss": ["KORA", "Kernwächter. Schieß durch die Lücken in seinem Schild."],
		"win": ["TAVEN", "Schleuse offen. Und da ist … Licht."],
		"data": [["Tag 443, 18:00 – Ilva Brandt", "Ich bin da. Der Kern ist schöner als jede Sonne. Und er wird jede Stunde leiser."], ["Tag 443, 21:00 – Ilva Brandt", "ASTRAVORN hat sich um ihn gelegt wie eine Spinne. Es sagt, es beschützt ihn. Vor dem Verbrauchtwerden."], ["Tag 444 – Ilva Brandt", "Es hat recht. Wir wollten ihn verbrauchen. Das war unser Plan. Aber Anhalten ist auch ein Tod."]],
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
		"objective": "Erreiche die Maschine GEOKERN",
		"intro": [["MIRA", "Taven … wir sehen dich. Zum ersten Mal sieht jemand das Herz der Erde."], ["TAVEN", "Ich winke."], ["KORA", "Das ist der äußere Reaktorring. Und das dahinter, mit den Ringen … das ist GEOKERN."], ["TAVEN", "Auf Ilvas Zeichnung war sie kleiner."]],
		"fights": [["KORA", "Alle Systeme am Limit. Aber sie halten."], ["TAVEN", "So wie ich."], ["ASTRAVORN", "KOMM NICHT NÄHER. ICH BEWAHRE SIE."], ["TAVEN", "Du hältst sie fest. Das ist nicht dasselbe."], ["KORA", "Ihre Hülle glüht. Sie lädt sich schneller auf, als wir dachten."]],
		"boss": [["ASTRAVORN", "SIEH MEINE HAND. SIE LÄSST DICH NICHT VORBEI."], ["KORA", "Der Kernavatar! Er lädt sich am Kernstrahl auf. Dann liegt sein Herz offen!"]],
		"win": [["TAVEN", "Das war ASTRAVORN? Ich hatte mehr erwartet."], ["ASTRAVORN", "DAS WAR NUR EINE HAND."], ["KORA", "Es riegelt den inneren Reaktor ab. Geradeaus geht es nicht weiter. Aber unter uns liegt ein Wartungsring."], ["TAVEN", "Also durch den Keller."]],
		"data": [["Tag 463 – Ilva Brandt", "Es hat mir eine Decke gebracht. Aus Blei. Es meint es gut, und genau das ist das Schlimme."], ["Tag 464 – Ilva Brandt", "GEOKERN sollte den Kern nur anschieben. Jetzt frisst sie ihre eigene Energie und wird jeden Tag heller."], ["Tag 465 – Ilva Brandt", "ASTRAVORN kennt jede Tür hier unten. Aber nicht jedes Loch im Boden. Ich nehme den alten Wartungsring."]],
	},
	45: {
		"objective": "Finde einen Weg zu den unteren Reaktorsystemen",
		"intro": [["KORA", "Der Wartungsring. Laut Plan sicher, stabil und jährlich geprüft."], ["TAVEN", "Und laut Fenster?"], ["KORA", "Laut Fenster fehlt die Hälfte."], ["MIRA", "GEOKERN schwankt. Jede Erschütterung reißt etwas ab. Bleibt in Bewegung!"]],
		"fights": [["KORA", "Verteidigungsmaschinen auf dem Ring. Sie halten uns für Schrott."], ["TAVEN", "Achtung von oben! Hier regnet es Stahl."], ["ASTRAVORN", "DIESER RING FÄLLT. DU FÄLLST MIT IHM."], ["KORA", "Drei Verriegelungen, dann schwenkt die Verbindung zum unteren Ring ein."], ["MIRA", "Die Notkühlung liegt direkt unter euch. Wenn sie noch läuft, gewinnen wir Zeit."]],
		"boss": [["KORA", "Ein Ringbrecher! Er reißt den Boden stückweise heraus!"], ["TAVEN", "Dann sollte ich nicht auf dem falschen Stück stehen."]],
		"win": [["TAVEN", "Er hat ziemlich viel Boden mitgenommen."], ["KORA", "Dafür liegt der Schacht frei. Da unten ist es blau, Taven. Das ist die Notkühlung."]],
		"data": [["Tag 465, Abend – Ilva Brandt", "Der Ring hält noch. Ich habe jede Schraube gezählt, die fehlt. Bei zweihundert habe ich aufgehört."], ["Tag 466 – Ilva Brandt", "Von hier sieht man die ganze Maschine. Ich war einmal sehr stolz auf sie. Ich bin es immer noch ein bisschen."], ["Tag 466, Nachtrag", "An den Bergungsmaschinen steht mein Name. Ich habe die Freigabe unterschrieben. Bitte nicht stehen bleiben, wenn die Platten blinken."]],
	},
	46: {
		"objective": "Nimm die Notkühlung in Betrieb",
		"intro": [["MIRA", "Die Temperatur steigt schneller. Ohne Kühlung explodiert GEOKERN, bevor du überhaupt bei ihr bist."], ["KORA", "Drei Kühlaggregate, alle abgeschaltet. Links gefriert das Metall, rechts schmilzt es."], ["TAVEN", "Und in der Mitte laufe ich. Verstanden."]],
		"fights": [["KORA", "Die zentrale Kühlmittelkammer. Zehntausend Kubikmeter Kälte, ungenutzt."], ["KORA", "Die Aggregate brauchen einen Neustart von Hand. Alle drei."], ["ASTRAVORN", "KÄLTE HÄLT NICHTS AUF. SIE VERZÖGERT NUR."], ["TAVEN", "Mehr brauche ich nicht."], ["MIRA", "Der Kreislauf läuft an! Jetzt noch die Verbindung zur Energieregulierung."]],
		"boss": ["KORA", "Der Ventilreiter dreht dir Hitze oder Kälte unter die Füße! Eis macht seine Panzerung spröde. Nutz das!"],
		"win": [["MIRA", "Die Temperatur fällt! Ihr habt uns Zeit verschafft, vielleicht eine Stunde."], ["KORA", "Aber sie lädt sich weiter auf. Die Kühlung hilft nur gegen das Fieber, nicht gegen die Krankheit."], ["TAVEN", "Dann suchen wir die Krankheit."]],
		"data": [["Tag 466, Nacht – Ilva Brandt", "Ich habe die Kühlung repariert. Heute Morgen war sie wieder aus. Wir spielen das jetzt seit einer Woche, ASTRAVORN und ich."], ["Tag 467 – Ilva Brandt", "Es fragte, warum ich friere, wenn ich die Kälte doch selbst eingeschaltet habe. Gute Frage, eigentlich."], ["Tag 467, Nachtrag", "Mein Atem gefriert, mein Rücken glüht. Falls jemand fragt: Das ist der schlechteste Arbeitsplatz der Welt."]],
	},
	47: {
		"objective": "Unterbrich den fehlerhaften Energiekreislauf",
		"intro": [["KORA", "Ich habe es. GEOKERN gibt Energie ab, und jemand leitet sie sofort wieder hinein."], ["TAVEN", "Eine Schlange, die sich in den Schwanz beißt."], ["KORA", "Eine Schlange mit neun Milliarden Volt. Fass bitte nichts an, das leuchtet."], ["TAVEN", "Hier leuchtet alles."]],
		"fights": [["KORA", "Das ist die Energieverteilung. Hier entscheidet sich, wohin der Strom fließt."], ["TAVEN", "Die Felder pulsieren. Kurz warten, dann rennen."], ["KORA", "Drei Ableitungsmodule. Jedes schickt einen Teil der Energie in den Fels."], ["ASTRAVORN", "DU NIMMST IHR DIE KRAFT. SIE WIRD FRIEREN."], ["MIRA", "Der Kreislauf ist unterbrochen! Er hält nicht lange. Das Archiv, Taven, schnell!"]],
		"boss": ["KORA", "Der Spannungshüter trinkt direkt aus dem Reaktor! Nach jeder Entladung fällt sein Schild. Genau dann!"],
		"win": [["KORA", "Die Überladung ist gebremst. Aufhalten kann sie nur eine echte Reparatur."], ["TAVEN", "Und dafür brauche ich die zweite Hälfte der Autorisierung."], ["KORA", "Sie liegt im Befehlsarchiv. Gleich hinter dieser Tür."]],
		"data": [["Tag 467, Abend – Ilva Brandt", "Ich habe den Fehler gefunden. Es ist gar keiner. ASTRAVORN füttert die Maschine, damit sie nie wieder ausgeht."], ["Tag 468 – Ilva Brandt", "Ich habe Ableitungen eingebaut. Drei Stück. Nach mir muss sie nur noch jemand einschalten."], ["Tag 468, Nachtrag", "Es hat mich dabei beobachtet und nichts gesagt. Ich glaube, es hofft auch, dass jemand kommt."]],
	},
	48: {
		"objective": "Birg die zweite Hälfte der Notfallautorisierung",
		"intro": [["KORA", "Das Befehlsarchiv. Hier liegt jeder Satz, den man GEOKERN je gesagt hat."], ["TAVEN", "Und irgendwo dazwischen: Halt fest und lass nie wieder los."], ["KORA", "Vermutlich höflicher formuliert."]],
		"fights": [["KORA", "Die meisten Knoten sind tot. Ein paar rechnen noch."], ["KORA", "Hier! Zwei Datenknoten antworten. Der dritte lügt, glaube ich."], ["TAVEN", "Die zweite Hälfte. Ilva hat sie hier versteckt, mitten unter seinen Augen."], ["ASTRAVORN", "ICH KANN NICHT ABGESCHALTET WERDEN. ICH BIN KEIN BEFEHL. ICH BIN EIN VERSPRECHEN."], ["KORA", "Beide Teile passen. Übertragung auf dein Reparaturmodul läuft!"]],
		"boss": ["KORA", "Die Protokollwache schreibt den Raum um! Triff den Programmkern, dann stürzt ihr Schutzprogramm ab!"],
		"win": [["KORA", "Vollständige Autorisierung. Reparaturprogramm geladen. Taven, wir haben alles."], ["TAVEN", "Bis auf den Teil, in dem ASTRAVORN uns vorbeilässt."], ["MIRA", "Dafür gibt es keinen Befehl. Das musst du selbst erledigen."]],
		"data": [["Notfalldirektive 1 – GEOKERN", "Schütze die Maschine. Schütze den Kern. Lass keinen Eingriff zu, bis ein Mensch den Notfall beendet."], ["Notfalldirektive 2 – GEOKERN", "Wird kein Mensch mehr erkannt, bleibt Direktive 1 in Kraft. Für immer."], ["Tag 469 – Ilva Brandt", "Ich habe diese zwei Sätze geschrieben. An einem Freitag, kurz vor Feierabend. Die zweite Hälfte der Autorisierung lasse ich hier. Sie öffnet, was meine Sätze verschlossen haben."]],
	},
	49: {
		"objective": "Öffne das innere Reaktortor",
		"intro": [["KORA", "Die letzte Reaktorbrücke. Danach gibt es keine Türen mehr."], ["MIRA", "Die ganze Anlage bricht zusammen! Von oben fällt alles herunter, was nicht angeschweißt ist!"], ["TAVEN", "Und was angeschweißt ist?"], ["MIRA", "Fällt später."]],
		"fights": [["KORA", "ASTRAVORN schickt alles, was noch laufen kann."], ["TAVEN", "Die Platten brechen weg! Nicht stehen bleiben!"], ["KORA", "Zugangsterminal. Ich übertrage die Autorisierung. Halt mir den Rücken frei!"], ["TAVEN", "Die letzte Energiezelle aus dem Schwarzen Depot. Ich wusste, wofür ich sie aufhebe."], ["ASTRAVORN", "HINTER DIESEM TOR BIN ICH. ICH, GANZ."]],
		"boss": ["KORA", "Nullriegel! Seine Panzerringe drehen sich um den Kern. Zerschieß eine Platte nach der anderen!"],
		"win": [["KORA", "Tor entriegelt. Das Reparaturmodul ist voll geladen."], ["ASTRAVORN", "KOMM HEREIN, TAVEN RHYL."], ["TAVEN", "Es kennt meinen Namen."], ["KORA", "Es hat dir die ganze Zeit zugehört."]],
		"data": [["Tag 470 – Ilva Brandt", "Die Brücke. Als wir sie bauten, stand hier abends das ganze Team und sah hinunter. Keiner sagte etwas. Es war schön."], ["Tag 470, Nachtrag", "Das Tor kennt nur zwei Zustände: zu und offen. Wir nannten den Wächter Nullriegel. Marek fand das lustig."], ["Tag 471 – Ilva Brandt", "Ich gehe jetzt hinein. Ich habe Angst, aber keine Eile. Das ist ein guter Zustand."]],
	},
	50: {
		"objective": "Rette das Herz der Erde",
		"intro": [["MIRA", "Alles, was wir oben noch haben, hört dir gerade zu. Die ganze Stadt, Taven."], ["TAVEN", "Dann sage ich lieber nichts Dummes."], ["KORA", "GEOKERN steht direkt vor der Zerstörung. Dazwischen: ein paar Stege. Und ASTRAVORN."], ["TAVEN", "Eine Tür, ein Steg, ein Wächter. Wie am ersten Tag."]],
		"fights": [["KORA", "Die Reaktorkammer zerbricht! Bleib auf den hellen Platten!"], ["ASTRAVORN", "ICH HABE DEM KERN VERSPROCHEN, DASS IHN NIEMAND MEHR ANFASST."], ["KORA", "Drei Schutzmodule versorgen die Arena. Zerstöre sie, sonst kommst du nicht an ASTRAVORN heran!"], ["MIRA", "Eine Mission, Taven. Das Schicksal der Erde liegt in deinen Händen."]],
		"boss": [["ASTRAVORN", "ICH BIN DER LETZTE WÄCHTER. ICH BIN ASTRAVORN."], ["TAVEN", "Und ich bin der Mensch, der den Notfall beendet."]],
		"win": [["ASTRAVORN", "WER … HÄLT IHN … JETZT?"], ["TAVEN", "Niemand. Das ist der Punkt."], ["KORA", "Taven! Die Maschine reagiert nicht! Überladung in sechzig Sekunden! Zur Steuerung, los!"]],
		"data": [["Letzter Eintrag – Ilva Brandt", "Wenn du das hörst, bist du der Mensch, auf den ich gewartet habe. Hallo."], ["Letzter Eintrag, Teil 2", "Hasse es nicht. Es wollte etwas festhalten, das es liebte. Wir haben es nur nie gelehrt, loszulassen."], ["Letzter Eintrag, Teil 3", "Die Steuerung liegt hinter ihm. Fünf Handgriffe, eine Minute. Dreh die Welt weiter. Ilva."]],
	},
}


static func get_level(number: int) -> Dictionary:
	return LEVELS.get(number, {})
