class_name LevelGen
extends RefCounted
## Builds a ready-to-play Battle for an adventure.

const TIER_COST := [0, 1.0, 2.0, 3.5, 5.5, 9.0]
const FIRST := ["Morgrim", "Eldra", "Vorn", "Ashka", "Thessaly", "Grotbag", "Presto", "Ulric", "Nyx", "Quillon", "Mordrek",
	"Sibyl", "Hesper", "Kael", "Ixtal", "Orsolya", "Zaphod", "Belisama", "Corvus", "Dunmore", "Elspeth", "Fenwick", "Gwydion", "Halvar"]
const LAST := ["the Grey", "the Pale", "of the Ashen Hand", "the Unblinking", "the Cruel", "the Mad", "Stormborn", "the Hollow",
	"the Lesser", "Ravenscar", "the Whispering", "of the Seventh Door", "Blackquill", "the Hungry", "the Unpaid"]

## Twists on the "retrieve the book" mission.  Early, low-danger missions have none.
## "carrier" replaces the pedestal with a thief who runs; the rest can combine on harder missions.
const MOD_INFO := {
	"chamber": "The book lies in a walled chamber. Teleporting needs line of sight, so find the doorway.",
	"ward": "The book is warded: you cannot teleport within 2 squares of it.",
	"channel": "The book resists. After touching it you must hold the square until your next turn.",
	"trap": "The book is a lure. The hall is quiet, but the moment you take it the guardians appear all around you. Only the book wins this mission, so prepare first.",
	"escape": "Only the book wins this mission, and you must carry it back to your starting square (warded against teleporting). Taking the book wakes every foe near it.",
	"carrier": "A thief carries the book and runs from you. Kill it to claim the book.",
}

## Reinforcement style for a mission: "none", "limited" (a few waves, then it is over) or "endless" (they keep coming, so
## killing everything cannot win). Deterministic from the offer, so the map screen can announce it.
static var force_reinf := ""     # test hook: make every eligible mission use this mode

static func reinf_mode(objective: String, diff: float, p_seed: int) -> String:
	if objective == "survive":
		return "endless"
	if force_reinf != "" and not (force_reinf == "endless" and objective == "slay_all"):
		return force_reinf
	if objective == "hold" and force_reinf == "":
		# a circle that nobody contests is no test: every hold mission gets waves, and the harder ones never stop coming
		var rh := RandomNumberGenerator.new()
		rh.seed = p_seed ^ 0x7e1af
		return "endless" if rh.randf() < clampf(0.25 + (diff - 1.6) * 0.15, 0.25, 0.55) else "limited"
	if diff < 1.8:
		return "none"
	var r := RandomNumberGenerator.new()
	r.seed = p_seed ^ 0x7e1af
	var x := r.randf()
	var p_lim := 0.0
	var p_end := 0.0
	match objective:
		"retrieve":
			p_lim = clampf((diff - 1.5) * 0.15, 0.0, 0.35)
			p_end = clampf((diff - 2.4) * 0.2, 0.0, 0.4)
		"slay_all":
			p_lim = clampf((diff - 1.8) * 0.2, 0.0, 0.4)
		"slay_wizard":
			p_lim = clampf((diff - 2.5) * 0.15, 0.0, 0.3)
			p_end = clampf((diff - 3.0) * 0.15, 0.0, 0.3)
		"hold":
			p_lim = clampf((diff - 1.8) * 0.2, 0.0, 0.4)
			p_end = clampf((diff - 2.4) * 0.2, 0.0, 0.4)
		"assassinate":
			p_lim = clampf((diff - 2.0) * 0.15, 0.0, 0.3)
			p_end = clampf((diff - 3.0) * 0.2, 0.0, 0.4)
		"escort":
			p_lim = clampf((diff - 2.0) * 0.15, 0.0, 0.3)
			p_end = clampf((diff - 2.6) * 0.2, 0.0, 0.4)
	if x < p_lim:
		return "limited"
	if x > 1.0 - p_end:
		return "endless"
	return "none"

static var force_lock := false    # test hook: every locked-door-capable gap is locked
static var force_belts := false   # test hook: foundry levels always get three belt runs
static var force_growth := -1     # test hook: 1 forces the region growth on, 0 off

## The creeping growth a forest or marsh level may carry ("" for none): a modifier rolled by difficulty.
static func growth_kind(env_id: String, diff: float, p_seed: int) -> String:
	if not (env_id in ["forest", "swamp", "ruins", "temple", "rift", "lair"]):
		return ""
	var on: bool
	if force_growth >= 0:
		on = force_growth == 1
	else:
		var r := RandomNumberGenerator.new()
		r.seed = p_seed ^ 0x61077
		on = diff >= 1.5 and r.randf() < clampf((diff - 1.4) * 0.18, 0.0, 0.35)
	if not on:
		return ""
	return {"forest": "creeper", "swamp": "bog_cap", "ruins": "crumbling_floor", "temple": "rising_tide", "rift": "rift_tear", "lair": "lair_vent"}[env_id]

static var force_elites := -1      # test hook: fixed elite count (-1 = by difficulty)

## How many elite monsters a mission holds: uncommon, more likely as difficulty rises. Deterministic from the offer so
## the map screen can announce it.
static func elite_count(diff: float, p_seed: int) -> int:
	if force_elites >= 0:
		return force_elites
	if diff < 1.7:
		return 0
	var r := RandomNumberGenerator.new()
	r.seed = p_seed ^ 0x3117e
	var n := 1 if r.randf() < clampf((diff - 1.6) * 0.12, 0.0, 0.28) else 0
	if n == 1 and diff >= 3.6 and r.randf() < 0.15:
		n = 2
	return n

const ELITE_MODS := {
	"armoured": {"adj": "Armoured", "hp": 2},
	"brutal": {"adj": "Brutal", "hp": 1, "dmg": 1},
	"swift": {"adj": "Swift", "mv": 2},
	"vampiric": {"adj": "Vampiric", "st": "vampiric"},
	"warded": {"adj": "Warded", "hp": 1, "st": "warded"},
	"regenerating": {"adj": "Regenerating", "ab": "regen"},
	"spiked": {"adj": "Spiked", "hp": 1, "ab": "thorns"},
}

static func make_elite(e: Entity, rng: RandomNumberGenerator) -> void:
	var keys: Array = ELITE_MODS.keys()
	var key: String = keys[rng.randi() % keys.size()]
	if key == "swift" and e.move <= 0:
		key = "armoured"
	var m: Dictionary = ELITE_MODS[key]
	e.nm = "%s %s" % [m.adj, e.nm]
	e.max_hp += int(m.get("hp", 0)) + 1
	e.hp = e.max_hp
	e.dmg += int(m.get("dmg", 0))
	e.move += int(m.get("mv", 0))
	if m.has("st"):
		e.status[m.st] = {"t": 99, "n": 1}
	if m.has("ab") and not e.has_ab(m.ab):
		e.ab.append(m.ab)
	if key == "armoured":
		e.ab.append("res:phys")
	e.props["elite"] = true

