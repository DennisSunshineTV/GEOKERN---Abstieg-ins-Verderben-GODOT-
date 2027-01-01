# Architektur

## Verzeichnisse

| Pfad | Inhalt |
| --- | --- |
| `src/core/` | Systeme, die in jeder Szene verfügbar sind (Autoloads) |
| `src/core/sound/` | Klänge, Musik und Umgebungsgeräusche abspielen |
| `src/campaign/` | Kapitel- und Leveldaten, Aufträge, Texte der Geschichte, Verbesserungen |
| `src/player/` | Spielfigur, Kamera, Modell und Animation |
| `src/combat/` | Treffer, Leben, Geschosse und Waffen |
| `src/enemies/`, `src/bosses/` | Gegner und Endgegner |
| `src/world/` | Sammelstücke, Fallen, Terminals, Plattformen |
| `src/effects/` | Funken, Trümmer, Rauch, Strahlen |
| `src/audio/` | Fertig erzeugte Klänge und Musik |
| `src/levels/` | Levelbasis, Level, Testgelände und Rohbau-Bausteine |
| `src/levels/director/` | Ablauf eines Levels: Kampfzonen, Boss, Zwischensequenzen |
| `src/levels/environment/` | Texturen, Materialien, Shader, Regen und Himmel für alle Level |
| `src/ui/` | Theme, Menüs und wiederverwendbare UI-Bausteine |
| `tests/` | Tests, Bot für ganze Level und Benchmark |
| `tools/` | Werkzeuge, die Ressourcen erzeugen |
| `tools/levels/` | Baukasten und Bauplan je Level |
| `tools/models/` | Formen von Gegnern, Bossen, Waffen und Objekten |
| `docs/referenz/` | Bildvorlagen. Sie werden nicht ins Spiel importiert. |

## Autoloads

Die Reihenfolge in `project.godot` ist wichtig: Jedes System nutzt nur die über ihm stehenden. Einzige Ausnahme ist `GameSession`, das zur Laufzeit `SceneRouter` aufruft.

| Autoload | Aufgabe |
| --- | --- |
| `ProjectCheck` | Fehlen nach einem Pull neue Klassen, Bilder oder Klänge in `.godot`, liest er das Projekt neu ein und startet das Spiel noch einmal. `class_name` muss dafür ganz oben stehen, höchstens hinter `@tool` |
| `Settings` | Optionen laden, prüfen und speichern; meldet Änderungen über `changed` |
| `Graphics` | Qualitätsstufen auf Fenster, Viewport und Levelumgebung anwenden |
| `GameInput` | Sticks aufbereiten, Gerät erkennen, Vibration, Mauszeiger |
| `SaveService` | Spielstand mit Sicherungskopie schreiben und lesen, dazu die Bestenlisten `best_times.json` (Level) und `boss_times.json` (einzelne Bosskämpfe) über alle Durchgänge (`BestTimes`) |
| `GameSession` | Aktueller Durchgang: Kampagne, Level, Zeit, Fortschritt |
| `Sound` | Klänge, Musik und Umgebungsgeräusche, Töne der Menüs |
| `SceneRouter` | Szenenwechsel mit Blende und Laden im Hintergrund |
| `DebugOverlay` | Bildrate (Einstellung „FPS anzeigen“) und Leistungsanzeige (F3) |

## Eingabe

- Aktionsnamen stehen in `InputActions`, die Belegung in der Input Map.
- Tasten fragt man direkt mit `Input` ab. Sticks kommen immer aus `GameInput.get_move_vector()` und `GameInput.consume_look_delta()`. Dort liegen Totzone, Außengrenze und Antwortkurve.
- `consume_look_delta()` verbraucht die Mausbewegung und darf nur von der aktiven Kamera aufgerufen werden.
- `ui_accept` und `ui_cancel` haben in Godot 4.8 ab Werk keine Gamepad-Tasten. Das Projekt ergänzt A und B.
- Nachladen und Interagieren teilen sich auf dem Gamepad eine Taste. In Reichweite eines Objekts (`Interactable`) hat Interagieren Vorrang.

## Rendering

Projektstandard ist der **Compatibility-Renderer (OpenGL)**. Er läuft auf jedem Rechner. Auf starken Rechnern `override.cfg.example` als `override.cfg` kopieren, dann startet das Spiel mit **Forward+**. Die Datei ist lokal und wird nicht versioniert. Der Editor selbst bleibt beim Projektstandard.

| Stufe | Compatibility | Forward+ zusätzlich |
| --- | --- | --- |
| Niedrig | keine Kantenglättung, kleine Schatten | – |
| Mittel | MSAA 4x, Glow, SSAO | – |
| Hoch | MSAA 4x, Glow, SSAO | volumetrischer Nebel |
| Ultra | wie Hoch, größere Schatten | volumetrischer Nebel, SSIL |

„Automatisch“ wählt Niedrig für integrierte Grafik, sonst Mittel für Compatibility und Hoch für Forward+. OpenGL meldet keinen Grafikkartentyp, deshalb werden dort nur Intel-Chips am Namen als integriert erkannt. Die Werte stehen in `src/core/graphics/presets/`.

`Graphics._apply_look()` legt den gemeinsamen Bildstil über alle Level: Leuchten, Umgebungsverdeckung, Kontrast und Sättigung. Wer den Stil ändern will, ändert ihn dort und nicht je Level.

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
| `PlayerCombat` | Waffen, Munition, Energie, Druckwelle und Energieschild |
| `WeaponRig` | Zeigt die Waffe und legt die Hände an |
| `PlayerCamera` | Verfolgerkamera, alle Werte in `player_camera.tscn` im Inspektor änderbar |
| `CameraProbe` | Tastet die Umgebung ab und bestimmt die erlaubte Entfernung |

- **Eingabehilfen:** Ein Sprung zählt noch 0,11 s nach einer Kante. Springen und Rollen dürfen 0,14 s zu früh gedrückt werden. Stufen bis 35 cm steigt die Figur von selbst hinauf.
- **Bodenkontakt** immer mit `player.is_grounded()` prüfen. `is_on_floor()` ist im Lauf oft `false`, weil die Figur eine eigene Bodenerkennung hat.
- **Kollision** ist ein Zylinder. Mit flachem Boden rutscht die Figur nicht von Kanten ab.
- **Der Körper dreht sich nie.** Die Blickrichtung steht in `Player.facing`, gedreht wird nur das Skelett.
- **Nach Teleports** immer `Player.teleport()` verwenden, sonst zieht die Interpolation eine Schliere.

### Kamera

