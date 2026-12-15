class_name SpellsBN
extends RefCounted
## Spell-specific mechanics: Counterspell and Contingency. gen_only.

static func list() -> Array:
	var L: Array = []
	var G := {"gen_only": true}
	L.append(SB.buff("counterspell", "Counterspell", "abjuration", 3, [Fx.self_st("counterspell", 8, 1)],
		"For eight turns, the first spell of level 2 or higher that a foe within six squares (and in sight) casts is countered: it is spent and does nothing.", G))
	L.append(SB.buff("contingency", "Contingency", "abjuration", 4, [Fx.self_st("storing", 8, 3)],
		"The next spell you cast (level 3 or lower, single or burst) is not cast but stored. It fires by itself, at the best target, the first time you fall to half HP or less.", G))
	return L