## How many rounds a "survive" mission lasts.
static func survive_turns(diff: float) -> int:
	return clampi(6 + int(diff * 1.5), 7, 14)

## Rounds the circle must be held on a "hold" mission.
static func hold_need(diff: float) -> int:
	return clampi(5 + int(diff / 1.5), 5, 8)

## The number shown after the goal text: rounds to survive or to hold (0 for other goals).
static func obj_turns(objective: String, diff: float) -> int:
	if objective == "survive":
		return survive_turns(diff)
	if objective == "hold":
		return hold_need(diff)
	return 0

## One reinforcement wave: monsters from the level's pool, up to `budget` worth of tier cost.
static func roll_wave(rng: RandomNumberGenerator, pool: Array, budget: float) -> Array:
	var ids: Array = []
	var safety := 0
	while budget > 0.9 and safety < 20 and not pool.is_empty():
		safety += 1
		var pick: Array = _weighted_entry(rng, pool)
		if pick.is_empty():
			break
		var cost: float = TIER_COST[DB.monsters[pick[0]].tier]
		if cost > budget + 1.0:
			continue
		ids.append(pick[0])
		budget -= cost
	return ids

static func mission_mods(objective: String, diff: float, p_seed: int) -> Array:
	if objective != "retrieve" or diff < 1.8:
		return []
	var r := RandomNumberGenerator.new()
	r.seed = p_seed ^ 0x5eed1234
	if diff >= 2.4 and r.randf() < 0.22:
		return ["carrier"]
	var n := 1 if diff < 3.0 else (2 if diff < 4.2 else 3)
	var pool := ["chamber", "ward", "channel", "trap", "escape"]
	var out: Array = []
	while out.size() < n and not pool.is_empty():
		out.append(pool.pop_at(r.randi() % pool.size()))
	return out

## Wall a 5x5 chamber around `pp`, leaving doorways, and clear its inside.
static func _carve_chamber(b: Battle, env: Dictionary, pp: Vector2i, start: Vector2i, diff: float) -> void:
	var bd := b.board
	var rng := b.rng
	var ring: Array = []
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var q := pp + Vector2i(dx, dy)
			if not bd.inb(q):
				continue
			if maxi(absi(dx), absi(dy)) < 2:
				bd.set_terrain(q, env.floor)
			else:
				ring.append(q)
	# doorways: never corners; the harder the mission, the fewer
	var doors: Array = []
	for q in ring:
		var d: Vector2i = q - pp
		if absi(d.x) != 2 or absi(d.y) != 2:
			doors.append(q)
	Battle.rshuffle(doors, b.rng)
	var n_doors := 1 if diff >= 3.5 else 2
	for q in ring:
		bd.set_terrain(q, "wall")
	for i in range(mini(n_doors, doors.size())):
		bd.set_terrain(doors[i], env.floor)
	# the start must still be able to reach the book; if not, open the middle of every side
	if not _flood(bd, start).has(pp):
		for q in ring:
			var d: Vector2i = q - pp
			if absi(d.x) == 0 or absi(d.y) == 0:
				bd.set_terrain(q, env.floor)

## Each region has its own weather odds (percent; the rest is clear).  Underground it is always still.
const WEATHER_ODDS := {
	"forest": {"rain": 22, "fog": 15, "gale": 6},
	"swamp": {"fog": 35, "rain": 25},
	"volcano": {"gale": 12},
	"glacier": {"gale": 32, "fog": 10},
	"ruins": {"gale": 22, "rain": 3},
	"peak": {"gale": 45, "fog": 10, "rain": 12},
	"keep": {},
	"temple": {},
}

static func roll_weather(env_id: String, p_seed: int) -> String:
	var odds: Dictionary = WEATHER_ODDS.get(env_id, {})
	var roll: int = int(absi(p_seed * 40503 + 977) % 100)
	var acc := 0
	for w in ["rain", "fog", "gale"]:
		acc += int(odds.get(w, 0))
		if roll < acc:
			return w
	return "clear"

