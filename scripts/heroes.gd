class_name Heroes
extends RefCounted

## SOL's hero roster, extracted from the original map: ~31 classes, 5 skills each.
## Most are PLACEHOLDERS (names only). Battlemage and Asassin are fully implemented.

const IMPLEMENTED := {
	"Battlemage": [
		{"name": "Crushing Blow",   "effect": "damage_flat", "value": 4,    "max": 5, "desc": "+4 attack damage per rank"},
		{"name": "Dimension Door",  "effect": "move_speed",  "value": 26,   "max": 5, "desc": "+26 move speed per rank"},
		{"name": "Electric Zap",    "effect": "cleave",      "value": 4,    "max": 5, "desc": "attacks also zap nearby foes (4/rank)"},
		{"name": "Finger of Death", "effect": "crit",        "value": 0.07, "mult": 3.0, "max": 5, "desc": "7%/rank chance for 3x damage"},
		{"name": "Mana Shield",     "effect": "dmg_reduce",  "value": 0.06, "max": 5, "desc": "take 6% less damage per rank"},
	],
	"Asassin": [
		{"name": "Backstab",             "effect": "damage_flat", "value": 5,    "max": 5, "desc": "+5 attack damage per rank"},
		{"name": "Deathstrike",          "effect": "crit",        "value": 0.08, "mult": 2.5, "max": 5, "desc": "8%/rank chance for 2.5x damage"},
		{"name": "Poison Coated Weapons","effect": "damage_pct",  "value": 0.08, "max": 5, "desc": "+8% attack damage per rank"},
		{"name": "Master Combatant",     "effect": "swing_pct",   "value": 0.07, "max": 5, "desc": "attack 7% faster per rank"},
		{"name": "Master Asassin",       "effect": "move_speed",  "value": 18,   "max": 5, "desc": "+18 move speed per rank"},
	],
}

## Greybox gameplay base stats (placeholders tuned for our action combat; the
## real SOL stats are WC3-scale and live in STATS as reference). Weapons still
## define attack damage + swing speed; a hero's base gives HP, armor, move.
const BASE := {
	"_default":   {"max_hp": 100, "armor": 0, "move_speed": 320},
	"Battlemage": {"max_hp": 95,  "armor": 1, "move_speed": 300},
	"Asassin":    {"max_hp": 80,  "armor": 0, "move_speed": 345},
}

