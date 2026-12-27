# GEOKERN – Abstieg ins Verderben

3D-Platformer mit Kampfsystem für Einzelspieler. Fünf Kapitel mit je zehn Leveln führen Spezialagent Taven Rhyl von der Erdoberfläche bis in die Kernregion.

Entwickelt mit **Godot 4.8** und GDScript. Alle Meshes, Materialien, Effekte, Klänge und Musikstücke entstehen mit Godot-Mitteln, ohne fremde Assets oder Plugins.

## Starten

1. Godot 4.8 öffnen, **Importieren** wählen und `project.godot` auswählen.
2. Mit **F5** starten.

## Steuerung

| Aktion | Xbox | PlayStation | Tastatur und Maus |
| --- | --- | --- | --- |
| Bewegen | L-Stick | L-Stick | W A S D |
| Kamera | R-Stick | R-Stick | Maus oder Pfeiltasten |
| Kamera zurücksetzen | R-Stick drücken | R-Stick drücken | V |
| Springen | A | Kreuz | Leertaste |
| Ausweichrolle | B | Kreis | Strg |
| Rennen | L-Stick drücken | L-Stick drücken | Umschalt |
| Nachladen | X | Quadrat | R |
| Interagieren | X | Quadrat | E |
| Waffe wechseln | Y oder Steuerkreuz links/rechts | Dreieck oder Steuerkreuz links/rechts | Q, 1 oder Mausrad |
| Zielen / Schießen | LT / RT | L2 / R2 | rechte / linke Maustaste |
| Spezialfähigkeiten | LB / RB | L1 / R1 | F / G |
| Einsatzziele | Ansicht | Create | Tab |
| Pause | Menü | Options | Esc |

F3 zeigt Leistungswerte, Alt+Eingabe wechselt den Vollbildmodus.

Rennen: auf dem Gamepad einmal drücken, auf der Tastatur halten. Zwischensequenzen überspringt die Sprungtaste.

## Inhalt

- 50 Level in fünf Kapiteln, alle spielbar, mit durchgehender Geschichte
- Jedes Level endet mit einem eigenen Boss: ein großer in jedem fünften Level, sonst ein kleinerer
- Finale in Level 50: 60 Sekunden, um die Maschine GEOKERN zu retten
- Fünf Waffen, die nach und nach dazukommen, dazu Druckwelle und Energieschild
- Acht Gegnerarten und sieben Arten von Kampfaufträgen
- 37 Verbesserungen in fünf Reitern der Werkstatt, bezahlt mit Energiekernen
- Drei Datenkerne je Level fürs Archiv
- Drei Schwierigkeitsgrade, automatisches Speichern

Level schaltet man nacheinander frei. Beim Start aus dem Editor gibt es im Hauptmenü den „Admin-Modus“: Eingeschaltet sind alle Kapitel und Level wählbar, ausgeschaltet nur die geschafften und das nächste.

## Stand

- [x] Phase 1 – Projektgrundlage
- [x] Phase 2 – Player Controller
- [x] Phase 3 – Kamera
- [x] Phase 4 – Grafik und Umgebung
- [x] Phase 5 – Gameplay
- [x] Phase 6 – Polish und Optimierung
- [x] Ausbau auf 50 Level in fünf Kapiteln

Aufbau, Renderer und Tests sind in [docs/ARCHITEKTUR.md](docs/ARCHITEKTUR.md) beschrieben.
