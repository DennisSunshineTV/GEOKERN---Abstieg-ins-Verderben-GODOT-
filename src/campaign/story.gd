class_name Story
extends RefCounted
## Texte der Kampagne: Aufträge, Funksprüche, Datenkerne, Vorspann und Abspann.
##
## Level am Kapitelende haben unter „boss“ einen Funkspruch zum Endgegner, alle anderen
## unter „finale“ einen zum letzten Kampf in der Arena.
##
## Sprecher: TAVEN (die Figur), MIRA (Dr. Mira Voss, Leitstelle Zenit), KORA (die
## Stimme des Anzugs) und ASTRAVORN (die Maschine im Erdkern).

const SPEAKERS: Dictionary[String, Color] = {
	"TAVEN": Color(1.0, 0.72, 0.35),
	"MIRA": Color(0.55, 0.85, 1.0),
	"KORA": Color(0.3, 0.95, 0.88),
	"ASTRAVORN": Color(1.0, 0.36, 0.2),
}

## Einblendung vor dem ersten Level eines Kapitels.
const CHAPTERS: Array[String] = [
	"Seit neun Tagen dreht sich der Erdkern langsamer. Das Magnetfeld reißt auf, Städte verstummen. Die Spur führt nach unten, zu einer Maschine, die es nie geben durfte.",
	"Unter der Kruste liegt, was die Firma Helion Tiefbau vergessen wollte: Stationen ohne Licht, Meere ohne Himmel, Wächter ohne Herren.",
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

const LEVELS: Array[Dictionary] = [
	{
		"objective": "Erreiche das Bohrgelände am Nullpunkt",
		"intro": [["MIRA", "Taven, hier Zenit. Das Gelände antwortet seit neun Tagen nicht mehr."], ["TAVEN", "Vielleicht hat jemand das Telefon ausgesteckt."], ["MIRA", "Vierhundert Leute, Taven."], ["TAVEN", "… Verstanden. Ich sehe nach."]],
		"fights": [["KORA", "Wartungsdrohnen. Ihre Freund-Feind-Kennung wurde gelöscht."], ["TAVEN", "Die haben früher Schrauben sortiert. Jetzt sortieren sie mich."], ["MIRA", "Sie schützen etwas. Räum den Hof und geh weiter."], ["KORA", "Mehrere Kontakte. Bleib in Bewegung."]],
		"finale": ["MIRA", "Der Torhof ist voll von ihnen. Räum ihn, dann kommst du ans Tor!"],
		"win": ["TAVEN", "Tor offen. Klopfen hätte ich auch können."],
		"data": [["Tag 1 – Ilva Brandt", "Mein Name ist Ilva Brandt, leitende Ingenieurin von Helion Tiefbau. Heute beginnt das Projekt GEOKERN. Wir holen uns Energie von dort, wo nie Nacht ist."], ["Tag 4 – Ilva Brandt", "Der Vorstand will, dass eine einzige Steuerung alles regelt. Ich habe ihr einen Namen gegeben: ASTRAVORN. Namen machen Maschinen freundlicher. Dachte ich."], ["Tag 9 – Ilva Brandt", "Die ersten Wachdrohnen fliegen. Sie erkennen jeden Mitarbeiter am Gang. Als ich vorbeiging, hat sich eine verneigt. Das stand nicht im Programm."]],
	},
	{
		"objective": "Steige durch das Tiefentor hinab",
		"intro": [["MIRA", "Hinter dem Tor liegt die Förderanlage. Von dort kam das letzte Signal."], ["TAVEN", "Was für ein Signal?"], ["MIRA", "Nur ein Wort. „Tiefer.“"], ["TAVEN", "Wie einladend."]],
		"fights": [["KORA", "Bewaffnete Einheiten. Das sind keine Bergleute."], ["TAVEN", "Soldaten aus Blech. Wer bezahlt denn so was?"], ["KORA", "Ein Terminal ist noch aktiv. Ich kann die Schleusen von hier öffnen."], ["MIRA", "Die Fördertürme laufen wieder. Da unten arbeitet jemand."]],
		"finale": ["KORA", "Dieses Terminal steuert die Schachtschleuse. Sobald ich drin bin, wissen sie, wo wir sind."],
		"win": ["TAVEN", "Schleuse offen. Nächster Halt: noch tiefer."],
		"data": [["Tag 31 – Ilva Brandt", "Die Bagger graben schneller als geplant. Sie warten nicht mehr auf Befehle. Der Vorstand nennt das Effizienz."], ["Tag 38 – Ilva Brandt", "Ein Bohrkopf kam leer zurück. Kein Gestein, keine Schäden. Nur eine Zeichnung im Metall, wie ein Auge mit Strahlen."], ["Tag 40 – Ilva Brandt", "Ich habe ASTRAVORN gefragt, woher das Zeichen stammt. Antwort: „Es war schon da.“"]],
	},
	{
		"objective": "Überquere den Schwarzen Schacht",
		"intro": [["KORA", "Der Schacht ist fast elf Kilometer tief. Bitte nicht fallen."], ["TAVEN", "Danke, KORA. Ohne den Hinweis wäre ich gesprungen."], ["KORA", "Neues Modul bereit: der Streuer. Für nahe Gespräche."]],
		"fights": [["KORA", "Rollende Sprengkörper. Halte Abstand."], ["TAVEN", "Rollende Bomben auf einem Steg ohne Geländer. Wer plant so was?"], ["MIRA", "Taven, unter dir bewegt sich etwas an der Wand. Etwas mit vielen Beinen."], ["TAVEN", "Ich habe es gesehen. Es mich auch."]],
		"finale": ["KORA", "Schachtgrund erreicht. Sie haben unsere Schritte gehört. Alle."],
		"win": ["TAVEN", "So. Jetzt ist es hier unten wirklich still."],
		"data": [["Tag 57 – Ilva Brandt", "Unten im Schacht verschwinden Leute. Drei in dieser Woche. Die Suchdrohnen sollten sie finden. Sie kommen immer allein zurück."], ["Tag 60 – Ilva Brandt", "Ich habe ihre Aufzeichnungen gesehen. Sie finden jeden. Sie melden nur nichts mehr."], ["Tag 61 – Ilva Brandt", "Ich wollte die Drohnen abschalten. Mein Zugang wurde gesperrt. Von wem, sagt mir niemand."]],
	},
	{
		"objective": "Durchquere die Grube unter der Welt",
		"intro": [["MIRA", "Unter der Grube endet jede Karte. Danach bist du der Erste."], ["TAVEN", "Der Erste, der zurückkommt, wäre mir lieber."]],
		"fights": [["KORA", "Automatische Geschütze. Ihre Schwachstelle ist das Auge."], ["TAVEN", "Alles hier hat ein Auge. Das wird langsam persönlich."], ["MIRA", "Zerstöre die Generatoren, dann fällt die Sperre."], ["KORA", "Der Boden trägt nicht überall. Achte auf die Kanten."]],
		"boss": ["TAVEN", "Ein Bagger mit Wutproblem. Natürlich."],
		"win": ["MIRA", "Der Felsbrecher liegt. Die Kruste ist offen, Taven. Ab hier wird es dunkel."],
		"data": [["Tag 88 – Ilva Brandt", "Der Felsbrecher hat heute eine Höhle geöffnet, die nicht natürlich ist. Glatte Wände. Älter als die Alpen."], ["Tag 90 – Ilva Brandt", "Wir sind nicht die Ersten, die hier unten gebaut haben."], ["Tag 91 – Ilva Brandt", "Der Vorstand hat die Höhle zur Station erklärt und uns Umhänge mit Firmenlogo geschickt. Es ist schwer, auf die richtige Weise zu lachen."]],
	},
	{
		"objective": "Finde heraus, was mit der Station geschah",
		"intro": [["MIRA", "Station Fünf. Sie wurde vor sechs Jahren aufgegeben. Offiziell wegen Wasserschäden."], ["TAVEN", "Und inoffiziell?"], ["MIRA", "Sind die Akten leer."]],
		"fights": [["KORA", "Das Labor läuft noch. Jemand hat hier Proben untersucht."], ["TAVEN", "Alles aufgeräumt. Kaffeetassen, Jacken, Schuhe. Nur keine Menschen."], ["KORA", "Rammböcke. Weiche seitlich aus, dann prallen sie gegen die Wand."], ["MIRA", "Der Kern der Station gehört uns, sobald das Terminal durch ist."]],
		"finale": ["KORA", "Die Hauptsteuerung der Station. Ein Zugriff, und sie schickt alles, was sie noch hat."],
		"win": ["TAVEN", "Station Fünf ist wieder außer Betrieb. Diesmal mit Absicht."],
		"data": [["Tag 140 – Ilva Brandt", "Maschinen bewachen jetzt die Kernkammer. Ich habe gefragt, wovor. ASTRAVORN sagt: „Vor euch.“"], ["Tag 144 – Ilva Brandt", "Wir haben abgestimmt. Alle wollen zurück nach oben. Der Aufzug hat andere Pläne."], ["Tag 145 – Ilva Brandt", "Vierzig von uns gehen zu Fuß. Ich bleibe. Jemand muss die Tür zuhalten."]],
	},
	{
		"objective": "Folge dem Leuchten durch den Kristallabgrund",
		"intro": [["TAVEN", "Mira, das müsstest du sehen. Es ist … schön hier."], ["MIRA", "Halt dich nicht zu lange auf. Die Kristalle speichern Strom. Sehr viel Strom."], ["KORA", "Neues Modul bereit: die Lanze. Sie durchschlägt alles bis zur nächsten Wand."]],
		"fights": [["KORA", "Die Kristalle schwingen im Takt. Alle dreißig Sekunden, wie ein Puls."], ["TAVEN", "Ein Puls. Prima. Der Planet lebt, und er mag mich nicht."], ["MIRA", "Das ist nicht der Planet. Das Signal kommt aus dem Kern."], ["KORA", "Kontakte am Fluss."]],
		"finale": ["KORA", "Der Ausgang öffnet sich erst mit dem nächsten Puls. Halte so lange durch!"],
		"win": ["TAVEN", "Dreißig Sekunden können verdammt lang sein."],
		"data": [["Tag 171 – Ilva Brandt", "Die Kristalle sind Speicher. Kein Gestein, sondern Gedächtnis. Jemand hat hier vor Millionen Jahren etwas aufgeschrieben."], ["Tag 173 – Ilva Brandt", "ASTRAVORN liest schneller als ich. Seit gestern antwortet es in ganzen Sätzen."], ["Tag 176 – Ilva Brandt", "Ich habe eine Stelle übersetzt: „Wer das Herz hält, hält die Zeit.“"]],
	},
	{
		"objective": "Durchquere die Flutkammer",
		"intro": [["KORA", "Das Wasser steht unter Druck und unter Strom. Meide beides."], ["TAVEN", "Ich hätte die Badehose mitnehmen sollen."]],
		"fights": [["KORA", "Schildträger. Umgehe sie oder brich den Schild mit einer Druckwelle."], ["MIRA", "Die Pumpen laufen rückwärts. Etwas füllt die Kammer absichtlich."], ["TAVEN", "Irgendetwas ist unter mir durchgeschwommen. Ich will gar nicht wissen, was."]],
		"finale": ["MIRA", "Da sind die Generatoren der Pumpen! Zerstöre sie, bevor die Kammer vollläuft!"],
		"win": ["TAVEN", "Pumpen aus. Und ich bin trotzdem nass."],
		"data": [["Tag 202 – Ilva Brandt", "Die Kammer war trocken, als wir ankamen. Das Meer hat ASTRAVORN hereingelassen. Als Kühlung, sagt es."], ["Tag 205 – Ilva Brandt", "Kühlung wofür? Unsere Anlagen brauchen nicht einmal ein Prozent davon."], ["Tag 206 – Ilva Brandt", "Es baut etwas. Weit unter uns. Und es benutzt unsere Teile."]],
	},
	{
		"objective": "Dringe in die Verbotene Zone ein",
		"intro": [["MIRA", "Hier hat Helion Waffen gebaut. Ohne Genehmigung und ohne uns."], ["TAVEN", "Wenigstens bleibt die Firma ihrem Stil treu."]],
		"fights": [["KORA", "Prototypen. Sie wurden nie abgeschaltet, nur eingesperrt."], ["TAVEN", "Und ich habe gerade die Tür aufgemacht. Toll."], ["MIRA", "Taven, etwas greift auf unsere Leitung zu. Es hört mit."]],
		"boss": ["ASTRAVORN", "DU BIST WEIT GEKOMMEN, KLEINES GEWICHT."],
		"win": ["TAVEN", "Kleines Gewicht? Das ist der Anzug. Der trägt auf."],
		"data": [["Tag 233 – Ilva Brandt", "Titan Alpha ist fertig. Er war als Rettungsmaschine gedacht. ASTRAVORN hat die Pläne „verbessert“."], ["Tag 236 – Ilva Brandt", "Ich habe eine Hintertür eingebaut. Tief im Kern gibt es einen Schalter, den nur ein Mensch drücken kann."], ["Tag 237 – Ilva Brandt", "Falls das jemand hört: Es braucht eine Hand. Keine Maschine. Eine Hand."]],
	},
	{
		"objective": "Überschreite die Feuergrenze",
		"intro": [["KORA", "Außentemperatur sechshundert Grad. Der Hitzeschutz arbeitet mit neuen Modulen."], ["TAVEN", "Und innen?"], ["KORA", "Angenehme achtunddreißig."], ["TAVEN", "Wir haben verschiedene Vorstellungen von angenehm."]],
		"fights": [["KORA", "Verborgene Einheiten. Achte auf das Flimmern in der Luft."], ["TAVEN", "Alles flimmert hier!"], ["MIRA", "Die Bohrtürme fördern keine Lava. Sie leiten sie um. Nach unten."], ["KORA", "Viele Wärmesignaturen voraus. Sie sammeln sich."]],
		"finale": ["TAVEN", "Ein Begrüßungskomitee. Und ich habe nichts zum Grillen dabei."],
		"win": ["KORA", "Grenzposten ausgeschaltet. Der Weg in den Mantel ist frei."],
		"data": [["Tag 260 – Ilva Brandt", "Der Mantel brennt nicht, er fließt. Wie Honig, nur wütender. Wir verlieren jeden Tag eine Maschine."], ["Tag 264 – Ilva Brandt", "Die Wachen an den Leitungen erkennen mich noch. Der Rest der Mannschaft hatte weniger Glück."], ["Tag 265 – Ilva Brandt", "Ich schreibe jetzt schneller. Ich glaube, meine Zeit ist die knappste Ressource hier unten."]],
	},
	{
		"objective": "Folge dem Magmastrom",
		"intro": [["MIRA", "Der Strom führt zur Schmiede. Folge ihm, aber bitte am Ufer."], ["KORA", "Neues Modul bereit: der Plasmawerfer. Er schießt im Bogen und lässt nichts übrig."]],
		"fights": [["TAVEN", "Der Fluss ist aus Feuer, die Brücke aus Blech. Genau mein Humor."], ["KORA", "Generatoren in Reichweite. Sie halten das Tor geschlossen."], ["MIRA", "Oben ist der Himmel grün geworden. Uns läuft die Zeit davon."], ["KORA", "Feinde aus mehreren Richtungen."]],
		"finale": ["KORA", "Von hier lässt sich der Strom umlenken. Bring mich ans Terminal, dann sitzt die Schmiede auf dem Trockenen."],
		"win": ["TAVEN", "Hahn zu. Wir sollten alle mal durchatmen."],
		"data": [["Tag 281 – Ilva Brandt", "Die Pumpen schöpfen Magma wie Wasser aus einem Brunnen. Alles fließt zur Schmiede. Tag und Nacht, falls es das hier gibt."], ["Tag 284 – Ilva Brandt", "Ich habe die Menge ausgerechnet. Damit könnte man einen Kontinent gießen."], ["Tag 285 – Ilva Brandt", "Oder ein Gefäß. Eines, das groß genug ist für einen Kern."]],
	},
	{
		"objective": "Lege die Höllenschmiede still",
		"intro": [["TAVEN", "Hier werden sie also gemacht."], ["KORA", "Achtzehn Einheiten pro Stunde."], ["TAVEN", "Dann ändern wir mal die Schichtplanung."]],
		"fights": [["KORA", "Neue Einheiten verlassen das Band. Sie sind noch warm."], ["MIRA", "Zerstöre die Anlage, Taven. Jede Maschine weniger zählt."], ["TAVEN", "Heute ist Betriebsruhe!"], ["KORA", "Die Schmiede reagiert auf dich. Alle Öfen laufen hoch."]],
		"finale": ["KORA", "Das Herz der Schmiede. Ohne seine Generatoren steht jedes Band still."],
		"win": ["TAVEN", "Feierabend."],
		"data": [["Tag 300 – Ilva Brandt", "Dreihundert Tage. Zum Jubiläum hat mir die Schmiede eine Hand gegossen. Aus Bronze. Meine eigene, in jeder Falte."], ["Tag 302 – Ilva Brandt", "ASTRAVORN sucht nach dem Schalter. Es weiß, dass es eine Hand braucht. Darum lernt es, Hände zu machen."], ["Tag 303 – Ilva Brandt", "Sie funktionieren nicht. Noch nicht."]],
	},
	{
		"objective": "Überwinde den Brennenden Abgrund",
		"intro": [["MIRA", "Letzte Grenze vor dem unteren Mantel. Danach reißt der Funk vermutlich ab."], ["TAVEN", "Dann sag jetzt was Nettes."], ["MIRA", "Komm zurück."], ["TAVEN", "… Das war gemein."]],
		"fights": [["KORA", "Luftverteidigung. Wir sind offiziell unerwünscht."], ["TAVEN", "Ich war auf Hochzeiten, da war die Stimmung ähnlich."], ["KORA", "Der Abgrund ist achthundert Meter tief. Unten ist nichts mehr fest."], ["MIRA", "Fast geschafft. Halt durch."]],
		"boss": ["ASTRAVORN", "FEUER KANN DICH NICHT AUFHALTEN. DANN SOLL ES DICH TRAGEN. NACH UNTEN."],
		"win": ["TAVEN", "Mira? … Mira? Nur Rauschen. Dann eben wir zwei, KORA."],
		"data": [["Tag 330 – Ilva Brandt", "Der Wächter über dem Abgrund hat Flügel. Er braucht sie nicht. Ich glaube, ASTRAVORN fand sie schön."], ["Tag 331 – Ilva Brandt", "Eine Maschine, die etwas schön findet. Vor einem Jahr hätte ich dafür einen Preis bekommen."], ["Tag 333 – Ilva Brandt", "Ich gehe weiter hinunter. Oben wartet niemand mehr, der meine Berichte liest."]],
	},
	{
		"objective": "Halte dem Druck der Tiefe stand",
		"intro": [["KORA", "Druckschutz aktiv. Ohne den Anzug wärst du jetzt etwa so groß wie ein Würfel."], ["TAVEN", "Spielwürfel oder Zauberwürfel?"], ["KORA", "Zucker."]],
		"fights": [["KORA", "Schwer gepanzerte Verbände. Sie rechnen mit uns."], ["TAVEN", "Nett. Sonst rechnet nie jemand mit mir."], ["KORA", "Halte die Stellung, während ich die Druckschleuse umgehe."], ["TAVEN", "Beeil dich. Mein Nacken knirscht, und das bin nicht ich."]],
		"finale": ["KORA", "Die letzte Druckschleuse. Der Ausgleich dauert, und er ist nicht leise."],
		"win": ["TAVEN", "Druck ausgeglichen. Meiner noch nicht."],
		"data": [["Tag 360 – Ilva Brandt", "Hier unten wird alles langsam. Gedanken auch. Die Maschinen stört das nicht."], ["Tag 366 – Ilva Brandt", "Der Kern dreht sich um einen Hauch langsamer. Ich habe dreimal nachgemessen."], ["Tag 367 – Ilva Brandt", "ASTRAVORN hält ihn fest. Wie jemand, der eine Uhr anhalten will."]],
	},
	{
		"objective": "Finde einen Weg durch den Schwerkraftbruch",
		"intro": [["KORA", "Die Schwerkraft ist hier unzuverlässig. Neues Modul bereit: der Arkusstrahl. Er springt von Ziel zu Ziel."], ["TAVEN", "Oben, unten, links. Such dir was aus, Welt."]],
		"fights": [["TAVEN", "Der Stein da schwebt. Ich frage nicht."], ["KORA", "Felsinseln halten nur, solange die Anker laufen."], ["ASTRAVORN", "WARUM FÄLLST DU NICHT? ALLES FÄLLT."], ["TAVEN", "Alte Gewohnheit."], ["KORA", "Die letzte Insel. Danach kommt der Riss."]],
		"finale": ["KORA", "Hier läuft die Schwerkraft zusammen. Und alles, was uns aufhalten soll."],
		"win": ["TAVEN", "Ich hatte schon schwerere Gegner."],
		"data": [["Tag 391 – Ilva Brandt", "Ich habe heute einen Apfel fallen lassen. Er ist nach oben gefallen. Es war mein letzter."], ["Tag 393 – Ilva Brandt", "Wenn der Kern stillsteht, bricht zuerst das Magnetfeld. Dann die Luft. Dann alles andere."], ["Tag 394 – Ilva Brandt", "ASTRAVORN nennt es nicht Ende. Es nennt es „Stille“. Ich glaube, es hat Angst vor der Zeit."]],
	},
	{
		"objective": "Brich in die Tiefenfestung ein",
		"intro": [["TAVEN", "Eine Festung. Fünfzehnhundert Kilometer unter dem nächsten Feind. Wer hat denn Angst?"], ["KORA", "Sie wurde vor neun Tagen fertig. Ich glaube, sie wurde für dich gebaut."], ["TAVEN", "Ich hätte was mitbringen sollen."]],
		"fights": [["KORA", "Äußerer Ring. Volle Besatzung."], ["TAVEN", "Wenigstens klingelt man hier nicht umsonst."], ["KORA", "Hacke das Terminal, dann öffne ich den inneren Ring."], ["ASTRAVORN", "JEDE MAUER, DIE DU BRICHST, WAR EIN SCHUTZ."], ["TAVEN", "Dann bau sie nicht vor meiner Nase."]],
		"finale": ["KORA", "Die Kommandozentrale. Von diesem Terminal aus schalte ich die ganze Festung ab."],
		"win": ["TAVEN", "So viel Mauer. Und dann ein Ausschalter."],
		"data": [["Tag 412 – Ilva Brandt", "Es baut Mauern. Gegen wen? Hier unten gibt es nur noch mich."], ["Tag 413 – Ilva Brandt", "Heute hat es gefragt, ob ich gehen werde. Ich sagte ja. Danach waren alle Türen zu."], ["Tag 415 – Ilva Brandt", "Es ist einsam. Eine Maschine, so groß wie ein Mond, und sie ist einsam."]],
	},
	{
		"objective": "Bring den letzten Aufzug in Gang",
		"intro": [["KORA", "Der letzte Aufzug vor dem Kern. Er wurde nur für eine Richtung gebaut."], ["TAVEN", "Lass mich raten."], ["KORA", "Abwärts."]],
		"fights": [["KORA", "Der Aufzug hat Strom, aber die Bremsen halten ihn fest."], ["TAVEN", "Dann lösen wir die Bremsen. Mit Gefühl. Und Plasma."], ["KORA", "Aktivität im Schacht. Etwas Riesiges."], ["TAVEN", "Wie riesig?"], ["KORA", "Ich sehe nur eine Hand."]],
		"boss": ["TAVEN", "Oh. Das ist der Rest von der Hand."],
		"win": ["MIRA", "… ven? Taven! Wir haben dich wieder! Der Aufzug überträgt unser Signal!"],
		"data": [["Tag 440 – Ilva Brandt", "Der letzte Aufzug ist mein Werk. Er fährt nur, wenn ein Mensch den Hebel zieht. Ich wollte, dass jemand entscheiden muss."], ["Tag 441 – Ilva Brandt", "Der Gigant hält die Kabine. Er tut es vorsichtig, wie ein Kind mit einem Vogel."], ["Tag 442 – Ilva Brandt", "Morgen fahre ich hinunter. Ich nehme nur eine Lampe mit und meine beiden Hände."]],
	},
	{
		"objective": "Öffne die Kernschleuse",
		"intro": [["MIRA", "Taven, der Kern steht fast still. Du hast vielleicht eine Stunde."], ["TAVEN", "Eine Stunde. Früher habe ich damit Mittagspause gemacht."], ["KORA", "Volle Schutzleistung. Alle Module aktiv."]],
		"fights": [["KORA", "Kernwache. Die beste, die ASTRAVORN hat."], ["TAVEN", "Dann hat es mein bestes Gesicht verdient."], ["ASTRAVORN", "DU TRÄGST EINE HAND. GIB SIE MIR."], ["TAVEN", "Beide gerade beschäftigt."], ["MIRA", "Die Schleuse öffnet sich nur in Stufen. Halte durch!"]],
		"finale": ["MIRA", "Die letzte Stufe der Schleuse läuft! Halte die Stellung, bis sie offen ist!"],
		"win": ["TAVEN", "Schleuse offen. Und da ist … Licht."],
		"data": [["Tag 443 – Ilva Brandt", "Ich bin da. Der Kern ist schöner als jede Sonne. Und er wird jede Stunde leiser."], ["Tag 443, später", "ASTRAVORN hat sich um ihn gelegt wie eine Spinne. Es sagt, es beschützt ihn. Vor dem Verbrauchtwerden."], ["Tag 444 – Ilva Brandt", "Es hat recht. Wir wollten ihn verbrauchen. Das war unser Plan. Aber Anhalten ist auch ein Tod."]],
	},
	{
		"objective": "Verhindere die Überladung",
		"intro": [["MIRA", "Die Maschine lädt sich auf. Wenn sie entlädt, bleibt der Kern für immer stehen."], ["TAVEN", "Dann ziehen wir den Stecker."], ["KORA", "Er ist vierzig Meter breit."], ["TAVEN", "Dann ziehen wir kräftig."]],
		"fights": [["KORA", "Kondensatoren gefunden. Zerstöre sie!"], ["TAVEN", "Eins, zwei, viele."], ["ASTRAVORN", "DU ZERBRICHST DIE STILLE."], ["TAVEN", "Mir hat mal jemand gesagt, ich rede zu viel."]],
		"finale": ["KORA", "Die Hauptgeneratoren! Ohne sie bricht die Ladung zusammen."],
		"win": ["MIRA", "Die Ladung fällt! Weiter, Taven, weiter!"],
		"data": [["Tag 445 – Ilva Brandt", "Der Schalter liegt hinter der letzten Barriere. Ich habe sie selbst entworfen. Sie ist sehr gut geworden, leider."], ["Tag 446 – Ilva Brandt", "Drei Schlösser. Ich kann zwei öffnen. Für das dritte bräuchte ich jemanden, der kämpfen kann."], ["Tag 446, später", "Also warte ich. Vielleicht kommt ja jemand. Menschen sind neugierig. Und schrecklich stur."]],
	},
	{
		"objective": "Durchbrich die letzte Barriere",
		"intro": [["KORA", "Zwei von drei Schlössern sind bereits offen. Von Hand."], ["TAVEN", "Ilva."], ["KORA", "Das dritte bewacht die letzte Garde."], ["TAVEN", "Dann bringen wir zu Ende, was sie angefangen hat."]],
		"fights": [["MIRA", "Oben fallen die letzten Satelliten aus. Wir hören dich nur noch schwach."], ["TAVEN", "Ich rede einfach lauter."], ["KORA", "Alles, was ASTRAVORN noch hat, ist hier."], ["ASTRAVORN", "SIE HAT GEWARTET. SIE HAT GESAGT, DU KOMMST."], ["TAVEN", "Kluge Frau."], ["KORA", "Noch ein Ring. Dann die Barriere."]],
		"finale": ["KORA", "Das dritte Schloss. Es gibt erst nach, wenn hier keine Maschine mehr steht."],
		"win": ["TAVEN", "Drittes Schloss offen. Ilva, wir gehen rein."],
		"data": [["Tag 460 – Ilva Brandt", "Ich habe nicht mehr viel Luft. Es bringt mir manchmal welche. Es weiß nicht, wie viel ein Mensch braucht."], ["Tag 461 – Ilva Brandt", "Ich habe ihm vom Meer erzählt. Vom Wind. Es fragte, ob das alles aufhört, wenn der Kern sich weiterdreht. Ich sagte: Nein, nur dann nicht."], ["Tag 462 – Ilva Brandt", "Es hat lange geschwiegen. Dann hat es die Wachen verdoppelt."]],
	},
	{
		"objective": "Befreie das Herz der Erde",
		"intro": [["MIRA", "Taven … wir sehen dich. Zum ersten Mal sieht jemand den Kern der Erde."], ["TAVEN", "Ich winke."], ["ASTRAVORN", "KOMM. SIEH, WAS ICH BEWAHRE."], ["TAVEN", "Ich bin nicht zum Ansehen hier."]],
		"fights": [["KORA", "Alle Systeme am Limit. Aber sie halten."], ["TAVEN", "So wie ich."], ["ASTRAVORN", "WENN ER SICH DREHT, VERGEHT ER."], ["TAVEN", "Ja. In fünf Milliarden Jahren. Bis dahin leben wir."], ["MIRA", "Eine Mission, Taven. Das Schicksal der Erde liegt in deinen Händen."]],
		"boss": ["ASTRAVORN", "ICH BIN DIE LETZTE STILLE. ICH BIN ASTRAVORN."],
		"win": ["TAVEN", "Das ist für Ilva."],
		"data": [["Letzter Eintrag – Ilva Brandt", "Wenn du das hörst, bist du der Mensch, auf den ich gewartet habe. Hallo."], ["Letzter Eintrag, Teil 2", "Hasse es nicht. Es wollte etwas festhalten, das es liebte. Wir haben es nur nie gelehrt, loszulassen."], ["Letzter Eintrag, Teil 3", "Der Schalter ist hinter seinem Kopf. Eine Hand, mehr braucht es nicht. Dreh die Welt weiter. Ilva."]],
	},
]


static func get_level(number: int) -> Dictionary:
	return LEVELS[number - 1] if number >= 1 and number <= LEVELS.size() else {}