const CATALOG := {
	"Air Mage": ["Smog", "(AOhw)", "(AOwk)", "(AHmt)", "(Aamk)"],
	"Arch Druid": ["(ANbr)", "(ANht)", "(AOsw)", "Dire Wolf Form", "(Aamk)"],
	"Asassin": ["Poison Coated Weapons", "Master Asassin", "Master Combatant", "Deathstrike", "Backstab"],
	"Bandit King": ["(AOwk)", "(A00J)", "Stunning Strike", "Final Strike", "(Aamk)"],
	"Battlemage": ["Chrusing Blow", "Dimension Door", "Electric Zap", "Finger of Death", "Mana Shield"],
	"Blood Elf Fanatic": ["Thirst for Revenge", "Fanatical Strike", "Fanatic Endurance", "Death in Battle", "Aura of Fanatism"],
	"Bounty Hunter": ["Mark of The Hunted", "Accurate Blow", "Crippling Blow", "Paralytic Attack", "(Aamk)"],
	"COT Sponser": ["(A02E)", "(AHtc)", "(AHtb)", "(AHbh)", "(AHav)"],
	"Captain Gosu!": ["Gosu Shockwave!", "Gosu Flash!", "Gosulation!", "Gosu Can o' Whoopass!", "Gosu Bonus!"],
	"Dark Savior": ["Greater Fire", "Medean Cold", "Greater Lightning", "Reign of Darkness", "(Aamk)"],
	"Demon General": ["Death Coil", "(ANdr)", "Sentrys Will", "Reincarnation", "(Aamk)"],
	"Demon Sentry": ["Death Coil", "Sentrys Will", "(ANdr)", "Reincarnation", "(Aamk)"],
	"Dire Wolf Form Arch Druid": ["(ANbr)", "(ANht)", "Nightmare", "Dire Wolf Form", "(Aamk)"],
	"Dreamguard": ["Waking Dream", "Brainblast", "Focus the Mind", "Nightmare", "(Aamk)"],
	"Goober": ["Tentacle Impale", "Spawn Tentacle", "(AEah)", "(AUls)", "(Aamk)"],
	"Herald of Anubis": ["Breath of the Dying", "Summon Undead", "(ANdr)", "(A01Q)", "(Aamk)"],
	"Human Hunter": ["(ANht)", "Hunters Fire", "(AOcr)", "Hunters Frenzy", "(Aamk)"],
	"Master Pit Lord": ["Cleaving Attack", "Reincarnation", "Gate", "Death Coil", "Demonic Strenght"],
	"Medean Queen": ["Medean Cold", "Medean Guards", "Frost Armor (medean)", "(AOre)", "(Aamk)"],
	"Pandaren Earthshaker": ["(A01C)", "(A01B)", "Pulverize", "(A01N)", "(Aamk)"],
	"Pandaren Samurai": ["Focused Attack", "(AEim)", "(AOcr)", "(AOre)", "(Aamk)"],
	"Pandaren Sorcerer": ["(AUfn)", "(A01E)", "Greater Rejuvenation", "(AHpx)", "(Aamk)"],
	"Ronin Penguin": ["(AUfn)", "(AUfu)", "Summon Polar Bear", "(AEtq)", "(Aamk)"],
	"Savior": ["Savior Teleport", "(AHtc)", "(AHbh)", "(AHav)", "(Aamk)"],
	"Sea Demi God": ["(AHwe)", "(AEev)", "(AOmi)", "(AEsb)", "(Aamk)"],
	"Shadow Elemental": ["Shadows Step", "Shadows Wall", "Shadow Swarm", "Summoning of the Night", "(Aamk)"],
	"Swamp Master": ["(ANmo)", "(AHwe)", "Swamp Brawler", "(AEsf)", "(Aamk)"],
	"The Grim Reaper": ["Animate Dead", "Rift", "Stop Time", "Skeletal Fighter", "Soul Catch"],
	"Void Boss": ["(AEev)", "(AHav)", "(AOcr)", "Bryans Anger!", "(Aamk)"],
	"Wizard": ["Firebolt", "Corpse Explosion", "Curse", "Leech Life", "(A02E)"],
	"Worm Lord": ["Worm Wave", "Worm Strike", "Wormy madness", "(ANdo)", "(Aamk)"],
}

