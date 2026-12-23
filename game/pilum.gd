extends Node3D
# A single reusable projectile. Travel is swept so the tip cannot skip a target.
var active := false
var velocity := Vector3.ZERO
var age := 0.
var delay := 0.
var soldier
var destination: Vector3
var weapon: Node3D
const G := Vector3(0, -9.81, 0)


func _ready():
	weapon = preload("res://art/pilum.glb").instantiate()
	add_child(weapon)
	hide()


func reset():
	active = false
	delay = 0
	hide()


func aim(hero, foe) -> bool:
	if active or not foe or hero.hp <= 0 or hero.stamina < 17 or hero.cooldown > 0 or hero.stun > 0:
		return false
	soldier = hero
	soldier.defend(false)
	soldier.face(foe.position - hero.position, .3)
	soldier.stamina -= 17
	soldier.cooldown = 1.13
	soldier.action("throw", .33, .8)
	soldier.outfit.blade.hide()
	soldier.outfit.spear.show()
	delay = .33
	active = true
	age = 0
	destination = (
		foe.position
		+ Vector3.UP * 1.1
		+ foe.velocity * minf(.45, hero.position.distance_to(foe.position) / 17.)
	)
	return true


func tick(dt: float):
	if not active:
		return
	if delay > 0:
		delay -= dt
		soldier.swing = -.94
		if delay > 0:
			return
		soldier.swing = 1.
		soldier.outfit.blade.show()
		soldier.outfit.spear.hide()
		soldier.sound.emit("sword")
		position = soldier.position + Vector3.UP * 1.63 - soldier.basis.z * .45
		var seconds := maxf(.14, position.distance_to(destination) / 17.5)
		velocity = (destination - position) / seconds - .5 * G * seconds
		show()
	var next := position + dt * velocity + .5 * G * dt * dt
	var query := PhysicsRayQueryParameters3D.create(position, next, 9)
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result:
		if result.collider is CharacterBody3D:
			result.collider.hit(soldier, 54 + soldier.perks[5] * 2, true)
		reset()
		return
	position = next
	velocity += G * dt
	look_at(position + velocity)
	rotate_object_local(Vector3.RIGHT, -PI / 2)
	age += dt
	if age > 1.67 or position.y < 0:
		reset()
