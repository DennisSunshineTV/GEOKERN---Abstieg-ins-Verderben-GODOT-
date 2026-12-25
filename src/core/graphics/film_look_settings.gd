class_name FilmLookSettings
extends Resource
## Werte für [FilmLook], je Level gespeichert.

## Stärke der Strahlen um die Sonne. 0 = keine.
@export_range(0.0, 2.0, 0.05) var shafts := 0.0
@export var shaft_color := Color(1.0, 0.75, 0.45)
## Farbton dunkler und heller Bildteile. Mittleres Grau (0,5) ändert nichts.
@export var shadow_tint := Color(0.46, 0.50, 0.54)
@export var light_tint := Color(0.54, 0.50, 0.45)
@export_range(0.5, 1.5, 0.01) var contrast := 1.0
@export_range(0.0, 1.0, 0.01) var vignette := 0.35
@export_range(0.0, 0.2, 0.005) var grain := 0.03
@export_range(0.0, 1.0, 0.05) var sharpness := 0.35
