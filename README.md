# GEOKERN – Abstieg ins Verderben

3D-Platformer mit Kampfsystem für Einzelspieler. Fünf Kapitel und 20 Level führen Spezialagent Taven Rhyl von der Erdoberfläche bis in die Kernregion.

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

- 20 Level in fünf Kapiteln, am Ende jedes Kapitels ein Endgegner (Level 4, 8, 12, 16 und 20)
- Fünf Waffen, die nach und nach dazukommen, dazu Druckwelle und Energieschild
- Acht Gegnerarten und vier Arten von Kampfaufträgen
- Energiekerne für Verbesserungen in der Werkstatt, drei Datenkerne je Level fürs Archiv
- Drei Schwierigkeitsgrade, automatisches Speichern

Beim Start aus dem Editor sind alle Level frei wählbar, im exportierten Spiel schaltet man sie nacheinander frei. Der Schalter heißt `UNLOCK_ALL_LEVELS` in `src/core/session/game_session.gd`.

## Stand

- [x] Phase 1 – Projektgrundlage
- [x] Phase 2 – Player Controller
- [x] Phase 3 – Kamera
- [x] Phase 4 – Grafik und Umgebung
- [x] Phase 5 – Gameplay
- [x] Phase 6 – Polish und Optimierung

Aufbau, Renderer und Tests sind in [docs/ARCHITEKTUR.md](docs/ARCHITEKTUR.md) beschrieben.
