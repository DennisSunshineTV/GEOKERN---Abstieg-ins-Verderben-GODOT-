# Architektur

## Verzeichnisse

| Pfad | Inhalt |
| --- | --- |
| `src/core/` | Systeme, die in jeder Szene verfügbar sind (Autoloads) |
| `src/campaign/` | Kapitel- und Leveldaten |
| `src/player/` | Spielfigur, Kamera, Modell und Animation |
| `src/levels/` | Levelbasis, Level, Testgelände und Rohbau-Bausteine |
| `src/levels/environment/` | Texturen, Materialien, Shader, Regen und Himmel für alle Level |
| `src/ui/` | Theme, Menüs und wiederverwendbare UI-Bausteine |
| `tests/` | Unit-Tests, Ablauftest und Benchmark |
| `tools/` | Werkzeuge, die Ressourcen erzeugen |
| `tools/levels/` | Baukasten und Bauplan je Level |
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

Physik läuft mit Jolt bei 120 Schritten pro Sekunde und Interpolation. Das halbiert die Eingabeverzögerung gegenüber 60 Schritten, und Bewegungen bleiben bei jeder Bildrate weich. Nach Teleports `reset_physics_interpolation()` aufrufen.

## Spielfigur

`Level` erzeugt Figur und Kamera selbst am `spawn_point`.

| Teil | Aufgabe |
| --- | --- |
| `Player` | Eingabe, Bewegung und Zustände (Boden, Luft, Rolle) |
| `player_movement.tres` | Alle Werte für das Laufgefühl, im Inspektor änderbar |
| `PlayerAnimator` | Berechnet in jedem Bild die Haltung aus Tempo, Richtung und Untergrund |
| `TavenModel` | Setzt die Haltung auf das Skelett um, Beine per IK |
| `PlayerCamera` | Verfolgerkamera, alle Werte in `player_camera.tscn` im Inspektor änderbar |
| `CameraProbe` | Tastet die Umgebung ab und bestimmt die erlaubte Entfernung |

- **Eingabehilfen:** Ein Sprung zählt noch 0,11 s nach einer Kante. Springen und Rollen dürfen 0,14 s zu früh gedrückt werden. Stufen bis 35 cm steigt die Figur von selbst hinauf.
- **Kollision** ist ein Zylinder. Mit flachem Boden rutscht die Figur nicht von Kanten ab.
- **Der Körper dreht sich nie.** Die Blickrichtung steht in `Player.facing`, gedreht wird nur das Skelett.
- **Nach Teleports** immer `Player.teleport()` verwenden, sonst zieht die Interpolation eine Schliere.

### Kamera

- **Wände:** Eine Kugel tastet den Weg von der Figur zur Kamera ab. Die Kamera steht nie in oder hinter einer Wand. Fühler links und rechts erkennen Wände früher, dadurch rückt sie weich heran.
- **Säulen** ignoriert sie im Vorbeilaufen. Wer länger als 0,45 s dahinter steht, bekommt die Kamera herangeholt. Dabei gleitet sie kurz durch die Säule. Als Säule zählt, was links und rechts Platz lässt.
- **Sprünge** geht sie nur zu 30 % mit. Bezug ist der zuletzt betretene Boden. Beim Sturz darunter folgt sie schnell.
- **Mitdrehen** gibt es nur auf dem Gamepad, 0,9 s nach der letzten eigenen Drehung. Abschaltbar in den Einstellungen.
- **Sehr nah** (unter 1,25 m) löst sich die Figur in ein Punktraster auf.
- **Erschütterung** löst `add_shake(stärke)` aus. Sie verschiebt nur das Bild, die Laufrichtung bleibt ruhig.
- Alles, was die Kamera aufhalten soll, muss auf der Physikebene `world` liegen.

Tavens Mesh entsteht in `taven_sculpture.gd` und liegt fertig gebacken in `taven_mesh.res`. Nach Änderungen am Aussehen neu erzeugen:

```
godot --headless --path . --script res://tools/bake_taven.gd
```

Die ganze Figur ist ein Mesh mit einem Material. Farbe, Metall, Rauheit und Leuchtkraft stecken in den Vertexdaten.

## Levelumgebung

Umgebungen entstehen aus Code und werden fertig gebacken, wie das Mesh der Figur. Zur Laufzeit läuft davon kein Skript mehr.

