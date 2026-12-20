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
