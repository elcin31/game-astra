extends SceneTree


# Same game camera and poses can be captured with the 0.1.0 scene.
func _initialize():
	run.call_deferred()


func run():
	var battle = preload("res://tests/battle.tscn").instantiate()
	root.add_child(battle)
	for i in range(75):
		await physics_frame
	battle.set_physics_process(false)
	for i in range(3):
		await process_frame
	await snap("formation")
	var man = battle.red[1]
	var axis = man.transform.basis
	battle.cam.position = man.position + axis * Vector3(-.2, 1.65, -.86)
	battle.cam.look_at(man.position + Vector3.UP * 1.6)
	# Refresh distance detail when cutting from the formation to a face.
	for u in battle.units:
		if "outfit" in u:
			u.outfit.lod(battle.cam.position.distance_to(u.position))
	if battle.cam.has_method("reset_physics_interpolation"):
		battle.cam.reset_physics_interpolation()
	for i in range(3):
		await process_frame
	await snap("soldier")
	quit()


func snap(id):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/" + id + ".png")
