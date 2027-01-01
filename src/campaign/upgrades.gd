class_name Upgrades
extends RefCounted
## Verbesserungen für Anzug und Waffen. Bezahlt wird mit Energiekernen.
##
## Eine neue Verbesserung braucht einen Eintrag in [constant ENTRIES] und eine Zeile in
## [method apply]. Die Kennungen stehen im Spielstand und dürfen sich nicht ändern.

const COSTS: Array[int] = [90, 180, 300, 460]

## Nicht mehr erhältlich: id -> höchste Stufe. Alte Spielstände bekommen den Preis zurück.
const REMOVED: Dictionary[StringName, int] = {&"harvest": 3}

## Reiter der Werkstatt in ihrer Reihenfolge.
const GROUPS: Dictionary[StringName, String] = {
	&"suit": "Anzug",
	&"weapons": "Waffen",
	&"tuning": "Waffentechnik",
	&"abilities": "Fähigkeiten",
	&"salvage": "Bergung",
}

## Wirkungen nennen immer, was gemeint ist: Lebenspunkte, Schildpunkte, Energie der Druckwelle
## (heilt nicht) oder Energiekerne (Währung). Kernsplitter werden beim Einsammeln zu Energiekernen.
## id -> Reiter, Titel, Wirkung je Stufe, höchste Stufe. Mit "weapon" erscheint der
## Eintrag erst, wenn die Figur die Waffe besitzt. "costs" ersetzt die üblichen Preise.
const ENTRIES: Dictionary[StringName, Dictionary] = {
	&"armor": {"group": &"suit", "title": "Keramikpanzer", "effect": "+20 Lebenspunkte", "max": 4},
	&"shield": {"group": &"suit", "title": "Schildgenerator", "effect": "+15 Schildpunkte", "max": 4},
	&"plating": {"group": &"suit", "title": "Verbundplatten", "effect": "6 % weniger Schaden", "max": 4},
	&"recharge": {"group": &"suit", "title": "Schildpuls", "effect": "Schild 10 s früher wieder einsetzbar", "max": 3},
	&"nanites": {"group": &"suit", "title": "Nanogel", "effect": "Heilt langsam bis 50 % Leben", "max": 3},
	&"thrusters": {"group": &"suit", "title": "Schubdüsen", "effect": "Ausweichrolle 30 % früher bereit", "max": 2},
	&"dampers": {"group": &"suit", "title": "Falldämpfer", "effect": "Stürze kosten 25 % weniger Leben", "max": 3},
	&"last_stand": {"group": &"suit", "title": "Notfallkern", "effect": "Fängt 1 tödlichen Treffer je Leben ab", "max": 1, "costs": [650]},

	&"pulse_rifle": {"group": &"weapons", "title": "Impulsgewehr", "effect": "+15 % Schaden", "max": 4, "weapon": &"pulse_rifle"},
	&"pulse_overload": {"group": &"weapons", "title": "Überspannung", "effect": "Öfter 1 Schuss mit Doppelschaden", "max": 3, "weapon": &"pulse_rifle"},
	&"shotgun": {"group": &"weapons", "title": "Shotgun", "effect": "+15 % Schaden", "max": 4, "weapon": &"shotgun"},
	&"shotgun_pump": {"group": &"weapons", "title": "Schnellrepetierer", "effect": "Nächster Schuss 10 % früher", "max": 3, "weapon": &"shotgun"},
	&"scattergun": {"group": &"weapons", "title": "Streuer", "effect": "+15 % Schaden", "max": 4, "weapon": &"scattergun"},
	&"scatter_load": {"group": &"weapons", "title": "Schrotladung", "effect": "+1 Kugel je Schuss", "max": 3, "weapon": &"scattergun"},
	&"lance": {"group": &"weapons", "title": "Lanze", "effect": "+15 % Schaden", "max": 4, "weapon": &"lance"},
	&"lance_coil": {"group": &"weapons", "title": "Speicherspule", "effect": "+4 Druckwellen-Energie je Treffer", "max": 3, "weapon": &"lance"},
	&"plasma_thrower": {"group": &"weapons", "title": "Plasmawerfer", "effect": "+15 % Schaden", "max": 4, "weapon": &"plasma_thrower"},
	&"plasma_chamber": {"group": &"weapons", "title": "Plasmakammer", "effect": "+12 % Explosionsradius", "max": 3, "weapon": &"plasma_thrower"},
	&"arc_caster": {"group": &"weapons", "title": "Arkusstrahl", "effect": "+15 % Schaden", "max": 4, "weapon": &"arc_caster"},
	&"arc_link": {"group": &"weapons", "title": "Kettenglied", "effect": "Blitz trifft 1 Gegner mehr", "max": 2, "weapon": &"arc_caster"},

	&"loader": {"group": &"tuning", "title": "Schnelllader", "effect": "Nachladen 12 % kürzer", "max": 3},
	&"magazine": {"group": &"tuning", "title": "Großmagazin", "effect": "+15 % Munition je Magazin", "max": 4},
	&"trigger": {"group": &"tuning", "title": "Taktgeber", "effect": "+6 % Feuerrate", "max": 3},
	&"optics": {"group": &"tuning", "title": "Zieloptik", "effect": "20 % weniger Streuung", "max": 3},
	&"analysis": {"group": &"tuning", "title": "Schwachstellenanalyse", "effect": "+12 % Schaden an Schwachstellen", "max": 4},
	&"holster": {"group": &"tuning", "title": "Magnethalfter", "effect": "Waffenwechsel 25 % schneller", "max": 2},

	&"reactor": {"group": &"abilities", "title": "Reaktor", "effect": "Druckwelle lädt 30 % schneller auf", "max": 3},
	&"capacitor": {"group": &"abilities", "title": "Speicherzelle", "effect": "+15 Energiespeicher für Druckwellen", "max": 4},
	&"efficiency": {"group": &"abilities", "title": "Sparschaltung", "effect": "Druckwelle: 8 % weniger Energie", "max": 3},
	&"shockwave": {"group": &"abilities", "title": "Druckwelle", "effect": "+20 % Schaden, größerer Radius", "max": 3},
	&"shield_field": {"group": &"abilities", "title": "Langzeitfeld", "effect": "Schild schützt 0,8 s länger voll", "max": 3},
	&"shield_burst": {"group": &"abilities", "title": "Entladung", "effect": "Schild trifft am Ende Gegner ringsum", "max": 3},

	&"magnet": {"group": &"salvage", "title": "Kernmagnet", "effect": "Zieht Kerne aus 1,5 m mehr an", "max": 3},
	&"collector": {"group": &"salvage", "title": "Kernsammler", "effect": "+8 % Energiekerne beim Einsammeln", "max": 4},
	&"crates": {"group": &"salvage", "title": "Kistenspürer", "effect": "+1 Energiekern je zerstörter Kiste", "max": 3},
	&"medic": {"group": &"salvage", "title": "Feldmedizin", "effect": "Heilkapseln heilen 20 % mehr", "max": 3},
	&"scavenger": {"group": &"salvage", "title": "Bergungsglück", "effect": "Gegner verlieren öfter Heilkapseln", "max": 3},
}