- **Wände:** Eine Kugel tastet den Weg von der Figur zur Kamera ab. Die Kamera steht nie in oder hinter einer Wand. Fühler links und rechts erkennen Wände früher, dadurch rückt sie weich heran.
- **Schulter:** Der Drehpunkt liegt `shoulder` Meter rechts der Figur, damit sie nicht hinter dem Fadenkreuz steht. Fehlt rechts der Platz, geht er rechtzeitig zurück.
- **Säulen** ignoriert sie im Vorbeilaufen. Wer länger als 0,45 s dahinter steht, bekommt die Kamera herangeholt. Dabei gleitet sie kurz durch die Säule. Als Säule zählt, was links und rechts Platz lässt.
- **Sprünge** geht sie nur zu 30 % mit. Bezug ist der zuletzt betretene Boden. Beim Sturz darunter folgt sie schnell.
- **Mitdrehen** gibt es nur auf dem Gamepad, 0,9 s nach der letzten eigenen Drehung. Abschaltbar in den Einstellungen.
- **Sehr nah** (unter 1,25 m) löst sich die Figur in ein Punktraster auf.
- **Erschütterung** löst `add_shake(stärke)` aus. Sie verschiebt nur das Bild, die Laufrichtung bleibt ruhig.
- Alles, was die Kamera aufhalten soll, muss auf der Physikebene `world` liegen.

**Ich-Ansicht** (`Settings.CAMERA_VIEW`, Standard ist die Verfolgerkamera): `PlayerCamera` sitzt dann auf `EYE_HEIGHT` in Tavens Augen und setzt `Player.is_first_person`. Das gilt nur, solange sie selbst das Bild zeigt, in Zwischensequenzen ist Taven ganz zu sehen. `TavenModel.set_first_person()` lässt vom Körper nur den Schatten übrig und zeigt stattdessen die Arme, die beim ersten Mal aus `taven_mesh.res` und den Modulen ausgeschnitten werden. `WeaponRig` hängt die Waffe an die Kamera (`VIEW_HIP`, beim Zielen unter das Fadenkreuz) und hält die Brust daran fest, damit die Hände ruhig liegen. Vor einer Wand hebt sich der Lauf. `PlayerAnimator` läuft deshalb nach der Kamera. Steht ein Ziel näher als die Mündung, beginnt der Schuss am Auge.

Tavens Körper entsteht in `taven_sculpture.gd` und liegt fertig gebacken in `taven_mesh.res`, Kopf und Haar liegen in `taven_head.res`. Nach Änderungen am Aussehen neu erzeugen (nur einen Teil: `-- body` oder `-- head`):

```
godot --headless --path . --script res://tools/bake_taven.gd
```

Der Körper ist ein Mesh mit einem Material. Farbe, Metall, Rauheit und Leuchtkraft stecken in den Vertexdaten. Ab Kapitel II kommen Schutzmodule hinzu (`taven_modules_1.res` bis `_4.res`, gesetzt mit `TavenModel.set_modules()`). Dasselbe Werkzeug erzeugt sie.

Der Kopf ist wie aus Ton geformt, Maße in Millimetern ab der Mitte zwischen den Augen:

- `taven_head_form.gd` verschmilzt Schädel, Knochen, Muskeln, Nase und Lippen weich zu einer Form. `distance()` sagt für jeden Punkt den Abstand zur Haut. Wer das Gesicht ändern will, fängt hier an.
- `taven_face.gd` spannt die Haut darüber und setzt Lider, Augen, Ohren und Hals an. Hier stehen auch Verlauf und Dichte von Bart und Brauen.
- `taven_hair.gd` baut die Frisur aus Büscheln, dazu Wimpern und einzelne Härchen an Brauen und Bart.
- `taven_skin.gdshader` lässt Licht weich durch die Haut streuen und spiegelt den Himmel in den Augen. `taven_hair.gdshader` lässt den Glanz quer zu den Strähnen laufen.

`taven_head.res` enthält vereinfachte Fassungen für die Ferne. Für Nahaufnahmen wie im Hauptmenü hält `TavenModel.set_head_detail()` den Kopf länger fein.

Haut, Brauen, Bart und Narbe sind Texturen (`face_albedo.png`, `face_relief.png`), dazu kommen `hair_strands.png` und `eye.png`. `tools/textures/face_map.gdshader` malt sie Haar für Haar nach `docs/referenz/taven_rhyl.png` und schattiert sie nach der Form. Nach Änderungen am Gesicht deshalb beides neu backen, Texturen und Kopf:

```
godot --path . --script res://tools/bake_face.gd
godot --headless --path . --script res://tools/bake_taven.gd
godot --headless --path . --import
```

`Finish.fabric` (UV2.y) sagt dem Shader, woraus eine Stelle besteht: 0 glatt, 1 Gewebe, 2 Haut, 3 Haar, 4 Auge. Ab 2 trägt UV die Lage auf der Textur. Stoff und Leder bekommen eine Gewebetextur. Sie haftet über die Ruhelage in CUSTOM0, damit sie beim Laufen nicht über die Figur rutscht.

Gegner, Bosse, Waffen und Geräte teilen `src/models/machine_material.tres`. Der Shader legt Bleche, Fugen und Schrauben (`hull_*.png`) in Objektkoordinaten auf jedes Bauteil. `figure_light.gdshaderinc` hellt alles Bewegliche leicht auf, damit es sich vom Hintergrund abhebt, ohne eine weitere Lampe zu kosten.

## Levelumgebung

Umgebungen entstehen aus Code und werden fertig gebacken, wie das Mesh der Figur. Zur Laufzeit läuft davon kein Skript mehr.

| Teil | Aufgabe |
| --- | --- |
| `tools/levels/level_01.gd` und folgende | Bauplan je Level: was steht wo |
| `LevelKit` | Bausteine: Geländer, Lampen, Kisten, Treppen, Fassaden, Trümmer |
| `LevelLandmarks` | Große Bauwerke: Kuppel, Türme, Radarkugel, Viadukt |
| `LevelIndustry` | Bergbau: Stege, Tunnel, Höhlen, Gleise, Maschinen, Lichtschächte |
| `LevelStation` | Innenräume: Wände mit Öffnungen, Glasfronten, Labor, Rundhallen, Roboterfabrik |
| `LevelDepths` | Natur unter der Erde: Kristalle, Felssäulen, Felsbrücken, Wasser, Wasserfälle |
| `LevelMantle` | Erdmantel und Kern: Lava, Panzertore, Öfen, Festungswerke, Energiesäulen |
| `LevelCrust` | Erdkruste: Zugwagen, Container, Förderbänder, Serverschränke, Alarmlampen |
| `LevelLabs` | Labortiefen: Archivtürme, Relaisturm, Energieröhren, Pressen, Kühlanlage, gespaltenes Tor |
| `LevelReactor` | Umfeld der Maschine: gebrochene Ringe, Segmentarena, Kühltanks, Datensäulen, Reaktortor, Randmauern |
| `LevelPlan`, `LevelRoute` | Level 5–10 und ab 15: bauen die Strecke Stück für Stück und zeichnen den Laufweg mit auf |
| `LevelGeometry` | Sammelt Flächen, Kollision und Lampen. `add_barrier()` setzt unsichtbare Sperren am Rand, die kein Licht schlucken |
| `LevelLighting` | Berechnet Lampenlicht, sichtbaren Himmel und Nässe je Vertex |
| `LevelOverlaps` | Gibt aufeinander liegenden Flächen einen Vorrang, damit nichts flackert |
| `LevelBaker` | Macht daraus `level_01_environment.scn` |

