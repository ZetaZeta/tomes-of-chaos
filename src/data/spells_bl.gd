class_name SpellsBL
extends RefCounted
## Wave 57: spells for the systems added in waves 57-60 (per-team sight, sharing and cooldowns, reaction choices, decrees).
## gen_only: new games only.

static func list() -> Array:
	var L: Array = []
	var G := {"selective": true, "gen_only": true}
	# ---- per-team line of sight: panes block sight only for viewers on the other side
	L.append(SB.row_wall("windowpane", "Windowpane", "illusion", 3, 5, 5, [Fx.obj("windowpane")],
		"A long sheet of glass that only your side can see through. Foes cannot see, target or shoot through it; you can, and so can your spells. Anyone can walk through. Lasts 8 turns.", G))
	L.append(SB.row_wall("silvered_glass", "Silvered Glass", "illusion", 4, 5, 3, [Fx.obj("silvered_glass")],
		"A one-way mirror wall: solid to everyone, but your side sees through it and foes see only their own reflections. 3 HP, 8 turns.", G))
	return L
