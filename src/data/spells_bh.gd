class_name SpellsBH
extends RefCounted
## Wave 47: spells that read the weather and the ground.  Pair with the rules in Battle: rain smothers flames and speeds lightning, fog
## lets clouds linger, a gale drives fire and clouds downwind, lightning runs through standing water and lights dry ground,
## cold freezes a pool around whoever stands in it, and fire melts ice and snow into shallow water.

static func list() -> Array:
	var L: Array = []
	L.append(SB.burst("hoarfrost", "Hoarfrost", "cryomancy", 2, 5, 1, [Fx.by_weather(
			[Fx.terr("ice"), Fx.dmg(2, "cold", "foe"), Fx.st("slowed", 2, 1, "foe")],
			[Fx.terr("ice"), Fx.dmg(2, "cold", "foe"), Fx.st("slowed", 2, 1, "foe")],
			[Fx.dmg(1, "cold", "foe")],
			[Fx.terr("ice"), Fx.dmg(1, "cold", "foe")])],
		"Frost on the ground. Under a clear sky the area turns to ice and foes take 1 cold damage; in rain or fog the cold bites deeper (2 damage, slowed two turns); a gale blows the frost away before it can settle (1 damage, no ice)."))
	L.append(SB.bolt("wind_shear", "Wind Shear", "storm", 2, 6, [Fx.by_weather(
			[Fx.dmg(1, "sonic", "foe"), Fx.push(1, "foe")],
			[Fx.dmg(1, "sonic", "foe"), Fx.push(1, "foe")],
			[Fx.dmg(3, "sonic", "foe"), Fx.push(1, "foe")],
			[Fx.dmg(1, "sonic", "foe"), Fx.push(1, "foe")])],
		"A slicing blade of air. 1 sonic damage and a shove; in a gale it does 3."))
	L.append(SB.bolt("dry_lightning", "Dry Lightning", "storm", 3, 6, [Fx.by_weather(
			[Fx.dmg(2, "elec", "foe"), Fx.st("soaked", 2, 1, "foe")],
			[Fx.dmg(3, "elec", "foe"), Fx.obj("fire", 2)],
			[Fx.dmg(3, "elec", "foe"), Fx.obj("fire", 2)],
			[Fx.dmg(3, "elec", "foe"), Fx.obj("fire", 2)])],
		"A bolt with no rain behind it. 3 elec damage and the ground where it lands catches fire; in rain it only does 2 (plus the rain's bonus) and leaves the target soaked instead."))
	L.append(SB.burst("flash_flood", "Flash Flood", "nature", 4, 6, 2, [
			Fx.terr("shallow", ["floor", "grass", "sand", "mud", "scorched", "snow", "carpet", "rubble", "bones", "ice", "bog"]),
			Fx.by_weather([Fx.st("soaked", 3, 1, "foe"), Fx.push(2, "foe", true)],
				[Fx.st("soaked", 2, 1, "foe"), Fx.push(1, "foe", true)],
				[Fx.st("soaked", 2, 1, "foe"), Fx.push(1, "foe", true)],
				[Fx.st("soaked", 2, 1, "foe"), Fx.push(1, "foe", true)])],
		"A wall of water sweeps across the ground, turning it to shallow water. Foes are soaked and swept back from the middle: farther and wetter if it is already raining. Lightning will run through the pool; so will anything else wet."))
	L.append(SB.aura("eye_of_the_storm", "Eye of the Storm", "storm", 4, 3, [Fx.by_weather(
			[Fx.set_weather("clear", 0), Fx.st("warded", 4, 1, "ally"), Fx.heal(2, "ally"), Fx.push(2, "foe")],
			[Fx.set_weather("clear", 0), Fx.st("warded", 4, 1, "ally"), Fx.heal(2, "ally"), Fx.push(2, "foe")],
			[Fx.set_weather("clear", 0), Fx.st("warded", 4, 1, "ally"), Fx.heal(2, "ally"), Fx.push(2, "foe")],
			[Fx.st("warded", 2, 1, "ally"), Fx.push(1, "foe")])],
		"The calm at the heart of a storm. If there is rain, fog or a gale, it ends at once; you and your allies nearby are warded for four turns and healed 2, and foes are thrown back two tiles. Under a clear sky there is nothing to calm: warded for two turns and foes pushed one tile.", {"selective": true}))
	L.append(SB.burst("drought", "Drought", "pyromancy", 3, 6, 3, [Fx.by_weather(
			[Fx.set_weather("clear", 0), Fx.st("parched", 4, 1, "foe"), Fx.st("blind", 2, 1, "foe")],
			[Fx.set_weather("clear", 0), Fx.st("parched", 4, 1, "foe")],
			[Fx.set_weather("clear", 0), Fx.st("parched", 4, 1, "foe")],
			[Fx.st("parched", 4, 1, "foe")])],
		"The air bakes dry. Foes in the area are parched for four turns (losing 1 HP a turn away from water and taking 1 more from fire) and any weather ends. If it was raining, the rain turns to scalding steam and they are blinded for two turns."))
	L.append(SB.aura("rain_dance", "Rain Dance", "nature", 3, 3, [Fx.by_weather(
			[Fx.heal(3, "ally"), Fx.st("regen", 3, 1, "ally")],
			[Fx.set_weather("rain", 3), Fx.heal(1, "ally")],
			[Fx.set_weather("rain", 3), Fx.heal(1, "ally")],
			[Fx.set_weather("rain", 3), Fx.heal(1, "ally")])],
		"A dance that calls the rain, and is nourished by it. Under a clear sky it brings three rounds of rain and heals allies nearby 1; if it is already raining, it heals them 3 and they regenerate for three turns.", {"selective": true}))
	L.append(SB.burst("reverse_belt", "Reverse Belt", "enchantment", 2, 6, 2, [Fx.belt("flip")],
		"Every conveyor belt in the area runs the other way from now on. Foes riding toward your line are carried back out."))
	L.append(SB.burst("jam_the_gears", "Jam the Gears", "transmutation", 2, 6, 2, [Fx.belt("jam"), Fx.st("slowed", 1, 1, "foe")],
		"Conveyor belts in the area seize up and crumble to rubble, and foes there are slowed for a turn."))
	L.append(SB.sp("lay_belt", "Lay Belt", "conjuration", 2, "free", 5, "single", 0, [Fx.belt("lay")],
		"The ground becomes a conveyor belt running away from you. At the end of every round it carries whoever stands on it one square."))
	L.append(SB.burst("belt_surge", "Belt Surge", "storm", 3, 6, 2, [Fx.belt("surge")],
		"Everyone standing on a conveyor belt in the area is carried one square along it right now, then again at the end of the round."))
	return L