Nach Änderungen am Bauplan neu backen (rund 90 Sekunden, mehrere Level gleichzeitig in eigenen Prozessen):

```
godot --headless --path . --script res://tools/bake_level.gd -- 1
godot --headless --path . --script res://tools/bake_layout.gd -- 1
```

Der zweite Aufruf verteilt Gegner und Gegenstände neu (siehe „Levelablauf“). Bei Level 1–4 und 11–14 davor `bake_paths.gd -- <Nummern>` ausführen, falls sich der Laufweg geändert hat.

- **Die gebackene Szene nie von Hand ändern.** Zusätzliche Knoten gehören in `level_01.tscn`.
- **Bewegliche Teile:** Ein Bauplan kann mit `get_parts()` und `build_part()` eigene Stücke liefern. `bake_level.gd` legt sie als `level_XX_part_<name>.scn` ab, nur Meshes mit Licht, ohne Kollision. Level 9 und 40 nutzen das für Fahrten: Zug und Abstiegskapsel stehen still, `TrainRide` und `CapsuleRide` ziehen Tunnel und Schacht an ihnen vorbei. So läuft die Figur wie auf festem Boden. Anfahren, Bremsen und Fahrgeräusch teilen sich beide in `LevelRide`.
- **Die Maschine GEOKERN** (`GeokernMachine`) besteht aus Kugel und drei Ringen in `src/levels/geokern/`, gebacken mit `bake_level.gd -- geokern [Stück]`. Der Bauplan stellt sie mit `_place_machine(Mitte, Größe)` in den Hintergrund. `strain` macht sie unruhig, `calm` führt sie am Ende von Rot nach Blau. Das Stück `strata` ist der Schacht durch die Erdschichten für die Schlusssequenz.
- **Texturen** werden beim Import auf dem Prozessor komprimiert (`compress_with_gpu=false` in den Projekteinstellungen). Auf der Grafikkarte erzeugt der alte Treiber des Laptops dabei Datenmüll. `test_textures.gd` prüft das Ergebnis.
- **Lampen:** Ihr Licht steckt in den Vertexdaten, die Anzahl ist deshalb egal. Zusätzlich entstehen wenige echte Lichter, die nur Render-Ebene 2 beleuchten. Alles Bewegliche (Figur, Gegner) gehört auf Ebene 2. So taucht es auch nicht in den einmalig aufgenommenen Spiegelungen auf.
- **Aufeinander liegende Flächen** aus Beton, Stahl, Platten, Fels, Asphalt oder Gitter sind erlaubt. Der Backvorgang regelt, welche vorn ist. Leuchtflächen und Glas brauchen mindestens 1 cm Abstand zum Untergrund, sonst warnt er.
- **Stärke der Spiegelung** auf nassem Boden: `mirror` in `surface.gdshader`, je Material änderbar.
- **Spiegelungen:** `baker.probes` legt Bereiche fest, die beim Laden einmal aufgenommen werden. Das geschieht in `Level.prepare()` hinter der Ladeblende, damit sie beim Aufblenden schon fertig sind.
- **Rücksetzpunkte:** `baker.checkpoints` legt fest, wo es nach einem Sturz weitergeht. Berührt die Figur einen Punkt im Umkreis von 5 m, gilt er als erreicht.
- **Helligkeit unter der Erde:** `ambient_light_source = 2` (feste Farbe) in der Levelszene, dazu `baker.min_sky` und `baker.lamp_scale` im Bauplan. Licht vom Himmel wäre in Höhlen fast schwarz. Räume mit vielen Lampen bekommen zusätzlich `baker.lamp_limit`, das begrenzt das Lampenlicht weich, damit nichts überstrahlt.
- **Leuchtende Flächen:** Kristall, Wasser, Glas und Wasserfall haben eigene Shader ohne vorberechnetes Licht. Lavafälle verdecken den Fels dahinter (`fall.gdshader` erkennt sie an der Farbe), Wasser legt sich als Licht darüber. Der Schein auf die Umgebung kommt aus den Lampen, die die Bausteine in `LevelDepths` und `LevelStation` selbst setzen.
- **Bildschirme:** `LevelGeometry.screen()` statt einer Leuchtfläche nehmen. Eingeschaltet laufen Kurven, Balken und Radar neben lesbaren Meldungen, ausgeschaltet zeigt das Glas einen Riss. Alles rechnet `screen.gdshader`, was auf welchem Schirm steht, ergibt sich aus dem Ort. Die Texte stehen in `tools/textures/screen_atlas.gd`, danach `bake_textures.gd -- screens` und einmal importieren.
- **Sperren nur für die Figur:** Physikebene `player_barrier`. Kamera, Gegner und Schüsse gehen hindurch, etwa beim Netz über dem Kartentisch (`HologramMap`).
- **Pflanzen und Efeu:** `LevelNature` merkt sich jedes Feld mit Bodenpflanzen (`LevelEnvironment.plants`). Dort raschelt es beim Laufen (`Undergrowth`), und `leaves.gdshader` biegt die Pflanzen um die Figur (globaler Shaderwert `walker`). Efeu an Wänden hält nur die Figur auf (`add_player_barrier()`) und gehört deshalb dicht an eine feste Wand.
- **Große Metallwände:** `Surface.ARMOR` statt `STEEL` nehmen. Die Platten sind größer und fast ohne Flecken, Rost würde sich auf hohen Wänden sichtbar wiederholen.
- **Regen** endet an der Höhenkarte (`cover_map`). Unter Dächern bleibt es ohne weiteres Zutun trocken.
- **Leistung:** Sonnenschatten nur einschalten, wenn die Sonne stärker als 0,25 ist. Sie kosten bis zu 4 ms je Bild. Dünne Streben (`LevelIndustry.beam()`) bleiben kantig und grob unterteilt. Große Wände verdecken, was dahinter liegt. Kleinteile verschwinden nach 62 m, kleine Objekte mit `MachineModel.set_reach()` ähnlich früh. Wo man weit sieht, spart `g.chunk_size = 48.0` im Bauplan etwa ein Drittel der Draw Calls.
- **Texturen** berechnet `tools/textures/surfaces.gdshader`. Neu erzeugen mit `godot --path . --script res://tools/bake_textures.gd` (braucht ein Fenster), danach `--import`. Eine einzelne Oberfläche: Namen anhängen, zum Beispiel `-- armor`. Bei einer neuen Oberfläche die Importeinstellungen von `armor_*` übernehmen, sonst fehlen die Mipmaps und sie flimmert.

