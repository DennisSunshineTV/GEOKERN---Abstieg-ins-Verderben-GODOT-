class_name WeaponCard
extends PanelContainer
## Alles über eine Waffe auf einer Karte, für die Seite „Waffen“ in [StoryPage]. Sämtliche
## Zahlen kommen aus [WeaponData] und [Upgrades], eine neue Waffe erscheint also von selbst.

## Freigestellte Bilder der Modelle, siehe tools/bake_previews.gd.
const PICTURE := "res://src/campaign/previews/weapon_%s.png"
const PICTURE_SIZE := Vector2(300, 130)
## Waffen, die man noch nicht hat, bleiben im Dunkeln.
const LOCKED_TINT := Color(0.3, 0.31, 0.34)
const TEXT_SIZE := 22
const VALUE_SIZE := 30
const TITLE_SIZE := 15

var _weapon: WeaponData
## Taste, mit der man die Waffe wählt.
var _slot: int


func _init(weapon: WeaponData, slot: int) -> void:
	_weapon = weapon
	_slot = slot
	theme_type_variation = &"SettingRow"
	mouse_filter = MOUSE_FILTER_PASS


func _ready() -> void:
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 12)
	add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 28)
	margin.add_child(row)

	var left := VBoxContainer.new()
	left.add_theme_constant_override(&"separation", 6)
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(left)
	left.add_child(_create_picture())
	var place := _add_label(left, "Taste %d   ·   Ab Level %d" % [_slot, _weapon.unlock_level], 19, UiPalette.MUTED)
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var right := VBoxContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_theme_constant_override(&"separation", 10)
	row.add_child(right)
	_add_label(right, _weapon.display_name.to_upper(), 25, _weapon.color).theme_type_variation = &"SectionLabel"
	_add_label(right, get_text(_weapon), TEXT_SIZE, UiPalette.PAPER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var values := HBoxContainer.new()
	right.add_child(values)
	var facts := get_facts(_weapon)
	for title in facts:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.add_theme_constant_override(&"separation", -4)
		values.add_child(column)
		_add_label(column, title.to_upper(), TITLE_SIZE, UiPalette.MUTED)
		_add_label(column, facts[title], VALUE_SIZE, UiPalette.PAPER)
	var upgrades := get_upgrades(_weapon)
	if not upgrades.is_empty():
		var shop := HBoxContainer.new()
		shop.add_theme_constant_override(&"separation", 14)
		right.add_child(shop)
		_add_label(shop, "Werkstatt:", 19, UiPalette.MUTED).size_flags_vertical = SIZE_SHRINK_BEGIN
		_add_label(shop, "\n".join(upgrades), 19, UiPalette.MUTED)


## Beschreibung, ergänzt um das, was sich aus den Werten ergibt.
static func get_text(weapon: WeaponData) -> String:
	var text := weapon.description
	if weapon.range_steps > 0:
		var steps := PackedStringArray()
		var length := weapon.reach / weapon.range_steps
		for step in weapon.range_steps:
			steps.append("%s bis %s" % [_number(weapon.damage * weapon.get_damage_share((step + 0.5) * length)), _meters((step + 1) * length)])
		text += " Schaden: %s. Weiter weg macht sie keinen." % ", ".join(steps)
	if weapon.blast_radius > 0.0:
		text += " Die Explosion trifft alles im Umkreis von %s, am Rand mit halber Kraft." % _meters(weapon.blast_radius)
	return text


## Überschrift -> Wert, in der Reihenfolge der Anzeige.
static func get_facts(weapon: WeaponData) -> Dictionary[String, String]:
	return {
		"Schaden": ("%d × " % weapon.pellets if weapon.pellets > 1 else "") + _number(weapon.damage),
		"Schuss je Sek.": _number(1.0 / weapon.fire_interval),
		"Schaden je Sek.": str(roundi(weapon.damage * weapon.pellets / weapon.fire_interval)),
		"Reichweite": _meters(weapon.reach) if weapon.projectile_gravity == 0.0 else "Bogen",
		"Magazin": str(weapon.magazine),
		"Nachladen": _number(weapon.reload_time) + " s",
		"Wechsel": _number(weapon.switch_time) + " s",
	}


static func get_upgrades(weapon: WeaponData) -> PackedStringArray:
	var result := PackedStringArray()
	for entry: Dictionary in Upgrades.ENTRIES.values():
		if entry.get("weapon", &"") == weapon.id:
			result.append("%s (%s, %d Stufen)" % [entry.title, entry.effect, entry.max])
	return result


## Mit geschütztem Leerzeichen, damit Zahl und Einheit in einer Zeile bleiben.
static func _meters(value: float) -> String:
	return _number(value) + "\u00a0m"


## Höchstens eine Stelle nach dem Komma.
static func _number(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0").replace(".", ",")


func _add_label(parent: Control, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	parent.add_child(label)
	return label


## Die Waffe vor einem weichen Schein in ihrer Farbe.
func _create_picture() -> Control:
	var is_known := _weapon.unlock_level == 1 or GameSession.is_level_unlocked(_weapon.unlock_level)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(_weapon.color, 0.2 if is_known else 0.05))
	gradient.set_color(1, Color(_weapon.color, 0.0))
	var glow := GradientTexture2D.new()
	glow.gradient = gradient
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	var back := _create_layer(glow, TextureRect.STRETCH_SCALE)
	back.custom_minimum_size = PICTURE_SIZE
	var front := _create_layer(load(PICTURE % _weapon.id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	front.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	front.modulate = Color.WHITE if is_known else LOCKED_TINT
	back.add_child(front)
	front.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return back


static func _create_layer(texture: Texture2D, stretch: TextureRect.StretchMode) -> TextureRect:
	var layer := TextureRect.new()
	layer.texture = texture
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = stretch
	layer.mouse_filter = MOUSE_FILTER_IGNORE
	return layer