## Reference stats pulled from the map. Many are placeholders (the map inherits
## them from base units); each entry's "placeholders" lists which were made up.
const STATS := {
	"Air Mage": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 20, "agi": 18, "int": 20, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary", "str", "agi"]},
	"Arch Druid": {"hp": 100, "damage": 12, "attack_cd": 2.04, "armor": 0, "move_speed": 300, "primary": "INT", "str": 18, "agi": 18, "int": 21, "placeholders": ["hp", "damage", "armor"]},
	"Asassin": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 20, "agi": 21, "int": 18, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary", "str"]},
	"Bandit King": {"hp": 100, "damage": 12, "attack_cd": 1.9, "armor": 0, "move_speed": 290, "primary": "STR", "str": 20, "agi": 18, "int": 18, "placeholders": ["hp", "damage", "armor", "move_speed", "primary", "str", "agi", "int"]},
	"Battlemage": {"hp": 100, "damage": 12, "attack_cd": 2.1, "armor": 0, "move_speed": 275, "primary": "STR", "str": 26, "agi": 11, "int": 22, "placeholders": ["hp", "damage", "armor"]},
	"Blood Elf Fanatic": {"hp": 640, "damage": 12, "attack_cd": 2.0, "armor": 2, "move_speed": 290, "primary": "STR", "str": 20, "agi": 18, "int": 18, "placeholders": ["damage", "attack_cd", "move_speed", "primary", "str", "agi", "int"]},
	"Bounty Hunter": {"hp": 100, "damage": 12, "attack_cd": 1.5, "armor": 0, "move_speed": 290, "primary": "INT", "str": 27, "agi": 10, "int": 17, "placeholders": ["hp", "damage", "move_speed"]},
	"COT Sponser": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 20, "agi": 18, "int": 18, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary", "str", "agi", "int"]},
	"Captain Gosu!": {"hp": 100, "damage": 12, "attack_cd": 1.9, "armor": 0, "move_speed": 290, "primary": "STR", "str": 24, "agi": 18, "int": 18, "placeholders": ["hp", "damage", "armor", "move_speed", "primary", "agi", "int"]},
	"Dark Savior": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 4, "move_speed": 290, "primary": "INT", "str": 15, "agi": 16, "int": 26, "placeholders": ["hp", "damage", "attack_cd", "move_speed"]},
	"Demon General": {"hp": 100, "damage": 12, "attack_cd": 2.1, "armor": 0, "move_speed": 290, "primary": "STR", "str": 24, "agi": 14, "int": 18, "placeholders": ["hp", "damage", "armor", "move_speed", "primary"]},
	"Demon Sentry": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 24, "agi": 14, "int": 18, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary"]},
	"Dire Wolf Form Arch Druid": {"hp": 100, "damage": 12, "attack_cd": 1.9, "armor": 0, "move_speed": 400, "primary": "INT", "str": 18, "agi": 18, "int": 21, "placeholders": ["hp", "damage", "armor"]},
	"Dreamguard": {"hp": 100, "damage": 12, "attack_cd": 1.94, "armor": 1, "move_speed": 290, "primary": "AGI", "str": 20, "agi": 23, "int": 16, "placeholders": ["hp", "damage", "move_speed"]},
	"Goober": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 20, "agi": 18, "int": 18, "placeholders": ["damage", "attack_cd", "armor", "move_speed", "primary", "str", "agi", "int"]},
	"Herald of Anubis": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "INT", "str": 18, "agi": 13, "int": 21, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed"]},
	"Human Hunter": {"hp": 500, "damage": 12, "attack_cd": 1.5, "armor": 0, "move_speed": 290, "primary": "STR", "str": 33, "agi": 18, "int": 19, "placeholders": ["damage", "armor", "move_speed", "agi"]},
	"Master Pit Lord": {"hp": 300, "damage": 12, "attack_cd": 2.1, "armor": 1, "move_speed": 255, "primary": "STR", "str": 33, "agi": 13, "int": 12, "placeholders": ["damage", "primary"]},
	"Medean Queen": {"hp": 150, "damage": 12, "attack_cd": 1.9, "armor": 3, "move_speed": 290, "primary": "STR", "str": 20, "agi": 12, "int": 25, "placeholders": ["damage", "move_speed", "primary"]},
	"Pandaren Earthshaker": {"hp": 100, "damage": 12, "attack_cd": 2.13, "armor": 0, "move_speed": 290, "primary": "STR", "str": 24, "agi": 18, "int": 16, "placeholders": ["hp", "damage", "armor", "move_speed", "primary", "agi"]},
	"Pandaren Samurai": {"hp": 100, "damage": 12, "attack_cd": 1.92, "armor": 0, "move_speed": 290, "primary": "AGI", "str": 20, "agi": 20, "int": 14, "placeholders": ["hp", "damage", "move_speed"]},
	"Pandaren Sorcerer": {"hp": 100, "damage": 12, "attack_cd": 2.08, "armor": 0, "move_speed": 290, "primary": "INT", "str": 18, "agi": 18, "int": 20, "placeholders": ["hp", "damage", "move_speed", "agi"]},
	"Ronin Penguin": {"hp": 100, "damage": 12, "attack_cd": 2.15, "armor": 0, "move_speed": 290, "primary": "INT", "str": 18, "agi": 18, "int": 22, "placeholders": ["hp", "damage", "armor", "move_speed"]},
	"Savior": {"hp": 100, "damage": 12, "attack_cd": 1.9, "armor": 4, "move_speed": 285, "primary": "STR", "str": 26, "agi": 15, "int": 10, "placeholders": ["hp", "damage", "primary"]},
	"Sea Demi God": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 16, "agi": 15, "int": 22, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary"]},
	"Shadow Elemental": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 370, "primary": "STR", "str": 20, "agi": 19, "int": 19, "placeholders": ["hp", "damage", "attack_cd", "armor", "primary", "str"]},
	"Swamp Master": {"hp": 100, "damage": 12, "attack_cd": 2.15, "armor": 0, "move_speed": 290, "primary": "STR", "str": 18, "agi": 12, "int": 20, "placeholders": ["hp", "damage", "armor", "move_speed", "primary"]},
	"The Grim Reaper": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "INT", "str": 15, "agi": 18, "int": 25, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "agi"]},
	"Void Boss": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 20, "agi": 18, "int": 18, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary", "str", "agi", "int"]},
	"Wizard": {"hp": 100, "damage": 12, "attack_cd": 4.0, "armor": 0, "move_speed": 290, "primary": "INT", "str": 18, "agi": 13, "int": 21, "placeholders": ["hp", "damage", "armor", "move_speed"]},
	"Worm Lord": {"hp": 100, "damage": 12, "attack_cd": 2.0, "armor": 0, "move_speed": 290, "primary": "STR", "str": 24, "agi": 16, "int": 16, "placeholders": ["hp", "damage", "attack_cd", "armor", "move_speed", "primary"]},
}