static func generate(env_id: String, diff: float, objective: String, p_seed: int, player: Dictionary) -> Battle:
	DB.init()
	var b := Battle.new(p_seed)
	var env: Dictionary = DB.envs[env_id]
	b.env_id = env_id
	var under_envs := ["crypt", "warren", "keep", "foundry", "cavern", "lair", "rift", "temple"]
	var tod_roll: int = int(absi(p_seed * 2654435761) % 100)
	b.tod = "under" if under_envs.has(env_id) else ("night" if tod_roll < 38 else "day")
	b.tod_base = b.tod
	b.weather = roll_weather(env_id, p_seed)
	b.weather_base = b.weather
	b.wind = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)][int(absi(p_seed * 31 + 7) % 4)]
	if b.weather == "fog":
		b.board.sight_limit = 4
	b.difficulty = diff
	b.objective = {"type": objective}
	var rmode := reinf_mode(objective, diff, p_seed)
	b.objective["reinf"] = rmode
	b.objective["turns"] = obj_turns(objective, diff)
	var rng := b.rng
	var bd := b.board
	var start := Vector2i(1, DB.H / 2)
	bd.floor_kind = env.floor

	# ---------------------------------------------------------- terrain
	var reach_set := {}
	for attempt in range(40):
		for i in range(bd.w * bd.h):
			bd.terr[i] = env.floor
			bd.variant[i] = rng.randi() % 4
		_gap_tiles = {}
		_iron_gaps = []
		_plug_gaps = []
		_place_solids(b, env, start)
		if attempt < 28:
			_place_structure(b, env, start)
		if env.fluid != "":
			_place_fluid(b, env, start)
		reach_set = _flood(bd, start)
		var free_total := 0
		for y in range(bd.h):
			for x in range(bd.w):
				var p := Vector2i(x, y)
				if _walkable_terrain(bd, p):
					free_total += 1
		if reach_set.size() >= int(free_total * 0.92) and reach_set.size() > 70 and reach_set.has(Vector2i(bd.w - 2, bd.h / 2)):
			break
	# ---------------------------------------------------------- mission twists
	var mods := mission_mods(objective, diff, p_seed)
	b.objective["mods"] = mods
	var pp := Vector2i(-1, -1)
	if objective == "retrieve" and not mods.has("carrier"):
		pp = Vector2i(bd.w - 2, bd.h / 2)
		if mods.has("chamber"):
			pp = Vector2i(bd.w - 4, bd.h / 2 + rng.randi_range(-1, 1))
			_carve_chamber(b, env, pp, start, diff)
			reach_set = _flood(bd, start)
			if not reach_set.has(pp):
				_open_path(bd, pp, start, reach_set, env.floor)
				reach_set = _flood(bd, start)
		elif not reach_set.has(pp):
			pp = Vector2i(-1, -1)     # fall back to a random spot below
	var free: Array = []
	for p in reach_set:
		free.append(p)
	# rooms: pockets of floor separated by the partitions' openings (open or doored)
	var room_of := {}
	var room_tiles: Array = []
	for p in free:
		if room_of.has(p) or _gap_tiles.has(p):
			continue
		var rid := room_tiles.size()
		var members: Array = []
		var stack: Array = [p]
		room_of[p] = rid
		while not stack.is_empty():
			var c: Vector2i = stack.pop_back()
			members.append(c)
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nb: Vector2i = c + dd
				if reach_set.has(nb) and not room_of.has(nb) and not _gap_tiles.has(nb):
					room_of[nb] = rid
					stack.append(nb)
		room_tiles.append(members)
	var dist_from_start := _dists(bd, start)
	var max_dist := 1
	for k in dist_from_start:
		max_dist = maxi(max_dist, int(dist_from_start[k]))

	# ---------------------------------------------------------- the wizard
	b.player = b.spawn_wizard(player.get("nm", "You"), start, Battle.PLAYER, player.get("hp", 5), Color("5a7aff"), player.get("spells", []))
	b.player.move = player.get("move", 2)
	b.player.arch = "wizard_player"
	var taken := {start: true}
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			taken[start + Vector2i(dx, dy)] = true
	if pp.x >= 0 and mods.has("chamber"):
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				taken[pp + Vector2i(dx, dy)] = true

	# ---------------------------------------------------------- locked iron doors with a lever, rockfalls in the tunnels
	if objective in ["slay_all", "slay_wizard", "retrieve", "assassinate"]:
		_lock_doors(b, env, start, taken)
		for pg in _plug_gaps:
			for q in pg:
				if not taken.has(q):
					b.spawn_object(_plug_t, q, -1, -1, true)
					taken[q] = true
	# ---------------------------------------------------------- conveyor belts (the foundry's machinery)
	if env_id == "foundry":
		var runs := rng.randi_range(1, 3)
		if force_belts:
			runs = 3
		for i in range(runs):
			var horiz := rng.randf() < 0.6
			var dir_ix := rng.randi_range(0, 1)
			var kind: String = (["belt_e", "belt_w"] if horiz else ["belt_s", "belt_n"])[dir_ix]
			var ln := rng.randi_range(3, 6)
			for attempt2 in range(24):
				var x0 := rng.randi_range(3, bd.w - 2 - (ln if horiz else 0))
				var y0 := rng.randi_range(0, bd.h - 1 - (0 if horiz else ln))
				var tiles: Array = []
				var good := true
				for j in range(ln):
					var q := Vector2i(x0 + (j if horiz else 0), y0 + (0 if horiz else j))
					if not reach_set.has(q) or _gap_tiles.has(q) or Board.cheb(q, start) <= 3 or bd.terrain(q) != env.floor:
						good = false
						break
					tiles.append(q)
				if good:
					for q in tiles:
						bd.set_terrain(q, kind)
					break
	# ---------------------------------------------------------- decor
	var decor: Array = env.decor
	var n_decor := rng.randi_range(2, 5)
	for i in range(n_decor):
		var p := _pick(rng, free, taken, 3)
		if p == Vector2i(-1, -1):
			break
		taken[p] = true
		b.spawn_object(decor[rng.randi() % decor.size()], p, -1, -1, true)
	# ---------------------------------------------------------- hazards
	var hz: Array = env.hazards
	var n_haz := clampi(1 + int(diff * 0.7) + rng.randi_range(0, 2), 1, 11)
	for i in range(n_haz):
		var id: String = _weighted(rng, hz, func(x): return true)
		var p := _pick(rng, free, taken, 4)
		if p == Vector2i(-1, -1):
			break
		taken[p] = true
		var o := b.spawn_object(id, p, -1, -1, true)
		o.timer = rng.randi_range(0, 2)
	# ---------------------------------------------------------- monster pool
	var maxtier := clampi(1 + int(diff / 1.5), 1, 5)
	var mintier := maxi(1, maxtier - 2)
	var pool: Array = []
	for m in env.monsters:
		var d: Dictionary = DB.monsters[m[0]]
		if d.tier <= maxtier and d.tier >= mintier - 1 and not d.get("summon", false) and m[1] > 0:
			if d.ab.has("boss") and diff < 3.5:
				continue
			pool.append(m)
	if pool.is_empty():
		for m in env.monsters:
			if DB.monsters[m[0]].tier <= maxtier and not DB.monsters[m[0]].get("summon", false):
				pool.append(m)
	pool = _gate_tough(pool, diff, objective)
	b.glyph_pool = []
	for m in pool:
		if DB.monsters[m[0]].tier <= maxi(2, maxtier - 1) and not DB.monsters[m[0]].ab.has("boss"):
			b.glyph_pool.append(m[0])

	# ---------------------------------------------------------- enemy wizards
	var n_wiz := 0
	match objective:
		"slay_wizard":
			n_wiz = 1 + (1 if diff >= 4.0 and rng.randf() < 0.5 else 0)
		"slay_all":
			n_wiz = 1 if rng.randf() < 0.30 + diff * 0.05 else 0
		"retrieve":
			n_wiz = 1 if (rng.randf() < 0.2 + diff * 0.05 and not mods.has("trap")) else 0
		"survive":
			n_wiz = 0
	for i in range(n_wiz):
		var p := _pick(rng, free, taken, bd.w - 5)
		if p == Vector2i(-1, -1):
			p = _pick(rng, free, taken, 8)
		taken[p] = true
		_make_enemy_wizard(b, env, p, diff)

	# ---------------------------------------------------------- monsters
	var budget := 2.5 + diff * 2.2
	if objective == "slay_wizard":
		budget *= 0.7
	if objective == "survive":
		budget = maxf(budget * 0.9, 3.0)
	elif objective in ["hold", "assassinate", "escort"]:
		budget *= 0.8
	# waves and elites are paid for out of the level's budget, so they do not simply stack on top of it
	if rmode == "limited":
		budget *= 0.85
	elif rmode == "endless":
		budget *= 0.75
	var growth := growth_kind(env_id, diff, p_seed)
	if growth != "":
		budget *= 0.9
	var n_elite := elite_count(diff, p_seed)
	budget = maxf(1.0, budget - 1.2 * float(n_elite))
	if rmode != "none":
		var waves := 1 + int(diff / 2.0)
		b.reinf = {"mode": rmode, "period": 4 if diff < 2.5 else 3, "arrive": 3, "waves_left": clampi(waves, 1, 3),
			"budget": 0.8 + diff * 0.55, "pool": pool.duplicate(), "spots": [], "ids": []}
		if objective == "survive":
			# a siege: frequent, sizeable waves that land close enough to reach you before time runs out
			b.reinf["arrive"] = 2
			b.reinf["period"] = 2
			b.reinf["budget"] = 2.6 + diff * 0.9
			b.reinf["near"] = true
		elif objective == "hold":
			# the circle is contested for the whole hold: waves every third round (every other round on the harder
			# levels), a good deal bigger than a plain garrison's, and enough of them to cover the hold
			b.reinf["arrive"] = 2
			b.reinf["period"] = 3 if diff < 2.5 else 2
			b.reinf["budget"] = 1.3 + diff * 0.65
			if rmode == "limited":
				b.reinf["waves_left"] = clampi(int(ceil(float(hold_need(diff)) / float(b.reinf["period"]))) + 1, 3, 5)
	if objective == "retrieve" and mods.has("escape") and not mods.has("trap"):
		budget *= 0.8      # the whole map is crossed twice, with the foes alive and awake on the way back
	if objective == "retrieve" and mods.has("trap"):
		budget *= 0.7      # the force arrives all at once, awake, right beside you, with a curse: so it is smaller than a spread-out garrison
	var guard_count := 0
	var safety := 0
	var pack_room := -1
	var pack_left := 0
	var pack_dorm := false
	var pack_aggro := 3
	while budget > 0.9 and safety < 40:
		safety += 1
		var pick: Array = _weighted_entry(rng, pool)
		if pick.is_empty():
			break
		var md: Dictionary = DB.monsters[pick[0]]
		var cost: float = TIER_COST[md.tier]
		if cost > budget + 1.0:
			continue
		if objective == "retrieve" and mods.has("trap"):
			# the whole opposition waits inside the book's trap and appears when it is taken
			if md.ab.has("stationary") or md.ab.has("boss"):
				budget -= cost * 0.5
				continue
			b.trap_force.append(pick[0])
			budget -= cost
			continue
		var p := Vector2i(-1, -1)
		if pack_left > 0 and pack_room >= 0:
			p = _pick(rng, room_tiles[pack_room], taken, 4)     # packs keep to one room
		if p == Vector2i(-1, -1):
			p = _pick(rng, free, taken, 5)
			pack_left = 0
		if p == Vector2i(-1, -1):
			break
		taken[p] = true
		var e := b.spawn_creature(pick[0], p, Battle.ENEMY, -1, true)
		if pack_left > 0:
			pack_left -= 1
		else:
			pack_room = room_of.get(p, -1)
			pack_left = rng.randi_range(1, 2)
			pack_dorm = rng.randf() < 0.55
			pack_aggro = rng.randi_range(3, 5)
		if md.ab.has("guard") or pack_dorm:
			e.dormant = true
			e.aggro = pack_aggro
		budget -= cost
		guard_count += 1
	# growth seeds, away from the start
	if growth != "":
		var seeds := 2 + int(diff / 2.0)
		if growth in ["crumbling_floor", "rising_tide", "lair_vent", "rift_tear"]:
			seeds = 1 + int(diff / 3.5)
		for i in range(seeds):
			var gp := _pick(rng, free, taken, 5)
			if gp == Vector2i(-1, -1):
				break
			taken[gp] = true
			var go := b.spawn_object(growth, gp, -2, -1, true)
			if DB.objs[growth].has("flow"):
				b._flow_start(go)
	if objective == "retrieve" and mods.has("trap"):
		b.trap_elites = n_elite
	# elites: the toughest regular monsters placed get a modifier
	if n_elite > 0:
		var regular: Array = []
		for ue in b.board.units_of(Battle.ENEMY):
			if ue.kind == Entity.CREATURE and not ue.has_ab("boss") and not ue.has_ab("stationary"):
				regular.append(ue)
		regular.sort_custom(func(a, c): return a.max_hp > c.max_hp)
		for i in range(mini(n_elite, regular.size())):
			make_elite(regular[i], rng)
	# ---------------------------------------------------------- objective props
	if objective == "retrieve" and mods.has("carrier"):
		# a thief carries the book and runs; a few bodyguards stay near it
		var best: Array = []
		for m in pool:
			var md: Dictionary = DB.monsters[m[0]]
			if md.tier <= 2 and md.mv >= 2 and not md.ab.has("stationary") and not md.ab.has("boss"):
				best.append(m)
		if best.is_empty():
			best = pool
		var pick: Array = _weighted_entry(rng, best)
		var tp := _pick(rng, free, taken, bd.w - 6)
		if tp == Vector2i(-1, -1):
			tp = _pick(rng, free, taken, 6)
		if tp != Vector2i(-1, -1) and not pick.is_empty():
			taken[tp] = true
			var th := b.spawn_creature(pick[0], tp, Battle.ENEMY, -1, true)
			th.props["carrier"] = true
			th.nm += " (carries the book)"
			th.move = maxi(th.move, 3)
			th.hp = th.hp + 1
			th.max_hp = th.hp
			b.book_pos = tp
			for i in range(1 + int(diff / 3.0)):
				var q := _pick(rng, free, taken, bd.w - 8)
				if q == Vector2i(-1, -1) or pool.is_empty():
					break
				taken[q] = true
				var g := b.spawn_creature(_weighted_entry(rng, pool)[0], q, Battle.ENEMY, -1, true)
				g.dormant = true
				g.aggro = 3
	elif objective == "retrieve":
		if pp.x < 0:
			pp = Vector2i(bd.w - 2, bd.h / 2)
			if not reach_set.has(pp):
				pp = _pick(rng, free, taken, bd.w - 4)
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				taken[pp + Vector2i(dx, dy)] = true
		b.spawn_object("pedestal", pp, -1, -1, true)
		b.book_pos = pp
		b.exit_pos = start
		# guards around the pedestal (inside the chamber when there is one)
		var gr := 1 if mods.has("chamber") else 2
		for i in range(2 + int(diff / 2.0)):
			if pool.is_empty():
				break
			var pick: Array = _weighted_entry(rng, pool)
			if mods.has("trap"):
				b.trap_force.append(pick[0])      # the book's guards wait inside the trap instead
				continue
			var ring: Array = []         # guards stand around the book, never on it
			for dy in range(-gr, gr + 1):
				for dx in range(-gr, gr + 1):
					var rq := pp + Vector2i(dx, dy)
					if rq != pp and bd.is_free(rq) and bd.unit_at(rq) == null:
						ring.append(rq)
			if ring.is_empty():
				break
			var q: Vector2i = ring[rng.randi() % ring.size()]
			var e := b.spawn_creature(pick[0], q, Battle.ENEMY, -1, true)
			e.dormant = true
			e.aggro = 3
	elif objective == "hold":
		var hp0 := Vector2i(bd.w / 2, bd.h / 2)
		if not reach_set.has(hp0):
			var best_d := 999
			for q in free:
				var dd := absi(q.x - hp0.x) + absi(q.y - hp0.y)
				if dd < best_d:
					best_d = dd
					hp0 = q
		b.hold_pos = hp0
		b.hold_need = hold_need(diff)
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				taken[hp0 + Vector2i(dx, dy)] = true
	elif objective == "assassinate":
		var top: Array = []
		var top_tier := 0
		for m in pool:
			var mt: int = DB.monsters[m[0]].tier
			if DB.monsters[m[0]].ab.has("stationary"):
				continue
			if mt > top_tier:
				top_tier = mt
				top = [m]
			elif mt == top_tier:
				top.append(m)
		if top.is_empty():
			top = pool
		var far: Array = []
		for q in free:
			if not taken.has(q) and not _gap_tiles.has(q) and int(dist_from_start.get(q, 0)) >= int(max_dist * 0.75):
				far.append(q)
		var tp2 := Vector2i(-1, -1)
		if not far.is_empty():
			tp2 = far[rng.randi() % far.size()]
		if tp2 == Vector2i(-1, -1):
			tp2 = _pick(rng, free, taken, bd.w - 6)
		if tp2 == Vector2i(-1, -1):
			tp2 = _pick(rng, free, taken, 6)
		if tp2 != Vector2i(-1, -1):
			taken[tp2] = true
			var tg := b.spawn_creature(_weighted_entry(rng, top)[0], tp2, Battle.ENEMY, -1, true)
			tg.props["target"] = true
			tg.nm += " (target)"
			tg.max_hp = int(ceil(tg.max_hp * 1.5)) + 1
			tg.hp = tg.max_hp
			tg.dormant = true
			tg.aggro = 3
			b.target_uid = tg.uid
			for i in range(2 + int(diff / 2.0)):
				var q2 := _pick(rng, free, taken, bd.w - 9)
				if q2 == Vector2i(-1, -1) or pool.is_empty():
					break
				taken[q2] = true
				var g2 := b.spawn_creature(_weighted_entry(rng, pool)[0], q2, Battle.ENEMY, -1, true)
				g2.dormant = true
				g2.aggro = 3
	elif objective == "escort":
		var ex := Vector2i(bd.w - 2, bd.h / 2)
		if not reach_set.has(ex):
			ex = _pick(rng, free, taken, bd.w - 4)
		if ex == Vector2i(-1, -1):
			ex = free[free.size() - 1]
		b.exit_pos = ex
		var vp := start + Vector2i(1, 0)
		if not bd.is_free(vp) or bd.unit_at(vp) != null:
			var alt: Array = bd.free_near_n(start, 1, 3)
			if not alt.is_empty():
				vp = alt[0]
		var vip := b.spawn_creature("escort_pilgrim", vp, Battle.PLAYER, -1, true)
		vip.props["free"] = true
		vip.props["vip"] = true
		vip.nm = "Pilgrim"
		vip.max_hp = 5 + int(diff)
		vip.hp = vip.max_hp
		b.vip_uid = vip.uid
	# nobody may stand on the book itself (it would be hidden under the sprite)
	if objective == "retrieve" and not mods.has("carrier"):
		for e in bd.units():
			for o in bd.objects_at(e.pos):
				if o.def_id == "pedestal":
					var spots: Array = []
					for dy in range(-2, 3):
						for dx in range(-2, 3):
							var sq: Vector2i = o.pos + Vector2i(dx, dy)
							if sq != o.pos and bd.is_free(sq):
								spots.append(sq)
					if not spots.is_empty():
						e.pos = spots[rng.randi() % spots.size()]
	# make sure there is at least something to fight
	if b.board.units_of(Battle.ENEMY).is_empty() and not (objective == "retrieve" and mods.has("trap")):
		var p := _pick(rng, free, taken, 6)
		if p != Vector2i(-1, -1) and not pool.is_empty():
			b.spawn_creature(pool[0][0], p, Battle.ENEMY, -1, true)
	# initial events so a view can build everything
	b.events.clear()
	for e in bd.ents:
		b.ev("spawn", {"id": e.uid, "ent": e, "pos": e.pos, "initial": true})
	if objective == "hold":
		b.msg("Hold the marked circle (stand within 1 square of its centre with no foe inside) for %d rounds in a row." % b.hold_need)
	elif objective == "assassinate":
		b.msg("Slay the marked champion and the mission is won.")
	elif objective == "escort":
		b.msg("Lead the Pilgrim to the green circle. It walks on its own while you are near. If it dies, you lose.")
	elif objective == "survive":
		b.msg("Survive %d rounds. Reinforcements keep coming." % int(b.objective.turns))
	if objective == "retrieve":
		if mods.has("carrier"):
			b.msg("The book is carried by a thief (marked in gold) who will run from you. Kill it to claim the book.")
		for m in mods:
			if MOD_INFO.get(m, "") != "" and m != "carrier":
				b.msg(MOD_INFO[m])
	if objective == "escort":
		_clear_escort_route(b)
	_ensure_paths(b, env)
	b.begin_player_phase()
	return b

