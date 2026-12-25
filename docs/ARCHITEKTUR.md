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
| `Settings` | Optionen laden, prüfen und speichern; meldet Änderungen über `changed` |
| `Graphics` | Qualitätsstufen auf Fenster, Viewport und Levelumgebung anwenden |
| `GameInput` | Sticks aufbereiten, Gerät erkennen, Vibration, Mauszeiger |
| `SaveService` | Spielstand mit Sicherungskopie schreiben und lesen |
| `GameSession` | Aktueller Durchgang: Kampagne, Level, Zeit, Fortschritt |
| `Sound` | Klänge, Musik und Umgebungsgeräusche, Töne der Menüs |
| `SceneRouter` | Szenenwechsel mit Blende und Laden im Hintergrund |
| `DebugOverlay` | Leistungsanzeige (F3) |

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
- **Säulen** ignoriert sie im Vorbeilaufen. Wer länger als 0,45 s dahinter steht, bekommt die Kamera herangeholt. Dabei gleitet sie kurz durch die Säule. Als Säule zählt, was links und rechts Platz lässt.
- **Sprünge** geht sie nur zu 30 % mit. Bezug ist der zuletzt betretene Boden. Beim Sturz darunter folgt sie schnell.
- **Mitdrehen** gibt es nur auf dem Gamepad, 0,9 s nach der letzten eigenen Drehung. Abschaltbar in den Einstellungen.
- **Sehr nah** (unter 1,25 m) löst sich die Figur in ein Punktraster auf.
- **Erschütterung** löst `add_shake(stärke)` aus. Sie verschiebt nur das Bild, die Laufrichtung bleibt ruhig.
- Alles, was die Kamera aufhalten soll, muss auf der Physikebene `world` liegen.

Tavens Mesh entsteht in `taven_sculpture.gd`, der Kopf in `taven_face.gd`, und liegt fertig gebacken in `taven_mesh.res`. Nach Änderungen am Aussehen neu erzeugen:

```
godot --headless --path . --script res://tools/bake_taven.gd
```

Die ganze Figur ist ein Mesh mit einem Material. Farbe, Metall, Rauheit und Leuchtkraft stecken in den Vertexdaten. Ab Kapitel II kommen Schutzmodule hinzu (`taven_modules_1.res` bis `_4.res`, gesetzt mit `TavenModel.set_modules()`). Dasselbe Werkzeug erzeugt sie.

Stoff und Leder sind im Mesh markiert (`Finish.fabric`, UV2.y) und bekommen eine Gewebetextur. Sie haftet über die Ruhelage in CUSTOM0, damit sie beim Laufen nicht über die Figur rutscht.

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
| `LevelPlan`, `LevelRoute` | Level 5–10 und ab 15: bauen die Strecke Stück für Stück und zeichnen den Laufweg mit auf |
| `LevelGeometry` | Sammelt Flächen, Kollision und Lampen |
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
- **Bewegliche Teile:** Ein Bauplan kann mit `get_parts()` und `build_part()` eigene Stücke liefern. `bake_level.gd` legt sie als `level_XX_part_<name>.scn` ab, nur Meshes mit Licht, ohne Kollision. Level 9 nutzt das für den Tunnel: Der Zug steht still, `TrainRide` zieht die Stücke an ihm vorbei. So läuft die Figur wie auf festem Boden.
- **Texturen** werden beim Import auf dem Prozessor komprimiert (`compress_with_gpu=false` in den Projekteinstellungen). Auf der Grafikkarte erzeugt der alte Treiber des Laptops dabei Datenmüll. `test_textures.gd` prüft das Ergebnis.
- **Lampen:** Ihr Licht steckt in den Vertexdaten, die Anzahl ist deshalb egal. Zusätzlich entstehen wenige echte Lichter, die nur Render-Ebene 2 beleuchten. Alles Bewegliche (Figur, Gegner) gehört auf Ebene 2. So taucht es auch nicht in den einmalig aufgenommenen Spiegelungen auf.
- **Aufeinander liegende Flächen** aus Beton, Stahl, Platten, Fels, Asphalt oder Gitter sind erlaubt. Der Backvorgang regelt, welche vorn ist. Leuchtflächen und Glas brauchen mindestens 1 cm Abstand zum Untergrund, sonst warnt er.
- **Stärke der Spiegelung** auf nassem Boden: `mirror` in `surface.gdshader`, je Material änderbar.
- **Spiegelungen:** `baker.probes` legt Bereiche fest, die beim Laden einmal aufgenommen werden. Das geschieht in `Level.prepare()` hinter der Ladeblende, damit sie beim Aufblenden schon fertig sind.
- **Rücksetzpunkte:** `baker.checkpoints` legt fest, wo es nach einem Sturz weitergeht. Berührt die Figur einen Punkt im Umkreis von 5 m, gilt er als erreicht.
- **Helligkeit unter der Erde:** `ambient_light_source = 2` (feste Farbe) in der Levelszene, dazu `baker.min_sky` und `baker.lamp_scale` im Bauplan. Licht vom Himmel wäre in Höhlen fast schwarz. Räume mit vielen Lampen bekommen zusätzlich `baker.lamp_limit`, das begrenzt das Lampenlicht weich, damit nichts überstrahlt.
- **Leuchtende Flächen:** Kristall, Wasser, Glas und Wasserfall haben eigene Shader ohne vorberechnetes Licht. Ihr Schein auf die Umgebung kommt aus den Lampen, die die Bausteine in `LevelDepths` und `LevelStation` selbst setzen.
- **Große Metallwände:** `Surface.ARMOR` statt `STEEL` nehmen. Die Platten sind größer und fast ohne Flecken, Rost würde sich auf hohen Wänden sichtbar wiederholen.
- **Regen** endet an der Höhenkarte (`cover_map`). Unter Dächern bleibt es ohne weiteres Zutun trocken.
- **Leistung:** Große Wände verdecken, was dahinter liegt. Kleinteile verschwinden nach 62 m.
- **Texturen** berechnet `tools/textures/surfaces.gdshader`. Neu erzeugen mit `godot --path . --script res://tools/bake_textures.gd` (braucht ein Fenster), danach `--import`. Eine einzelne Oberfläche: Namen anhängen, zum Beispiel `-- armor`. Bei einer neuen Oberfläche die Importeinstellungen von `armor_*` übernehmen, sonst fehlen die Mipmaps und sie flimmert.

