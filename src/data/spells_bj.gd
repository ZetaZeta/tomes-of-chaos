class_name SpellsBJ
extends RefCounted
## Wave 54: mechanics that were once on the skipped list, now built.
##  * missile walls: objects that stop bolts, rays and aimed spells but not feet or sight (Wind Wall)
##  * position history: send a foe back to where its last turn began (Temporal Push and Temporal Wall)
##  * stored spells: a hidden glyph that holds your next spell until a foe steps on it (Spell-Trap Glyph)
##  * living-only gates (Antilife Shell), keep-out light (Solar Barrier), spellburn (hurt yourself for casts)
## Everything here is gen_only: new games only, so old saves keep their classic books.

static func list() -> Array:
	var L: Array = []
	var G := {"selective": true, "gen_only": true}
	# ---- missile walls and gates
	L.append(SB.wall("wind_wall", "Wind Wall", "storm", 3, 5, 5, [Fx.obj("wind_wall")],
		"A roaring curtain of air. Bolts, rays and aimed spells die in it, from either side; feet and eyes pass through freely.", G))
	L.append(SB.row_wall("solar_barrier", "Solar Barrier", "divine", 4, 5, 3, [Fx.obj("solar_barrier")],
		"A wall of daylight foes cannot cross (your side walks through it), and it scorches any that stand beside it: 1 radiant damage a round.", G))
	L.append(SB.row_wall("antilife_shell", "Antilife Shell", "divine", 5, 4, 5, [Fx.obj("antilife_shell")],
		"A shimmering shell living foes cannot cross. The dead and constructs walk through it. Lasts 8 turns.", G))
	L.append(SB.burst("zone_of_retention", "Zone of Retention", "abjuration", 4, 5, 0, [Fx.obj("retention_zone")],
		"The ground itself holds on: foes within two tiles of the spot are rooted each round for five turns, and each takes 1 force damage.", G))
	# ---- position history
	L.append(SB.bolt("temporal_push", "Temporal Push", "spatial", 3, 6, [Fx.rewind_pos(), Fx.st("slowed", 1, 1, "foe")],
		"Send a foe back to where it stood when its previous turn began, slowed. Bosses are immune.", G))
	L.append(SB.row_wall("temporal_wall", "Temporal Wall", "spatial", 4, 5, 3, [Fx.obj("temporal_wall")],
		"A sheet of stopped time. Any foe that steps into it is thrown back to where it began its previous turn. Lasts 5 turns.", G))
	# ---- stored spells
	L.append(SB.buff("spell_trap_glyph", "Spell-Trap Glyph", "abjuration", 3, [Fx.self_st("inscribing", 8, 2)],
		"Your next spell of level 2 or lower (a single target or a burst) is written into a hidden glyph beside its target instead of being cast. The first foe to step on it takes the spell.", G))
	L.append(SB.buff("symbol_of_waiting", "Symbol of Waiting", "abjuration", 5, [Fx.self_st("inscribing", 8, 4)],
		"Your next spell of level 4 or lower (a single target or a burst) is written into a hidden glyph beside its target. The first foe to step on it takes the spell.", G))
	L.append(SB.buff("grand_inscription", "Grand Inscription", "abjuration", 6, [Fx.self_st("inscribing", 8, 6)],
		"Your next spell, of any level (single target or burst), is written into a hidden glyph beside its target. The first foe to step on it takes the spell.", G))
	# ---- risk and sacrifice
	L.append(SB.buff("spellburn", "Spellburn", "evocation", 2, [Fx.self_dmg(2, "force"), Fx.extra_cast(2)],
		"Burn your own vitality for power: take 2 force damage and cast two extra spells this turn.", G))
	L.append(SB.buff("crimson_surge", "Crimson Surge", "blood", 4, [Fx.self_dmg(2, "necro"), Fx.extra_cast(3), Fx.self_st("empowered", 6, 1)],
		"A wicked bargain: take 2 necrotic damage, cast three extra spells this turn, and deal +1 damage for six turns.", G))
	# ---- hijack and dismissal
	L.append(SB.burst("hijack_conjuration", "Hijack Conjuration", "enchantment", 5, 6, 3, [Fx.mutiny()],
		"Every summoned creature in the area, from foes, abandons its master and fights for you, for the rest of the battle.", G))
	L.append(SB.bolt("dismissal", "Dismissal", "abjuration", 4, 6, [Fx.only(Fx.kill("", 0, 0, "foe"), "illusion"), Fx.banish(3, {}, "foe")],
		"Banish a foe from the board for three turns. Phantoms and illusions are simply sent home for good.", G))
	# ---- fire, wind and teeth
	L.append(SB.cone("sweeping_flames", "Sweeping Flames", "pyromancy", 3, 3, [Fx.dmg(2, "fire", "foe"), Fx.obj("fire", 2)],
		"A scything sheet of fire across a wide arc: 2 fire damage, and the ground burns for two turns.", G))
	L.append(SB.ray("airstream", "Airstream", "storm", 2, 6, [Fx.push(2, "")],
		"A hard line of wind shoves everything in a line two tiles along it, friend and foe.", {"gen_only": true}))
	L.append(SB.row_wall("gauntlet_of_teeth", "Gauntlet of Teeth", "nature", 3, 5, 5, [Fx.obj("gnashing_jaws")],
		"A row of snapping jaws bursts from the ground: foes that step on it take 2 damage and are held a turn.", G))
	L.append(SB.burst("thunder_orb", "Thunder Orb", "storm", 4, 5, 0, [Fx.obj("thunder_orb")],
		"A crackling sphere hangs in the air (3 HP). Each round everything hostile within 2 tiles takes 2 lightning damage and is slowed.", G))
	L.append(SB.burst("death_candle", "Death Candle", "necromancy", 2, 5, 0, [Fx.obj("death_candle")],
		"A black candle that burns for six turns. Foes within three tiles take 1 necrotic damage a round and sicken.", G))
	L.append(SB.summon("undead_legion", "Undead Legion", "necromancy", 6, 4, "skeleton", 5,
		"A rank of five skeletons claws out of the ground.", G))
	return L
