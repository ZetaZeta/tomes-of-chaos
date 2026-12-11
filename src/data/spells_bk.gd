class_name SpellsBK
extends RefCounted
## Wave 55: ideas mined from the 2nd-edition wizard and priest compendia (names only: the scans are too poor to read
## their text, so each spell here is our own design on the compendium's idea).  gen_only: new games only.

static func list() -> Array:
	var L: Array = []
	var G := {"selective": true, "gen_only": true}
	L.append(SB.bolt("cold_hand", "Cold Hand", "cryomancy", 1, 1,
		[Fx.dmg(2, "cold", "foe"), Fx.st("slowed", 2, 1, "foe")], "A touch that drains the warmth from a foe: 2 cold damage and slowed for two turns.", G))
	L.append(SB.bolt("darkfire", "Darkfire", "pyromancy", 3, 6,
		[Fx.dmg(3, "fire", "foe"), Fx.st("blind", 2, 1, "foe")], "Flame that gives no light. 3 fire damage, and the foe cannot see for two turns.", G))
	L.append(SB.bolt("sunbolt", "Sunbolt", "divine", 4, 6,
		[Fx.dmg(3, "radiant", "foe"), Fx.only(Fx.dmg(2, "radiant", "foe"), "undead"), Fx.st("blind", 2, 1, "foe")],
		"A lance of noon: 3 radiant damage and blind for two turns, and the dead take 2 more.", G))
	L.append(SB.bolt("hammer_of_justice", "Hammer of Justice", "divine", 3, 5,
		[Fx.dmg(2, "holy", "foe"), Fx.only(Fx.st("stunned", 1, 1, "foe"), "unholy")],
		"A blow from nowhere: 2 holy damage; fiends and the undead are also stunned a turn.", G))
	L.append(SB.ray("magic_boomerang", "Magic Boomerang", "evocation", 2, 5,
		[Fx.dmg(1, "force", "foe"), Fx.dmg(1, "force", "foe")], "A spinning blade of force flies out along a line and returns: everything in the line is struck twice for 1 force damage.", G))
	L.append(SB.ray("falling_wall", "Falling Wall", "earth", 4, 4,
		[Fx.dmg(3, "phys", "foe"), Fx.terr("rubble", ["floor", "grass", "sand", "mud", "scorched", "snow", "carpet", "bones"])],
		"A slab of stone topples along a line: 3 physical damage to everything beneath it, and the ground is left as rubble.", G))
	L.append(SB.cone("waves_of_sand", "Waves of Sand", "earth", 3, 4,
		[Fx.dmg(1, "phys", "foe"), Fx.st("blind", 1, 1, "foe"), Fx.push(1, "foe")], "A scouring surge of sand: 1 damage, blinded for a turn, and driven back a tile.", G))
	L.append(SB.cone("tempestcone", "Tempestcone", "storm", 4, 4,
		[Fx.dmg(2, "elec", "foe"), Fx.dmg(1, "sonic", "foe"), Fx.push(1, "foe")], "A cone of howling storm: 2 lightning and 1 sonic damage, and everything is shoved back a tile.", G))
	L.append(SB.ray("gauntlet_of_winds", "Gauntlet of Winds", "storm", 4, 6,
		[Fx.push(3, "foe"), Fx.dmg(1, "sonic", "foe"), Fx.st("slowed", 1, 1, "foe")], "A wall of wind driven down a line: foes are flung three tiles back, hurt 1 and slowed.", G))
	L.append(SB.burst("ice_spikes", "Ice Spikes", "cryomancy", 2, 5, 1, [Fx.obj("ice_spikes")],
		"A patch of jagged ice: foes that step on it take 2 cold damage and are slowed. Lasts 7 turns.", G))
	L.append(SB.row_wall("wall_of_sound", "Wall of Sound", "storm", 3, 5, 3, [Fx.obj("sound_wall")],
		"A wall of deafening noise. Foes that can cast cannot cross it, and anyone beside it is silenced and takes 1 sonic damage each round.", G))
	L.append(SB.burst("swirling_scythes", "Swirling Scythes", "evocation", 4, 5, 0, [Fx.obj("swirling_scythes")],
		"A whirl of blades hangs over the spot for four turns: every foe within two tiles takes 2 physical damage each round.", G))
	L.append(SB.burst("temporal_anomaly", "Temporal Anomaly", "spatial", 5, 6, 2,
		[Fx.rewind_pos(), Fx.st("hesitant", 1, 1, "foe")], "Time hiccups over the area. Every foe is sent back to where its previous turn began, and its next attack is wasted.", G))
	L.append(SB.burst("illusory_artillery", "Illusory Artillery", "illusion", 4, 7, 2,
		[Fx.dmg(3, "psychic", "foe"), Fx.st("feared", 1, 1, "foe")], "A barrage that is not really there, though the foes believe it: 3 psychic damage and a moment of terror.", G))
	L.append(SB.aura("mass_fanaticism", "Mass Fanaticism", "enchantment", 4, 4,
		[Fx.st("empowered", 3, 1, "ally"), Fx.st("stalwart", 3, 1, "ally")], "Your allies near you fight with zeal: +1 damage and a shield against their first hurt for three turns.", G))
	L.append(SB.aura("dead_march", "Dead March", "necromancy", 4, 8,
		[Fx.only(Fx.st("hasted", 4, 1, "ally"), "undead"), Fx.only(Fx.st("empowered", 4, 1, "ally"), "undead")], "The dead on your side surge forward: undead allies anywhere near you are hasted and strengthened for four turns.", G))
	L.append(SB.aura("scrying_mirror", "Scrying Mirror", "divination", 2, 9,
		[Fx.reveal(), Fx.st("truesight", 5, 1, "ally")], "A silver mirror shows everything hidden on the field: traps, ambushers and invisible foes are revealed, and your side sees through illusions for five turns.", G))
	L.append(SB.buff("vampire_dagger", "Vampire Dagger", "necromancy", 3,
		[Fx.wield_x("a vampire dagger", "melee", 2, "necro", 0, [], false, [], {"lifesteal": 1})], "A dagger that drinks: strikes do 2 necrotic damage and heal you 1.", G))
	L.append(SB.burst("wildmagic_tempest", "Wildmagic Tempest", "chaos", 5, 6, 3,
		[Fx.random([[Fx.dmg(4, "fire", "foe")], [Fx.dmg(4, "cold", "foe")], [Fx.dmg(4, "elec", "foe")], [Fx.st("stunned", 2, 1, "foe")],
			[Fx.st("feared", 3, 1, "foe")], [Fx.push(3, "foe")], [Fx.st("asleep", 2, 1, "foe")], [Fx.st("burning", 3, 1, "foe")]], "foe")],
		"The magic goes wild over the area. Each foe suffers one random effect: a 4-damage blast of fire, cold or lightning, or stun, terror, sleep, burning or a hard shove.", G))
	L.append(SB.sp("sungate", "Sungate", "divine", 5, "tile", 6, "burst", 3, [Fx.by_tod(
			[Fx.heal(3, "ally"), Fx.dmg(3, "radiant", "foe")],
			[Fx.heal(1, "ally"), Fx.dmg(1, "radiant", "foe")],
			[Fx.heal(2, "ally"), Fx.dmg(2, "radiant", "foe")],
			[Fx.heal(2, "ally"), Fx.dmg(2, "radiant", "foe")])],
		"A door of daylight opens over the area. By day it heals allies 3 and burns foes for 3 radiant damage; at night only 1 and 1; elsewhere 2 and 2.", G))
	L.append(SB.ally("wound_bind", "Wound Bind", "divine", 1, 3,
		[Fx.heal(2, "ally"), Fx.strip(["bleeding", "poisoned", "burning"], "ally")], "Bandage an ally: heal 2 and stop bleeding, poison and burning.", G))
	# bait: enemies within nine steps head for it (see EnemyAI._approach)
	L.append(SB.burst("fools_hoard", "Fool's Hoard", "illusion", 3, 6, 0, [Fx.obj("fools_hoard")],
		"A glittering heap of gold that is not there. Foes within nine steps rush toward it; the first to touch it, and all beside it, take 2 psychic damage, are stunned a turn and slowed. Lasts 8 turns.", G))
	L.append(SB.burst("siren_beacon", "Siren Beacon", "enchantment", 4, 6, 0, [Fx.obj("siren_beacon")],
		"A song nobody can resist. Foes within nine steps are drawn to it, and each round those within two tiles take 1 psychic damage and are charmed for a turn. It has 2 HP and lasts 8 turns.", G))
	L.append(SB.summon("eternal_champion", "Eternal Champion", "divine", 5, 4, "phantom_knight", 1,
		"A phantom knight rises to defend you and fights until the battle ends.", G))
	L.append(SB.ally("hold_effects", "Hold Effects", "spatial", 3, 4, [Fx.st("timeless", 3, 1, "ally")],
		"Hold time still around an ally for three turns: none of its other effects, good or bad, wear off meanwhile. Cast it on someone who is blessed, hasted or shielded, and the gifts wait for you.", G))
	return L