## Everything the wizard has to reach must be reachable: the lever without crossing a locked door, every foe once the doors are open.
## Blocking objects (pylons, rubble, walls of ice) on the route are cleared, and a chasm that cuts the level in two gets a bridge.
static func _ensure_paths(b: Battle, env: Dictionary) -> void:
	var start: Vector2i = b.player.pos
	var lv: Vector2i = b.lever_pos()
	var goals: Array = []
	if lv.x >= 0:
		goals.append([lv, false])
	if b.objective.get("type") == "retrieve" and b.book_pos.x >= 0 and not b.has_mod("carrier"):
		goals.append([b.book_pos, true])      # the book itself must be reachable, even with no guards beside it
	for e in b.board.units_of(Battle.ENEMY):
		if e.alive and e.pos.x >= 0 and not e.has_ab("fly"):
			goals.append([e.pos, true])
	for g in goals:
		var tgt: Vector2i = g[0]
		var doors: bool = g[1]
		if _route(b, start, tgt, doors, false, false).has(tgt):
			continue
		var prev := _route(b, start, tgt, doors, false, true)
		if not prev.has(tgt):
			prev = _route(b, start, tgt, doors, true, true)
		if not prev.has(tgt):
			prev = _route(b, start, tgt, doors, true, true, true)     # sealed in: cut through rock, lava and water
		if not prev.has(tgt):
			continue
		var p: Vector2i = tgt
		while p != start:
			for o in b.board.objects_at(p).duplicate():
				if o.alive and DB.objs[o.def_id].get("bm", false):
					b.remove_entity(o, "cleared")
			var td := b.board.tdef(p)
			if td.get("fall", false) or td.get("lava", false) or td.get("deep", false) or (td.get("block", false) and b.board.terrain(p) != "door_iron_locked"):
				b.board.set_terrain(p, env.floor)
			p = prev[p]

