class_name EnemyAI
extends RefCounted
## Decision making for everything on the enemy side.

const STATUS_VALUE := {
	"burning": 2.0, "poisoned": 2.0, "bleeding": 1.5, "slowed": 1.5, "rooted": 2.0, "stunned": 3.0, "deferred": 2.5,
	"frozen": 3.0, "petrified": 3.5, "gaseous": 2.0, "asleep": 3.5, "blind": 2.2, "silenced": 0.5, "confused": 2.0, "feared": 2.5,
	"charmed": 5.0, "dominated": 6.0, "gummed": 1.6, "marked": 2.0, "doomed": 6.0, "weakened": 2.5, "cursed": 0.5, "glowing": 0.3,
	# beneficial
	"hasted": 3.0, "shielded": 3.0, "mirror": 3.0, "stoneskin": 2.0, "warded": 2.0, "invisible": 2.0,
	"regen": 2.0, "empowered": 2.5, "reflect": 1.5, "deathward": 1.0, "levitating": 0.5, "thorns": 1.0,
	"fireshield": 1.5, "blessed": 1.5, "phased": 1.0, "swiftcast": 2.0,
	"cocoon": 1.0, "unraveling": 1.5, "lured": 2.0, "rebound": 1.5, "missileward": 1.5, "anchored": 0.5, "freemove": 1.0,
}

## Skill per team: 1 = the original greedy AI, 2 = the improved one (spell timing and value, caster positioning).
## The balance bot and the enemy side both use it; tests can set a team to 1 to compare.
static var skill := {0: 2, 1: 3}
static var dbg := false
static var mount_aware := true    # wizards climb onto steeds and value mount spells (tests switch it off to measure what it is worth)
static var wx_aware := true      # weather and ground awareness (tests switch it off to measure what it is worth)

const MORE_VALUE := {
	"hesitant": 2.0, "aversion": 1.5, "forgetful": 2.0, "jostled": 1.0, "prone": 1.5, "gummed": 0.8, "conductive": 1.0,
	"soaked": 0.8, "parched": 1.2, "unwarded": 1.0, "riposte": 2.0, "overlooked": 1.5, "slick": 0.5, "spurned": 1.0,
}

## A retrieve mission still gives the wizard somewhere to go when there is nobody left to fight: the book, then (on an escape mission) the exit.
static func _bot_has_goal(b: Battle, e: Entity) -> bool:
	if e != b.player or b.objective.get("type") != "retrieve" or bot_ignores_book or b.result != "":
		return false
	return not b.book_taken or b.has_mod("escape")

## test hook for the balance sim: on a trap mission the bot spends its first turns setting up (summons, long buffs, permanence)
static var bot_preps := true

static func _trap_waiting(b: Battle) -> bool:
	return b.objective.get("type") == "retrieve" and b.has_mod("trap") and not b.book_taken and b.result == ""

static func _prep_active(b: Battle, e: Entity) -> bool:
	return bot_preps and e == b.player and b.round_no <= 14 and b.board.units_of(Battle.ENEMY).is_empty()

## What is worth casting before the book is touched, in order: long-lasting buffs, then permanence, then every summon.
static func _prep_kind(sp: Dictionary) -> int:
	var summon := false
	var other := false
	var buff := true
	var long_ := false
	var perm := false
	for f in sp.fx:
		match f.k:
			"summon", "summon_tier":
				if f.get("rogue", false):
					return -1
				summon = true
			"permanent":
				perm = true
			"self_st", "st":
				var side: String = f.get("side", "self")
				if DB.STATUS.has(f.s) and not DB.STATUS[f.s].get("bad", false) and side in ["self", "ally", ""]:
					if int(f.get("t", 0)) >= 5:
						long_ = true
				else:
					buff = false
			_:
				other = true
	if perm and not other:
		return 1
	if summon and not perm:
		return 2
	if long_ and buff and not other and not summon:
		return 0
	return -1

static func _prep_candidates(b: Battle, e: Entity) -> Array:
	var out: Array = []
	var seen := {}
	for sid in e.spells:
		if seen.has(sid):
			continue
		seen[sid] = true
		var sp: Dictionary = DB.spells[sid]
		var k := _prep_kind(sp)
		if k < 0 or b.cooldown_left(e, sid) > 0:
			continue
		var ts: Array = SpellEngine.valid_targets(b, e, sp)
		if ts.is_empty():
			continue
		var t: Vector2i = ts[0]
		var bd := 999
		for q in ts:
			var d := Board.cheb(q, e.pos)
			if k == 2 and d < 1:
				continue
			if d < bd:
				bd = d
				t = q
		out.append([k, sid, t])
	out.sort_custom(func(x, y): return x[0] < y[0])
	return out

static func _prep_pending(b: Battle, e: Entity) -> bool:
	return _prep_active(b, e) and not _prep_candidates(b, e).is_empty()

static func _prep_cast(b: Battle, e: Entity) -> bool:
	for c in _prep_candidates(b, e):
		var before: int = e.casts_left
		if b.cast_spell(e, c[1], c[2]):
			return true
		if e.casts_left != before:
			return true
	return false

## Allies trail the wizard while there is nobody to fight.
static func _follow_wizard(b: Battle, e: Entity) -> void:
	var prev := {}
	var reach := b.board.reach(e, e.moves_left, prev, true)
	var best: Vector2i = e.pos
	var bs := Board.cheb(e.pos, b.player.pos)
	for p in reach:
		var d := Board.cheb(p, b.player.pos)
		if d < bs and d >= 1:
			bs = d
			best = p
	if best != e.pos:
		b.walk(e, b.board.path_from(prev, e.pos, best))

## test hook for the balance sim: the bot plays a retrieve mission as plain slaughter
static var bot_ignores_book := false

static func _v(e: Entity) -> int:
	return int(skill.get(e.team, 2))

static func take_turn(b: Battle, e: Entity) -> void:
	if not e.alive or e.acted or b.result != "":
		return
	if e.dormant:
		for u in b.board.units_of(Battle.PLAYER):
			var dd := Board.cheb(u.pos, e.pos)
			if dd <= e.aggro and (dd <= 2 or b.board.los(u.pos, e.pos, e.team)):
				e.dormant = false
				b.ev("alert", {"id": e.uid})
				break
		if e.dormant:
			return
	if e.has_st("confused") or e.has_st("feared") or e.has_st("lured"):
		return
	var hostiles := _hostiles(b, e)
	if hostiles.is_empty() and _trap_waiting(b):
		if e == b.player:
			if _prep_active(b, e):
				var n := 0
				while b.can_cast(e) and n < 6 and b.result == "":
					n += 1
					if not _prep_cast(b, e):
						break
				if _prep_pending(b, e):
					return         # more to set up: spend the turn where we stand
		elif e.team == Battle.PLAYER and e.moves_left > 0 and not e.has_st("rooted"):
			_follow_wizard(b, e)
			return
	if hostiles.is_empty() and not _bot_has_goal(b, e):
		return        # (a trap mission starts with no foes, yet the bot still has a book to fetch)
	if e.props.get("carrier", false):
		_flee(b, e, hostiles)
		return
	if e.props.get("vip", false):
		_vip_step(b, e)
		return
	# teleporters blink next to trouble
	if e.has_ab("teleport") and b.rng.randf() < 0.4:
		var nearest := _nearest(e, hostiles)
		if nearest != null and Board.cheb(nearest.pos, e.pos) > 3:
			var spots := b.board.free_near(nearest.pos, 2)
			if not spots.is_empty():
				b.teleport(e, spots[b.rng.randi() % spots.size()])
				if not e.alive:
					return
	var wiz2 := _v(e) >= 2 and e.kind == Entity.WIZARD and not e.has_ab("stationary")
	if _v(e) >= 3 and e.kind == Entity.CREATURE and e.has_spellbook() and not e.has_ab("stationary") and not e.props.get("carrier", false):
		wiz2 = true        # casters among the monsters stay back and cast, like a wizard would
	_try_mount(b, e)
	if e.team == Battle.PLAYER and _v(e) >= 2 and _breakout(b, e, hostiles):
		if not e.alive or b.result != "":
			return
	if wiz2 and e.moves_left > 0 and not e.has_st("rooted"):
		_wizard_step(b, e, hostiles)
		if not e.alive or b.result != "":
			return
	if e.has_spellbook():
		var was_mounted := not e.mount.is_empty()
		var casts_now := 0
		while b.can_cast(e) and b.result == "" and e.alive and casts_now < 12:
			casts_now += 1
			if not _try_cast(b, e):
				break
			if not was_mounted and e.kind == Entity.WIZARD:
				if e.mount.is_empty():
					_try_mount(b, e)         # a steed that was just called up
				if not e.mount.is_empty():
					was_mounted = true
					if wiz2 and e.moves_left > 0 and e.alive and b.result == "":
						_wizard_step(b, e, _hostiles(b, e))     # new legs, new position
	if wiz2:
		# a wizard stays where it stood: hit whatever is in reach, never wade in
		hostiles = _hostiles(b, e)
		var best: Entity = null
		var bs := -999.0
		for t in hostiles:
			if e.alive and e.attacks_left > 0 and b.can_attack(e, t):
				var sc := _target_score(b, e, t)
				if sc > bs:
					bs = sc
					best = t
		if best != null:
			b.attack(e, best)
		return
	var backline := _v(e) >= 3 and e.has_ab("summoner") and not e.has_ab("stationary")
	if backline:
		_hang_back(b, e, hostiles)
		if not e.alive or b.result != "":
			return
	var guard := 0
	while e.alive and e.attacks_left > 0 and b.result == "" and guard < 4:
		guard += 1
		hostiles = _hostiles(b, e)
		if hostiles.is_empty():
			return
		if backline:
			# a summoner only hits what is already in reach; its minions do the walking
			var tgt: Entity = null
			var ts := -999.0
			for t in hostiles:
				if b.can_attack(e, t):
					var sc2 := _target_score(b, e, t)
					if sc2 > ts:
						ts = sc2
						tgt = t
			if tgt == null:
				break
			b.attack(e, tgt)
			continue
		if not _act_once(b, e, hostiles):
			break
	# nothing to hit: still close the distance
	if e.alive and e.moves_left > 0 and not e.has_ab("stationary") and b.result == "":
		hostiles = _hostiles(b, e)
		if not hostiles.is_empty():
			if backline:
				var nd2 := 99
				for h in hostiles:
					nd2 = mini(nd2, Board.cheb(e.pos, h.pos))
				if nd2 <= 6:
					return          # close enough: stay behind the minions
			_approach(b, e, hostiles)