Maße für Sprungstrecken: Lücken bis 2,6 m und Stufen bis 1 m sind aus dem normalen Lauf gut zu schaffen. `tests/levels/` läuft jedes Level vom Start bis in die Arena ab (Basis: `LevelTestCase`). Der Testläufer springt an Kanten und über Hindernisse von 0,5 bis 1,3 m Höhe.

### Verwitterter Look

Vorlage ist `docs/referenz/Grafikvorbild/apocalypse.png`. Bisher auf Level 1 bis 3 angewendet.

| Baustein | Aufgabe |
|---|---|
| `tools/levels/level_nature.gd` (`LevelNature`) | Wiesen, Büsche, Bäume, Efeu, Ranken, Laub. Eigener Zufallsgenerator, damit Bewuchs die übrige Geometrie nicht verschiebt |
| `tools/levels/level_ruins.gd` (`LevelRuins`) | Schilder, Autowracks, Laternen, Turmruinen, Hochstraße, Bewehrung |
| `tools/textures/leaf_atlas.gd`, `sign_atlas.gd` | Zeichnen die Atlanten `leaves` und `signs`. Neu erzeugen mit `bake_textures.gd -- leaves signs`, danach `--import` |
| `LevelGeometry.rock()`, `terrain()` | Feines Felsrelief nur in der sichtbaren Fläche. Die Kollision bleibt glatt, das Licht wird vor der Kollision berechnet (`light_origins`) |
| `baker.ground_cover` | Farbe und Stärke von Staub oder Moos auf waagerechten Flächen. Deckkraft 0 schaltet ab |
| `FilmLook`, `FilmLookSettings` | Bildstimmung je Level: Sonnenstrahlen, Farbton, Kontrast, Vignette, Korn. Wird in der Levelszene eingetragen |

Bei tief stehender Sonne braucht das Licht `directional_shadow_pancake_size = 150`, sonst zeigt sich an der Schattengrenze eine helle Naht.

## Levelablauf

Zwei erzeugte Ressourcen je Level beschreiben, was wo passiert. Beide nicht von Hand ändern.

| Ressource | Inhalt | Erzeugt von |
| --- | --- | --- |
| `level_XX_path.tres` (`LevelPath`) | Laufweg, freie Flächen, Arena | `bake_paths.gd` (Level 1–4, 11–14), `bake_level.gd` (übrige) |
| `level_XX_layout.tres` (`LevelLayout`) | Kampfzonen, Sammelstücke, Fallen, Plattformen, Kisten | `bake_layout.gd` |

`Level` startet damit den `LevelDirector`. Er führt durch die Abschnitte `INTRO`, `EXPLORE`, `BOSS_INTRO`, `BOSS` und `VICTORY`.

