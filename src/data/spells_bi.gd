class_name SpellsBI
extends RefCounted
## Wave 52: the whole battlefield.  Decrees cover a side for the rest of the battle (or a number of rounds), including whatever
## arrives or is summoned later; the permanent spells put one lasting condition on a single creature.  These spells are only
## found in books written in new games (gen_only), so the fixed library older saves use stays exactly as it was.

const G := {"selective": true, "gen_only": true}

static func list() -> Array:
	var L: Array = []
	# ---------------------------------------------------------------- decrees
	L.append(SB.sp("warlord_banner", "Warlord's Banner", "evocation", 4, "self", -1, "all", 0, [Fx.decree("warlord_banner")],
		"A standard planted in the air above the field. Everything that fights for you hits harder, and so does everything that comes to fight for you later.", G))
	L.append(SB.sp("bulwark_ages", "Bulwark of Ages", "abjuration", 5, "self", -1, "all", 0, [Fx.decree("bulwark_ages")],
		"The battlefield itself takes your side. Blows glance off your people and the elements lose their bite, for as long as the fight goes on.", G))
	L.append(SB.sp("law_frailty", "Law of Frailty", "enchantment", 4, "self", -1, "all", 0, [Fx.decree("law_frailty")],
		"A decree no foe can break: their strength is not what it was. It holds for the whole battle, reinforcements included.", G))
	L.append(SB.sp("edict_reckoning", "Edict of Reckoning", "divination", 5, "self", -1, "all", 0, [Fx.decree("edict_reckoning", 8)],
		"Every foe is written into the ledger. For eight rounds everything that hurts them hurts them more.", G))
	L.append(SB.sp("endless_winter", "Endless Winter", "cryomancy", 5, "self", -1, "all", 0, [Fx.decree("endless_winter")],
		"Winter settles over the field and does not leave. Your enemies wade through it; your own people have been taught to bear it.", G))
	L.append(SB.sp("plague_year", "Plague Year", "necromancy", 5, "self", -1, "all", 0, [Fx.decree("plague_year", 5)],
		"A year's worth of pestilence in five rounds. Every foe sickens, and no healing will reach them while it lasts.", G))
	L.append(SB.sp("hymn_recovery", "Hymn of Recovery", "divine", 4, "self", -1, "all", 0, [Fx.decree("hymn_recovery", 8)],
		"A hymn that does not need a singer. Every creature on your side mends a little at the end of each round.", G))
	L.append(SB.sp("mass_forgetting", "Mass Forgetting", "illusion", 4, "self", -1, "all", 0, [Fx.decree("mass_forgetting", 8)],
		"The enemy remembers only what is directly in front of it, and that includes the ones who arrive late.", G))
	L.append(SB.sp("chronal_skew", "Chronal Skew", "spatial", 5, "self", -1, "all", 0, [Fx.decree("chronal_skew", 4)],
		"Time bends in your favour for four rounds: your side races ahead while every foe wades through syrup.", G))
	L.append(SB.sp("rain_of_stars", "Rain of Stars", "evocation", 5, "self", -1, "all", 0, [Fx.dmg(2, "force", "foe")],
		"The sky opens above every enemy on the field, wherever it stands.", G))
	# ---------------------------------------------------------------- permanent
	L.append(SB.ally("oath_iron", "Oath of Iron", "abjuration", 3, 5, [Fx.st("stoneskin", 99, 1, "ally")],
		"An ally swears itself to the stone. Physical blows are lessened for the rest of the battle.", {"gen_only": true}))
	L.append(SB.ally("unending_vigour", "Unending Vigour", "nature", 4, 5, [Fx.st("regen", 99, 1, "ally")],
		"An ally is knit into the growing things. It heals a little every turn until the battle is over.", {"gen_only": true}))
	L.append(SB.bolt("curse_ages", "Curse of Ages", "enchantment", 3, 5, [Fx.st("weakened", 99, 1, "foe"), Fx.st("slowed", 99, 1, "foe")],
		"An old, patient curse. The target hits softer and moves slower until it dies.", {"gen_only": true}))
	L.append(SB.ally("everlasting_flame", "Everlasting Flame", "pyromancy", 3, 5, [Fx.st("fireshield", 99, 1, "ally")],
		"A flame that cannot go out wraps an ally. Whoever strikes it in melee is burned, for the rest of the battle.", {"gen_only": true}))
	return L