static func _hostiles(b: Battle, e: Entity) -> Array:
	var out: Array = []
	var rogue := e.has_st("rampage") or e.has_st("maddened")
	for u in b.board.units():
		if not u.alive or u == e:
			continue
		# rampagers share a grudge against everyone else, not against each other
		if e.has_st("rampage") and u.has_st("rampage") and not e.has_st("maddened"):
			continue
		if u.has_st("gravescent") and e.has_ab("undead") and not rogue:
			continue
		if u.team != e.team or rogue or u.has_st("rampage"):
			if u.has_st("overlooked") and Board.cheb(u.pos, e.pos) > 1 and u.team != e.team:
				continue
			if e.has_st("forgetful") and Board.cheb(u.pos, e.pos) > 2:
				continue
			out.append(u)
	if e.has_st("goaded"):
		var gu: int = int(e.props.get("goad_uid", -1))
		for u in out:
			if u.uid == gu:
				return [u]
	return out

static func _nearest(e: Entity, list: Array) -> Entity:
	var best: Entity = null
	var bd := 999
	for u in list:
		var d := Board.cheb(e.pos, u.pos)
		if d < bd:
			bd = d
			best = u
	return best

static func _target_score(b: Battle, e: Entity, t: Entity) -> float:
	var s := 0.0
	var dmg := maxi(e.dmg, 1)
	if t.hp <= dmg:
		s += 5.0
	s += 3.0 / float(maxi(t.hp, 1))
	if t.kind == Entity.WIZARD:
		s += 3.0
	if _v(e) >= 3 and t.has_ab("summoner"):
		s += 2.5
	if t.props.get("vip", false):
		s += 3.5
	if t.has_ab("phantom") and t.team != e.team:
		s += 6.0 if not e.has_st("truesight") else -9.0
	if t.has_st("shielded") or t.has_st("mirror"):
		s -= 2.0
	s -= Board.cheb(e.pos, t.pos) * 0.1
	return s

## Attack if something is in reach (moving first if needed). Returns true if it did something.
static func _act_once(b: Battle, e: Entity, hostiles: Array) -> bool:
	# 0. shooters back away from anything that is about to hit them, then shoot
	if _v(e) >= 3 and _is_shooter(e) and e.moves_left > 0 and not e.has_ab("stationary") and not e.has_st("rooted"):
		var cur_min := 99
		for h in hostiles:
			cur_min = mini(cur_min, Board.cheb(e.pos, h.pos))
		if cur_min <= 2:
			var kprev := {}
			var kreach := b.board.reach(e, e.moves_left, kprev, true)
			var ktile := Vector2i(-1, -1)
			var kt: Entity = null
			var ksc := -999.0
			for p in kreach:
				if p == e.pos:
					continue
				var mind := 99
				for h in hostiles:
					mind = mini(mind, Board.cheb(p, h.pos))
				if mind < 3 or mind <= cur_min:
					continue
				for t in hostiles:
					if _hit_kind_from(b, e, p, t) == "ranged":
						var ksc2 := _target_score(b, e, t) + 0.3 * float(mind) - 0.04 * float(kreach[p])
						if ksc2 > ksc:
							ksc = ksc2
							ktile = p
							kt = t
			if kt != null:
				b.walk(e, b.board.path_from(kprev, e.pos, ktile))
				if e.alive and kt.alive and b.can_attack(e, kt):
					return b.attack(e, kt)
				return false
	# 1. attack from where we stand
	var best: Entity = null
	var bs := -999.0
	for t in hostiles:
		if b.can_attack(e, t):
			var sc := _target_score(b, e, t)
			if sc > bs:
				bs = sc
				best = t
	if best != null:
		return b.attack(e, best)
	# 2. move so that an attack becomes possible
	if e.moves_left > 0 and not e.has_ab("stationary") and not e.has_st("rooted"):
		var prev := {}
		var reach := b.board.reach(e, e.moves_left, prev, true)
		var best_tile := Vector2i(-1, -1)
		var best_t: Entity = null
		var best_sc := -999.0
		for p in reach:
			if p == e.pos:
				continue
			for t in hostiles:
				var kind := _hit_kind_from(b, e, p, t)
				if kind == "":
					continue
				var sc := _target_score(b, e, t)
				if kind == "ranged":
					# ranged units like distance
					sc += 0.35 * Board.cheb(p, t.pos)
				else:
					sc -= 0.05 * reach[p]
				if sc > best_sc:
					best_sc = sc
					best_tile = p
					best_t = t
		if best_t != null:
			var path := b.board.path_from(prev, e.pos, best_tile)
			b.walk(e, path)
			if e.alive and best_t.alive and b.can_attack(e, best_t):
				return b.attack(e, best_t)
			return false
	return false

## The escorted pilgrim: walks for the exit while the wizard is close, steering clear of foes, and never fights.
static func _vip_step(b: Battle, e: Entity) -> void:
	if e.moves_left <= 0 or e.has_st("rooted") or b.exit_pos.x < 0:
		return
	if Board.cheb(e.pos, b.player.pos) > 5:
		return
	var field := _dist_field(b, e, [b.exit_pos])
	if not field.has(e.pos):
		field = _dist_field(b, e, [b.exit_pos], true)    # no safe road: take the risky one rather than stand still
	var prev := {}
	var reach := b.board.reach(e, e.moves_left, prev, true)
	var foes := _hostiles(b, e)
	var best := e.pos
	var best_s := -999.0
	for p in reach:
		var sc := -float(field.get(p, 60))
		for h in foes:
			if h.is_unit():
				var d := Board.cheb(p, h.pos)
				if d <= 1:
					sc -= 4.0
				elif d <= 2:
					sc -= 1.5
				# a sleeping guard wakes when the pilgrim wanders into its watch: let the wizard deal with it first
				if h.dormant and d <= int(h.aggro) + 1 and b.round_no < 12:
					sc -= 3.0
				elif not h.dormant and d <= 4:
					sc -= 0.8
		if p == e.pos:
			sc += 0.2
		if sc > best_s:
			best_s = sc
			best = p
	if best != e.pos:
		b.walk(e, b.board.path_from(prev, e.pos, best))

## Summoners keep their minions between themselves and the foe: step away from anything close, toward friends.
static func _hang_back(b: Battle, e: Entity, hostiles: Array) -> void:
	if e.moves_left <= 0 or e.has_st("rooted"):
		return
	var cur_min := 99
	for h in hostiles:
		cur_min = mini(cur_min, Board.cheb(e.pos, h.pos))
	if cur_min > 4:
		return
	var prev := {}
	var reach := b.board.reach(e, e.moves_left, prev, true)
	var best := e.pos
	var best_sc := -999.0
	for p in reach:
		var mind := 99
		for h in hostiles:
			mind = mini(mind, Board.cheb(p, h.pos))
		var friends := 0
		for u in b.board.units():
			if u.alive and u != e and u.team == e.team and Board.cheb(u.pos, p) <= 2:
				friends += 1
		var sc := float(mini(mind, 5)) + 0.5 * float(mini(friends, 3)) - 0.1 * float(reach[p])
		if b.board.is_dangerous(e, p):
			sc -= 3.0
		if p == e.pos:
			sc += 0.5
		if sc > best_sc:
			best_sc = sc
			best = p
	if best != e.pos:
		b.walk(e, b.board.path_from(prev, e.pos, best))

## A unit whose ranged attack is at least as good as its melee one.
static func _is_shooter(e: Entity) -> bool:
	return e.ranged.size() >= 3 and int(e.ranged[1]) >= e.dmg and not e.has_ab("reach")

static func _hit_kind_from(b: Battle, e: Entity, p: Vector2i, t: Entity) -> String:
	if e.has_st("feared") or e.has_st("nauseous") or e.has_st("peacevow"):
		return ""
	var dist := Board.cheb(p, t.pos)
	if e.has_st("netted") and dist > 1:
		return ""
	var reach := 2 if e.has_ab("reach") else 1
	if dist <= reach:
		if dist == 2 and not b.board.los(p, t.pos, e.team):
			pass
		else:
			return "melee"
	if e.ranged.size() >= 3:
		var r: int = e.ranged[0]
		if e.has_st("blind"):
			r = 1
		if b.weather == "gale":
			r = maxi(1, r - 2)
		if dist <= r and b.board.los(p, t.pos, e.team) and SpellEngine.is_targetable(e, t):
			return "ranged"
	return ""