Maße für Sprungstrecken: Lücken bis 2,6 m und Stufen bis 1 m sind aus dem normalen Lauf gut zu schaffen. `tests/levels/` läuft jedes Level vom Start bis in die Arena ab (Basis: `LevelTestCase`). Der Testläufer springt an Kanten und über Hindernisse von 0,5 bis 1,3 m Höhe.

### Verwitterter Look

Vorlage ist `docs/referenz/Grafikvorbild/apocalypse.png`. Auf alle gebauten Level angewendet.

| Baustein | Aufgabe |
|---|---|
| `tools/levels/level_nature.gd` (`LevelNature`) | Wiesen, Büsche, Bäume, Efeu, Ranken, Laub. Eigener Zufallsgenerator, damit Bewuchs die übrige Geometrie nicht verschiebt |
| `tools/levels/level_ruins.gd` (`LevelRuins`) | Schilder, Autowracks, Laternen, Turmruinen, Hochstraße, Bewehrung |
| `tools/textures/leaf_atlas.gd`, `sign_atlas.gd` | Zeichnen die Atlanten `leaves` und `signs`. Neu erzeugen mit `bake_textures.gd -- leaves signs`, danach `--import` |
| `LevelGeometry.rock()`, `terrain()` | Feines Felsrelief nur in der sichtbaren Fläche. Die Kollision bleibt glatt, das Licht wird vor der Kollision berechnet (`light_origins`) |
| `baker.ground_cover` | Farbe und Stärke von Staub oder Moos auf waagerechten Flächen. Deckkraft 0 schaltet ab |
| `tools/levels/level_dresser.gd` (`LevelDresser`) | Lässt fertige Level altern: Geröll, Staubwehen, Schrott, Papier, Bewuchs, hängende Kabel. Sucht sich seine Plätze mit Strahlen entlang des Weges und in der Arena. Je Level eine Vorlage in `baker.dress`, zum Beispiel `LevelDresser.ash()` |
| `LevelIndustry.light_shaft()`, `shaft.gdshader` | Lichtkegel durch offene Decken. Die Fläche dreht sich zur Kamera und zeigt deshalb keine Kanten |
| `baker.lamp_purity` | Wie farbig Lampenlicht auf Flächen fällt. Unter 1 bleiben Fels und Beton natürlich, die Leuchten selbst behalten ihre Farbe |
| `FilmLook`, `FilmLookSettings` | Bildstimmung je Level: Sonnenstrahlen, Farbton, Kontrast, Vignette, Korn. Wird in der Levelszene eingetragen |

Gegen sichtbare Wiederholung wechselt `rock.gdshader` ab 13 m auf eine größere Kachel, `surface.gdshader` blendet die Flecken einer Kachel ab 12 m aus. Muster aus `noise_map` wiederholen sich nach 1 / Faktor Metern, deshalb dort Faktoren unter 0,1 verwenden. In `LevelIndustry.cavern()` wird der Fels fast nur quer zur Fläche verschoben. Sonst faltet er sich, und einzelne Dreiecke fangen Sonnenlicht.

Bei tief stehender Sonne braucht das Licht `directional_shadow_pancake_size = 150`, sonst zeigt sich an der Schattengrenze eine helle Naht.

## Levelablauf

Zwei erzeugte Ressourcen je Level beschreiben, was wo passiert. Beide nicht von Hand ändern.

| Ressource | Inhalt | Erzeugt von |
| --- | --- | --- |
| `level_XX_path.tres` (`LevelPath`) | Laufweg, freie Flächen, Arena | `bake_paths.gd` (Level 1–4, 11–14), `bake_level.gd` (übrige) |
| `level_XX_layout.tres` (`LevelLayout`) | Kampfzonen, Sammelstücke, Fallen, Plattformen, Kisten | `bake_layout.gd` |

`Level` startet damit den `LevelDirector`. Er führt durch die Abschnitte `INTRO`, `EXPLORE`, `BOSS_INTRO`, `BOSS` und `VICTORY`, in Level 50 nach dem Boss zusätzlich durch `FINALE`.

