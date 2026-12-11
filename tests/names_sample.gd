extends SceneTree
func _init() -> void:
	DB.init()
	var G = load("res://src/autoload/game.gd").new()
	G.save_dir = "user://scratch_saves"
	var dup := 0
	var pats := {}
	var total := 0
	var names_seen := {}
	for g in range(2):
		G.new_game("T")
		for w in range(10):
			var line := []
			var topics := {}
			for o in G.s.offers:
				if o.has("gb"):
					line.append("%s [%s L%d]" % [o.gb.nm, o.gb.school.substr(0, 4), o.gb.tier])
					pats[o.gb.tpl] = pats.get(o.gb.tpl, 0) + 1
					total += 1
					names_seen[o.gb.nm] = names_seen.get(o.gb.nm, 0) + 1
			if g == 0:
				print("OFFERS ", " | ".join(line))
			var o2: Dictionary = G.s.offers[w % 3]
			var b := LevelGen.generate(o2.env, o2.diff, o2.obj, o2.seed, {"nm": "T", "hp": 8, "spells": [], "move": 2})
			b.result = "win"
			G.finish_battle(b, o2)
	print("PATTERNS ", pats.size(), " distinct of ", total, " books; distinct names ", names_seen.size())
	print("USED ", pats)
	quit()