## The book thief: runs to the square farthest from every hostile; fights back only when cornered.
static func _flee(b: Battle, e: Entity, hostiles: Array) -> void:
	if e.moves_left > 0 and not e.has_st("rooted") and not e.has_ab("stationary"):
		var goals: Array = []
		for t in hostiles:
			goals.append(t.pos)
		var field := _dist_field(b, e, goals)
		var prev := {}
		var reach := b.board.reach(e, e.moves_left, prev, true)
		var best := e.pos
		var bd: int = field.get(e.pos, 999)
		for p in reach:
			var d: int = field.get(p, 999)
			if d > bd or (d == bd and p != e.pos and b.rng.randf() < 0.3):
				bd = d
				best = p
		if best != e.pos:
			b.walk(e, b.board.path_from(prev, e.pos, best))
	var guard := 0
	while e.alive and e.attacks_left > 0 and b.result == "" and guard < 2:
		guard += 1
		var target: Entity = null
		for t in _hostiles(b, e):
			if b.can_attack(e, t):
				target = t
				break
		if target == null:
			break
		b.attack(e, target)

static func _approach(b: Battle, e: Entity, hostiles: Array) -> void:
	if e.has_st("rooted"):
		return
	var goals: Array = []
	for t in hostiles:
		goals.append(t.pos)
	var field := _dist_field(b, e, goals)
	if not field.has(e.pos) and _v(e) >= 2:
		# no way through to anyone: a locked iron door between us and them means find the lever
		var lv := b.lever_pos()
		if lv.x >= 0:
			field = _dist_field(b, e, [lv])
	# bait (Fool's Hoard, Siren Beacon): foes within a short walk head for it instead of for you
	var lures: Array = []
	for o in b.board.ents:
		if o.alive and o.kind == Entity.OBJECT and o.odef().get("lure", false) and o.props.get("owner_team", -1) != e.team:
			lures.append(o.pos)
	if not lures.is_empty():
		var lf := _dist_field(b, e, lures)
		if lf.get(e.pos, 999) <= 9:
			field = lf
	var prev := {}
	var reach := b.board.reach(e, e.moves_left, prev, true)
	var cur_d: int = field.get(e.pos, 999)
	var best := e.pos
	var bd := cur_d
	var threats := _threat_types(hostiles)
	var bh := _tile_hazard(b, e, e.pos, threats)
	for p in reach:
		var d: int = field.get(p, 999)
		var hz := _tile_hazard(b, e, p, threats) if d <= bd else 0.0
		# never step onto a hostile; keep one tile away unless adjacent attack
		if d < bd or (d == bd and p != e.pos and (hz < bh or (hz == bh and b.rng.randf() < 0.3))):
			bd = d
			best = p
			bh = hz
	if best != e.pos and bd < cur_d:
		b.walk(e, b.board.path_from(prev, e.pos, best))

static func _dist_field(b: Battle, e: Entity, goals: Array, risk: bool = false, solid: bool = false) -> Dictionary:
	var dist := {}
	var q: Array = []
	for g in goals:
		dist[g] = 0
		q.append(g)
	var head := 0
	while head < q.size():
		var cur: Vector2i = q[head]
		head += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if dx == 0 and dy == 0:
					continue
				var n := cur + Vector2i(dx, dy)
				if dist.has(n) or not b.board.inb(n):
					continue
				if not b.board.terrain_walkable(e, n) or (not risk and b.board.is_dangerous(e, n)):
					continue
				if solid:
					var occ: Entity = b.board.unit_at(n)
					if occ != null and occ.alive and occ.team != e.team and not e.flies() and not e.phases():
						continue    # a body in the way: they have to fight through it
				dist[n] = dist[cur] + 1
				q.append(n)
	return dist

# ================================================================== v2 helpers
static func _no_effect(en: Entity, dt: String) -> bool:
	if dt == "holy" and not (en.has_ab("undead") or en.has_ab("fiend") or en.has_ab("vul:holy")):
		return true
	if en.has_ab("undead") and dt in ["poison", "necro"]:
		return true
	if en.has_ab("construct") and dt in ["poison", "psychic"]:
		return true
	return false

static func _foe_power(en: Entity) -> float:
	var p := float(en.dmg)
	if en.ranged.size() >= 2:
		p = maxf(p, float(en.ranged[1]))
	return p

## How much a control effect is worth on this foe: dangerous foes matter, foes already out of action do not.
static func _control_scale(en: Entity) -> float:
	for s_ in ["stunned", "asleep", "frozen", "petrified", "feared", "charmed", "paralyzed"]:
		if en.has_st(s_):
			return 0.15
	if en.has_ab("stationary") and en.ranged.size() < 3:
		return 0.2
	return clampf(0.45 + 0.17 * _foe_power(en), 0.45, 2.0)

## How much a defensive or buffing effect is worth to this creature right now: nothing if no enemy is near.
static func _need_scale(b: Battle, en: Entity) -> float:
	var near := 0
	for u in b.board.units():
		if u.alive and u.team != en.team and u.is_unit() and Board.cheb(u.pos, en.pos) <= 7:
			near += 1
	return clampf(0.2 + 0.3 * float(near), 0.2, 1.0)

static func _summon_scale(f: Dictionary) -> float:
	var m := 1.0
	if f.get("rogue", false):
		m *= 0.3
	if int(f.get("timed", 0)) > 0:
		m *= 0.6
	return m

## A loose summon attacks whatever is nearest, so it is only worth releasing among the enemy and well away from us.
static func _rogue_place(b: Battle, caster: Entity, target: Vector2i, f: Dictionary) -> float:
	if not f.get("rogue", false):
		return 1.0
	var friends := 0
	var foes := 0
	for u in b.board.units():
		if not u.alive or not u.is_unit():
			continue
		var d := Board.cheb(u.pos, target)
		if u.team == caster.team and d <= 3:
			friends += 1
		elif u.team != caster.team and d <= 4:
			foes += 1
	var m := maxf(0.05, 1.0 - 0.35 * float(friends)) * (1.0 + 0.4 * minf(float(foes), 3.0))
	if Board.cheb(caster.pos, target) < 5:
		m *= 0.2
	return m


## What an object is worth: its periodic and on-touch effects judged for each side, summed over the creatures it will reach.
static func _obj_fx_value(fxl: Array, rogue_ok: bool = true) -> Dictionary:
	var foe := 0.0
	var ally := 0.0
	var harm_ally := 0.0
	for ox in fxl:
		var sd: String = ox.get("side", "")
		match ox.k:
			"dmg", "drain":
				var n := float(ox.get("n", 1))
				if sd != "ally":
					foe += n * 1.0
				if sd != "foe":
					harm_ally += n * 1.0
			"heal":
				if sd != "foe":
					ally += float(ox.get("n", 1)) * 0.8
			"st":
				var bad: bool = DB.STATUS[ox.s].get("bad", false)
				var v: float = STATUS_VALUE.get(ox.s, MORE_VALUE.get(ox.s, 2.4 if bad else 1.9))
				if bad:
					if sd != "ally":
						foe += v * 0.7
					if sd != "foe":
						harm_ally += v * 0.7
				elif sd != "foe":
					ally += v * 0.5
			"summon", "summon_tier", "summon_pool":
				foe += 2.0 if rogue_ok else 0.5
			"push", "yank":
				foe += 0.5
			"kill":
				foe += 3.0
				harm_ally += 3.0
			_:
				foe += 0.5
				harm_ally += 0.3 if sd != "foe" else 0.0
	return {"foe": foe, "ally": ally, "harm_ally": harm_ally}

static func _score_obj(b: Battle, caster: Entity, f: Dictionary, ents: Array, v2: bool, target: Vector2i) -> float:
	var od: Dictionary = DB.objs[f.o]
	var fxs: Array = []
	for key in ["tick", "on_enter", "pulse", "cycle", "on_spawn"]:
		if od.has(key) and od[key].has("fx"):
			fxs.append_array(od[key].fx)
	var life: int = int(f.get("t", -2)) if int(f.get("t", -2)) != -2 else int(od.get("life", 4))
	var turns := float(clampi(life if life > 0 else 4, 1, 6))
	var any_hostile := false
	var total := 0.0
	if not v2:
		var harm_foe_v1 := 0.0
		var help_ally_v1 := 0.0
		var harm_ally_v1 := 0.0
		for ox in fxs:
			var good1: bool = ox.k == "heal" or (ox.k == "st" and not DB.STATUS[ox.s].get("bad", false))
			var sd1: String = ox.get("side", "")
			if good1:
				if sd1 != "foe":
					help_ally_v1 = 1.0
			else:
				if sd1 != "ally":
					harm_foe_v1 = 1.0
				if sd1 != "foe":
					harm_ally_v1 = 1.0
		for en in ents:
			if not en.is_unit():
				continue
			if en.team != caster.team:
				any_hostile = true
				total += 1.8 * harm_foe_v1 if not fxs.is_empty() else 0.3
			else:
				total += 0.8 * help_ally_v1 - 1.6 * harm_ally_v1
		return total + (0.2 if not any_hostile else 0.0)
	# periodic effects hit everything inside the object's own radius; on-touch effects catch what walks into it
	var tick_fx: Array = []
	var touch_fx: Array = []
	var r := 0
	for key in ["tick", "pulse", "cycle", "on_spawn"]:
		if od.has(key) and od[key].has("fx"):
			tick_fx.append_array(od[key].fx)
			r = maxi(r, int(od[key].get("r", 0)))
	if od.has("on_enter") and od.on_enter.has("fx"):
		touch_fx.append_array(od.on_enter.fx)
	var cyc: Dictionary = od.get("cycle", {})
	var per: float = float(maxi(1, int(cyc.get("period", 1)))) if not cyc.is_empty() else 1.0
	var reps := maxf(1.0, minf(turns, 3.0) / per)
	var vt := _obj_fx_value(tick_fx, true)
	var vo := _obj_fx_value(touch_fx, true)
	var in_reach: Array = ents
	if r > 0:
		in_reach = []
		for u in b.board.units():
			if u.alive and u.is_unit() and Board.cheb(u.pos, target) <= r:
				in_reach.append(u)
	for en in in_reach:
		if not en.is_unit():
			continue
		if en.team != caster.team:
			any_hostile = true
			total += vt.foe * reps * _control_scale(en) * 0.9
		else:
			total += (vt.ally * reps - vt.harm_ally * reps * 1.4) * _need_scale(b, en) * 0.8
	if not touch_fx.is_empty():
		for u in b.board.units():
			if not u.alive or not u.is_unit():
				continue
			var d := Board.cheb(u.pos, target)
			if u.team != caster.team:
				if d <= 4:
					any_hostile = true
					total += vo.foe * (0.55 if d <= 2 else 0.3) * _control_scale(u) * (1.5 if od.has("roam") else 1.0)
			elif d <= 2:
				total -= vo.harm_ally * 0.3
	if od.has("roam") and od.roam.get("mode", "") == "seek":
		for u in b.board.units():          # a hunting object also finds foes further off
			if u.alive and u.is_unit() and u.team != caster.team and Board.cheb(u.pos, target) <= 6:
				total += (vo.foe + vt.foe) * 0.4
	if od.get("bm", false):
		# a wall earns its keep when foes are closing in and it stands between us and them
		var near_foes := 0
		var nearest := 99
		for u in b.board.units():
			if u.alive and u.is_unit() and u.team != caster.team:
				var dd := Board.cheb(u.pos, caster.pos)
				nearest = mini(nearest, dd)
				if dd <= 5:
					near_foes += 1
		if near_foes > 0 and Board.cheb(target, caster.pos) <= 3 and Board.cheb(target, caster.pos) < nearest:
			total += 0.9 + 0.35 * float(mini(near_foes, 3))
	if not any_hostile:
		total += 0.2
	return minf(total, 12.0)

