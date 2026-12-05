class_name SpellsBG
extends RefCounted
## Wave 57: spells for the new doors. Closed doors (bone gates, wooden doors, bramble curtains) block sight until
## someone steps through; these open them, shut them, make new ones, or rig them. Breach spells also smash them.

const FLOORS := ["floor", "carpet", "scorched", "rubble", "bones", "sand", "grass", "mud", "snow", "ice"]

static func list() -> Array:
	var L: Array = []
	L.append(SB.burst("knock", "Knock", "spatial", 1, 6, 3, [Fx.terr("door_wood_open", ["door_wood", "door_wood_trap"]), Fx.terr("door_bone_open", ["door_bone"]), Fx.terr("door_iron_open", ["door_iron", "door_iron_locked"]), Fx.terr("bramble_open", ["bramble"])],
		"Every closed door, gate and thicket within three tiles of the target swings open."))
	L.append(SB.burst("slam_the_doors", "Slam the Doors", "spatial", 1, 6, 3, [Fx.terr("door_wood", ["door_wood_open"]), Fx.terr("door_bone", ["door_bone_open"]), Fx.terr("door_iron", ["door_iron_open"]), Fx.terr("bramble", ["bramble_open"])],
		"Every open door within three tiles of the target slams shut, and nobody on the other side can see through."))
	L.append(SB.sp("conjure_door", "Conjure Door", "conjuration", 1, "free", 5, "single", 0, [Fx.terr("door_wood", FLOORS)],
		"A door stands where there was none. It blocks sight, not feet, until someone steps through."))
	L.append(SB.sp("boobytrapped_door", "Boobytrapped Door", "pyromancy", 2, "free", 5, "single", 0, [Fx.terr("door_wood_trap", FLOORS + ["door_wood", "door_wood_open"])],
		"A wooden door rigged with flame: whoever opens it first takes 3 fire damage and catches alight."))
	L.append(SB.sp("door_to_door", "Door to Door", "spatial", 3, "door", 8, "single", 0, [Fx.door_link(8)],
		"Choose any door in range. It is joined to the door nearest you by a pair of gates for eight turns: step into one and you leave by the other. Anyone may use them, foes too.", {"los": false}))
	L.append(SB.sp("animate_wall", "Animate Wall", "earth", 4, "wall", 5, "single", 0, [Fx.animate_wall("walking_wall")],
		"A wall tears itself loose from the masonry and fights for you, leaving rubble where it stood. It works on rock and on walls built by spells.", {"los": false}))
	return L
