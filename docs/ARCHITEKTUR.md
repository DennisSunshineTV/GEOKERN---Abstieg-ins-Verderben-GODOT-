# Architektur

## Verzeichnisse

| Pfad | Inhalt |
| --- | --- |
| `src/core/` | Systeme, die in jeder Szene verfügbar sind (Autoloads) |
| `src/campaign/` | Kapitel- und Leveldaten |
| `src/levels/` | Levelbasis, Testgelände und Rohbau-Bausteine |
| `src/ui/` | Theme, Menüs und wiederverwendbare UI-Bausteine |
| `tests/` | Unit-Tests, Ablauftest und Benchmark |
| `docs/referenz/` | Bildvorlagen. Sie werden nicht ins Spiel importiert. |

## Autoloads

Die Reihenfolge in `project.godot` ist wichtig: Jedes System nutzt nur die über ihm stehenden. Einzige Ausnahme ist `GameSession`, das zur Laufzeit `SceneRouter` aufruft.

| Autoload | Aufgabe |
| --- | --- |
| `Settings` | Optionen laden, prüfen und speichern; meldet Änderungen über `changed` |
| `Graphics` | Qualitätsstufen auf Fenster, Viewport und Levelumgebung anwenden |
| `GameInput` | Sticks aufbereiten, Gerät erkennen, Vibration, Mauszeiger |
| `SaveService` | Spielstand mit Sicherungskopie schreiben und lesen |
| `GameSession` | Aktueller Durchgang: Kampagne, Level, Zeit, Fortschritt |
| `SceneRouter` | Szenenwechsel mit Blende und Laden im Hintergrund |
| `DebugOverlay` | Leistungsanzeige (F3) |

## Eingabe

- Aktionsnamen stehen in `InputActions`, die Belegung in der Input Map.
- Tasten fragt man direkt mit `Input` ab. Sticks kommen immer aus `GameInput.get_move_vector()` und `GameInput.consume_look_delta()`. Dort liegen Totzone, Außengrenze und Antwortkurve.
- `consume_look_delta()` verbraucht die Mausbewegung und darf nur von der aktiven Kamera aufgerufen werden.
- `ui_accept` und `ui_cancel` haben in Godot 4.8 ab Werk keine Gamepad-Tasten. Das Projekt ergänzt A und B.
- Nachladen und Interagieren teilen sich auf dem Gamepad eine Taste. In Reichweite eines Objekts hat Interagieren Vorrang (Umsetzung in Phase 5).

## Rendering

Projektstandard ist der **Compatibility-Renderer (OpenGL)**. Er läuft auf jedem Rechner. Auf starken Rechnern `override.cfg.example` als `override.cfg` kopieren, dann startet das Spiel mit **Forward+**. Die Datei ist lokal und wird nicht versioniert. Der Editor selbst bleibt beim Projektstandard.

| Stufe | Compatibility | Forward+ zusätzlich |
| --- | --- | --- |
| Niedrig | keine Kantenglättung, kleine Schatten | – |
| Mittel | MSAA 2x, Glow | – |
| Hoch | MSAA 4x, Glow, SSAO | volumetrischer Nebel |
| Ultra | wie Hoch, größere Schatten | volumetrischer Nebel, SSIL |

„Automatisch“ wählt Niedrig für integrierte Grafik, sonst Mittel für Compatibility und Hoch für Forward+. OpenGL meldet keinen Grafikkartentyp, deshalb werden dort nur Intel-Chips am Namen als integriert erkannt. Die Werte stehen in `src/core/graphics/presets/`.

Levelumgebungen werden so gestaltet, wie sie maximal aussehen sollen. `Graphics` schaltet ab, was Stufe oder Renderer nicht hergeben. SSIL und volumetrischer Nebel werden am `Level`-Knoten aktiviert, nicht in der Umgebung, weil Godot sonst im Compatibility-Renderer warnt.

Physik läuft mit Jolt bei 60 Schritten pro Sekunde und Interpolation. Bewegungen bleiben dadurch auch bei anderen Bildraten weich. Nach Teleports `reset_physics_interpolation()` aufrufen.

## Szenen laden

Szenen wechselt nur `SceneRouter.go_to()`. Er kompiliert zuerst alle Skripte der Zielszene im Haupt-Thread und lädt den Rest im Hintergrund. Kompiliert Godot 4.8 Skripte in einem Lade-Thread, bleibt der Ladebildschirm in seltenen Fällen hängen (vgl. godot#125416). Deshalb `ResourceLoader.load_threaded_request()` nicht an anderer Stelle für Szenen mit Skripten verwenden.

## Ein Level hinzufügen

1. Neue Szene mit `Level` (`src/levels/level.gd`) an der Wurzel anlegen und `world_environment`, `sun` und `spawn_point` zuweisen.
2. In `src/campaign/campaign.tres` beim passenden Level `title` und `scene_path` eintragen.
3. Am Levelende `GameSession.complete_level()` aufrufen. Das speichert und schaltet das nächste Level frei.

Level ohne `scene_path` öffnen das Testgelände. `GrayboxBlock` liefert Quader mit Kollision und Meterraster für Rohbauten.

## Spielstand

`user://saves/campaign.json`, dazu `campaign.backup.json` als Sicherung. Ist die Hauptdatei beschädigt, wird die Sicherung geladen. Bei Formatänderungen `SaveData.VERSION` erhöhen und alte Daten in `from_dictionary()` umwandeln.

## Tests

`godot` steht für den Pfad zur Godot-Konsolenversion.

```
godot --headless --path . res://tests/test_runner.tscn
godot --path . res://tests/test_runner.tscn -- integration
godot --path . res://tests/benchmark.tscn
```

Der erste Aufruf führt alles ohne Fenster aus. Der zweite spielt den Menüablauf mit simuliertem Gamepad sichtbar durch und legt Bildschirmfotos in `tests/output/` ab. Der dritte misst alle Qualitätsstufen. Tests verwenden eigene Verzeichnisse und ändern keine echten Spielstände.
