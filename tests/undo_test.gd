extends SceneTree
## godot --headless -s tests/undo_test.gd -> a battle replayed from its seed and action log must end up identical
func sig(b: Battle) -> String:
	var parts := []
	for e in b.board.ents:
		parts.append("%d:%s:%d,%d:%d" % [e.uid, e.def_id, e.pos.x, e.pos.y, e.hp])
	return "r%d|%s|%d" % [b.round_no, ",".join(parts), b.rng.randi()]

func make(env: String, seed_: int) -> Battle:
	return LevelGen.generate(env, 3.0, "slay_all", seed_, {"nm": "T", "hp": 8, "spells": ["magic_missile", "raise_skeleton", "firestorm"], "move": 2})

func _init() -> void:
	DB.init()
	var bad := 0
	var total := 0
	for env in ["foundry", "cavern", "ruins", "glacier", "forest"]:
		for sd in range(1, 7):
			var b := make(env, sd * 13 + 1)
			var r := RandomNumberGenerator.new()
			r.seed = sd
			for turn in range(4):
				if b.result != "":
					break
				var foes := b.board.units_of(Battle.ENEMY)
				if not foes.is_empty():
					var f: Entity = foes[r.randi() % foes.size()]
					var sid: String = ["magic_missile", "raise_skeleton", "firestorm"][r.randi() % 3]
					var tp: Vector2i = f.pos
					if sid == "raise_skeleton":
						tp = b.player.pos + Vector2i(1, 0)
					if b.board.inb(tp):
						var a := {"k": "cast", "u": b.player.uid, "id": sid, "p": tp, "placed": []}
						b.log_action(a)
						b.apply_action(a)
						b.events.clear()
				if b.result != "":
					break
				var reach := b.board.reach(b.player, b.player.moves_left, {}, true)
				var spots: Array = reach.keys()
				if not spots.is_empty():
					var prev := {}
					b.board.reach(b.player, b.player.moves_left, prev, true)
					var dest: Vector2i = spots[r.randi() % spots.size()]
					var path: Array = b.board.path_from(prev, b.player.pos, dest)
					if not path.is_empty():
						var a2 := {"k": "walk", "u": b.player.uid, "path": path}
						b.log_action(a2)
						b.apply_action(a2)
						b.events.clear()
				var a3 := {"k": "end"}
				b.log_action(a3)
				b.apply_action(a3)
				b.events.clear()
			var want := sig(b)
			var b2 := make(env, sd * 13 + 1)
			b2.replay(b.action_log)
			total += 1
			if sig(b2) != want:
				bad += 1
				print("MISMATCH ", env, " ", sd)
	print("UNDO TEST mismatches ", bad, " of ", total)
	quit()