static func _dmg_estimate(b: Battle, caster: Entity, f: Dictionary) -> float:
	match f.k:
		"opening":
			return float(f.n) * 1.5
		"dmg_allies":
			var a := 0
			for u in b.board.units_of(caster.team):
				if u.alive and u.kind == Entity.CREATURE and u != caster:
					a += 1
			return 1.0 + minf(float(a), float(f.cap))
		"dmg_clutter":
			return 1.0 + float(mini(int(f.cap), 2))
		"dmg_jump":
			return float(f.base) + 1.0
		"toss":
			return float(f.impact) * 0.8
		"lunge":
			return float(f.n)
		"seekers":
			return 3.0
		"nova":
			return float(f.n) * 0.6
		"kindred", "dmg_if_death", "echo_dmg", "detonate":
			return 2.5
		"dmg_per_status", "dmg_per_buff", "cascade", "engaged", "overflow":
			return float(f.get("n", f.get("per", 2))) + 1.0
		"nonlethal":
			return float(f.n)
	return 2.0

## A wizard's own safety: where could foes reach it next turn?
static func _danger_at(b: Battle, p: Vector2i, hostiles: Array, fields: Dictionary) -> float:
	var d := 0.0
	for h in hostiles:
		if not h.alive or h.dormant or not h.is_unit():
			continue
		if h.has_st("stunned") or h.has_st("asleep") or h.has_st("frozen") or h.has_st("petrified") or h.has_st("feared"):
			continue
		var power := _foe_power(h) * (0.25 if h.props.get("carrier", false) else 1.0)
		var mv: int = 0 if (h.has_ab("stationary") or h.has_st("rooted")) else h.move
		var fld: Dictionary = fields.get(h.uid, {})
		var wd: int = int(fld.get(p, 999))
		var reach := 2 if h.has_ab("reach") else 1
		if wd <= mv + reach:
			d += power + 1.0
		elif h.ranged.size() >= 3 and Board.cheb(p, h.pos) <= int(h.ranged[0]) + mv:
			d += float(h.ranged[1]) + 0.5
	return d

static func _wizard_step(b: Battle, e: Entity, hostiles: Array) -> void:
	var fields := {}
	var near: Array = []
	for h in hostiles:
		if h.alive and h.is_unit() and Board.cheb(h.pos, e.pos) <= 12:
			near.append(h)
			fields[h.uid] = _dist_field(b, h, [h.pos], false, screen_aware)
	var threats := _threat_types(near)
	var everyone: Array = []
	for h in hostiles:
		if h.alive and h.is_unit():
			everyone.append(h)
	if everyone.is_empty() and not _bot_has_goal(b, e):
		return     # (a trap mission starts with no foes: the bot still has to go and fetch the book)
	# the player's wizard also has a mission: fetch the book, then get out
	var goal := Vector2i(-1, -1)
	if e == b.player and b.objective.get("type") == "retrieve" and not bot_ignores_book:
		if not b.book_taken and not b.has_mod("carrier"):
			goal = b.book_pos
		elif b.has_mod("escape"):
			goal = b.exit_pos
	if e == b.player:
		match b.objective.get("type", ""):
			"hold":
				if b.hold_pos.x >= 0:
					goal = b.hold_pos
			"escort":
				var vv: Entity = b.vip_ent()
				if vv != null and vv.alive:
					goal = b.exit_pos if Board.cheb(vv.pos, e.pos) <= 3 else vv.pos
			"assassinate":
				if b.round_no >= 4:
					for t2 in b.board.ents:
						if t2.alive and t2.uid == b.target_uid:
							goal = t2.pos
	var aggr: bool = e.spells.is_empty() or b.round_no >= 6
	if e == b.player and b.objective.get("type") == "survive" and survive_kite:
		aggr = false    # the clock is the win condition: never charge in, keep away and keep casting
	var gfield := {}
	if goal.x >= 0:
		gfield = _dist_field(b, e, [goal], b.round_no >= 12)
	var prev := {}
	var reach := b.board.reach(e, e.moves_left, prev, b.round_no < 12)
	var best := e.pos
	var best_s := -999.0
	# touch and short-range spells: a wizard has to stand where they can be cast, so judge each tile by what it could cast from there
	var shorts: Array = []
	if not aggr and b.can_cast(e):
		for sid in e.spells:
			var ssp: Dictionary = DB.spells[sid]
			if ssp.rng >= 0 and ssp.rng <= 3 and ssp.tgt != "self" and not shorts.has(sid):
				shorts.append(sid)
	for p in reach:
		var danger := _danger_at(b, p, near, fields)
		var nd := 99
		for h in everyone:
			nd = mini(nd, Board.cheb(p, h.pos))
		var sc := -danger * 2.2 - absf(float(nd) - 4.0) * 0.35 - _tile_hazard(b, e, p, threats)
		if aggr:
			# out of spells, or the fight has stalled: go and finish it
			sc = -danger * 0.3 - float(nd) * 0.8
		# stay in sight of a target: a wizard that hides where nothing can be hit wastes its turn
		var seen := false
		for h in near:
			if Board.cheb(p, h.pos) <= 6 and b.board.los(p, h.pos, e.team):
				seen = true
				break
		if goal.x >= 0:
			sc += absf(float(nd) - 4.0) * 0.35 * 0.6 - 0.45 * float(gfield.get(p, 40))
		elif not seen:
			sc -= 1.2
		if not shorts.is_empty() and nd <= 4:
			var keep := e.pos
			e.pos = p
			var bs_short := 0.0
			for sid in shorts:
				var ssp2: Dictionary = DB.spells[sid]
				for t in SpellEngine.valid_targets(b, e, ssp2):
					bs_short = maxf(bs_short, score_spell(b, e, ssp2, t))
			e.pos = keep
			sc += minf(bs_short, 8.0) * 0.45
		if p == e.pos:
			sc += 0.25
		else:
			sc -= 0.03 * float(reach[p])
		if sc > best_s:
			best_s = sc
			best = p
	if dbg:
		print("STEP from ", e.pos, " best ", best, " score ", best_s, " aggr ", aggr, " goal ", goal, " reach ", reach.size(), " every ", everyone.size(), " moves ", e.moves_left)
	if best != e.pos:
		b.walk(e, b.board.path_from(prev, e.pos, best))

## Spells are single-use and a wizard casts once a turn, so summons and big plays belong early.
static func _timing_bonus(b: Battle, caster: Entity, sp: Dictionary) -> float:
	var bonus := 0.0
	var early: bool = b.round_no <= 3
	for f in sp.fx:
		if f.k in ["summon", "summon_tier"] and early and not f.get("rogue", false):
			bonus += 1.5
			break
	# survive: the clock is the win, so bodies and walls between the wizard and the foes are worth more than damage, and worth most early
	if survive_stall and caster == b.player and b.objective.get("type") == "survive":
		for f in sp.fx:
			if f.k in ["summon", "summon_tier"] and not f.get("rogue", false):
				bonus += 1.5 if b.round_no <= 5 else 0.7
				break
			if f.k == "obj" and DB.objs.has(str(f.get("o", ""))) and DB.objs[str(f.o)].get("bm", false):
				bonus += 1.0
				break
	return bonus

