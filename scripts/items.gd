class_name Items
extends RefCounted

## Item templates. A weapon defines your attack (damage + swing cooldown); a
## trinket gives one flat bonus. Fast-vs-slow is a tradeoff, not a strict upgrade.

const WEAPONS := [
    {"kind": "weapon", "name": "Dagger",    "damage": 6,  "cooldown": 0.26},
    {"kind": "weapon", "name": "Sword",     "damage": 11, "cooldown": 0.42},
    {"kind": "weapon", "name": "Spear",     "damage": 14, "cooldown": 0.55},
    {"kind": "weapon", "name": "Warhammer", "damage": 22, "cooldown": 0.85},
]

const TRINKETS := [
    {"kind": "trinket", "name": "Vigor Charm", "stat": "hp",     "value": 40},
    {"kind": "trinket", "name": "Whetstone",   "stat": "damage", "value": 6},
    {"kind": "trinket", "name": "Swift Band",  "stat": "speed",  "value": 0.12},
]

static func random_item() -> Dictionary:
    if randf() < 0.6:
        return WEAPONS[randi() % WEAPONS.size()].duplicate()
    return TRINKETS[randi() % TRINKETS.size()].duplicate()

static func by_name(n: String) -> Dictionary:
    for it in WEAPONS + TRINKETS:
        if it.get("name") == n:
            return it.duplicate()
    return {}