static func get_level(progress: SaveData, id: StringName) -> int:
	return progress.upgrades.get(id, 0) if progress else 0


## Preis der nächsten Stufe oder -1, wenn die höchste erreicht ist.
static func get_cost(progress: SaveData, id: StringName) -> int:
	var level := get_level(progress, id)
	if level >= int(ENTRIES[id].max):
		return -1
	return ENTRIES[id].get("costs", COSTS)[level]


## Energiekerne, die eine entfernte Verbesserung bis zu dieser Stufe gekostet hat.
static func get_refund(id: StringName, level: int) -> int:
	var total := 0
	for k in clampi(level, 0, REMOVED.get(id, 0)):
		total += COSTS[k]
	return total


static func can_buy(progress: SaveData, id: StringName) -> bool:
	var cost := get_cost(progress, id)
	return cost > 0 and progress.cores >= cost


static func buy(progress: SaveData, id: StringName) -> bool:
	if not can_buy(progress, id):
		return false
	progress.cores -= get_cost(progress, id)
	progress.upgrades[id] = get_level(progress, id) + 1
	return true


## Einträge eines Reiters, ohne Angabe alle. Waffen erscheinen erst, wenn die Figur sie
## besitzt.
static func get_available(weapon_level: int, group := &"") -> Array[StringName]:
	var result: Array[StringName] = []
	for id in ENTRIES:
		if group != &"" and ENTRIES[id].group != group:
			continue
		var weapon := _find_weapon(ENTRIES[id].get("weapon", &""))
		if weapon == null or weapon.unlock_level <= weapon_level:
			result.append(id)
	return result


