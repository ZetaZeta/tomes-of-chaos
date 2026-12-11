extends SceneTree
## godot --headless -s tests/reach_probe.gd -> per environment, levels where the wizard cannot walk to the lever or to a ground foe (locked doors counted as open once the lever is pulled)
func _init() -> void:
	DB.init()
	var bad := {}
	var n := 0
	for env in DB.envs.keys():
		for sd in range(1, 41):
			for obj in ["slay_all", "retrieve"]:
				LevelGen.force_lock = true
				var b := LevelGen.generate(env, 2.5 + (sd % 4), obj, sd * 11 + 5, {"nm": "T", "hp": 7, "spells": []})
				n += 1
				var lv: Vector2i = b.lever_pos()
				var start: Vector2i = b.player.pos
				if lv.x >= 0 and not LevelGen._route(b, start, lv, false, false, false).has(lv):
					bad[env + " lever"] = bad.get(env + " lever", 0) + 1
				for e in b.board.units_of(Battle.ENEMY):
					if e.alive and e.pos.x >= 0 and not e.has_ab("fly") and not LevelGen._route(b, start, e.pos, true, false, false).has(e.pos):
						bad[env + " foe"] = bad.get(env + " foe", 0) + 1
						print("BADLEVEL ", env, " ", sd, " ", obj, " foe at ", e.pos, " start ", start)
						break
	LevelGen.force_lock = false
	print("REACH PROBE ", bad, " of ", n)
	quit()