- **Kampfzonen** (`Encounter`) schließen ein Kraftfeld und schicken Gegnerwellen. Es gibt sieben Aufgaben: alle besiegen, Terminal hacken, Generatoren zerstören, durchhalten, mehrere Terminals bedienen, Gegenstände einsammeln, falsche Funksignale abschalten. Wer 9 s außer Sicht feststeckt, taucht an einer freien Stelle neu auf. So kann keine Zone hängen bleiben.
- **Aufträge:** `missions.gd` legt je Kampfzone Aufgabe und Texte fest. Level ohne Eintrag wechseln die Aufgaben selbst ab. Die Zahl der Einträge muss zur Zahl der Zonen passen. `skin` gibt Generatoren ein anderes Aussehen (Projektor, Geröll, Eis, Verteidigungskern), `item` bestimmt den Gegenstand, `airborne` schickt nur Flieger.
- **Boss:** Sind alle Zonen geschafft, öffnet sich das Tor zur Arena. Dort wartet in jedem Level ein Boss. Ob es ein Hauptboss ist, sagt `CampaignData.is_main_boss()` (jedes fünfte Level).
- **Förderbänder** stehen im `LevelPath` (`belts`, `belt_motion`) und schieben die Figur.
- **Bodenfelder** (`FloorTrap`: Strom, Frost, Glut) und **Holowände** (`HoloGate`) setzt der Bauplan mit `route.trap_deck()`, `route.traps()` und `route.holo()`. Beide warnen, bevor sie schaden.
- **Hologramme** (`Hologram`: Person, Gesteinsschichten, Erdmodell) sind reine Kulisse und kommen mit `_hologram()` aus dem Bauplan.
- **Gegnerauswahl:** `_roster` im `LevelDirector` nennt je Gegner Punkte und erstes Level.
- **Niederlage:** weiter am letzten Rücksetzpunkt. Er zählt erst, wenn die Kampfzonen davor geschafft sind (`allows_checkpoint()`). Der Boss gibt bei jedem Phasenwechsel Heilung frei. Ab der dritten Niederlage im selben Level sinkt der erlittene Schaden um je 10 %, höchstens um 40 %, und der Bosskampf beginnt in der bereits erreichten Phase (`HELP_AFTER`).
- **Zwischensequenzen** laufen über `Cinematic` und lassen sich immer überspringen. Ein weiches Licht an der Filmkamera beleuchtet dabei nur Figuren.
- **Vorwärmen:** `Prewarm` zeigt hinter der Ladeblende einmal alle Shader, Modelle und Effekte. Sonst übersetzt Godot sie mitten im Kampf, und das Bild stockt. Neue Shader in `src/combat/shaders` und `src/world/shaders` nimmt es von selbst auf, andere Ordner dort eintragen.
- **Texte** (Aufträge, Funksprüche, Datenkerne, Abspann) stehen in `story.gd`.

## Kampf

`Battle.current` ist der Treffpunkt aller Kampfsysteme eines Levels und in Menüs `null`.

- **Treffer:** Ziele nehmen `take_hit(hit: Hit) -> bool` entgegen. `HitZone` leitet Treffer an einem Bauteil weiter, zum Beispiel an einer Schwachstelle.
- **Geschosse, Effekte und Sammelstücke** haben keine eigenen Knoten. `Projectiles`, `Effects` und `Pickups` zeichnen sie gesammelt.
- **Waffen** sind Ressourcen in `src/combat/weapons/` (`WeaponData`), dazu ein Modell aus `tools/models/weapon_models.gd` und ein Eintrag in `PlayerCombat.WEAPONS`.
- **Schwierigkeitsgrade:** `Battle.DIFFICULTY` legt erlittenen Schaden, Leben und Tempo der Gegner fest.
- **Verbesserungen** stehen in `upgrades.gd`. `Upgrades.apply()` überträgt sie auf die Figur. `GROUPS` sind die Reiter der Werkstatt, je Reiter höchstens zehn Einträge. Kennungen nicht umbenennen, sie stehen im Spielstand.

### Gegner und Bosse

