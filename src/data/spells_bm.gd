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
	# ---- blobs that keep dividing
	L.append(SB.summon("rubber_jelly", "Rubber Jelly", "conjuration", 3, 4, "rubber_jelly", 1,
		"A wobbling mass that shrugs off blows. Every hit, even one it fully resists, pinches it in two: each half has half its HP. Hit it softly and the room fills with jelly.", G))
	L.append(SB.summon("gelatin_titan", "Gelatin Titan", "conjuration", 5, 4, "gelatin_titan", 1,
		"A vast quivering jelly, resistant to blows and cold, that divides every time it is struck, for friend and foe alike.", G))
	L.append(SB.sp("ravenous_ooze", "Ravenous Ooze", "conjuration", 4, "free", 4, "single", 0, [Fx.summon_rogue("ravenous_ooze", 1, 2)],
		"An ooze that feeds on the dungeon and buds a new ooze each turn it can. It answers to no one: after two turns of grace it eats whatever is nearest. Never more than 14 at once.", G))
	return L