| Teil | Aufgabe |
| --- | --- |
| `tools/levels/level_01.gd` | Bauplan: was steht wo |
| `LevelKit` | Bausteine: Geländer, Lampen, Kisten, Treppen, Fassaden, Trümmer |
| `LevelLandmarks` | Große Bauwerke: Kuppel, Türme, Radarkugel, Viadukt |
| `LevelGeometry` | Sammelt Flächen, Kollision und Lampen |
| `LevelLighting` | Berechnet Lampenlicht, sichtbaren Himmel und Nässe je Vertex |
| `LevelOverlaps` | Gibt aufeinander liegenden Flächen einen Vorrang, damit nichts flackert |
| `LevelBaker` | Macht daraus `level_01_environment.scn` |

Nach Änderungen am Bauplan neu backen (rund 45 Sekunden):

```
godot --headless --path . --script res://tools/bake_level.gd -- 1
```

- **Die gebackene Szene nie von Hand ändern.** Gegner, Auslöser und Effekte gehören in `level_01.tscn`.
- **Texturen** werden beim Import auf dem Prozessor komprimiert (`compress_with_gpu=false` in den Projekteinstellungen). Auf der Grafikkarte erzeugt der alte Treiber des Laptops dabei Datenmüll. `test_textures.gd` prüft das Ergebnis.
- **Lampen:** Ihr Licht steckt in den Vertexdaten, die Anzahl ist deshalb egal. Zusätzlich entstehen wenige echte Lichter, die nur Render-Ebene 2 beleuchten. Alles Bewegliche (Figur, Gegner) gehört auf Ebene 2. So taucht es auch nicht in den einmalig aufgenommenen Spiegelungen auf.
- **Aufeinander liegende Flächen** aus Beton, Stahl, Platten, Fels, Asphalt oder Gitter sind erlaubt. Der Backvorgang regelt, welche vorn ist. Leuchtflächen und Glas brauchen mindestens 1 cm Abstand zum Untergrund, sonst warnt er.
- **Stärke der Spiegelung** auf nassem Boden: `mirror` in `surface.gdshader`, je Material änderbar.
- **Spiegelungen:** `baker.probes` legt Bereiche fest, die beim Laden einmal aufgenommen werden. Das geschieht in `Level.prepare()` hinter der Ladeblende, damit sie beim Aufblenden schon fertig sind.
- **Regen** endet an der Höhenkarte (`cover_map`). Unter Dächern bleibt es ohne weiteres Zutun trocken.
- **Leistung:** Große Wände verdecken, was dahinter liegt. Kleinteile verschwinden nach 62 m.
- **Texturen** berechnet `tools/textures/surfaces.gdshader`. Neu erzeugen mit `godot --path . --script res://tools/bake_textures.gd` (braucht ein Fenster), danach `--import`.

Maße für Sprungstrecken: Lücken bis 2,6 m und Stufen bis 1 m sind aus dem normalen Lauf gut zu schaffen. `tests/levels/` läuft jedes Level vollständig ab.

## Szenen laden

Szenen wechselt nur `SceneRouter.go_to()`. Er kompiliert zuerst alle Skripte der Zielszene im Haupt-Thread und lädt den Rest im Hintergrund. Kompiliert Godot 4.8 Skripte in einem Lade-Thread, bleibt der Ladebildschirm in seltenen Fällen hängen (vgl. godot#125416). Deshalb `ResourceLoader.load_threaded_request()` nicht an anderer Stelle für Szenen mit Skripten verwenden.

## Ein Level hinzufügen

1. Bauplan `tools/levels/level_XX.gd` schreiben und backen.
2. Neue Szene mit `Level` (`src/levels/level.gd`) an der Wurzel anlegen und `world_environment`, `sun` und `spawn_point` zuweisen.
3. In `src/campaign/campaign.tres` beim passenden Level `title` und `scene_path` eintragen.
4. Am Levelende `GameSession.complete_level()` aufrufen. Das speichert und schaltet das nächste Level frei.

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

Der erste Aufruf führt alles ohne Fenster aus. Der zweite spielt den Menüablauf mit simuliertem Gamepad sichtbar durch und legt Bildschirmfotos in `tests/output/` ab. Der dritte misst alle Qualitätsstufen. Nur die Bewegungs- und Kameratests, schneller als Echtzeit: `godot --headless --fixed-fps 60 --path . res://tests/test_runner.tscn -- player`. Tests verwenden eigene Verzeichnisse und ändern keine echten Spielstände. Den Durchlauf der Level startet die Gruppe `levels` auf dieselbe Weise.