# ================================================================== casting
static func _try_cast(b: Battle, e: Entity) -> bool:
	var best_id := ""
	var best_t := Vector2i.ZERO
	var best_s := 1.4
	if _v(e) >= 2:
		# a spell is single-use, so an unused one is wasted: the longer the fight goes, the lower the bar
		best_s = maxf(0.5, 1.4 - 0.12 * float(maxi(0, b.round_no - 3)))
	var seen := {}
	for sid in e.spells:
		if seen.has(sid):
			continue
		seen[sid] = true
		var sp: Dictionary = DB.spells[sid]
		for t in SpellEngine.valid_targets(b, e, sp):
			var s := score_spell(b, e, sp, t) + b.rng.randf() * (0.3 if _v(e) >= 2 else 0.6)
			if s > best_s:
				best_s = s
				best_id = sid
				best_t = t
	if best_id == "":
		return false
	return b.cast_spell(e, best_id, best_t)

static func score_spell(b: Battle, caster: Entity, sp: Dictionary, target: Vector2i) -> float:
	var tiles := SpellEngine.tiles_for(b, caster, sp, target)
	var total := _score_list(b, caster, sp.fx, tiles, target, sp)
	if caster.team == b.player.team and b.objective.get("type") == "escort":
		total -= _pilgrim_peril(b, sp, tiles)
	if _v(caster) >= 2 and sp.get("lvl", 1) >= 1:
		total += _timing_bonus(b, caster, sp)
		if mission_aware and caster.team == b.player.team:
			total += _mission_bonus(b, caster, sp, tiles)
	return total

static var survive_stall := true    # survive missions: summons and blockers score extra
static var survive_kite := true
## Escort: a spell that burns or damages the square the pilgrim stands in is a disaster, and lingering flames next to it follow it round.
static func _pilgrim_peril(b: Battle, sp: Dictionary, tiles: Array) -> float:
	var vip: Entity = b.vip_ent()
	if vip == null or not vip.alive:
		return 0.0
	var harm := false
	var lingers := false
	for f in sp.fx:
		if f.k in ["dmg", "burn"] or (f.k == "st" and f.get("s", "") in ["burning", "poisoned", "bleeding"]):
			harm = true
		if f.k == "obj" and f.get("o", "") in ["fire", "flames", "lava", "acid", "poison_cloud", "gas", "stink", "bonfire"]:
			harm = true
			lingers = true
	if not harm:
		return 0.0
	if vip.pos in tiles:
		return 12.0
	if lingers:
		for t in tiles:
			if Board.cheb(t, vip.pos) <= 2:
				return 5.0
	return 0.0

static var mission_aware := false # the player's side values stalling, guarding and holding by mission (tests switch it off)
const STALL_ST := ["slowed", "rooted", "stunned", "frozen", "petrified", "asleep", "feared", "confused", "charmed", "blind", "deferred", "lured", "entangled", "held"]
const GUARD_ST := ["shielded", "mirror", "stoneskin", "warded", "regen", "blessed", "deathward", "fireshield", "invisible", "hasted"]

## What a spell is worth to the mission on top of its fight value.  Survive: stall the foes that are near the wizard and keep it healthy.
## Escort: guard the pilgrim and stall or kill whoever is closing on it.  Hold: keep foes away from the circle.
static func _mission_bonus(b: Battle, caster: Entity, sp: Dictionary, tiles: Array) -> float:
	var ot: String = str(b.objective.get("type", ""))
	if ot != "survive" and ot != "escort" and ot != "hold":
		return 0.0
	var goal: Vector2i = caster.pos
	var vip: Entity = null
	if ot == "escort":
		vip = b.vip_ent()
		if vip == null or not vip.alive:
			return 0.0
		goal = vip.pos
	elif ot == "hold":
		if b.hold_pos.x < 0:
			return 0.0
		goal = b.hold_pos
	if ot == "survive" and b.round_no >= int(b.objective.get("turns", 99)) - 1:
		return 0.0
	var foes: Array = []
	var guard: Array = []
	for en in SpellEngine.ents_on(b, tiles, false):
		if not en.alive or not en.is_unit():
			continue
		if en.team != caster.team:
			foes.append(en)
		elif en == vip or (ot == "survive" and en == caster):
			guard.append(en)
	var bonus := 0.0
	var fxl: Array = sp.fx
	for f in fxl:
		match f.k:
			"st":
				var bad: bool = DB.STATUS[f.s].get("bad", false)
				if bad and f.s in STALL_ST:
					for en in foes:
						if not en.has_st(f.s):
							bonus += 0.7 * _near_goal(en, goal) * _control_scale(en)
				elif not bad and f.s in GUARD_ST:
					for en in guard:
						if not en.has_st(f.s):
							bonus += 1.0 * (1.5 if en == vip else 1.0)
			"push", "tele", "yank":
				for en in foes:
					bonus += 0.6 * _near_goal(en, goal)
			"heal":
				for en in guard:
					bonus += 0.4 * float(mini(int(f.n), en.max_hp - en.hp)) * (1.3 if en == vip else 1.0)
			"dmg", "kill":
				for en in foes:
					bonus += 0.25 * _near_goal(en, goal) * (2.0 if (vip != null and Board.cheb(en.pos, goal) <= 2) else 1.0)
			"obj", "terr", "shape":
				# walls, doors and blockers: worth something when foes are bearing down on what we protect
				var close := 0
				for u in b.board.units():
					if u.alive and u.is_unit() and u.team != caster.team and Board.cheb(u.pos, goal) <= 5:
						close += 1
				if close > 0 and Board.cheb(goal, tiles[0] if not tiles.is_empty() else goal) <= 6:
					bonus += 0.4 * float(mini(close, 3))
	return clampf(bonus, 0.0, 3.5)

static func _near_goal(en: Entity, goal: Vector2i) -> float:
	var d := Board.cheb(en.pos, goal)
	return 1.0 if d <= 3 else (0.6 if d <= 6 else 0.2)

