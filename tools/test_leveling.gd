extends SceneTree
# Self-check for WC3-faithful leveling math (Heroes.level_bonuses).
# Run: godot --headless --path . --script res://tools/test_leveling.gd

func _init() -> void:
	# Level 1 adds nothing, so the hand-tuned base stats are untouched.
	var b1 := Heroes.level_bonuses("Battlemage", 1)
	assert(b1["hp"] == 0 and b1["damage"] == 0 and b1["armor"] == 0, "L1 must add nothing")

	# Battlemage: STR primary, +3.1 str/level. At L5, 4 levels = 12.4 str gained.
	var b5 := Heroes.level_bonuses("Battlemage", 5)
	assert(b5["hp"] == int(round(Heroes.HP_PER_STR * 3.1 * 4)), "battlemage L5 hp")
	assert(b5["damage"] == int(round(Heroes.DMG_PER_PRIMARY * 3.1 * 4)), "battlemage L5 dmg from STR")

	# Asassin: AGI primary, +3.0 agi/level -> damage, armor, attack speed all off AGI.
	var a5 := Heroes.level_bonuses("Asassin", 5)
	assert(a5["damage"] == int(round(Heroes.DMG_PER_PRIMARY * 3.0 * 4)), "asassin L5 dmg from AGI")
	assert(a5["armor"] == int(round(Heroes.ARMOR_PER_AGI * 3.0 * 4)), "asassin L5 armor")
	assert(a5["attack_speed_pct"] > 0.0, "asassin gains attack speed")

	# Unknown class falls back to _default growth and still scales.
	assert(Heroes.level_bonuses("Nonexistent", 5)["hp"] > 0, "default growth applies")

	# Opening balance: the easiest grunt (30 HP) vs the starting Worn Sword (10 dmg).
	var GRUNT_HP := 30
	var START_DMG := 10
	var l1_dmg := START_DMG + int(Heroes.level_bonuses("Battlemage", 1)["damage"])
	var l1_hits := ceili(float(GRUNT_HP) / float(l1_dmg))
	assert(l1_hits >= 3 and l1_hits <= 5, "grunt should take 3-5 hits at level 1")
	assert(l1_dmg < GRUNT_HP, "no one-shot on the grunt at level 1 without gear")
	var l5_dmg := START_DMG + int(Heroes.level_bonuses("Battlemage", 5)["damage"])
	assert(l5_dmg >= GRUNT_HP, "Battlemage should one-shot the grunt by level 5")

	print("leveling self-check: OK")
	quit()
