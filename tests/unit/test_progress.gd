extends TestCase
## Werkstatt, Datenkerne, Rücksetzpunkte und alte Spielstände.


func test_upgrades_cost_cores_and_end_at_maximum() -> void:
	var progress := SaveData.new()
	progress.cores = 89
	check(not Upgrades.buy(progress, &"armor"), "Zu wenig Kerne")
	progress.cores = 5000
	var spent := 0
	for cost in Upgrades.COSTS:
		check(Upgrades.buy(progress, &"armor"), "Stufe für %d Kerne" % cost)
		spent += cost
	check_equal(progress.cores, 5000 - spent, "Restliche Kerne")
	check(not Upgrades.buy(progress, &"armor"), "Über die letzte Stufe hinaus geht nichts")
	check_equal(Upgrades.get_cost(progress, &"armor"), -1, "Kein weiterer Preis")


func test_weapons_appear_when_owned() -> void:
	check(not &"arc_caster" in Upgrades.get_available(1), "Arkusstrahl fehlt am Anfang")
	check_equal(Upgrades.get_available(50).size(), Upgrades.ENTRIES.size(), "Am Ende ist alles da")


func test_every_upgrade_belongs_to_a_tab() -> void:
	var count := 0
	for group in Upgrades.GROUPS:
		var ids := Upgrades.get_available(50, group)
		check(ids.size() > 0 and ids.size() <= WorkshopMenu.ROWS * WorkshopMenu.COLUMNS, "%s passt auf eine Seite" % group)
		check(Upgrades.get_available(1, group).size() > 0, "%s ist nie leer" % group)
		count += ids.size()
	check_equal(count, Upgrades.ENTRIES.size(), "Kein Eintrag ohne Reiter")
	for id in Upgrades.ENTRIES:
		var entry := Upgrades.ENTRIES[id]
		check((entry.get("costs", Upgrades.COSTS) as Array).size() >= entry.max, "%s hat genug Preise" % id)


func test_new_fields_survive_saving() -> void:
	var progress := SaveData.new()
	progress.cores = 321
	progress.upgrades[&"shield"] = 2
	progress.weapon = &"lance"
	progress.add_data_core(3, 1)
	progress.add_data_core(3, 2)
	progress.set_checkpoint(4, 2)
	var text := JSON.stringify(progress.to_dictionary())
	var loaded := SaveData.from_dictionary(JSON.parse_string(text))
	check_equal(loaded.cores, 321, "Kerne")
	check_equal(loaded.upgrades.get(&"shield", 0), 2, "Verbesserung")
	check(loaded.has_data_core(3, 1) and not loaded.has_data_core(3, 0), "Datenkerne einzeln gemerkt")
	check_equal(loaded.count_data_cores(), 2, "Anzahl Datenkerne")
	check_equal(loaded.weapon, &"lance", "Letzte Waffe")
	check_equal(loaded.checkpoint_level, 4, "Level des Rücksetzpunkts")
	check_equal(loaded.checkpoint_index, 2, "Rücksetzpunkt")


func test_removed_upgrade_is_refunded_once() -> void:
	var old := SaveData.new().to_dictionary()
	old["cores"] = 10
	old["upgrades"] = {"harvest": 2, "lance_coil": 1, "armor": 1, "unbekannt": 3}
	var loaded := SaveData.from_dictionary(JSON.parse_string(JSON.stringify(old)))
	check_equal(loaded.cores, 10 + Upgrades.COSTS[0] * 2 + Upgrades.COSTS[1], "Preis von Energieernte und Speicherspule zurück")
	check_equal(loaded.upgrades.keys(), [&"armor"], "Nur gültige Verbesserungen bleiben")
	var again := SaveData.from_dictionary(JSON.parse_string(JSON.stringify(loaded.to_dictionary())))
	check_equal(again.cores, loaded.cores, "Nur einmal erstattet")


func test_old_save_still_loads() -> void:
	var old := SaveData.new().to_dictionary()
	for key: String in ["cores", "upgrades", "data_cores", "checkpoint_level", "checkpoint_index", "is_campaign_finished"]:
		old.erase(key)
	old["version"] = 1
	old["highest_unlocked_level"] = 6
	old["best_times"] = {"4": 300.0, "5": 400.0}
	var loaded := SaveData.from_dictionary(JSON.parse_string(JSON.stringify(old)))
	check(loaded != null, "Spielstand der Version 1 lädt")
	if loaded:
		check_equal(loaded.highest_unlocked_level, 12, "Das alte Level 6 ist jetzt Level 12")
		check_equal(loaded.best_times.keys(), [4, 11], "Bestzeiten wandern mit")
		check_equal(loaded.cores, 0, "Neue Werte beginnen leer")


func test_completing_a_level_clears_checkpoint() -> void:
	var progress := SaveData.new()
	progress.set_checkpoint(1, 3)
	progress.complete_level(1, 300.0)
	check_equal(progress.checkpoint_level, 0, "Rücksetzpunkt gelöscht")
	check(progress.is_level_unlocked(2), "Nächstes Level offen")
	progress.complete_level(SaveData.LEVEL_COUNT, 900.0)
	check(progress.is_campaign_finished, "Kampagne geschafft")


func test_workshop_texts_fit_on_the_card() -> void:
	for id in Upgrades.ENTRIES:
		var entry := Upgrades.ENTRIES[id]
		var prices: Array = entry.get("costs", Upgrades.COSTS)
		for cost: int in [prices[int(entry.max) - 1], -1]:
			var card := UpgradeCard.new()
			add_child(card)
			card.show_state(entry, 0, cost, true)
			var room := UpgradeCard.SIZE.x - 48.0 - card._cost.get_minimum_size().x - 12.0
			var width := card._effect.get_minimum_size().x
			check(width <= room, "%s: „%s“ ist %d px zu breit" % [id, entry.effect, width - room])
			card.free()
