class_name SpellsBM
extends RefCounted
## Wave 58: last batch for the new systems (panes, cooldowns, chorus, reaction choices). gen_only.

static func list() -> Array:
	var L: Array = []
	var G := {"selective": true, "gen_only": true}
	L.append(SB.row_wall("oracles_window", "Oracle's Window", "illusion", 2, 4, 3, [Fx.obj("windowpane")],
		"A short sheet of one-way glass: your side sees and shoots through it, foes cannot. Anyone can walk through. Lasts 8 turns.", G))
	L.append(SB.bolt("tireless_hand", "Tireless Hand", "evocation", 2, 5, [Fx.push(2, "foe")],
		"An invisible hand shoves a foe two squares. Comes back every 2 turns.", {"selective": true, "gen_only": true, "cd": 2}))
	L.append(SB.bolt("patient_frost", "Patient Frost", "cryomancy", 3, 5, [Fx.st("slowed", 2, 1, "foe"), Fx.dmg(1, "cold", "foe")],
		"A creeping chill: 1 cold damage and the foe is slowed. Comes back every 3 turns.", {"selective": true, "gen_only": true, "cd": 3}))
	L.append(SB.burst("ember_ring", "Ember Ring", "pyromancy", 2, 4, 1, [Fx.dmg(1, "fire", "foe")],
		"A ring of embers: 1 fire damage in a small area. Comes back every 2 turns.", {"selective": true, "gen_only": true, "cd": 2}))
	L.append(SB.buff("echo_mantle", "Echo Mantle", "enchantment", 2, [Fx.self_st("chorus", 8, 2)],
		"Your next spell of level 2 or lower is echoed by up to two of your creatures within four tiles.", G))
	L.append(SB.ally("vengeful_ward", "Vengeful Ward", "abjuration", 4, 4, [Fx.st("retort", 8, 3, "ally"), Fx.st("warded", 3, 1, "ally")],
		"For eight turns, three times, when a foe strikes this creature in melee you may let it strike back at once. It is also warded for three turns.", G))
	return L