## Überträgt alle Stufen und den Schwierigkeitsgrad auf die Figur.
static func apply(player: Player, progress: SaveData) -> void:
	var level := func(id: StringName) -> int: return get_level(progress, id)
	_apply_suit(player, level)
	_apply_weapons(player.combat, level)
	_apply_abilities(player.combat, level)
	player.pickup_range = 1.5 * level.call(&"magnet")
	player.core_bonus = 0.08 * level.call(&"collector")
	player.crate_bonus = level.call(&"crates")
	player.healing_scale = 1.0 + 0.2 * level.call(&"medic")
	player.healing_luck = 1.0 + 0.35 * level.call(&"scavenger")


static func _apply_suit(player: Player, level: Callable) -> void:
	var health := player.health
	var full := health.get_ratio() >= 1.0
	health.max_health = 100.0 + 20.0 * level.call(&"armor")
	health.set_max_shield(50.0 + 15.0 * level.call(&"shield"))
	health.regeneration = 1.0 * level.call(&"nanites")
	health.set_max_rescues(level.call(&"last_stand"))
	if full:
		health.heal(health.max_health)
	player.damage_taken_scale = 1.0 - 0.06 * level.call(&"plating")
	if Battle.current:
		player.damage_taken_scale *= Battle.current.difficulty.damage_taken
	player.dodge_cooldown_scale = 1.0 - 0.3 * level.call(&"thrusters")
	player.fall_damage_scale = 1.0 - 0.25 * level.call(&"dampers")


static func _apply_weapons(combat: PlayerCombat, level: Callable) -> void:
	for weapon in PlayerCombat.WEAPONS:
		combat.weapon_scales[weapon.id] = 1.0 + 0.15 * level.call(weapon.id)
	var overload: int = level.call(&"pulse_overload")
	combat.overload_interval = 10 - 2 * overload if overload > 0 else 0
	combat.pump_scale = 1.0 - 0.1 * level.call(&"shotgun_pump")
	combat.extra_pellets = level.call(&"scatter_load")
	combat.lance_energy = 4.0 * level.call(&"lance_coil")
	combat.blast_scale = 1.0 + 0.12 * level.call(&"plasma_chamber")
	combat.arc_jumps = 3 + level.call(&"arc_link")
	combat.reload_scale = 1.0 - 0.12 * level.call(&"loader")
	combat.set_magazine_scale(1.0 + 0.15 * level.call(&"magazine"))
	combat.fire_rate_scale = 1.0 + 0.06 * level.call(&"trigger")
	combat.spread_scale = 1.0 - 0.2 * level.call(&"optics")
	combat.weak_point_scale = 1.0 + 0.12 * level.call(&"analysis")
	combat.switch_scale = 1.0 - 0.25 * level.call(&"holster")


static func _apply_abilities(combat: PlayerCombat, level: Callable) -> void:
	combat.energy_rate = 5.0 * (1.0 + 0.3 * level.call(&"reactor"))
	combat.set_max_energy(100.0 + 15.0 * level.call(&"capacitor"))
	combat.ability_cost_scale = 1.0 - 0.08 * level.call(&"efficiency")
	combat.set_shield_cooldown(40.0 - 10.0 * level.call(&"recharge"))
	combat.shockwave_scale = 1.0 + 0.2 * level.call(&"shockwave")
	combat.shield_duration = 4.0 + 0.8 * level.call(&"shield_field")
	combat.shield_burst = 40.0 * level.call(&"shield_burst")


static func _find_weapon(id: StringName) -> WeaponData:
	for weapon in PlayerCombat.WEAPONS:
		if weapon.id == id:
			return weapon
	return null