- **Kante des Kraftfelds:** `Encounter.find_rim()` sucht beim Levelstart rundum die Kante des Bodens und zieht das Feld (`Barrier.fit()`) dorthin, damit niemand zwischen Plattform und Feld abstürzt. Startpunkte von Gegnern außerhalb entfallen.
- **Levelzeit am Rücksetzpunkt:** `SaveData.checkpoint_time` hält die Zeit beim Speichern fest, nach dem Laden läuft die Uhr dort weiter. Ein Rücksetzpunkt, den man vor dem Ende eines Kampfs berührt, zählt, sobald die Zonen davor geschafft sind (`Level._touched`).
- **Kampfzonen** (`Encounter`) schließen ein Kraftfeld und schicken Gegnerwellen. Es gibt acht Aufgaben: alle besiegen, Angreifer abwehren (jeder Abschuss zählt), Terminal hacken, Generatoren zerstören, durchhalten, mehrere Terminals bedienen, Gegenstände einsammeln, falsche Funksignale abschalten. Beim Hacken kommt die erste Welle beim Betreten, die übrigen erst, wenn man das Terminal startet. Wer 9 s außer Sicht feststeckt, taucht an einer freien Stelle neu auf. So kann keine Zone hängen bleiben.
- **Aufträge:** `missions.gd` legt je Kampfzone Aufgabe und Texte fest. Level ohne Eintrag wechseln die Aufgaben selbst ab. Die Zahl der Einträge muss zur Zahl der Zonen passen. `skin` gibt Generatoren ein anderes Aussehen (Projektor, Geröll, Eis, Verteidigungskern), `item` bestimmt den Gegenstand, `airborne` schickt nur Flieger.
- **Geräte:** `device` stellt bei Bedienaufgaben ein passendes Gerät statt des Hack-Pults auf (Ventilrad, Schaltkasten, Riegel, Lüfter …). Modell, Klang und Bewegung stehen in `Terminal.DEVICES`, gebaut werden sie in `tools/models/device_models.gd`. Das Pult bleibt Rechnern vorbehalten: Hacken, Funksignale, Kontrollterminals in Level 8.
- **Boss:** Sind alle Zonen geschafft, öffnet sich das Tor zur Arena. Dort wartet in jedem Level ein Boss. Ob es ein Hauptboss ist, sagt `CampaignData.is_main_boss()` (jedes fünfte Level).
- **Förderbänder** stehen im `LevelPath` (`belts`, `belt_motion`) und schieben die Figur.
- **Brechende Platten** (`CrumblingPlate`, Glas oder Blech) stehen im `LevelPath` (`crumbles`, `crumble_kinds`). Der Bauplan setzt sie mit `route.crumble()`. Sie brechen kurz nach dem Betreten weg und kehren zurück.
- **Aschewolken:** `route.haze()` markiert Zonen im `LevelPath`, der Knoten `AshHaze` in der Levelszene verdichtet dort den Dunst. **Erdstöße** liefert der Knoten `Tremors`.
- **Druckwellen** (Level 36): `route.pressure()` markiert Zonen, `route.shelter()` setzt Schutzfelder (`PressureDome`) hinein. Der Knoten `PressureField` in der Levelszene gibt den Takt vor: Ruhe, Warnung, Welle. Wandernde Schutzfelder wechseln sich dabei ab.
- **Metallblöcke** (`MagnetBlock`, Level 37) pendeln quer zum Weg. `route.magnet()` setzt sie auf Stege ab 6,5 m Breite, damit neben dem Block immer Platz zum Ausweichen bleibt.
- **Kranlasten** (`CraneLoad`, Level 7) pendeln am Seil quer über den Weg und stoßen die Figur weg. Punkt und Takt stehen in `LevelPath.loads` und `load_phases`. Die Lastenkrake schwingt dieselben Container im Bosskampf.
- **Abgestürzt:** Wer mehr als `max_fall` Meter fällt, wird zurückgesetzt. Landet die Figur vorher auf Boden, von dem kein Weg wieder hinaufführt, holt `Level.is_lost()` sie nach gut einer Sekunde zurück. Das gilt in allen Leveln außer Level 1, dort führt eine Treppe zurück (`has_way_back`). `LevelTestCase.find_pits()` spürt solche Stellen beim Bauen auf.
- **Datenkerne** legt `bake_layout.gd` in der Reihenfolge des Wegs ab: Der erste am Weg ist Nummer 1. `test_content.gd` prüft das für alle Level.
- **Lichtscanner** (`LightScanner`, Level 38) ist ein Knoten der Levelszene: Lichtkegel in Blickrichtung und eine Welle, die Gegner durch Licht und Ton verrät. Vor dem ersten Auftrag leuchtet er nur schwach.
- **Bodenfelder** (`FloorTrap`: Strom, Frost, Glut) und **Holowände** (`HoloGate`) setzt der Bauplan mit `route.trap_deck()`, `route.traps()` und `route.holo()`. Beide warnen, bevor sie schaden.
- **Trümmerfall** (`DebrisFall`): `route.debris()` markiert Zonen, in denen Trümmer von der Decke stürzen. Jeder Einschlag kündigt sich am Boden an.
- **Hologramme** (`Hologram`: Person, Gesteinsschichten, Erdmodell) sind reine Kulisse und kommen mit `_hologram()` aus dem Bauplan.
- **Gegnerauswahl:** `_roster` im `LevelDirector` nennt je Gegner Punkte und erstes Level.
- **Tode:** `GameSession.level_deaths` zählt Niederlagen je Durchgang eines Levels und wird mit dem Rücksetzpunkt gespeichert. Ein Neustart beginnt bei 0. Die Auswertung zeigt sie.
- **Niederlage:** weiter am letzten Rücksetzpunkt. Er zählt erst, wenn die Kampfzonen davor geschafft sind (`allows_checkpoint()`). Der Boss gibt bei jedem Phasenwechsel Heilung frei. Ab der dritten Niederlage im selben Level sinkt der erlittene Schaden um je 10 %, höchstens um 40 %, und der Bosskampf beginnt in der bereits erreichten Phase (`HELP_AFTER`).
- **Einzelner Bosskampf** (`GameSession.start_boss_fight()`): dasselbe Level, aber `LevelDirector.is_boss_only` erledigt alle Kampfzonen, stellt die Figur in die Arena und beginnt sofort. `GameSession.progress` ist dabei eine Kopie der Kampagne mit deren Waffen und Verbesserungen, gespeichert wird davon nichts. Es gibt keine Belohnung, kein Finale und keine Hilfe nach Niederlagen. `fight_time` zählt ab Kampfbeginn und beginnt nach einer Niederlage von vorn.
- **Sieg über den Boss:** Nach der Explosion fallen die Kerne, kurz darauf läuft `ROAM_TIME` (10 s) zum Einsammeln. `HudCanvas` zeigt den Rest unten rechts als orange Leiste. Solange ist die Figur geschützt (`Player.is_protected`). Die Levelzeit bleibt schon stehen, sobald der Boss keine Energie mehr hat (`GameSession.stop_clock()`), auch vor dem Finale in Level 50.
- **Startfahrt:** `Cinematic.fly_back()` gleitet den Weg entlang rückwärts bis hinter die Figur und blickt dabei immer nach vorn ins Level. Sie endet genau in der Ansicht, mit der man losspielt. Vor Wänden und Decken weicht sie früh aus (`_measure_room()`).
- **Zwischensequenzen** laufen über `Cinematic` und lassen sich überspringen, nur die Schlusssequenz (`Ending`) nicht. Ein weiches Licht an der Filmkamera beleuchtet dabei nur Figuren.
- **Finale** (`src/levels/level_50/`): `Level.starts_finale` lässt nach dem Boss die Reparatur beginnen. `FinalRepair` führt durch fünf Handgriffe an fünf Anschlüssen (`RepairPort`), danach laufen die 60 Sekunden (`HudCountdown`). Der Stand vor der Reparatur hat einen eigenen Rücksetzpunkt (`FinalRepair.SAVE_INDEX`): Wer scheitert oder das Spiel verlässt, muss den Boss nicht noch einmal besiegen. `Ending` zeigt danach die Schlusssequenz und den Abspann, ihre Texte stehen in `Story.FINALE` und `Story.ENDING`.
- **Vorwärmen:** `Prewarm` zeigt hinter der Ladeblende einmal alle Shader, Modelle und Effekte. Sonst übersetzt Godot sie mitten im Kampf, und das Bild stockt. Neue Shader in `src/combat/shaders` und `src/world/shaders` nimmt es von selbst auf, andere Ordner dort eintragen.
- **Abspann** (`CreditsRoll`): Mitwirkende, Entstehung und Lizenzen laufen von unten nach oben, danach steht der Dank an den Spieler. Überspringen geht nicht, auch das Pausenmenü bleibt solange zu (`Ending.is_running`). Derselbe Baustein läuft nach dem Finale und im Hauptmenü unter „Lizenzen“ → „Abspann“. Texte in `credits.gd`, die Bausteine der Engine kommen direkt aus Godot.
- **Texte** (Aufträge, Funksprüche, Datenkerne) stehen in `story.gd`.

