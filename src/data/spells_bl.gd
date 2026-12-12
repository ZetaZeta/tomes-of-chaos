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
	# ---- recurring spells (cooldowns): they stay in the book, so each casting is a modest one
	L.append(SB.bolt("recurring_spark", "Recurring Spark", "evocation", 2, 5, [Fx.dmg(1, "elec", "foe"), Fx.st("jolted", 1, 1, "foe")],
		"A small bolt of lightning, 1 damage. Comes back every 2 turns.", {"selective": true, "gen_only": true, "cd": 2}))
	L.append(SB.ally("mending_hum", "Mending Hum", "divine", 2, 4, [Fx.heal(2, "ally")],
		"A soft note that heals an ally 2. Comes back every 2 turns.", {"selective": true, "gen_only": true, "cd": 2}))
	L.append(SB.burst("pulse_of_flame", "Pulse of Flame", "pyromancy", 3, 5, 1, [Fx.dmg(2, "fire", "foe")],
		"A thudding burst of fire: 2 fire damage in a small area. Comes back every 3 turns.", {"selective": true, "gen_only": true, "cd": 3}))
	L.append(SB.ally("echoing_ward", "Echoing Ward", "abjuration", 3, 4, [Fx.st("shielded", 2, 1, "ally")],
		"A ward that blocks the first blow for two turns. Comes back every 3 turns.", {"selective": true, "gen_only": true, "cd": 3}))
	L.append(SB.bolt("tidal_lash", "Tidal Lash", "cryomancy", 4, 5, [Fx.dmg(3, "cold", "foe"), Fx.push(1, "foe")],
		"A whip of seawater: 3 cold damage and a shove. Comes back every 3 turns.", {"selective": true, "gen_only": true, "cd": 3}))
	L.append(SB.burst("unquiet_dead", "Unquiet Dead", "necromancy", 4, 5, 0, [Fx.summon("skeleton", 1)],
		"A skeleton claws out of the ground. Comes back every 3 turns.", {"selective": true, "gen_only": true, "cd": 3}))
	# ---- spell sharing: your creatures echo your next spell
	L.append(SB.buff("chorus_of_many", "Chorus of Many", "enchantment", 4, [Fx.self_st("chorus", 8, 3)],
		"Your next spell of level 3 or lower is echoed by up to two of your creatures within four tiles: each casts it again at the same target.", G))
	L.append(SB.buff("grand_chorus", "Grand Chorus", "enchantment", 6, [Fx.self_st("chorus", 8, 5)],
		"Your next spell of level 5 or lower is echoed by up to two of your creatures within four tiles: each casts it again at the same target.", G))
	# ---- reactions you choose: after a foe hurts the unit, you are asked whether to use it
	L.append(SB.ally("retort_stance", "Retort Stance", "evocation", 2, 4, [Fx.st("retort", 8, 2, "ally")],
		"For eight turns, the first two times a foe strikes this creature in melee you may choose to let it strike back at once.", G))
	L.append(SB.ally("flicker_ward", "Flicker Ward", "spatial", 3, 4, [Fx.st("flicker", 8, 1, "ally")],
		"The next time this creature is hurt, you may choose to let it flicker to the safest square within three tiles.", G))
	L.append(SB.ally("guardian_eye", "Guardian Eye", "divine", 3, 4, [Fx.st("guardian_eye", 8, 2, "ally")],
		"For eight turns, twice, when an ally within four tiles is left at 2 HP or less you may choose to heal them for 3.", G))
	return L