## Breadth-first walk from `start`. Returns tile -> previous tile. Blocking objects stop the walk unless `ignore_objs`; chasms are crossed only if `bridge`.
static func _route(b: Battle, start: Vector2i, goal: Vector2i, open_doors: bool, bridge: bool, ignore_objs: bool, carve: bool = false) -> Dictionary:
	var prev := {start: start}
	var q: Array = [start]
	var head := 0
	while head < q.size() and not prev.has(goal):
		var cur: Vector2i = q[head]
		head += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n := cur + Vector2i(dx, dy)
				if (dx == 0 and dy == 0) or prev.has(n) or not b.board.inb(n):
					continue
				var td := b.board.tdef(n)
				var locked: bool = b.board.terrain(n) == "door_iron_locked"
				if td.get("block", false) and not (locked and open_doors) and not carve:
					continue
				if (td.get("deep", false) or td.get("lava", false)) and not carve:
					continue
				if td.get("fall", false) and not bridge:
					continue
				if not ignore_objs:
					var hit := false
					for o in b.board.objects_at(n):
						if o.alive and DB.objs[o.def_id].get("bm", false):
							hit = true
					if hit:
						continue
				prev[n] = cur
				q.append(n)
	return prev

## The pilgrim must be able to walk to the exit: objects dropped after the exit was chosen can seal it off, so clear the ones on the shortest terrain route.
static func _clear_escort_route(b: Battle) -> void:
	var v: Entity = b.vip_ent()
	if v == null or b.exit_pos.x < 0:
		return
	if EnemyAI._dist_field(b, v, [b.exit_pos], true).has(v.pos):
		return
	# breadth-first over terrain alone, then remove the blocking objects along the way
	var prev := {v.pos: v.pos}
	var q: Array = [v.pos]
	var head := 0
	while head < q.size() and not prev.has(b.exit_pos):
		var cur: Vector2i = q[head]
		head += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n := cur + Vector2i(dx, dy)
				if (dx == 0 and dy == 0) or prev.has(n) or not b.board.inb(n):
					continue
				var td := b.board.tdef(n)
				if td.get("block", false) or td.get("fall", false) or (td.get("deep", false) and not v.swims()):
					continue
				prev[n] = cur
				q.append(n)
	if not prev.has(b.exit_pos):
		return
	var p: Vector2i = b.exit_pos
	while p != v.pos:
		for o in b.board.objects_at(p).duplicate():
			if o.alive and DB.objs[o.def_id].get("bm", false):
				b.remove_entity(o, "cleared")
		p = prev[p]