## Kampf

`Battle.current` ist der Treffpunkt aller Kampfsysteme eines Levels und in Menüs `null`.

- **Treffer:** Ziele nehmen `take_hit(hit: Hit) -> bool` entgegen. `HitZone` leitet Treffer an einem Bauteil weiter, zum Beispiel an einer Schwachstelle.
- **Geschosse, Effekte und Sammelstücke** haben keine eigenen Knoten. `Projectiles`, `Effects` und `Pickups` zeichnen sie gesammelt.
- **Waffen** sind Ressourcen in `src/combat/weapons/` (`WeaponData`), dazu ein Modell aus `tools/models/weapon_models.gd`, ein Klang, ein Symbol in `WeaponIcons` und ein Eintrag in `PlayerCombat.WEAPONS`. Die Reihenfolge dort ist auch die der Zahlentasten (`InputActions.WEAPON_SLOTS`), Level 1 beginnt mit `START_WEAPON` (Impulsgewehr), jedes weitere mit der zuletzt benutzten Waffe (`SaveData.weapon`). Ein Modellteil `Pump` gleitet nach jedem Schuss mit der linken Hand (Shotgun). Mit `range_steps` sinkt der Schaden eines Geschosses in gleich langen Stufen, bis er am Ende von `reach` null ist (Shotgun). `is_fiery` zeichnet statt der leuchtenden Kugel einen Feuerstoß (`Effects.fire_burst()`, `fire_trail()`, `fire_hit()`), getroffen wird weiter mit einem einzelnen Geschoss. `switch_time` sperrt das Schießen nach dem Wechsel zu dieser Waffe, beim Impulsgewehr 1 s.
- **Schwierigkeitsgrade:** `DifficultyRules` legt erlittenen Schaden, Leben von Gegnern und Bossen, Tempo der Geschosse, Zahl der gleichzeitigen Angreifer und den Anteil der Heilpakete fest. Leicht ist die Grundlage. Muss ein Boss in einer Zeitspanne Schaden nehmen, gehört die Schwelle durch `_get_timed_damage()`, damit sie auf Schwer zu schaffen bleibt.
- **Druckwelle:** Sie läuft über den Boden. Fliegende Gegner höher als `SHOCKWAVE_HEIGHT` über den Füßen der Figur trifft sie nicht.
- **Schild:** Er lädt sich nie von selbst auf. `PlayerCombat.use_shield()` füllt ihn auf und schützt dabei kurz vor allen Treffern, danach läuft eine Wartezeit (`shield_cooldown`, 40 s, je Stufe Schildpuls 10 s weniger). Energie braucht nur die Druckwelle. Sie lädt sich mit der Zeit auf (`energy_rate`), Treffer, besiegte Gegner und gesicherte Bereiche geben keine. Nach einer Niederlage ist er wieder voll.
- **Verbesserungen** stehen in `upgrades.gd`. `Upgrades.apply()` überträgt sie auf die Figur. `GROUPS` sind die Reiter der Werkstatt, je Reiter höchstens zwölf Einträge (`WorkshopMenu.ROWS`). Kennungen nicht umbenennen, sie stehen im Spielstand.

### Gegner und Bosse

- Verhalten ist ein Ablauf mit `await` in `_behave()`. Er wartet auf `ticked`. Bei Betäubung oder Zerstörung bleibt der Takt aus, und der Ablauf steht von selbst still.
- Neuer Gegner: Klasse in `src/enemies/types/` von `Enemy` ableiten, Modell in `tools/models/enemy_models.gd` formen, in `_roster` eintragen.
- Bosse liegen in `src/bosses/types/boss_XX_name.gd`. Die Nummer ordnet sie dem Level zu. `Boss` bringt drei Phasen, Schwachstellen und fertige Angriffe mit. Jede Phase hat in `_fight()` eigene Angriffe, dazu steigen Stärke und Tempo (`PHASE_POWER`, `PHASE_SHOT_SPEED`) und die Atempausen werden kürzer (`PHASE_REST`). `test_boss_phases.gd` prüft das für alle 50. Der Schachtjäger (Level 3) zielt nur auf die Stelle, an der er die Figur zuletzt gehört hat (`Player.is_loud()`, Schüsse, Sprünge). `MechBoss`, `SpiderBoss` und `FloatBoss` sind Grundlagen für Zweibeiner, Mehrbeiner und Flieger.
- Bausteine für Bosse: `ArmRig` (Greifarme), `ShieldBubble` (Schutzschild), `BossDevice` (zerstörbares Gerät in der Arena, etwa Datensäule oder Kupplung), `VentFan` (freizuschießender Lüfter), `ClampWall` (ausfahrende Sperrwand), `SinkingFloor` (Arenaboden aus absinkenden Segmenten, steht als Knoten in der Levelszene, weil der Boden im Backergebnis fehlt), `FrostPatch` (vereiste Bodenfläche), `BossSwitch` (Gerät in der Arena, das man im Kampf bedient, zum Beispiel Lichtsender oder Schutzmodul), `SlideSlab` (geschobene Platte, die vor Druckwellen schützt), `ScrapShield` (kreisende Trümmer), `ShieldCarrier` (Drohne mit Schildplatte), `SegmentFloor` (ringförmiger Boden, dessen Segmente herausgerissen werden oder wegbrechen, ebenfalls ein Knoten der Levelszene), `HeatSector` (Bodenausschnitt, der heiß oder kalt wird), `HoloBarrier` (wandernde Schranke aus Licht). Helfer eines Bosses kommen über `_add_minion()`.
- Modelle neu erzeugen: `godot --headless --path . --script res://tools/bake_models.gd`

### Physikebenen

1 Welt, 2 Figur, 3 Gegner, 6 Interaktion, 7 Sammelstücke, 8 Auslöser.

## Klang

Alle Klänge und Musikstücke sind berechnet und liegen fertig in `src/audio/`. Neu erzeugen:

```
godot --headless --path . --script res://tools/bake_sounds.gd -- shot_pulse
godot --headless --path . --script res://tools/bake_music.gd -- 2 17 50
```

Ohne Namen erzeugt `bake_sounds.gd` alle Klänge. `bake_music.gd` nimmt Levelnummern (2 bis 50), `chapter 1 2 3 4 5` (Boss und Umgebung, dazu Level 1) oder `menu`. Die Partituren stehen in `tools/music/level_songs.gd`: Tonart, Tempo, Akkorde, Thema, Instrumente, Rhythmus und Kulisse je Level. Instrumente und Spielweise liegen in `level_music.gd`, die Klangerzeugung in `music_synth.gd`. Je Level laufen `level_XX_explore` und `level_XX_combat` gleichzeitig, im Kampf wird die zweite Spur eingeblendet. Deshalb müssen beide gleich lang bleiben. Schaltflächen bekommen ihre Töne von selbst.