static func _score_list(b: Battle, caster: Entity, fxl: Array, tiles: Array, target: Vector2i, sp: Dictionary) -> float:
	var v2 := _v(caster) >= 2
	var ctx := {"caster": caster, "team": caster.team}
	var total := 0.0
	for f in fxl:
		var ents := SpellEngine.ents_on(b, tiles, f.k == "dmg" or f.k == "drain")
		var hit: Array = []
		for en in ents:
			if SpellEngine.passes_side(f, en, ctx):
				hit.append(en)
		match f.k:
			"dmg", "drain":
				for en in hit:
					var amount := float(minf(f.n, maxf(en.hp, 1)))
					var kill_bonus := 3.0 if f.n >= en.hp else 0.0
					var wiz := 1.5 if en.kind == Entity.WIZARD else 0.0
					var v := amount + kill_bonus + wiz
					if en.kind == Entity.OBJECT:
						v = 0.2
					elif en.has_ab("imm:" + f.t):
						v = 0.0
					elif v2 and _no_effect(en, f.t):
						v = 0.0
					elif v2 and en.has_ab("res:" + f.t):
						v = maxf(0.0, v - 1.0)
					elif v2 and en.has_ab("vul:" + f.t):
						v += 1.0
					if v2 and wx_aware and v > 0.0:
						v += _ground_bonus(b, caster, en, f)
					if en.team == caster.team:
						total -= v * (4.0 if en.props.get("vip", false) else 1.4)    # the pilgrim must not be hurt: losing it loses the mission
					else:
						total += v
			"kill":
				for en in hit:
					if not en.is_unit() or en.has_ab("boss"):
						continue
					if en.team == caster.team:
						total -= 30.0 if en.props.get("vip", false) else 8.0
					else:
						total += 5.0 + en.hp
			"st":
				var bad: bool = DB.STATUS[f.s].get("bad", false)
				var val: float = STATUS_VALUE.get(f.s, MORE_VALUE.get(f.s, (2.4 if bad else 1.9) if v2 else 1.0))
				for en in hit:
					if not en.is_unit() or en.has_st(f.s):
						continue
					if bad:
						if en.team == caster.team:
							total += -val * 1.2
						else:
							var vv := val
							if v2:
								vv *= _control_scale(en)
							total += vv
							if f.s == "silenced" and en.kind != Entity.WIZARD:
								total -= vv
					else:
						if en.team == caster.team:
							var bv := val * (1.0 if en == caster else 0.7)
							if v2:
								bv *= _need_scale(b, en)
							total += bv
						else:
							total -= val
			"heal":
				for en in hit:
					if not en.is_unit():
						continue
					var missing: int = en.max_hp - en.hp
					if en.team == caster.team:
						total += minf(float(missing), float(f.n)) * 1.8
					else:
						total -= minf(float(missing), float(f.n)) * 1.5
			"summon":
				var md: Dictionary = DB.monsters[f.m]
				var spots := b.board.free_near(target, 3)
				var cnt := mini(f.c, spots.size())
				var sv: float = cnt * (md.hp * 0.9 + md.dmg * 2.0 + (1.5 if md.has("rg") else 0.0))
				if v2:
					sv *= _summon_scale(f) * _rogue_place(b, caster, target, f)
					if mount_aware and caster.kind == Entity.WIZARD and caster.mount.is_empty() and md.ab.has("mount"):
						sv += 0.5 * _steed_value(b, caster, int(md.mv), md.ab.has("fly"), int(md.hp))   # a wizard will climb on it
				total += sv
			"summon_tier":
				if v2:
					var spots2 := b.board.free_near(target, 3)
					var cnt2 := mini(int(f.c), spots2.size())
					var tr: int = int(f.tier)
					total += cnt2 * (3.0 + 4.0 * tr + 2.0 * (1.0 + tr)) * _summon_scale(f) * _rogue_place(b, caster, target, f)
				else:
					total += 0.3
			"self_st":
				if v2 and not caster.has_st(f.s):
					var bad2: bool = DB.STATUS[f.s].get("bad", false)
					var val2: float = STATUS_VALUE.get(f.s, MORE_VALUE.get(f.s, 1.9 if v2 else 1.2))
					total += (-val2 if bad2 else val2 * _need_scale(b, caster))
				else:
					total += 0.3
			"wield":
				if v2:
					total += 0.0 if caster.props.has("wielding") else 2.5 + 1.2 * float(maxi(f.get("dmg", 1), 0)) * _need_scale(b, caster)
				else:
					total += 0.3
			"shape":
				if v2:
					total += 2.5 * _need_scale(b, caster) if not f.get("other", false) and caster.form == "" else 0.8
				else:
					total += 0.3
			"by_tod":
				if v2:
					var tl: Array = f.get(b.tod, [])
					if tl.is_empty():
						tl = f.default
					if not tl.is_empty():
						total += _score_list(b, caster, tl, tiles, target, sp)
				else:
					total += 0.3
			"random":
				if v2 and not f.opts.is_empty():
					var acc := 0.0
					for opt in f.opts:
						acc += _score_list(b, caster, opt, tiles, target, sp)
					total += acc / float(f.opts.size())
				else:
					total += 0.3
			"opening", "knell", "dmg_allies", "dmg_clutter", "dmg_jump", "overflow", "nova", "cascade", "engaged", "dmg_per_status", \
			"dmg_per_buff", "nonlethal", "dmg_lost", "kindred", "dmg_if_death", "echo_dmg", "detonate", "lunge":
				if v2:
					var est := _dmg_estimate(b, caster, f)
					for en in hit:
						if not en.is_unit() or en.team == caster.team:
							continue
						var kv := minf(est, float(en.hp)) + (3.0 if est >= en.hp else 0.0) + (1.5 if en.kind == Entity.WIZARD else 0.0)
						if f.k == "knell" and en.hp <= int(f.hp):
							kv = 5.0 + en.hp
						total += kv
				else:
					total += 0.3
			"ally_strike":
				if v2:
					var n_al := 0
					for u in b.board.units_of(caster.team):
						if u.alive and u.kind == Entity.CREATURE and u != caster:
							n_al += 1
					total += float(f.n if f.n > 0 else 2) * minf(float(n_al), 1.0 if f.get("one", false) else 4.0) * 0.9
				else:
					total += 0.3
			"strip":
				if v2:
					for en in hit:
						if en.is_unit() and en.team != caster.team:
							for st_name in f.list:
								if en.has_st(st_name):
									total += 1.5
				else:
					total += 0.3
			"banish", "disarm", "drop_weapon", "steal_spell", "mimic":
				if v2 and f.k in ["banish", "steal_spell", "mimic"]:
					total += _score_special(b, caster, f, hit, tiles, target, sp)
				elif v2:
					for en in hit:
						if en.is_unit() and en.team != caster.team:
							total += 1.5 * _control_scale(en)
				else:
					total += 0.3
			"obj":
				total += _score_obj(b, caster, f, ents, v2, target)
			"push", "yank":
				if v2 and f.k == "yank":
					total += _score_special(b, caster, f, hit, tiles, target, sp)
				else:
					for en in hit:
						if en.is_unit():
							total += 0.8 if en.team != caster.team else -0.8
			"cleanse":
				for en in hit:
					if en.team == caster.team and en.is_unit():
						for s in en.status:
							if DB.STATUS[s].get("bad", false):
								total += 2.0
			"max_hp":
				for en in hit:
					if en.team == caster.team:
						total += 1.5
			"poly":
				for en in hit:
					if en.is_unit() and en.team != caster.team and en.hp >= 3:
						total += 1.5
			"clone", "steal", "set_hp", "lose_spells", "dispel", "tele":
				if v2 and f.k in ["set_hp", "lose_spells", "tele"]:
					total += _score_special(b, caster, f, hit, tiles, target, sp)
				else:
					for en in hit:
						if en.is_unit() and en.team != caster.team:
							total += 1.0
			"wild":
				total += 1.6
			"raise":
				if v2:
					var rad: int = int(f.get("rad", 0))
					var rv := 0.0
					var cnt_r := 0
					for cp in b.board.corpses.keys():
						if (rad > 0 and Board.cheb(cp, target) <= rad) or (rad == 0 and cp == target):
							if b.board.is_free(cp) and cnt_r < 4:
								cnt_r += 1
								var rm: Dictionary = DB.monsters.get(b.board.corpses[cp].back(), {})
								rv += 1.0 + 0.7 * float(rm.get("hp", 2)) + 1.2 * float(rm.get("dmg", 1))
					total += rv * (0.6 if int(f.get("timed", 0)) > 0 else 0.9)
				else:
					total += 0.2
			_:
				if v2:
					total += _score_special(b, caster, f, hit, tiles, target, sp)
				elif f.k in ["terr", "reveal", "ignite", "shatter", "wake", "blink", "swap", "shuffle", "extra_cast", "extra_move", "restore"]:
					total += 0.2
				else:
					total += 0.3
	return total

# ---- the long tail of odd effects: each judged by what it does for the caster's side right now ----

## How dangerous a tile is for the caster: foes close by, weighted by how hard they hit.
static func _threat_at(b: Battle, caster: Entity, p: Vector2i) -> float:
	var th := 0.0
	for u in b.board.units():
		if u.alive and u.is_unit() and u.team != caster.team:
			var d := Board.cheb(u.pos, p)
			if d <= 6:
				th += _foe_power(u) * (1.0 if d <= 1 else (0.7 if d <= 3 else 0.3))
	return th

## ---------------------------------------------------------------- weather and ground
static var _sp_types := {}

## The damage types a spell can deal (looking inside weather and ground branches).
static func _fx_types(fxl: Array, out: Dictionary) -> void:
	for f in fxl:
		if f.k == "dmg" or f.k == "drain":
			out[str(f.t)] = true
		elif f.k == "by_weather":
			for k in ["rain", "fog", "gale", "default"]:
				_fx_types(f.get(k, []), out)

static func _spell_types(sid: String) -> Dictionary:
	if not _sp_types.has(sid):
		var out := {}
		_fx_types(DB.spells[sid].get("fx", []), out)
		_sp_types[sid] = out
	return _sp_types[sid]

## What damage types the creatures hostile to `e` may still throw at it (unused spells only).
static func _threat_types(hostiles: Array) -> Dictionary:
	var out := {}
	for h in hostiles:
		if not h.alive or not h.is_unit() or h.dormant or h.has_st("silenced"):
			continue
		for sid in h.spells:
			if DB.spells.has(sid):
				for t in _spell_types(sid):
					out[t] = true
	return out

## Extra value (positive = good for the caster when it lands on a foe) of a damage effect because of the ground the target stands on:
## lightning arcing through a pool, cold freezing it, fire melting ice, lightning lighting dry ground.
static func _ground_bonus(b: Battle, caster: Entity, en: Entity, f: Dictionary) -> float:
	if not en.is_unit() or en.flies():
		return 0.0
	var td := b.board.tdef(en.pos)
	var mat := str(td.get("mat", ""))
	var t := str(f.t)
	var bonus := 0.0
	if t == "elec" and mat == "water":
		for u in b.water_pool_units(en.pos, en):
			bonus += 0.8 if u.team != caster.team else -1.2
	elif t == "cold" and mat == "water":
		bonus += 1.6
	elif t == "fire" and (mat == "ice" or mat == "snow"):
		bonus += 0.6
	elif t == "elec" and int(f.n) >= 2 and td.get("flam", false) and not td.get("block", false) and b.weather != "rain" and not en.has_st("soaked"):
		bonus += 1.4
	return bonus

## How good a weather is for the caster's side (clear = 0): shooters hate fog and gale, fire hates rain, lightning loves it.
static func _wx_value(b: Battle, caster: Entity, w: String) -> float:
	var mine := 0.0
	var theirs := 0.0
	for u in b.board.units():
		if not u.alive or not u.is_unit() or u.dormant:
			continue
		var shoot := 1.0 if (u.ranged.size() >= 3 and int(u.ranged[0]) >= 3) else 0.0
		var fire := 0.0
		var elec := 0.0
		for sid in u.spells:
			if DB.spells.has(sid):
				var ty := _spell_types(sid)
				fire += 1.0 if ty.has("fire") else 0.0
				elec += 1.0 if ty.has("elec") else 0.0
		var v := 0.0
		match w:
			"fog":
				v = -0.6 * shoot - 0.2 * minf(fire, 2.0)
			"gale":
				v = -0.7 * shoot
			"rain":
				v = 0.45 * minf(elec, 2.0) - 0.5 * minf(fire, 2.0)
		if u.team == caster.team:
			mine += v
		else:
			theirs += v
	return mine - theirs

## How uncomfortable a tile is to stand on, given what the other side could throw at whoever stands there.
const REGION_OBJS := ["crumbling_floor", "rising_tide", "lair_vent", "rift_tear"]

static var reinf_aware := true
static var screen_aware := false   # the wizard counts its own summons and allies as a wall when judging how soon foes can reach it

## Marked reinforcement squares land a wave at the end of next round: the player's side keeps out of reach of the arrival point.
static func _reinf_danger(b: Battle, e: Entity, p: Vector2i) -> float:
	if not reinf_aware or e.team != b.player.team or _v(e) < 2 or b.reinf.is_empty() or b.reinf.spots.is_empty():
		return 0.0
	var d := 99
	for sp in b.reinf.spots:
		d = mini(d, Board.cheb(p, sp))
	return 1.6 if d <= 2 else (0.8 if d <= 4 else 0.0)