- Verhalten ist ein Ablauf mit `await` in `_behave()`. Er wartet auf `ticked`. Bei Betäubung oder Zerstörung bleibt der Takt aus, und der Ablauf steht von selbst still.
- Neuer Gegner: Klasse in `src/enemies/types/` von `Enemy` ableiten, Modell in `tools/models/enemy_models.gd` formen, in `_roster` eintragen.
- Bosse liegen in `src/bosses/types/boss_XX_name.gd`. Die Nummer ordnet sie dem Level zu. `Boss` bringt drei Phasen, Schwachstellen und fertige Angriffe mit. `MechBoss`, `SpiderBoss` und `FloatBoss` sind Grundlagen für Zweibeiner, Mehrbeiner und Flieger.
- Bausteine für Bosse: `ArmRig` (Greifarme), `ShieldBubble` (Schutzschild), `BossDevice` (zerstörbares Gerät in der Arena, etwa Datensäule oder Kupplung), `FrostPatch` (vereiste Bodenfläche). Helfer eines Bosses kommen über `_add_minion()`.
- Modelle neu erzeugen: `godot --headless --path . --script res://tools/bake_models.gd`

### Physikebenen

1 Welt, 2 Figur, 3 Gegner, 6 Interaktion, 7 Sammelstücke, 8 Auslöser.

## Klang

Alle Klänge und Musikstücke sind berechnet und liegen fertig in `src/audio/`. Neu erzeugen:

```
godot --headless --path . --script res://tools/bake_sounds.gd -- shot_pulse
godot --headless --path . --script res://tools/bake_music.gd -- 1 2 3 4 5 menu
```

Ohne Namen erzeugt `bake_sounds.gd` alle Klänge. Je Kapitel laufen `explore_N` und `combat_N` gleichzeitig, im Kampf wird die zweite Spur eingeblendet. Deshalb müssen beide gleich lang bleiben. Schaltflächen bekommen ihre Töne von selbst.

## Anzeige

`Hud` enthält Texte und Einblendungen. `HudCanvas` zeichnet Leben, Waffe, Fadenkreuz, Bossleiste und Zielmarke direkt.

Hinter dem Hauptmenü steht `MenuStage` (`src/ui/main_menu/stage/`): Taven auf einem Felsvorsprung, dahinter die Kulisse `CoreScenery` mit dem aufbrechenden Erdkern, drei Halteringen, Lavasee, Stationen und schwebenden Brocken. Netze und Rauschen entstehen einmal beim Laden, danach bewegen Shader fast alles. Alle sechs bis zehn Sekunden folgt ein Ausbruch; `MenuStage` gibt dafür nur die Sekunden seit dem letzten Ausbruch an `CoreScenery.update()` weiter. Mit `erupt()` lässt er sich auslösen.

## Szenen laden

Szenen wechselt nur `SceneRouter.go_to()`. Er kompiliert zuerst alle Skripte der Zielszene im Haupt-Thread und lädt den Rest im Hintergrund. Kompiliert Godot 4.8 Skripte in einem Lade-Thread, bleibt der Ladebildschirm in seltenen Fällen hängen (vgl. godot#125416). Deshalb `ResourceLoader.load_threaded_request()` nicht an anderer Stelle für Szenen mit Skripten verwenden.

## Ein Level hinzufügen

1. Bauplan `tools/levels/level_XX.gd` schreiben (Basis: `LevelPlan`) und backen, danach `bake_layout.gd` ausführen.
2. Neue Szene mit `Level` (`src/levels/level.gd`) an der Wurzel anlegen und `world_environment`, `sun` und `spawn_point` zuweisen.
3. In `src/campaign/campaign.tres` beim passenden Level `title` und `scene_path` eintragen.
4. Einen Boss in `src/bosses/types/`, Texte in `story.gd` und bei Bedarf Aufträge in `missions.gd` ergänzen. `test_content.gd` meldet, was fehlt.

Auswertung, Speichern und Freischalten übernimmt der `LevelDirector`.

Level ohne `scene_path` öffnen das Testgelände. `GrayboxBlock` liefert Quader mit Kollision und Meterraster für Rohbauten.

## Spielstand

Zum Testen sind alle Level wählbar: `UNLOCK_ALL_LEVELS` in `game_session.gd`. Für die normale Freischaltung auf `false` setzen. Im exportierten Spiel ist der Schalter immer wirkungslos.

Gespeichert wird automatisch an Rücksetzpunkten, nach Käufen und am Levelende: `user://saves/campaign.json`, dazu `campaign.backup.json` als Sicherung. Ist die Hauptdatei beschädigt, wird die Sicherung geladen. Bei Formatänderungen `SaveData.VERSION` erhöhen und alte Daten in `from_dictionary()` umwandeln.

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

Er ist unverwundbar und findet Stellen, an denen ein Level hängen bleibt. Mit dem Zusatz `mortal` kann er verlieren. Das hilft beim Einschätzen der Schwierigkeit, ersetzt aber keinen Menschen: Der Bot weicht kaum aus.
