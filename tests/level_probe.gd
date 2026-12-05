extends SceneTree
## Generates levels for every region and prints a sample map plus how often the structure survives the connectivity check.
func _init() -> void:
	DB.init()
	var show := OS.get_cmdline_user_args().has("show")
	var bad := 0
	var total := 0
	for env_id in DB.envs:
		var ok := 0
		for sd in range(30):
			var b := LevelGen.generate(env_id, 2.5, "slay_all", sd * 7 + 3, {"nm": "P", "hp": 7, "spells": []})
			total += 1
			var walls := 0
			for y in range(b.board.h):
				for x in range(b.board.w):
					if b.board.tdef(Vector2i(x, y)).get("block", false):
						walls += 1
			var lv_locked := false
			for y in range(b.board.h):
				for x in range(b.board.w):
					if b.board.terrain(Vector2i(x, y)) == "door_iron_locked":
						lv_locked = true
			if lv_locked and (b.lever_pos().x < 0 or not LevelGen._flood(b.board, b.player.pos).has(b.lever_pos())):
				print("LEVER UNREACHABLE ", env_id, " seed ", sd * 7 + 3)
				bad += 1
			for y in range(b.board.h):
				for x in range(b.board.w):
					if b.board.terrain(Vector2i(x, y)) == "door_iron_locked":
						b.board.set_terrain(Vector2i(x, y), "door_iron_open")
			var reach := LevelGen._flood(b.board, b.player.pos)
			var free_total := 0
			for y in range(b.board.h):
				for x in range(b.board.w):
					if LevelGen._walkable_terrain(b.board, Vector2i(x, y)):
						free_total += 1
			if reach.size() >= int(free_total * 0.92):
				ok += 1
			else:
				bad += 1
			if show and sd == 0:
				print("== ", env_id, " walls ", walls)
				for y in range(b.board.h):
					var line := ""
					for x in range(b.board.w):
						var p := Vector2i(x, y)
						var ch := "."
						var tn: String = b.board.terrain(p)
						if tn.begins_with("belt_"):
							ch = {"belt_e": ">", "belt_w": "<", "belt_n": "^", "belt_s": "v"}[tn]
						elif tn.begins_with("door_") or tn.begins_with("bramble"):
							ch = "+"
						elif tn == "lever":
							ch = "L"
						if b.board.tdef(p).get("block", false):
							ch = "#"
						elif b.board.unit_at(p) != null:
							ch = "@" if b.board.unit_at(p) == b.player else "m"
						line += ch
					print(line)
		print(env_id, " connected ", ok, "/30")
	print("PROBE DONE bad ", bad, " of ", total)
	quit()
