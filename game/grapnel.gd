extends RefCounted
# Deck drill. The target starts off the starboard side. The two tow lines
# join the wooden shaft at its rear ring and are reeled in after impact.
const MOUNT := Vector3(6.34, 0, -8)
const WINCH := Vector3(4., .73, -8)
const FREE := Vector3(17., -1.97, -9.6)
var mount: Node3D
var hook: MeshInstance3D
var rope: MeshInstance3D
var hulk: Node3D
var struck := false


func setup(m, a):
	if not mount:
		var frame = load("res://art/harpax.glb").instantiate()
		m.world.zone.add_child(frame)
		for mesh in frame.get_children():
			mesh.material_override = m.world.land
		mount = frame.get_node("Mount")
		hook = frame.get_node("Grapnel")
		rope = frame.get_node("Tow")
		mount.position = MOUNT
		hulk = preload("res://art/navis.glb").instantiate()
		m.world.zone.add_child(hulk)
		for mesh in hulk.get_children():
			mesh.material_override = m.world.land
		hulk.get_node("Oars").hide()
		hulk.scale = Vector3.ONE * .86
	# Restoring a completed pull must not throw the hook a second time.
	pose(m, 1. if a.state.step > 1 else 0., false)


func pose(m, t: float, live := true):
	var shot := clampf(t / .29, 0., 1.)
	if t >= .29 and not struck and live:
		m.cue.emit("clang")
	struck = t >= .29
	hulk.position = FREE - Vector3.RIGHT * 3.4 * smoothstep(.35, 1., t)
	hulk.rotation.y = .074 * smoothstep(.35, 1., t)
	var aim := hulk.to_global(Vector3(-1.59, 2.1, 1.81))
	var start := MOUNT + Vector3.UP * 1.13
	var delta := aim - start
	var forward := Vector3(delta.x, 0, delta.z).normalized()
	mount.quaternion = Quaternion(Vector3.RIGHT, forward)
	var hit := aim - forward * 1.08
	hook.position = start.lerp(hit, shot) + Vector3.UP * (4.8 * shot * (1. - shot))
	var tangent := hit - start + Vector3.UP * (4.8 * (1. - 2. * shot))
	var slope := smoothstep(0., .16, shot) * (1. - smoothstep(.85, 1., shot))
	hook.quaternion = Quaternion(Vector3.RIGHT, forward.slerp(tangent.normalized(), slope))
	var end := hook.to_global(Vector3(-1.15, 0., 0.))
	var span := end - WINCH
	rope.position = WINCH
	rope.quaternion = Quaternion(Vector3.RIGHT, span.normalized())
	rope.scale = Vector3(span.length(), 1., 1.)
