extends SceneTree
## Plays whole campaigns with a simple bot. godot --headless -s tests/campaign_sim.gd -- mode=gen|classic n=20 seed=1 battles=30 tag=x
## Output: /home/claude/work/out/campaign_<mode>_<tag>_<seed>.json  (one row per battle)
var args := {}

func _prep(G: Node) -> void:
	G.s.prepared = []
	var known: Array = G.known_spells()
	var by_role := {"attack": [], "summon": [], "control": [], "defense": [], "util": []}
	for id in known:
		by_role[G._spell_role(DB.spells[id])].append(id)
	for r in by_role:
		by_role[r].sort_custom(func(a, b): return DB.spells[a].lvl > DB.spells[b].lvl)
	var order := ["attack", "summon", "attack", "control", "defense", "attack", "summon", "util"]
	var progress := true
	while progress:
		progress = false
		for r in order:
			for id in by_role[r]:
				if G.can_prepare(id):
					G.s.prepared.append(id)
					by_role[r].erase(id)
					progress = true
					break

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("=", true, 1)
		if p.size() == 2:
			args[p[0]] = p[1]
	DB.init()
	var mode: String = args.get("mode", "gen")
	var n := int(args.get("n", 20))
	var seed_ := int(args.get("seed", 1))
	var nb := int(args.get("battles", 30))
	var rows: Array = []
	var rng := RandomNumberGenerator.new()
	for c in range(n):
		rng.seed = seed_ * 1000 + c
		var G: Node = load("res://src/autoload/game.gd").new()
		G.save_dir = "user://scratch_saves_" + mode
		G.new_game("Bot")
		if mode == "classic":
			G.s["gen"] = false
			G.sync_books()
			G.s.primer = G.roll_primer(rng)
			G.s.books = ["primer"]
		G.s["seed"] = seed_ * 1000 + c
		G.make_offers()
		var losses_row := 0
		for bi in range(nb):
			var offer: Dictionary = G.s.offers[rng.randi() % G.s.offers.size()]
			_prep(G)
			var b: Battle = G.start_battle(offer)
			var guard := 0
			while b.result == "" and guard < 40:
				guard += 1
				for u in b.board.units_of(Battle.PLAYER):
					EnemyAI.take_turn(b, u)
				if b.result == "":
					b.end_player_phase()
				b.events.clear()
			if b.result == "":
				b.result = "loss"
			rows.append({"c": c, "i": bi, "win": b.result == "win", "diff": offer.diff, "obj": offer.obj, "known": G.known_spells().size(), "cap": G.mind_cap(), "prep": G.s.prepared.size(), "lvl": G.s.level, "bk": offer.get("book", "") != ""})
			G.finish_battle(b, offer)
	var f := FileAccess.open("/home/claude/work/out/campaign_%s_%s_%d.json" % [mode, args.get("tag", "x"), seed_], FileAccess.WRITE)
	f.store_string(JSON.stringify(rows))
	f.close()
	print("CAMPAIGN DONE ", mode, " rows ", rows.size())
	quit()