static func _make_enemy_wizard(b: Battle, env: Dictionary, p: Vector2i, diff: float) -> void:
	var rng := b.rng
	var hp := clampi(2 + int(diff * 0.8), 3, 9)
	var n := clampi(2 + int(diff * 0.9), 3, 8)
	var maxlvl := clampi(1 + int(diff / 1.3), 1, 5)
	var schools: Array = env.wizards
	var school: String = schools[rng.randi() % schools.size()]
	var cands: Array = []
	for id in DB.spell_order:
		var s: Dictionary = DB.spells[id]
		if s.school != school and not (rng.randf() < 0.15 and s.school in schools):
			continue
		if s.lvl > maxlvl:
			continue
		var useful := false
		for f in s.fx:
			if not (f.k in ["blink", "swap", "shuffle", "extra_move", "extra_cast", "restore", "reveal", "terr", "raise", "wake", "tele", "lose_spells"]):
				useful = true
		if useful and s.tgt != "corpse":
			cands.append(id)
	if cands.is_empty():
		cands = ["magic_missile"]
	var spells: Array = []
	for i in range(n):
		spells.append(cands[rng.randi() % cands.size()])
	var nm: String = FIRST[rng.randi() % FIRST.size()] + " " + LAST[rng.randi() % LAST.size()]
	var w := b.spawn_wizard(nm, p, Battle.ENEMY, hp, DB.school_col(school), spells, school)
	w.arch = "wizard"
	w.move = 2

static func _weighted(rng: RandomNumberGenerator, lst: Array, filt: Callable) -> String:
	var total := 0.0
	for x in lst:
		total += x[1]
	var r := rng.randf() * total
	for x in lst:
		r -= x[1]
		if r <= 0:
			return x[0]
	return lst[0][0]

## Hard-to-kill monsters (physical resistance, regeneration, stoneskin and the like) are a problem for a young wizard whose
## spell list may be a single 1-damage summon.  They arrive later, and are rarer in "kill everything" missions, where a creature the
## player cannot hurt cannot be fled from; missions with another objective can still throw them in, so spell lists stay varied.
static func is_tough(d: Dictionary) -> bool:
	for a in d.ab:
		if a in ["res:phys", "imm:phys", "regen", "st:stoneskin", "st:regen", "st:shielded"]:
			return true
	return false

static func _gate_tough(pool: Array, diff: float, objective: String) -> Array:
	var out: Array = []
	for m in pool:
		var d: Dictionary = DB.monsters[m[0]]
		if not is_tough(d):
			out.append(m)
			continue
		var phys: bool = d.ab.has("res:phys") or d.ab.has("imm:phys") or d.ab.has("st:stoneskin")
		var w: float = float(m[1])
		if objective == "slay_all":
			if diff < (2.6 if phys else 1.6):
				continue                      # not yet
			w *= 0.35 if diff < 3.6 else (0.6 if diff < 4.8 else 0.85)
		else:
			if diff < (2.0 if phys else 1.2):
				continue
			w *= 1.0 if diff < 3.0 else 1.3
		out.append([m[0], w])
	return out if not out.is_empty() else pool


static func _weighted_entry(rng: RandomNumberGenerator, lst: Array) -> Array:
	if lst.is_empty():
		return []
	var total := 0.0
	for x in lst:
		total += x[1]
	var r := rng.randf() * total
	for x in lst:
		r -= x[1]
		if r <= 0:
			return x
	return lst[0]

## Random free tile with x >= min_x not already taken.
static func _pick(rng: RandomNumberGenerator, free: Array, taken: Dictionary, min_x: int) -> Vector2i:
	for i in range(60):
		var p: Vector2i = free[rng.randi() % free.size()]
		if p.x >= min_x and not taken.has(p):
			return p
	return Vector2i(-1, -1)

## Some of the foundry's iron gaps are locked; one lever, somewhere the wizard can reach without passing a locked door, opens them all.
static func _lock_doors(b: Battle, env: Dictionary, start: Vector2i, taken: Dictionary) -> void:
	if _iron_gaps.is_empty() or _lock_p <= 0.0:
		return
	var bd := b.board
	var locked: Array = []
	for g in _iron_gaps:
		if b.rng.randf() < _lock_p:
			locked.append(g)
			for p in g:
				bd.set_terrain(p, "door_iron_locked")
	if locked.is_empty():
		return
	var d := _dists(bd, start)
	var cands: Array = []
	for p in d:
		if int(d[p]) >= 4 and bd.terrain(p) == env.floor and not _gap_tiles.has(p) and not taken.has(p):
			cands.append(p)
	if cands.is_empty():
		for g in locked:
			for p in g:
				bd.set_terrain(p, "door_iron")
		return
	cands.sort_custom(func(a, c): return int(d[a]) > int(d[c]))
	var top: int = maxi(1, cands.size() / 3)
	var pick: Vector2i = cands[b.rng.randi() % top]
	bd.set_terrain(pick, "lever")
	taken[pick] = true
	b.msg("Iron doors here are locked. Step on the lever on your side of them and every one grinds open.")

