extends SceneTree
## godot --headless -s tests/escort_probe.gd  -> for every environment, how many escort levels have the pilgrim cut off from the exit
func _init() -> void:
	DB.init()
	var bad := {}
	var tot := {}
	for env in DB.envs.keys():
		for sd in range(1, 31):
			var b := LevelGen.generate(env, 2.5, "escort", sd * 7 + 3, {"nm": "T", "hp": 7, "spells": []})
			var v := b.vip_ent()
			tot[env] = tot.get(env, 0) + 1
			if v == null:
				continue
			var f := EnemyAI._dist_field(b, v, [b.exit_pos], true)
			if not f.has(v.pos):
				bad[env] = bad.get(env, 0) + 1
				if bad[env] == 1:
					var objs := []
					for o in b.board.ents:
						if o.kind == Entity.OBJECT and o.alive and DB.objs[o.def_id].get("bm", false):
							objs.append(o.def_id + str(o.pos))
					print("CUT ", env, " vip ", v.pos, " exit ", b.exit_pos, " blockers ", objs.slice(0, 8))
	print("ESCORT PROBE ", bad, " of ", tot.size() * 30)
	quit()