static func _tile_hazard(b: Battle, e: Entity, p: Vector2i, threats: Dictionary) -> float:
	var rd := _reinf_danger(b, e, p)
	if rd > 0.0:
		return rd + _tile_hazard_core(b, e, p, threats)
	return _tile_hazard_core(b, e, p, threats)

static func _tile_hazard_core(b: Battle, e: Entity, p: Vector2i, threats: Dictionary) -> float:
	if e.flies() or _v(e) < 2 or not wx_aware:
		return 0.0
	var td := b.board.tdef(p)
	var mat := str(td.get("mat", ""))
	var h := 0.0
	if mat == "water":
		if threats.has("elec"):
			h += 1.0
		if threats.has("cold"):
			h += 0.6
	if (mat == "ice" or mat == "snow") and threats.has("fire"):
		h += 0.6
	if td.get("flam", false) and not td.get("block", false) and b.weather != "rain":
		if threats.has("fire"):
			h += 0.8
		elif threats.has("elec"):
			h += 0.5
	# region modifiers: ground about to give way, flood or run with lava, and a rift about to throw whoever stands near it
	for o in b.board.ents:
		if not o.alive or o.kind != Entity.OBJECT or not REGION_OBJS.has(o.def_id):
			continue
		var od: Dictionary = o.odef()
		if od.has("flow"):
			if str(od.flow.to) != "shallow" and Board.cheb(p, o.pos) <= 1 + int(o.props.get("flow_tiles", []).size() > 3):
				h += 0.7
			for ft in o.props.get("flow_tiles", []):
				if str(od.flow.to) != "shallow" and Board.cheb(p, ft.p) <= 1:
					h += 0.5
					break
		elif od.has("cycle") and Board.cheb(p, o.pos) <= int(od.cycle.r):
			h += 0.6 if o.timer >= int(od.cycle.period) - 2 else 0.25
	# a conveyor carries you at the end of the round: judge the tile it drops you on
	if td.has("belt") and not b.board.tdef(p + Vector2i(td.belt)).has("belt"):
		var dp: Vector2i = p + Vector2i(td.belt)
		if b.board.inb(dp) and not b.board.tdef(dp).get("block", false):
			h += 0.8 * _tile_hazard(b, e, dp, threats)
	# a gale drives fire: a flammable tile just downwind of a flame is about to burn
	if b.weather == "gale" and td.get("flam", false):
		for o in b.board.objects_at(p - b.wind):
			if o.odef().get("spread", false):
				h += 1.6
	return h

## Belt spells: carrying a foe away from us (or into harm) and our own riders toward the fight is good; the reverse is bad.
static func _belt_value(b: Battle, caster: Entity, f: Dictionary, tiles: Array, target: Vector2i) -> float:
	var mode := str(f.mode)
	if mode == "lay":
		var n := 0
		for u in b.board.units():
			if u.alive and u.is_unit() and u.team != caster.team and Board.cheb(u.pos, target) <= 3:
				n += 1
		return 0.4 + 0.4 * float(mini(n, 3)) if wx_aware and _v(caster) >= 2 else 0.4
	var gain := 0.0
	for t in tiles:
		var u: Entity = b.board.unit_at(t)
		var td: Dictionary = b.board.tdef(t)
		if u == null or not u.alive or not u.is_unit() or not td.has("belt") or u.flies():
			continue
		var dv: Vector2i = Vector2i(td.belt)
		if mode == "flip":
			dv = -dv
		elif mode == "jam":
			dv = Vector2i.ZERO
		var cur := float(Board.cheb(t, caster.pos))
		var nxt := float(Board.cheb(t + dv, caster.pos))
		var foe: bool = u.team != caster.team
		# what the belt does now (surge: once) versus what it would do afterwards
		var shift := nxt - cur if mode != "jam" else -(float(Board.cheb(t + Vector2i(td.belt), caster.pos)) - cur)
		var good := 0.0
		if mode == "jam":
			good = 0.8 if foe else -0.8
			# jamming stops a belt that was carrying a foe toward us; spare a belt carrying them away
			good += (0.5 if shift > 0 else -0.5) * (1.0 if foe else -1.0)
		else:
			good = 0.6 * shift
			if not foe:
				good = -good
			if foe and shift == 0:
				good = 0.0
		gain += good
	return clampf(gain, -2.0, 3.0) if wx_aware and _v(caster) >= 2 else clampf(gain, 0.0, 1.0)

## ---------------------------------------------------------------- mounts
## What a steed is worth to this rider: the stride it adds, wings, and the hit points that soak up blows first.
static func _steed_value(b: Battle, e: Entity, mv: int, fly: bool, hp: int) -> float:
	var v := 0.4 + 0.3 * float(maxi(0, mv - b.calc_move(e))) + 0.2 * float(mini(hp, 5))
	if fly and not e.flies():
		v += 0.8
	return v

## A wizard with a willing steed beside it climbs on before moving (it costs a square), if the steed is worth more than
## the wizard's own legs.  Returns true if it mounted.
static func _try_mount(b: Battle, e: Entity) -> bool:
	if not mount_aware or e.kind != Entity.WIZARD or not e.mount.is_empty() or e.moves_left < 1 or not e.alive:
		return false
	if e.has_st("rooted") or e.has_st("prone") or e.has_st("caged") or e.has_st("confused"):
		return false
	var best: Entity = null
	var bv := 1.5
	for u in b.board.units_of(e.team):
		if u == e or not u.alive or u.kind != Entity.CREATURE or not u.has_ab("mount") or u.props.get("free", false):
			continue
		if Board.cheb(u.pos, e.pos) > 1 or u.hp < 2:
			continue
		var v := _steed_value(b, e, u.move, u.has_ab("fly"), u.hp)
		if v > bv:
			bv = v
			best = u
	return best != null and b.mount_steed(e, best)

## ---------------------------------------------------------------- locked doors and rockfalls
const PLUG_IDS := ["rubble_plug", "ice_plug"]

static func _plugs(b: Battle) -> Array:
	var out: Array = []
	for o in b.board.ents:
		if o.alive and o.kind == Entity.OBJECT and PLUG_IDS.has(o.def_id):
			out.append(o)
	return out

## The player's side, when no hostile can be reached on foot: walk to the lever, or knock a way through a rockfall or ice block.
## Returns true if it did something that used up the turn's attention (the caller carries on with spells either way).
static func _breakout(b: Battle, e: Entity, hostiles: Array) -> bool:
	var goals: Array = []
	for t in hostiles:
		if t.alive and t.is_unit() and not t.dormant:
			goals.append(t.pos)
	if goals.is_empty():
		for t in hostiles:
			if t.alive and t.is_unit():
				goals.append(t.pos)
	var field := _dist_field(b, e, goals)
	if field.has(e.pos):
		return false
	# a goal of the mission (the book) may also be what is out of reach; the same two remedies apply
	var lv := b.lever_pos()
	if lv.x >= 0:
		var lf := _dist_field(b, e, [lv])
		if lf.has(e.pos):
			_walk_down(b, e, lf)
			return true
	var plugs := _plugs(b)
	if plugs.is_empty():
		return false
	var near: Entity = null
	var nd := 999
	for pl in plugs:
		var d := Board.cheb(e.pos, pl.pos)
		if d < nd:
			nd = d
			near = pl
	if near == null:
		return false
	if nd <= 1:
		if b.can_attack(e, near):
			b.attack(e, near)
		return true
	var spots: Array = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var q: Vector2i = near.pos + Vector2i(dx, dy)
			if (dx != 0 or dy != 0) and b.board.inb(q) and b.board.terrain_walkable(e, q) and b.board.unit_at(q) == null:
				spots.append(q)
	if spots.is_empty():
		return false
	var pf := _dist_field(b, e, spots)
	if not pf.has(e.pos):
		return false
	_walk_down(b, e, pf)
	if e.alive and Board.cheb(e.pos, near.pos) <= 1 and b.can_attack(e, near):
		b.attack(e, near)
	return true

## One walk along a distance field, as far as the unit's movement allows.
static func _walk_down(b: Battle, e: Entity, field: Dictionary) -> void:
	var prev := {}
	var reach := b.board.reach(e, e.moves_left, prev, true)
	var best := e.pos
	var bd: int = field.get(e.pos, 999)
	for p in reach:
		var d: int = field.get(p, 999)
		if d < bd:
			bd = d
			best = p
	if best != e.pos:
		b.walk(e, b.board.path_from(prev, e.pos, best))

static func _unused_spells(b: Battle, caster: Entity) -> int:
	return caster.spells.size()        # spells leave the list when cast

