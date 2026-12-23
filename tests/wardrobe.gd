extends SceneTree
# Exhaustive attachment and finite-pose regression, not a penetration detector.
const Service = preload("res://game/service.gd")
const Outfit = preload("res://characters/outfit.gd")
const ACTIONS = [
	"quick", "right", "left", "thrust", "heavy", "vertical", "riposte", "bash", "throw"
]
var poses := 0


func _initialize():
	run.call_deferred()


func compatible(actor, kit: Array) -> bool:
	var clothing = actor.outfit
	if clothing.kit != kit or not clothing.head.mesh:
		return false
	if (
		clothing.torso.get_node("Cloak").visible != (kit[5] == 1)
		or clothing.spare.visible != (kit[7] == 1)
	):
		return false
	var blade := "Hasta" if kit[6] == 2 else "Blade" + str(kit[6])
	if (
		clothing.blade.mesh != Outfit.pieces[blade]
		or clothing.guard.mesh != Outfit.pieces["Shield" + str(kit[8])]
	):
		return false
	var torso = clothing.torso
	if (
		clothing.blade.get_parent() != torso.get_node("ArmR/HandR/GripR")
		or clothing.guard.get_parent() != torso.get_node("ArmL/HandL/GripL")
	):
		return false
	for move in ACTIONS:
		actor.action(move, .3, .4)
		for t in [.14, .3, .61]:
			actor.action_time = actor.action_duration - t
			actor.motion.animate(actor, .05, .1)
			poses += 1
			for part in [clothing.head, clothing.guard, clothing.blade, clothing.spare]:
				if (
					not part.global_transform.is_finite()
					or part.global_position.distance_squared_to(actor.global_position) > 6.25
				):
					return false
	return true


func run():
	var actor = preload("res://characters/unit.gd").new()
	root.add_child(actor)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/cloth.gdshader")
	actor.setup("lucius", Vector3.ZERO, mat, 0)
	var record := Service.fresh()
	record.drill = 4
	var count := 1
	for limit in Outfit.OPTIONS:
		count *= limit
	for n in range(count):
		var index := n
		for slot in range(Outfit.OPTIONS.size()):
			record.gear[slot] = index % Outfit.OPTIONS[slot]
			index = index / Outfit.OPTIONS[slot]
		record.face[6] = n % 4
		Service.fit(actor, record)
		if not compatible(actor, record.gear):
			printerr("FAIL: invalid attachment ", record.gear)
			quit(1)
			return
	print("WARDROBE kits ", count, " poses ", poses)
	quit()