## Faithful WC3 leveling, scaled to this game's small numbers. In Warcraft III a
## hero gains fixed STR/AGI/INT every level (GROWTH, from the map), and attributes
## convert to combat stats: STR->HP, AGI->armor + attack speed, primary->damage.
## We keep WC3's structure and ratios but divide HP and damage down from WC3's
## 25/str and 1/primary so the greybox scale stays playable. (Full WC3-scale
## numbers are a future rebalance.) Only levels past 1 add growth, so level 1
## still matches the hand-tuned BASE stats above.
const HP_PER_STR := 4.0        # WC3: 25
# Tuned (not WC3-scaled) so the opening feels right: a level-1 Battlemage with
# the starting weapon takes a few hits to down the easiest grunt, and grows into
# one-shotting that grunt around level 5. See tools/test_leveling.gd.
const DMG_PER_PRIMARY := 2.0   # WC3: 1
const ARMOR_PER_AGI := 0.3     # WC3 value (scale-free)
const ATKSPD_PER_AGI := 0.02   # WC3 value: +2% attack speed per agility (scale-free)

# Per-level attribute gains + primary, extracted from war3map.w3u (SOL Waugriff
# MOD). 23 heroes carry real map data; others fall back to _default. A 0.0 means
# the map inherited that gain from the base unit (unknown here), not no growth.
const GROWTH := {
	"_default": {"str": 2.0, "agi": 2.0, "int": 2.0, "primary": "STR"},
	"Arch Druid": {"str": 2.6, "agi": 1.2, "int": 2.6, "primary": "INT"},
	"Asassin": {"str": 1.2, "agi": 3.0, "int": 1.8, "primary": "AGI"},
	"Battlemage": {"str": 3.1, "agi": 0.8, "int": 2.2, "primary": "STR"},
	"Blood Elf Fanatic": {"str": 3.9, "agi": 1.9, "int": 0.0, "primary": "STR"},
	"Bounty Hunter": {"str": 2.2, "agi": 1.5, "int": 2.2, "primary": "INT"},
	"Captain Gosu!": {"str": 2.9, "agi": 1.3, "int": 0.0, "primary": "STR"},
	"Dark Savior": {"str": 4.0, "agi": 2.0, "int": 4.5, "primary": "INT"},
	"Dire Wolf Form Arch Druid": {"str": 2.4, "agi": 1.2, "int": 0.0, "primary": "INT"},
	"Dreamguard": {"str": 2.4, "agi": 1.8, "int": 1.9, "primary": "AGI"},
	"Herald of Anubis": {"str": 2.1, "agi": 0.0, "int": 3.3, "primary": "INT"},
	"Human Hunter": {"str": 4.0, "agi": 2.8, "int": 2.1, "primary": "STR"},
	"Master Pit Lord": {"str": 4.8, "agi": 1.6, "int": 1.4, "primary": "STR"},
	"Medean Queen": {"str": 1.5, "agi": 1.5, "int": 5.0, "primary": "INT"},
	"Pandaren Earthshaker": {"str": 0.0, "agi": 1.4, "int": 1.6, "primary": "STR"},
	"Pandaren Samurai": {"str": 2.3, "agi": 1.6, "int": 1.9, "primary": "AGI"},
	"Pandaren Sorcerer": {"str": 2.0, "agi": 1.0, "int": 3.0, "primary": "INT"},
	"Ronin Penguin": {"str": 1.5, "agi": 0.0, "int": 3.0, "primary": "INT"},
	"Savior": {"str": 4.6, "agi": 1.9, "int": 0.8, "primary": "STR"},
	"Shadow Elemental": {"str": 2.2, "agi": 4.0, "int": 2.0, "primary": "AGI"},
	"Swamp Master": {"str": 2.1, "agi": 1.2, "int": 0.0, "primary": "INT"},
	"The Grim Reaper": {"str": 1.3, "agi": 1.3, "int": 4.0, "primary": "INT"},
	"Wizard": {"str": 2.1, "agi": 0.0, "int": 3.3, "primary": "INT"},
	"Worm Lord": {"str": 3.8, "agi": 1.8, "int": 1.0, "primary": "STR"},
}