static func _walkable_terrain(bd: Board, p: Vector2i) -> bool:
	var td := bd.tdef(p)
	return not (td.get("block", false) or td.get("deep", false) or td.get("fall", false) or td.get("lava", false))

## Walking distance (in steps) from `start` over walkable terrain.
static func _dists(bd: Board, start: Vector2i) -> Dictionary:
	var dist := {start: 0}
	var q: Array = [start]
	var head := 0
	while head < q.size():
		var c: Vector2i = q[head]
		head += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var nb := c + Vector2i(dx, dy)
				if (dx != 0 or dy != 0) and bd.inb(nb) and not dist.has(nb) and _walkable_terrain(bd, nb):
					dist[nb] = int(dist[c]) + 1
					q.append(nb)
	return dist

static func _flood(bd: Board, start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var q: Array = [start]
	var head := 0
	while head < q.size():
		var cur: Vector2i = q[head]
		head += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n := cur + Vector2i(dx, dy)
				if (dx == 0 and dy == 0) or seen.has(n) or not bd.inb(n):
					continue
				if not _walkable_terrain(bd, n):
					continue
				seen[n] = true
				q.append(n)
	return seen

## Layout profile per region: how its walls divide the board. Each seed still varies counts, gap widths and positions.
##  kind: "rooms" (vertical partitions), "hall" (central corridor with side chambers), "keep" (walled inner hall),
##        "tunnels" (chambers joined by narrow gaps), "treeline" (wide-gapped belts), "open"
##  cuts: [min, max] partitions; gap: [min, max] opening width; ragged: chance a wall tile is missing (ruin)
const STRUCT := {
	"crypt": {"kind": "hall", "gap": [1, 2], "ragged": 0.0, "door": "door_bone", "door_p": 0.75},
	"keep": {"kind": "keep", "gap": [1, 2], "ragged": 0.05, "door": "door_wood", "door_p": 0.8},
	"warren": {"kind": "tunnels", "cuts": [2, 3], "gap": [1, 1], "ragged": 0.0, "door": "door_wood", "door_p": 0.5},
	"cavern": {"kind": "tunnels", "cuts": [2, 3], "gap": [1, 2], "ragged": 0.0, "plug": "rubble_plug", "plug_p": 0.4},
	"foundry": {"kind": "rooms", "cuts": [2, 3], "gap": [1, 2], "ragged": 0.0, "door": "door_iron", "door_p": 0.75, "lock_p": 0.55},
	"temple": {"kind": "rooms", "cuts": [1, 2], "gap": [2, 3], "ragged": 0.1, "door": "door_wood", "door_p": 0.35},
	"ruins": {"kind": "rooms", "cuts": [1, 2], "gap": [1, 3], "ragged": 0.35, "door": "door_wood", "door_p": 0.3},
	"forest": {"kind": "treeline", "cuts": [1, 2], "gap": [2, 4], "ragged": 0.2, "door": "bramble", "door_p": 0.6},
	"swamp": {"kind": "treeline", "cuts": [1, 1], "gap": [3, 4], "ragged": 0.4, "door": "bramble", "door_p": 0.6},
	"glacier": {"kind": "treeline", "cuts": [1, 2], "gap": [2, 3], "ragged": 0.25, "plug": "ice_plug", "plug_p": 0.4},
	"peak": {"kind": "treeline", "cuts": [1, 2], "gap": [2, 3], "ragged": 0.2, "plug": "rubble_plug", "plug_p": 0.4},
	"lair": {"kind": "keep", "gap": [2, 3], "ragged": 0.15, "door": "door_bone", "door_p": 0.5},
	"volcano": {"kind": "open"},
	"rift": {"kind": "random"},
}

static var _gap_tiles := {}      # every opening cut into a partition this attempt (door or not)
static var _door_t := ""
static var _door_p := 0.0
static var _lock_p := 0.0
static var _plug_t := ""
static var _plug_p := 0.0
static var _iron_gaps: Array = []     # gaps filled with iron doors this attempt (some become locked)
static var _plug_gaps: Array = []     # gaps that get a rockfall or ice block in them

## Fill a gap with doors (all of its tiles, or none), by the region's door type and chance.
static func _doorize(b: Battle, tiles: Array, start: Vector2i) -> void:
	if tiles.is_empty():
		return
	if _plug_t != "":
		if b.rng.randf() < _plug_p:
			var pg: Array = []
			for p in tiles:
				if b.board.inb(p) and Board.cheb(p, start) > 2 and not b.board.tdef(p).get("block", false):
					pg.append(p)
			if not pg.is_empty():
				_plug_gaps.append(pg)
		return
	if _door_t == "" or b.rng.randf() >= _door_p:
		return
	var placed: Array = []
	for p in tiles:
		if b.board.inb(p) and Board.cheb(p, start) > 2 and not b.board.tdef(p).get("block", false):
			b.board.set_terrain(p, _door_t)
			placed.append(p)
	if _door_t == "door_iron" and not placed.is_empty():
		_iron_gaps.append(placed)

static func _wall_tile(env: Dictionary, rng: RandomNumberGenerator, prefer_wall: bool) -> String:
	var solids: Array = env.solid
	if prefer_wall and solids.has("wall"):
		return "wall"
	return solids[rng.randi() % solids.size()]

static func _put_wall(b: Battle, env: Dictionary, p: Vector2i, start: Vector2i, ragged: float, prefer_wall: bool) -> void:
	var bd := b.board
	if not bd.inb(p) or Board.cheb(p, start) <= 2:
		return
	if ragged > 0.0 and b.rng.randf() < ragged:
		return
	bd.set_terrain(p, _wall_tile(env, b.rng, prefer_wall))

## A vertical partition at x with `gaps` openings of width `gw`.
static func _vcut(b: Battle, env: Dictionary, x: int, y0: int, y1: int, gaps: int, gw: int, start: Vector2i, ragged: float, pw: bool) -> void:
	var rng := b.rng
	var open := {}
	for k in range(gaps):
		var gy := rng.randi_range(y0, maxi(y0, y1 - gw + 1))
		for j in range(gw):
			open[gy + j] = true
	for y in range(y0, y1 + 1):
		if not open.has(y):
			_put_wall(b, env, Vector2i(x, y), start, ragged, pw)
	var gt: Array = []
	for y in open:
		if y >= y0 and y <= y1:
			gt.append(Vector2i(x, y))
			_gap_tiles[Vector2i(x, y)] = true
	_doorize(b, gt, start)

static func _hcut(b: Battle, env: Dictionary, y: int, x0: int, x1: int, gaps: int, gw: int, start: Vector2i, ragged: float, pw: bool) -> void:
	var rng := b.rng
	var open := {}
	for k in range(gaps):
		var gx := rng.randi_range(x0, maxi(x0, x1 - gw + 1))
		for j in range(gw):
			open[gx + j] = true
	for x in range(x0, x1 + 1):
		if not open.has(x):
			_put_wall(b, env, Vector2i(x, y), start, ragged, pw)
	var gt: Array = []
	for x in open:
		if x >= x0 and x <= x1:
			gt.append(Vector2i(x, y))
			_gap_tiles[Vector2i(x, y)] = true
	_doorize(b, gt, start)

static func _place_structure(b: Battle, env: Dictionary, start: Vector2i) -> void:
	var rng := b.rng
	var bd := b.board
	var prof: Dictionary = STRUCT.get(env.id, {"kind": "open"})
	var kind: String = prof.kind
	if kind == "random":
		kind = ["rooms", "tunnels", "keep", "treeline", "hall", "open"][rng.randi() % 6]
		prof = {"kind": kind, "cuts": [1, 3], "gap": [1, 3], "ragged": 0.2}
	var gap: Array = prof.get("gap", [1, 2])
	var ragged: float = prof.get("ragged", 0.0)
	_door_t = str(prof.get("door", ""))
	_lock_p = float(prof.get("lock_p", 0.0))
	if force_lock and _lock_p > 0.0:
		_lock_p = 1.0
	_plug_t = str(prof.get("plug", ""))
	_plug_p = float(prof.get("plug_p", 0.0))
	_door_p = float(prof.get("door_p", 0.0))
	if env.id == "rift":
		_door_t = ["door_wood", "door_bone", "door_iron", "bramble"][rng.randi() % 4]
		_door_p = 0.5
	var pw: bool = kind in ["rooms", "hall", "keep", "tunnels"]
	match kind:
		"rooms", "tunnels", "treeline":
			var cuts: Array = prof.get("cuts", [1, 2])
			var n := rng.randi_range(cuts[0], cuts[1])
			var span := float(bd.w - 4) / float(n + 1)
			for i in range(n):
				var x := 3 + int(round(span * float(i + 1))) + rng.randi_range(-1, 1)
				var gaps := 1 if kind == "tunnels" else rng.randi_range(1, 2)
				_vcut(b, env, clampi(x, 4, bd.w - 3), 0, bd.h - 1, gaps, rng.randi_range(gap[0], gap[1]), start, ragged, pw)
			if kind == "rooms" and rng.randf() < 0.5:
				# one room is split again, top from bottom
				var hx0 := 3 + int(round(span))
				_hcut(b, env, bd.h / 2 + rng.randi_range(-1, 0), hx0 + 1, mini(bd.w - 2, hx0 + int(span) - 1), 1, rng.randi_range(gap[0], gap[1]), start, ragged, pw)
		"hall":
			# a corridor down the middle with chambers above and below, reached through gaps
			var ya := 3
			var yb := bd.h - 4
			_hcut(b, env, ya, 3, bd.w - 1, rng.randi_range(2, 3), rng.randi_range(gap[0], gap[1]), start, ragged, pw)
			_hcut(b, env, yb, 3, bd.w - 1, rng.randi_range(2, 3), rng.randi_range(gap[0], gap[1]), start, ragged, pw)
			for i in range(rng.randi_range(1, 2)):
				var vx := rng.randi_range(5, bd.w - 3)
				for y in range(0, ya):
					_put_wall(b, env, Vector2i(vx, y), start, ragged, pw)
				for y in range(yb + 1, bd.h):
					_put_wall(b, env, Vector2i(vx + rng.randi_range(-2, 2), y), start, ragged, pw)
		"keep":
			# a walled inner hall on the far side, entered through gates
			var x0 := rng.randi_range(6, 7)
			var x1 := bd.w - 2 - rng.randi_range(0, 1)
			var y0 := rng.randi_range(1, 2)
			var y1 := bd.h - 1 - rng.randi_range(2, 3)
			var gates := rng.randi_range(1, 2)
			_vcut(b, env, x0, y0, y1, gates, rng.randi_range(gap[0], gap[1]), start, ragged, pw)
			_hcut(b, env, y0, x0, x1, 1, rng.randi_range(gap[0], gap[1]), start, ragged, pw)
			_hcut(b, env, y1, x0, x1, 1, rng.randi_range(gap[0], gap[1]), start, ragged, pw)

## Cut a straight-ish passage from `from` toward `to` until it joins the reachable area.
static func _open_path(bd: Board, from: Vector2i, to: Vector2i, reach_set: Dictionary, floor_t: String) -> void:
	var cur := from
	for i in range(40):
		if reach_set.has(cur):
			return
		if bd.tdef(cur).get("block", false) or bd.tdef(cur).get("deep", false) or bd.tdef(cur).get("lava", false):
			bd.set_terrain(cur, floor_t)
		var dx := signi(to.x - cur.x)
		var dy := signi(to.y - cur.y)
		cur += Vector2i(dx, 0) if dx != 0 else Vector2i(0, dy)

static func _place_solids(b: Battle, env: Dictionary, start: Vector2i) -> void:
	var rng := b.rng
	var bd := b.board
	var solids: Array = env.solid
	var n := rng.randi_range(5, 10)
	for i in range(n):
		var t: String = solids[rng.randi() % solids.size()]
		var p := Vector2i(rng.randi_range(3, bd.w - 3), rng.randi_range(0, bd.h - 1))
		var size := rng.randi_range(1, 4) if t in ["wall"] else rng.randi_range(1, 2)
		for j in range(size):
			if bd.inb(p) and Board.cheb(p, start) > 2:
				bd.set_terrain(p, t)
			p += Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
	# a few lone obstacles at the edges for atmosphere
	for i in range(rng.randi_range(2, 5)):
		var p := Vector2i(rng.randi_range(0, bd.w - 1), 0 if rng.randf() < 0.5 else bd.h - 1)
		if Board.cheb(p, start) > 2:
			bd.set_terrain(p, solids[0])

static func _place_fluid(b: Battle, env: Dictionary, start: Vector2i) -> void:
	var rng := b.rng
	var bd := b.board
	var kind: String = env.fluid
	var n := rng.randi_range(1, 3)
	for i in range(n):
		var p := Vector2i(rng.randi_range(4, bd.w - 4), rng.randi_range(1, bd.h - 2))
		var size := rng.randi_range(3, 8)
		for j in range(size):
			if bd.inb(p) and Board.cheb(p, start) > 3 and not bd.tdef(p).get("block", false):
				bd.set_terrain(p, kind)
				# shallows around deep water
				if kind == "water":
					for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var q: Vector2i = p + dd
						if bd.inb(q) and bd.terrain(q) == env.floor and rng.randf() < 0.5:
							bd.set_terrain(q, "shallow")
			p += Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
	# a marsh has standing water between the bog: open pools that conduct lightning and freeze
	if env.id == "swamp":
		for i in range(rng.randi_range(1, 2)):
			var q := Vector2i(rng.randi_range(4, bd.w - 4), rng.randi_range(1, bd.h - 2))
			for j in range(rng.randi_range(3, 6)):
				if bd.inb(q) and Board.cheb(q, start) > 3 and not bd.tdef(q).get("block", false):
					bd.set_terrain(q, "shallow")
				q += Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
