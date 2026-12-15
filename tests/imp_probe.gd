extends SceneTree
func _init() -> void:
	DB.init()
	for sd in range(1, 5):
		var b := LevelGen.generate("cavern", 2.0, "slay_all", sd * 7 + 1, {"nm": "T", "hp": 8, "spells": ["infernal_pact", "magic_missile"], "move": 2})
		b.player.casts_left = 5
		var tp: Vector2i = b.player.pos + Vector2i(1, 0)
		for q in b.board.free_near(b.player.pos, 2):
			tp = q
			break
		b.cast_spell(b.player, "infernal_pact", tp, [])
		b.events.clear()
		var imps := b.board.units().filter(func(u): return u.def_id == "imp_servant")
		print("seed ", sd, " imps ", imps.size(), " free ", imps.map(func(u): return u.props.get("free", false)), " mv/at ", imps.map(func(u): return [u.moves_left, u.attacks_left]))
		b.apply_action({"k": "end"})
		b.events.clear()
		print("  next turn phase ", b.phase, " mv/at ", imps.map(func(u): return [u.alive, u.moves_left, u.attacks_left, u.dormant, u.statuses_dbg() if u.has_method("statuses_dbg") else u.status.keys()]))
		var im: Entity = imps[0]
		var pv := {}
		var rc := b.board.reach(im, 30, pv, true)
		var tested := 0
		for p in rc:
			var dd := Board.cheb(p, im.pos)
			if dd >= 5 and dd <= 6 and b.board.unit_at(p) == null and tested < 3:
				tested += 1
				var f := b.spawn_creature("goblin", p, Battle.ENEMY, -1)
				f.dormant = false
				var prev := {}
				var reach := b.board.reach(im, im.moves_left, prev, true)
				var found := false
				var why := ""
				for q in reach:
					var k := EnemyAI._hit_kind_from(b, im, q, f)
					if k != "":
						found = true
						break
				var dists := []
				for q in reach:
					if Board.cheb(q, f.pos) <= 3:
						dists.append([q, b.board.los(q, f.pos, im.team), SpellEngine.is_targetable(im, f)])
						if dists.size() > 2:
							break
				print("   foe d=", Board.cheb(im.pos, f.pos), " reachsize ", reach.size(), " firing spot ", found, " samples ", dists)
	quit()
