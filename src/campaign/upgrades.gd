class_name Upgrades
extends RefCounted
## Verbesserungen für Anzug und Waffen. Bezahlt wird mit Energiekernen.

const COSTS: Array[int] = [90, 180, 300, 460]

## id -> Titel, Wirkung je Stufe, höchste Stufe.
const ENTRIES: Dictionary[StringName, Dictionary] = {
	&"armor": {"title": "Keramikpanzer", "effect": "+20 Lebenspunkte", "max": 4},
	&"shield": {"title": "Schildgenerator", "effect": "+15 Schild", "max": 4},
	&"reactor": {"title": "Reaktor", "effect": "Energie lädt 30 % schneller", "max": 3},
	&"loader": {"title": "Schnelllader", "effect": "Nachladen 12 % kürzer", "max": 3},
	&"shockwave": {"title": "Druckwelle", "effect": "+20 % Schaden, größerer Radius", "max": 3},
	&"pulse_rifle": {"title": "Impulsgewehr", "effect": "+15 % Schaden", "max": 4},
	&"scattergun": {"title": "Streuer", "effect": "+15 % Schaden", "max": 4},
	&"lance": {"title": "Lanze", "effect": "+15 % Schaden", "max": 4},
	&"plasma_thrower": {"title": "Plasmawerfer", "effect": "+15 % Schaden", "max": 4},
	&"arc_caster": {"title": "Arkusstrahl", "effect": "+15 % Schaden", "max": 4},
}


static func get_level(progress: SaveData, id: StringName) -> int:
	return progress.upgrades.get(id, 0) if progress else 0


## Preis der nächsten Stufe oder -1, wenn die höchste erreicht ist.
static func get_cost(progress: SaveData, id: StringName) -> int:
	var level := get_level(progress, id)
	return COSTS[level] if level < int(ENTRIES[id].max) else -1


static func can_buy(progress: SaveData, id: StringName) -> bool:
	var cost := get_cost(progress, id)
	return cost > 0 and progress.cores >= cost


static func buy(progress: SaveData, id: StringName) -> bool:
	if not can_buy(progress, id):
		return false
	progress.cores -= get_cost(progress, id)
	progress.upgrades[id] = get_level(progress, id) + 1
	return true


## Waffen erscheinen in der Werkstatt erst, wenn die Figur sie besitzt.
static func get_available(weapon_level: int) -> Array[StringName]:
	var result: Array[StringName] = []
	for id in ENTRIES:
		var weapon := _find_weapon(id)
		if weapon == null or weapon.unlock_level <= weapon_level:
			result.append(id)
	return result


## Überträgt alle Stufen und den Schwierigkeitsgrad auf die Figur.
static func apply(player: Player, progress: SaveData) -> void:
	var full := player.health.get_ratio() >= 1.0
	player.health.max_health = 100.0 + 20.0 * get_level(progress, &"armor")
	player.health.max_shield = 50.0 + 15.0 * get_level(progress, &"shield")
	if full:
		player.health.refill()
	player.combat.energy_rate = 5.0 * (1.0 + 0.3 * get_level(progress, &"reactor"))
	player.combat.reload_scale = 1.0 - 0.12 * get_level(progress, &"loader")
	player.combat.shockwave_scale = 1.0 + 0.2 * get_level(progress, &"shockwave")
	for weapon in PlayerCombat.WEAPONS:
		player.combat.weapon_scales[weapon.id] = 1.0 + 0.15 * get_level(progress, weapon.id)
	if Battle.current:
		player.damage_taken_scale = Battle.current.difficulty.x


static func _find_weapon(id: StringName) -> WeaponData:
	for weapon in PlayerCombat.WEAPONS:
		if weapon.id == id:
			return weapon
	return null
