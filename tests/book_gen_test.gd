extends SceneTree
## godot --headless -s tests/book_gen_test.gd -> new games write ladder books as they are won; old saves keep the fixed library
func _init() -> void:
	DB.init()
	var bad := 0
	var total := 0
	var Game_ = load("res://src/autoload/game.gd").new()
	Game_.save_dir = "user://scratch_saves"
	for g in range(3):
		Game_.new_game("T")
		var seen := {}
		var names := {}
		for w in range(30):
			var o: Dictionary = Game_.s.offers[w % 3]
			var b := LevelGen.generate(o.env, o.diff, o.obj, o.seed, {"nm": "T", "hp": 8, "spells": [], "move": 2})
			b.result = "win"
			var res: Dictionary = Game_.finish_battle(b, o)
			if res.book == "":
				continue
			var bk: Dictionary = DB.books[res.book]
			total += 1
			var lv: Array = bk.spells.map(func(x): return DB.spells[x].lvl)
			var ok: bool = bk.spells.size() >= 1 and bk.spells.size() <= 4 and lv[lv.size() - 1] == bk.tier
			for i in range(1, lv.size()):
				if lv[i] < lv[i - 1]:
					ok = false
			for sid in bk.spells:
				if seen.has(sid) or DB.spells[sid].school != bk.school:
					ok = false
				seen[sid] = true
			if names.has(bk.nm):
				ok = false
			names[bk.nm] = true
			if not ok:
				bad += 1
				print("BAD ", bk)
		# save, reload: same library
		var n1: int = Game_.s.books.size()
		Game_.save_game()
		Game_.load_game(Game_.slot)
		if Game_.s.books.size() != n1 or DB.books.size() != n1:
			bad += 1
			print("RELOAD MISMATCH")
		if g == 0:
			print("sample: ", DB.books.values().slice(1, 6).map(func(x): return "%s L%d %s" % [x.nm, x.tier, x.spells.map(func(y): return DB.spells[y].lvl)]))
	# classic save still uses the fixed library
	Game_.s["gen"] = false
	Game_.sync_books()
	if DB.books.size() < 100:
		bad += 1
		print("CLASSIC LIBRARY BROKEN ", DB.books.size())
	print("BOOK GEN TEST bad ", bad, " of ", total, " books")
	quit()
