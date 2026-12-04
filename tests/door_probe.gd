extends SceneTree
## How many doors do generated levels have? Counts door gaps (connected door tiles) per level, per region.
func _init() -> void:
	DB.init()
	for env_id in DB.envs:
		var hist := {}
		var n := 60
		for sd in range(n):
			var b := LevelGen.generate(env_id, 2.5, "slay_all", sd * 11 + 5, {"nm": "P", "hp": 7, "spells": []})
			var seen := {}
			var gaps := 0
			for y in range(b.board.h):
				for x in range(b.board.w):
					var p := Vector2i(x, y)
					var t: String = b.board.terrain(p)
					if (t.begins_with("door_") or t.begins_with("bramble")) and not seen.has(p):
						gaps += 1
						var q: Array = [p]
						seen[p] = true
						while not q.is_empty():
							var c: Vector2i = q.pop_back()
							for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
								var nb: Vector2i = c + d
								if not seen.has(nb) and b.board.inb(nb):
									var tn: String = b.board.terrain(nb)
									if tn.begins_with("door_") or tn.begins_with("bramble"):
										seen[nb] = true
										q.append(nb)
			hist[gaps] = int(hist.get(gaps, 0)) + 1
		var keys: Array = hist.keys()
		keys.sort()
		var out := []
		for k in keys:
			out.append("%d doors: %d" % [k, hist[k]])
		print(env_id, " (of ", n, ") ", ", ".join(out))
	quit()