## Anzeige

`Hud` enthält Texte und Einblendungen. `HudCanvas` zeichnet, was sich ständig bewegt: Fadenkreuz, Treffer, Bossleiste, Zielmarke. Die Bossleiste hat je Phase einen Abschnitt. Ist der Boss unverwundbar, bekommt sie einen Schildrahmen mit laufenden Lichtstreifen und dem Hinweis „UNVERWUNDBAR“. `HudCorners` zeichnet Leben, Waffe, Fähigkeiten und Auftrag und wird nur bei Änderungen neu gezeichnet, `HudCompass` den Kompass am oberen Rand. Farben, Schriften und Balken teilen sich alle über `HudDrawing`, die Waffensilhouetten liegen in `WeaponIcons`.

## Menüs

Alle Menüs teilen sich `geokern_theme.tres` und `UiPalette`: dunkle Flächen, helle Schrift, eine Akzentfarbe (Bernstein). Bausteine in `src/ui/components/`:

| Baustein | Zweck |
|---|---|
| `MenuEntry` | Menüpunkt mit heller Auswahlplatte, dazu `follow_mouse()` für alles, was der Mauszeiger auswählen darf |
| `TabStrip` | Reiter mit wandernder Unterstreichung, geblättert mit den Schultertasten. Mit `is_nested` als Unterreiter, geblättert mit links und rechts |
| `PreviewImage` | Levelbild mit Überblendung und Verlauf für die Schrift |
| `StatColumn` | Kennzahl mit Überschrift und Raute, etwa der Spielstand oben rechts im Hauptmenü |
| `PercentRing` | Prozentzahl im gelben Kreis, in der Einsatzvorschau der Fortschritt des Levels (`SaveData.get_level_percent()`: jeder Datenkern 10 %, der Rest verteilt auf die Kernsplitter). Kapitel und Gesamtfortschritt sind der Durchschnitt ihrer Level (`get_percent()`) |
| `SettingRow`, `ButtonHint` | Zeile der Einstellungen, Tastenhinweis passend zum Gerät |

Die Einstellungen (`SettingsMenu`) sind nach Kategorien in Reiter sortiert. Eine neue Option kommt in `settings_menu.gd` in die passende Liste, eine neue Kategorie ist ein weiterer Eintrag im selben Dictionary. „Steuerung“ (`ControlsPage`) hat Unterreiter und zeigt die Tastenbelegung aus der Input Map. Neue Aktionen dort in `ENTRIES` eintragen. Unter „HUD“ lassen sich Kapitel/Level, Kernsplitter, Levelzeit, Bestzeit und Kompass ausblenden (`Settings.SHOW_LEVEL`, `SHOW_SHARDS`, `SHOW_TIME`, `SHOW_BEST_TIME`, `SHOW_COMPASS`), was darunter steht, rückt nach oben. `MARKER_SIZE` stellt die Größe der Zielmarke ein, `MarkerPreview` zeigt sie im Menü. Das HUD hört auf `Settings.changed` und reagiert auch im Pausenmenü sofort, die Abdunkelung ist dort währenddessen schwächer. Die laufende Herzlinie zeichnet `HudPulse` auf einer eigenen Fläche, damit `HudCorners` nicht in jedem Bild neu gezeichnet wird.

`MainMenu` schaltet zwischen Hauptseite, Schwierigkeitsgrad, `ChapterPage`, `BossPage` und Einstellungen um und legt Speicherplätze, Geschichte (`StoryPage`, Texte in `Story.PROLOGUE`, `PEOPLE` und `CHAPTERS`; dazu je geschafftem Level ein Teil aus `Journey.PARTS`; der Reiter „Waffen“ zeigt je Waffe eine `WeaponCard`, alle Zahlen kommen aus `WeaponData` und `Upgrades`, die Bilder aus `tools/bake_previews.gd -- weapons`), Lizenzen (`CreditsPage`, Texte in `Credits`, Lizenztexte direkt aus der Engine, letzter Reiter spielt den Abspann; beide Seiten bauen auf `TextPage` auf) und Fortschritt (`ProgressMenu` mit aufklappbaren Kapiteln aus `ProgressRow`, auch im Pausenmenü) darüber. Das Archiv (`ArchiveMenu`) ist derzeit nirgends verlinkt. Die Werkstatt gibt es nur im Spiel: im Pausenmenü und in der Auswertung nach einem Level. Der Schriftzug entsteht in `logo.gdshader` aus Abstandsfeldern und bleibt dadurch in jeder Auflösung scharf.

`BossPage` („Boss Kampf“) listet alle Bosse. Beschreibung und Schwachstelle stehen in `BossNames.DETAILS` und erscheinen erst, wenn der Boss besiegt ist; die Bestzeiten stehen in einer Spalte (`MenuEntry.detail_width`). Frei ist einer je Schwierigkeitsgrad, sobald `best_times.json` für sein Level dort eine Zeit kennt (`GameSession.is_boss_unlocked()`). Namen und Bilder kommen aus `BossNames`, damit das Menü keine Bossmodelle lädt.

Dahinter steht `MenuStage` (`src/ui/main_menu/stage/`): Taven im Gegenlicht vor der zerstörten Stadt. Die Stadt backt `bake_level.gd -- menu` aus `tools/levels/level_menu.gd`. Jede Seite wählt mit `show_view()` eine Kameraeinstellung aus `VIEWS`. SSAO bleibt dort aus, weil es im Compatibility-Renderer erst nach der eigenen Tiefenunschärfe gerechnet wird und Sprenkel auf den weichen Hintergrund zeichnet.

Die Levelbilder für „Fortsetzen“, Kapitelwahl und Ladebildschirm liegen in `src/campaign/previews/`. Nach Änderungen an der Grafik eines Levels neu aufnehmen (Fenster nötig), danach `--import`:

```
godot --path . --resolution 1280x720 --script res://tools/bake_previews.gd -- 1 2 3
```

Mit `-- bosses 1 2 3` entstehen die Bilder für die Bossauswahl (`boss_01.jpg`). Die Bosse erscheinen mit dem Gesicht zum Eingang, von dort fotografiert das Werkzeug. Es setzt sie nach rechts oben (`BOSS_PLACE`), weil links und unten im Menü die Schrift liegt. Mit `-- weapons` entstehen die freigestellten Bilder der Waffen (`weapon_shotgun.png`) für die Seite „Waffen“. Nach Änderungen an einem Waffenmodell neu aufnehmen, bei neuen Bildern in den Importeinstellungen Mipmaps einschalten. Nicht mehrere Läufe zugleich starten, sie teilen sich den Shader-Zwischenspeicher.