static func _score_special(b: Battle, caster: Entity, f: Dictionary, hit: Array, tiles: Array, target: Vector2i, sp: Dictionary) -> float:
	var foes: Array = []
	var allies: Array = []
	for en in hit:
		if not en.is_unit():
			continue
		if en.team != caster.team:
			foes.append(en)
		else:
			allies.append(en)
	var nd := _need_scale(b, caster)
	var unused := _unused_spells(b, caster)
	var k: String = f.k
	match k:
		# --- tempo and resources: only worth something if there is something left to cast
		"extra_cast", "bank_casts":
			return float(f.get("n", 1)) * 1.3 * (1.0 if unused >= 2 else 0.2)
		"extra_move", "ally_step":
			return 0.8 * nd + (1.2 if b.round_no >= 5 else 0.0)
		"restore":
			var rc := 0
			for i in range(b.used_spells.size()):
				var rs: Dictionary = DB.spells[b.used_spells[i]]
				if f.has("school") and rs.school != f.school:
					continue
				if rs.lvl > f.get("max", 99) or rs.lvl < f.get("min", 0):
					continue
				rc += 1
			return minf(float(rc), float(f.get("n", 1))) * (1.2 + 0.25 * float(rc > 0 and b.round_no >= 4))
		"grant":
			return float(f.get("n", 1)) * 1.6 if b.round_no <= 9 else 0.8
		"extend", "permanent":
			var gs := 0
			for st in caster.status.keys():
				if not DB.STATUS[st].get("bad", false) and caster.status[st].t < 90:
					gs += 1
			return 0.9 * float(mini(gs, 3))
		"enchant":
			return 1.8 * nd + 0.4
		"drain_casts", "lose_spells", "expend", "steal_spell", "tax":
			var wv := 0.0
			for en in foes:
				if en.kind == Entity.WIZARD and en.has_spellbook():
					wv += 3.0
				elif k == "tax":
					wv += 1.2
			return wv
		# --- moving yourself
		"blink", "gate", "dash", "relay", "step_to_target", "portals":
			var gain := _threat_at(b, caster, caster.pos) - _threat_at(b, caster, target)
			if b.round_no >= 6 or caster.spells.is_empty():
				gain += 0.35 * float(Board.cheb(caster.pos, target)) if k != "portals" else 0.0
			return clampf(gain, -3.0, 5.0) + 0.3
		"shuffle", "swap", "rewind":
			return clampf(_threat_at(b, caster, caster.pos) * 0.5, 0.2, 3.0)
		"toss":
			# the thrown creature is whoever stands beside the caster (as the spell picks it); value the landing, not the origin
			var thrown: Entity = null
			for u in b.board.units():
				if not u.alive or u == caster or Board.cheb(u.pos, caster.pos) > 1:
					continue
				if f.who == "foe" and (u.team == caster.team or u.has_ab("boss") or u.has_st("anchored")):
					continue
				if f.who == "ally" and u.team != caster.team:
					continue
				if f.bomb and u.owner_uid != caster.uid:
					continue
				if thrown == null or u.hp > thrown.hp:
					thrown = u
			if thrown == null or not b.board.is_free(target):
				return -3.0
			var splash := float(f.get("splash", 0))
			if f.bomb:
				splash = float(mini(thrown.hp, int(f.get("cap", 8))))
			var tv2 := 0.0
			if f.who == "foe":
				tv2 += float(f.get("impact", 0)) + 0.8              # it lands hurt, and out of the caster's face
			for u in b.board.units():
				if u == thrown or not u.alive or Board.cheb(u.pos, target) > 1:
					continue
				var sv := minf(splash, float(maxi(u.hp, 1))) * (1.0 if not f.bomb or splash >= 3.0 else 0.5)
				tv2 += sv if u.team != caster.team else -1.5 * sv
			if f.who == "ally" and splash > 0.0 and tv2 > 0.0:
				tv2 += 0.4
			return minf(tv2, 7.0)
		"tele", "banish", "yank", "hurl":
			var tv := 0.0
			for en in foes:
				tv += 0.7 + 0.5 * _foe_power(en) * (1.0 if Board.cheb(en.pos, caster.pos) <= 3 else 0.5)
			for en in allies:
				tv -= 1.5
			return tv
		# --- hard control of single foes
		"set_hp", "dump", "thresh_kill", "trap_soul", "halve", "sap_max", "swap_hp", "burst_creature", "calcify", "unlife":
			var hv := 0.0
			for en in foes:
				if en.has_ab("boss"):
					continue
				match k:
					"set_hp":
						hv += maxf(0.0, float(mini(en.hp, 12) - int(f.n))) * 1.0 + (2.0 if en.hp > int(f.n) else 0.0)
					"dump":
						hv += minf(float(en.hp), float(f.get("max", 4))) * 0.9
					"trap_soul":
						hv += (5.0 + en.hp) if en.hp <= int(f.get("hp_max", 3)) else 1.0
					"thresh_kill":
						hv += (5.0 + en.hp) if en.hp <= int(f.get("hp", 4)) else 1.2
					"swap_hp":
						hv += maxf(0.0, float(mini(en.hp, 12) - caster.hp)) * 0.8
					"burst_creature":
						hv += 2.0 + 0.5 * float(en.hp)
					_:
						hv += 1.6
			return hv
		"possess", "puppet", "mutiny", "leash", "goad", "hunter", "haunt", "thief", "provoke", "copy_boon", "turn_weapon", "swap_stats", "bind", "mutate", "swap_bodies", "borrow":
			var cv := 0.0
			for en in foes:
				cv += (2.4 if k in ["possess", "puppet", "mutiny"] else 1.5) * _control_scale(en) * 1.2
			if k == "provoke":
				cv = 1.2 if not foes.is_empty() else 0.3
			if k in ["mutate", "borrow", "swap_bodies"]:
				cv = 1.0 if not (foes.is_empty() and allies.is_empty()) else 0.3
			return cv
		"ride":
			if caster.kind != Entity.WIZARD or not caster.mount.is_empty():
				return 0.0
			var rv := 0.0
			for en in allies:
				if en != caster and en.has_ab("mount") and not en.props.get("free", false):
					rv = maxf(rv, _steed_value(b, caster, int(en.move), en.has_ab("fly"), int(en.hp)))
			return clampf(0.9 * rv, 0.0, 3.2) if mount_aware else 1.0 * rv
		# --- helping allies
		"loan", "thp", "pledge", "transfer", "heal_over", "recall", "undo", "max_hp", "fuse":
			var av := 0.0
			for en in allies:
				av += (0.6 + 0.9 * _need_scale(b, en)) * (1.0 if en != caster else 0.8)
			return av
		# --- making new bodies
		"animate_wall":
			return 2.0 * (0.6 + 0.6 * nd) * (1.0 if b.round_no <= 6 else 0.7)
		"conjure_mount":
			if caster.kind != Entity.WIZARD:
				return 0.0
			if not mount_aware:
				return 2.0 * (0.6 + 0.6 * nd) * (1.0 if b.round_no <= 6 else 0.7)
			if not caster.mount.is_empty():
				return 0.1
			var cmd: Dictionary = DB.monsters[f.m]
			return clampf(0.9 * _steed_value(b, caster, int(cmd.mv), cmd.ab.has("fly"), int(cmd.hp)), 0.3, 3.2) * (1.0 if b.round_no <= 8 else 0.6)
		"animate", "raise_from", "chimera", "copy_creature", "free_soul", "seekers", "leap_fire":
			if k == "seekers" and b.board.units_of(1 - caster.team).is_empty():
				return 0.0
			var cnt := maxi(1, mini(int(f.get("c", f.get("n", 1))), b.board.free_near(target, 2).size()))
			var base := 2.6 if k in ["copy_creature", "chimera"] else (1.5 if k == "seekers" else 2.0)
			if k == "animate":
				var found := 0
				for oe in SpellEngine.ents_on(b, tiles, false):
					if oe.kind == Entity.OBJECT and f.get("from", []).has(oe.def_id):
						found += 1
				base = 2.0 if found > 0 else 0.0
			return base * float(cnt) * (0.6 + 0.6 * nd) * (1.0 if b.round_no <= 6 else 0.7)
		"shape":
			return 1.6 * nd
		"belt":
			return _belt_value(b, caster, f, tiles, target)
		# --- the world: only matters with foes standing in it
		"terr", "shatter", "breach", "carve", "rot_wood", "quake", "landslip", "ignite", "ignite_poison", "convert", "snuff", "absorb_fire", "rotate", "invert", "balance", "unmask", "reveal", "reave", "siphon", "cull", "burst_burning", "shrapnel":
			var near := 0
			for u in b.board.units():
				if u.alive and u.is_unit() and u.team != caster.team and Board.cheb(u.pos, target) <= 3:
					near += 1
			return 0.5 + 0.5 * float(mini(near, 3))
		"by_ground":
			var gm: String = ""
			var tdd: Dictionary = b.board.tdef(target)
			gm = str(tdd.get("mat", "stone"))
			var fl: Array = f.table[gm] if f.table.has(gm) else f.default
			return _score_list(b, caster, fl, tiles, target, sp) if not fl.is_empty() else 0.0
		"by_weather":
			var wl: Array = f.get(b.weather, [])
			if wl.is_empty():
				wl = f.default
			return _score_list(b, caster, wl, tiles, target, sp) if not wl.is_empty() else 0.0
		"decree":
			for d in b.decrees:
				if d.id == f.id and d.team == caster.team:
					return 0.0
			var dd: Dictionary = DB.DECREES[f.id]
			var n_ally := 0
			var n_foe := 0
			for u in b.board.units():
				if u.alive and u.team == caster.team:
					n_ally += 1
				elif u.alive:
					n_foe += 1
			var span: float = 5.0 if int(f.rounds) <= 0 else minf(float(f.rounds), 5.0)
			var val: float = 0.0
			val += n_ally * (dd.get("ally", []).size() * 0.9 + float(dd.get("heal", 0)) * 0.8)
			val += n_foe * (dd.get("foe", []).size() * 0.9 + float(dd.get("dmg", [0])[0]) * 1.1)
			return clampf(val * span / 5.0, 0.0, 9.0)
		"set_weather":
			if _v(caster) < 2 or not wx_aware:
				return 0.7
			return clampf(0.3 + _wx_value(b, caster, str(f.get("w", "clear"))) - _wx_value(b, caster, b.weather), -2.0, 3.5)
		"contingent", "mimic":
			return 1.4 * nd + (0.5 if b.round_no <= 4 else 0.0)
		"cleanse", "strip":
			return 0.0
	# anything else: some value when it touches creatures, a little otherwise
	return 0.9 if not (foes.is_empty() and allies.is_empty()) else 0.3