static func growth_of(cls: String) -> Dictionary:
	return GROWTH.get(cls, GROWTH["_default"])

static func primary_of(cls: String) -> String:
	return growth_of(cls).get("primary", "STR")

## Per-level stat bonuses from WC3 attribute growth, scaled. Pure function, so it
## can be unit-tested (tools/test_leveling.gd). Level 1 returns all zeros.
static func level_bonuses(cls: String, level: int) -> Dictionary:
	var g: Dictionary = growth_of(cls)
	var lv := float(max(0, level - 1))
	var str_gain: float = float(g["str"]) * lv
	var agi_gain: float = float(g["agi"]) * lv
	var int_gain: float = float(g["int"]) * lv
	var prim_gain := str_gain
	match g.get("primary", "STR"):
		"AGI": prim_gain = agi_gain
		"INT": prim_gain = int_gain
	return {
		"hp": int(round(HP_PER_STR * str_gain)),
		"armor": int(round(ARMOR_PER_AGI * agi_gain)),
		"attack_speed_pct": ATKSPD_PER_AGI * agi_gain,
		"damage": int(round(DMG_PER_PRIMARY * prim_gain)),
	}

static func classes() -> Array:
	var c := IMPLEMENTED.keys()
	for k in CATALOG.keys():
		if k not in c: c.append(k)
	c.sort()
	return c

static func is_implemented(cls: String) -> bool:
	return IMPLEMENTED.has(cls)

static func skills_of(cls: String) -> Array:
	if IMPLEMENTED.has(cls): return IMPLEMENTED[cls]
	if CATALOG.has(cls):
		var out := []
		for n in CATALOG[cls]:
			out.append({"name": n, "effect": "", "value": 0, "max": 5, "desc": "Placeholder — not implemented yet"})
		return out
	return IMPLEMENTED["Battlemage"]

static func base_of(cls: String) -> Dictionary:
	return BASE.get(cls, BASE["_default"])

static func stats_of(cls: String) -> Dictionary:
	return STATS.get(cls, {})