## Szenen laden

Szenen wechselt nur `SceneRouter.go_to()`. Er kompiliert zuerst alle Skripte der Zielszene im Haupt-Thread und lädt den Rest im Hintergrund. Kompiliert Godot 4.8 Skripte in einem Lade-Thread, bleibt der Ladebildschirm in seltenen Fällen hängen (vgl. godot#125416). Deshalb `ResourceLoader.load_threaded_request()` nicht an anderer Stelle für Szenen mit Skripten verwenden.

## Ein Level hinzufügen

1. Bauplan `tools/levels/level_XX.gd` schreiben (Basis: `LevelPlan`) und backen, danach `bake_layout.gd` ausführen.
2. Neue Szene mit `Level` (`src/levels/level.gd`) an der Wurzel anlegen und `world_environment`, `sun` und `spawn_point` zuweisen.
3. In `src/campaign/campaign.tres` beim passenden Level `title` und `scene_path` eintragen.
4. Einen Boss in `src/bosses/types/`, Texte in `story.gd` und bei Bedarf Aufträge in `missions.gd` ergänzen. `test_content.gd` meldet, was fehlt.

Auswertung, Speichern und Freischalten übernimmt der `LevelDirector`. Die Zeilen der Auswertung (`ResultsScreen`, `BossResultsScreen`) sind je eine `ResultRow` mit Zeichen und Wert.

Level ohne `scene_path` öffnen das Testgelände. `GrayboxBlock` liefert Quader mit Kollision und Meterraster für Rohbauten.

## Spielstand

Zum Testen macht der Admin-Modus im Hauptmenü (`Settings.ADMIN_MODE`, abgefragt über `GameSession.is_admin()`) alle Level wählbar. Ohne ihn zeigt die Kapitelwahl nur geschaffte Level und das nächste. Im exportierten Spiel fehlt der Menüpunkt, und die Einstellung ist wirkungslos. Kernsplitter stehen als „gefunden von vorhanden“ in der Einsatzvorschau, im Hauptmenü, im Kapitelfortschritt und während des Levels oben rechts. Gezählt werden die Energiekerne aus `LevelLayout.cores`, nicht die aus Gegnern und Kisten.

Gespeichert wird automatisch an Rücksetzpunkten, nach Käufen und am Levelende: `user://autosave/campaign.json`, dazu `campaign.backup.json` als Sicherung. Der eigene Ordner sorgt dafür, dass „Fortsetzen“ nicht mitkommt, wenn man die Speicherplätze auf einen anderen PC kopiert: Dort erscheint es erst, wenn ein Platz geladen wurde. Bis 0.0.015 lag die Datei in `user://saves`, `SaveService.move_old_campaign()` zieht sie beim ersten Start einmalig um. Ist die Hauptdatei beschädigt, wird die Sicherung geladen. Daneben gibt es in `user://saves` fünf Plätze (`savegame01.json` bis `savegame05.json`, ältere `slot_1.json` usw. benennt `SaveService.rename_old_slots()` beim Start um), die man im Pausenmenü selbst belegt (`SaveMenu`). Laden geht dort und im Hauptmenü, Löschen auf beiden Seiten. „Ordner öffnen“ zeigt die Dateien im Dateimanager, damit man sie auf einen anderen PC mitnehmen kann. Kommt das Fenster wieder nach vorn, liest die Seite die Plätze neu ein. Überschreiben, Laden und Löschen fragen vorher nach (`ConfirmDialog`). Beim Laden gibt es als dritte Antwort „Ja & zurück ins Hauptmenü“ (`GameSession.load_slot_to_menu`). `SaveData.slot` merkt sich den Platz des laufenden Durchgangs: Wird er gelöscht, verschwindet auch `campaign.json` und damit „Fortsetzen“. Fehlt die Datei des Platzes oder stammt `campaign.json` aus der Zeit vor den Plätzen (kein `saved_at`), blendet `SaveService.load_continue()` „Fortsetzen“ nur aus und löscht nichts. Eine neue Kampagne wird erst gespeichert, wenn man es selbst tut: Solange `GameSession.is_unsaved` gilt, ruht das automatische Speichern, und ein vorhandener Stand bleibt unberührt. Ohne Spielstand fehlt im Hauptmenü „Fortsetzen“. Erst das Speichern auf einen Platz löst `campaign.json` ab, vor der Rückkehr ins Hauptmenü fragt `LeaveMenu`: „Ja, speichern“ führt über die Speicherplätze ins Hauptmenü, „Nein, nicht speichern“ verwirft die neue Kampagne. Ein Platz merkt sich Fortschritt, Level und Rücksetzpunkt (im Spiel „Checkpoint“), nicht die genaue Stelle. Energiekerne gibt es je Quelle nur einmal pro Kampagne: Eingesammelte Kernsplitter (`SaveData.shards`) liegen nie wieder da, Gegner, Kisten, Kampfzonen und Bosse merkt sich `SaveData.loot` über ihre Kennung (`LevelDirector._claim()`). Endloser Nachschub in Kampfzonen und vom Boss gerufene Gegner geben keine. Bei Formatänderungen `SaveData.VERSION` erhöhen und alte Daten in `from_dictionary()` umwandeln.

## Tests

`godot` steht für den Pfad zur Godot-Konsolenversion.

```
godot --headless --path . res://tests/test_runner.tscn
godot --path . res://tests/test_runner.tscn -- integration
godot --path . res://tests/benchmark.tscn
```

Der erste Aufruf führt alles ohne Fenster aus. Der zweite spielt den Menüablauf mit simuliertem Gamepad sichtbar durch und legt Bildschirmfotos in `tests/output/` ab. Der dritte misst alle Qualitätsstufen. Nur die Bewegungs- und Kameratests, schneller als Echtzeit: `godot --headless --fixed-fps 60 --path . res://tests/test_runner.tscn -- player`. Tests verwenden eigene Verzeichnisse und ändern keine echten Spielstände. Den Durchlauf der Level startet die Gruppe `levels` auf dieselbe Weise, ein einzelnes Level `levels/test_level_02.gd`. Die Kampfregeln prüft `gameplay`.

Ein Bot spielt ganze Level mit Kampfzonen, Terminals und Finale:

```
godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- 1 2 3
```

Mit dem Zusatz `boss` spielt er nur den Bosskampf. Er ist unverwundbar und findet Stellen, an denen ein Level hängen bleibt. Mit dem Zusatz `mortal` kann er verlieren. Das hilft beim Einschätzen der Schwierigkeit, ersetzt aber keinen Menschen: Der Bot weicht kaum aus.
