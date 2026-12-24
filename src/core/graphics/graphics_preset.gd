class_name GraphicsPreset
extends Resource
## Eine Qualitätsstufe. Werte werden ausschließlich von [code]Graphics[/code] angewendet.

@export var display_name := ""

@export_group("Kanten und Geometrie")
@export var msaa := Viewport.MSAA_DISABLED
## Fehlergrenze in Pixeln für automatische LODs. Höher = weniger Dreiecke.
@export_range(0.5, 8.0, 0.5) var lod_threshold := 1.0

@export_group("Schatten")
@export var directional_shadow_size := 2048
@export var positional_shadow_size := 2048
@export var shadow_filter := RenderingServer.SHADOW_QUALITY_SOFT_LOW
@export var shadow_mode := DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
@export_range(20.0, 300.0, 5.0) var shadow_distance := 80.0

@export_group("Effekte")
## Effekte sind nur aktiv, wenn das Level sie vorsieht UND die Stufe sie erlaubt.
@export var glow := true
@export var ssao := false
## Die folgenden Effekte gibt es nur im Forward+-Renderer.
@export var ssil := false
@export var volumetric_fog := false
