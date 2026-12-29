extends Node3D
var world = preload("res://world/valley.gd").new()
var mission = preload("res://game/mission.gd").new()
var options = preload("res://game/quality.gd").new()
var cam = preload("res://game/orbit.gd").new()
var hud = preload("res://ui/overlay.gd").new()
var menu = preload("res://ui/menu.gd").new()
var controller = preload("res://game/controls.gd").new()
var music = preload("res://game/audio.gd").new()
var intro_time := 0.
var paused := false
var ready_for_input := false
var diagnostic = preload("res://game/diagnostics.gd").new()
var quarter = preload("res://ui/quarter.gd").new()
var atelier
const Council = preload("res://ui/council.gd")
var director = preload("res://game/cinema.gd").new()
var register = preload("res://ui/register.gd").new()
var chosen := ""
const Service = preload("res://game/service.gd")


func _ready():
	options.load_options()
	add_child(world)
	add_child(mission)
	add_child(cam)
	add_child(music)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.options = options
	layer.add_child(hud)
	layer.add_child(diagnostic)
	menu.probe = diagnostic
	diagnostic.complete.connect(stop_probe)
	cam.options = options
	controller.view = hud
	controller.cam = cam
	controller.opts = options
	cam.fov = 55
	cam.near = .066
	mission.transition.connect(page)
	mission.message.connect(hud.toast)
	mission.cue.connect(music.play)
	hud.action.connect(act)
	hud.look.connect(func(delta): cam.turn(delta * options.sensitivity))
	options.configure(world)
	mission.prepare(world)
	page("title")
	get_viewport().size_changed.connect(resized)
	get_tree().auto_accept_quit = false
	ready_for_input = true
	var args = OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "--roma-soak" and args[1].is_valid_int():
		get_tree().change_scene_to_file.call_deferred("res://game/diagnostics/battle.tscn")


func resized():
	if hud.page != "play":
		hud.finish()


func page(id: String):
	if mission.unsaved:
		id = "write_error"
	if (
		mission.arc
		and (
			id
			in [
				"arrival", "reading", "debate", "evidence", "laurels", "atlas", "basin", "local_map"
			]
		)
	):
		preload("res://ui/annals.gd").show(self, id)
		return
	if id in ["emporium", "commission", "inventory", "map", "tasks"]:
		quarter.open(self, id)
		return
	if id == "pause" and mission.yard.style >= 0:
		id = "yard_pause"
	menu.show(id, hud, options, mission.story, mission.ROSTER_SIZE)
	if id == "yard_end":
		hud.label(
			(
				("Hit count" if options.english else "Попадания")
				+ "  %d    ·    %.1f s" % [mission.yard.hits, mission.yard.total]
			)
		)
	if id == "play":
		for actor in mission.roster:
			if actor.activity == "talk":
				actor.activity = ""
		cam.far = world.horizon
		cam.fov = 55
		if mission.navy:
			mission.navy.camera(cam, 1.)
		else:
			cam.follow(mission.hero, .1)
		mission.hud(hud, cam)
	elif id == "title":
		intro_time = 0.
		title_camera()
	elif id in ["brief", "parley", "market", "council", "scribe", "petition", "decree"]:
		mission.hero.picture.hide()
		var other = (
			mission.forum.objective(mission)
			if world.town
			else (mission.leader if id == "brief" else mission.enemies[0])
		)
		other.picture.show()
		other.outfit.lod(0.)
		if other.distant:
			other.distant.hide()
		other.rotation.y = PI
		cam.position = other.position + Vector3(-.54, 1.66, 2.61)
		cam.fov = 46
		cam.look_at(other.position + Vector3.UP * 1.16)
	elif id == "end":
		cam.position = Vector3(-4, 3.8, -18)
		cam.look_at(Vector3(3, 1.3, -36))


func title_camera():
	cam.position = Vector3(1.34 + .12 * sin(intro_time * .18), 1.32, 9.25)
	cam.fov = 47
	cam.look_at(Vector3(-.68, 1.28, 7))


func launch(data: Dictionary = {}):
	mission.prepare(world, data)
	if data.has("destination"):
		mission.Annals.travel(mission, data.destination)
		return
	cam.reset(mission.hero.rotation.y)
	if not data:
		mission.checkpoint()
	options.apply(world)
	if mission.arc:
		page("laurels" if mission.story.saga.get("done", false) else "play")
		return
	page(
		(
			{
				4: "end",
				8: "finale",
				12: "victory",
				14: "escaped",
				18: "settled",
				21: "withdraw",
				24: "chapter"
			}
			. get(mission.story.stage, "play")
		)
	)


func edit_soldier(saved: Dictionary = {}):
	hud.start("editor")
	hud.hide()
	atelier = preload("res://ui/atelier.gd").new()
	hud.get_parent().add_child(atelier)
	atelier.holdings = mission.story if saved else null
	atelier.setup(world, hud, saved)
	atelier.closed.connect(close_editor)


func close_editor(ok: bool, record: Dictionary):
	var changing: bool = atelier.editing
	atelier.get_parent().remove_child(atelier)
	atelier.queue_free()
	atelier = null
	cam.current = true
	hud.show()
	if not ok:
		page("pause" if changing else "paths")
		return
	if not changing:
		mission.prepare(world)
		cam.reset(0.)
		options.apply(world)
	if not changing:
		mission.story.cargo.issued = record.gear.duplicate()
	mission.story.service = record.duplicate(true)
	Service.fit(mission.hero, record)
	mission.checkpoint()
	page("pause" if changing else "play")


func stop_probe():
	if not diagnostic.active:
		return
	diagnostic.leave(self)
	hud.show()
	page("monitor")


func act(id: String):
	if mission.unsaved:
		var record = mission.unsaved
		if id == "retry_save" and mission.story.save(0, record):
			mission.unsaved = {}
			launch(record)
		elif id == "rollback":
			var previous = mission.story.read_slot(0, mission.ROSTER_SIZE)
			if previous:
				mission.unsaved = {}
				launch(previous)
		return
	if id == "result_save" and hud.page == "cinema":
		director.finish(self)
		if not mission.unsaved:
			page("save")
			menu.parent = "play"
		return
	if id in ["slots_hist", "slots_alt"] and hud.page == "chronicles":
		mission.story.path = mission.story.Archive.PATHS[id.get_slice("_", 1)]
		page("slots")
		menu.parent = "chronicles"
		return
	if id in ["back", "escape"] and hud.page == "slots" and menu.parent == "chronicles":
		mission.story.path = mission.story.Archive.PATHS.line
		Council.choose(self)
		return
	if (
		id == "pompeian"
		and hud.page in ["withdraw", "chapter"]
		and mission.story.saga.get("mode") == "alt"
		and mission.story.stage in [21, 24]
	):
		mission.Annals.depart(mission, "reserve")
		return
	if id == "sail_east" and hud.page == "chapter":
		mission.Annals.depart(mission, "nile")
		return
	if mission.arc:
		if id in ["records", "older", "newer", "vita", "vita_next", "vita_prev"]:
			register.open(self, id)
			return
		if id == "company" or (id.begins_with("issue_") and hud.page == "company"):
			if id != "company":
				preload("res://game/detachment.gd").issue(mission, id.substr(6))
			preload("res://ui/detachment.gd").show(self)
			return
		if id == "escape" and hud.page in ["company", "records", "vita"]:
			page("pause")
			return
		if id == "record" and hud.page == "evidence":
			mission.arc.advance(mission)
			return
		if id in ["vote0", "vote1"] and hud.page == "debate":
			mission.arc.choose(mission, int(id.right(1)))
			return
		if id == "atlas_page" and hud.page == "atlas":
			mission.arc.atlas_last = not mission.arc.atlas_last
			page("atlas")
			return
		if id == "escape" and hud.page in ["basin", "local_map"]:
			page("atlas")
			return
		if id in ["atlas", "basin", "local_map"]:
			page(id)
			return
		if id.begins_with("replay") and hud.page == "atlas":
			var entry = mission.story.read_slot(100 + int(id.substr(6)), mission.ROSTER_SIZE)
			if entry:
				launch(entry)
				page("arrival")
			return
		if id == "escape" and hud.page in ["atlas", "debate", "evidence", "laurels"]:
			if hud.page != "laurels":
				page("pause" if hud.page == "atlas" else "play")
			return
	if hud.page == "cinema":
		if id in ["escape", "skip"]:
			director.finish(self)
		return
	if id == "begin_chronicle" and hud.page == "overwrite":
		Council.orders(self)
		return
	if id == "chronicles" or (id == "escape" and hud.page in ["orders_caesar", "overwrite"]):
		Council.choose(self)
		return
	if id == "escape" and hud.page == "chronicles":
		page("title")
		return
	if id in ["resume_hist", "resume_alt", "new_hist", "new_alt"]:
		chosen = id.get_slice("_", 1)
		var session = mission.Campaign.new()
		session.path = session.Archive.PATHS[chosen]
		var data = session.read_slot(0, mission.ROSTER_SIZE)
		if id.begins_with("resume_"):
			if data and data.get("saga", {}).get("mode") == chosen:
				launch(data)
		elif data:
			hud.start("overwrite")
			(
				hud
				. label(
					(
						"Replace this chronicle’s automatic save? Manual saves remain available."
						if options.english
						else "Заменить автосохранение этой хроники? Ручные сохранения останутся доступными."
					)
				)
			)
			hud.button("begin_chronicle", "start")
			hud.button("chronicles", "back")
			hud.finish()
		else:
			Council.orders(self)
		return
	if id in ["scouts", "physician"] and hud.page == "orders_caesar":
		mission.prepare(world)
		var st = mission.story
		st.saga = st.Archive.begin(chosen)
		st.path = st.Archive.PATHS[chosen]
		st.saga.flags.ravenna = id
		if id == "scouts":
			st.pila += 2
		else:
			st.bandages += 2
		options.apply(world)
		cam.reset(0.)
		if not mission.checkpoint():
			return
		page("play")
		director.begin(
			self,
			"camp",
			"I    /    ALEA IACTA EST",
			(
				[
					"Orders from Ravenna. The Senate demands that Caesar give up his command.",
					"Tribune, keep the men together. No torches on the road."
				]
				if options.english
				else [
					"Приказ из Равенны. Сенат требует, чтобы Цезарь сложил командование.",
					"Трибун, не дай людям отстать. На дороге не зажигать факелов."
				]
			),
			mission.leader
		)
		return
	if diagnostic.active:
		if id == "escape":
			stop_probe()
		return
	if id == "escape" and hud.page in ["goods", "tasks", "map"]:
		if hud.page == "goods":
			hud.panel.command("back")
		else:
			page("pause")
		return
	if (
		id in ["purchase", "resell", "usegood", "nextgood", "prevgood", "inventory", "tasks", "map"]
		or id.begins_with("track_")
	):
		quarter.open(self, id)
		return
	if id in ["yard", "return_title"] or (id == "escape" and hud.page in ["yard", "yard_end"]):
		mission.prepare(world)
		page("yard" if id == "yard" else "title")
		return
	if id.begins_with("bout") or id == "rematch":
		var style: int = mission.yard.style if id == "rematch" else int(id.right(1))
		mission.prepare(world)
		mission.yard.enter(mission, style)
		cam.reset(0.)
		page("play")
		return
	if id == "escape" and hud.page == "yard_pause":
		page("play")
		return
	if id == "probe":
		hud.start("benchmark")
		hud.hide()
		diagnostic.enter(self)
		return
	if id == "result":
		DisplayServer.clipboard_set(diagnostic.recent)
		for b in hud.panel.get_children():
			if b is Button and b.text == hud.word("result"):
				b.text = hud.word("copied")
		return
	if (
		id in options.fine
		or id in ["defaults", "overlay", "shake", "opacity", "southpaw", "reverse"]
	):
		menu.option(id, world)
		page(hud.page)
		for b in hud.panel.get_children():
			if b is Button and b.text.begins_with(hud.word(id)):
				b.grab_focus()
		return
	if atelier:
		if id == "escape":
			atelier.finish(false)
		return
	if id == "escape":
		match hud.page:
			"monitor", "advanced", "adjust":
				page("settings")
			"custom2":
				page("advanced")
			"play":
				page("pause")
			"pause", "training", "recruit", "brief", "parley", "market", "council", "scribe", "petition", "decree":
				page("play")
			"lost", "end", "finale", "victory", "escaped", "settled", "withdraw", "chapter", "title":
				return
			_:
				page(menu.parent)
		return
	if id.begins_with("load") or id == "continue":
		var data: Dictionary = mission.story.read_slot(
			0 if id == "continue" else int(id.right(1)), mission.ROSTER_SIZE
		)
		if data:
			launch(data)
		return
	if id.begins_with("write"):
		var ok: bool = mission.save(int(id.right(1)))
		if ok:
			page(menu.parent if menu.parent in menu.RESULTS else "play")
			if hud.page in menu.RESULTS:
				hud.label(
					hud.word("saved") + "   ·   " + hud.word("slot") + " " + id.right(1),
					18,
					false,
					hud.GOLD
				)
			else:
				hud.toast("saved")
		else:
			page("save")
			hud.label("failed", 20, false, Color.SALMON)
			hud.toast("failed")
		return
	match id:
		"harbour":
			page("harbour")
		"embark":
			mission.embark()
			cam.reset(0.)
			page("play")
			preload("res://game/books/crossing.gd").open(self, id)
		"rome":
			mission.to_rome()
			options.apply(world)
			cam.reset(0.)
			page("play")
			preload("res://game/books/crossing.gd").open(self, id)
		"east", "plain":
			mission.cross_adriatic()
			options.apply(world)
			cam.reset(0.)
			page("play")
			preload("res://game/books/crossing.gd").open(self, id)
		"depart":
			mission.depart()
			options.apply(world)
			cam.reset(0.)
			page("play")
			preload("res://game/books/crossing.gd").open(self, id)
		"onward":
			mission.onward()
			options.apply(world)
			cam.reset(0.)
			page("play")
			preload("res://game/books/crossing.gd").open(self, id)
		"start":
			if mission.story.read_slot(0, mission.ROSTER_SIZE):
				page("confirm")
			else:
				page("paths")
		"fresh":
			page("paths")
		"canon":
			launch()
		"create":
			edit_soldier()
		"armoury":
			edit_soldier(mission.story.service)
		"repair":
			quarter.open(self, "repair")
		"leave":
			if hud.page == "pause" and not mission.checkpoint():
				return
			mission.prepare(world)
			options.apply(world)
			page("title")
		"back":
			page(menu.parent)
		"advanced", "custom2", "adjust", "monitor", "settings", "guide", "save", "slots", "pause", "journal", "play":
			if hud.page == "play" and id == "journal":
				page("pause")
			page(id)
		"language", "quality", "camera", "audio", "buttons", "touch":
			menu.option(id, world)
			page("adjust" if id in ["camera", "buttons", "touch"] else "settings")
			for b in hud.panel.get_children():
				if b is Button and b.text.begins_with(hud.word(id)):
					b.grab_focus()
		_:
			# Input events can land together before the first physics tick.
			if (
				id == "hit"
				and not mission.hero.motion.carried
				and not mission.hero.subjective
				and controller.guarding()
			):
				mission.hero.defend(true)
			mission.act(id, controller.direction(), cam)
			if (
				not mission.unsaved
				and id in ["men", "pay"]
				and mission.story.saga
				and mission.story.stage == 1
				and not "river" in mission.story.saga.seen
			):
				director.begin(
					self,
					"river",
					"RVBICO   /   XIII",
					(
						[
							"Across this river lies Italy. To cross under arms is an act of war.",
							"Make for Ariminum. Keep the bridge clear for the cohorts."
						]
						if options.english
						else [
							"За рекой Италия. Перейдём с оружием — начнётся война.",
							"Идём к Аримину. Освободите мост для когорт."
						]
					),
					mission.leader,
					"play",
					true
				)


func _input(event):
	if not ready_for_input:
		return
	if hud.page == "goods":
		if not paused:
			hud.panel.handle(event)
		get_viewport().set_input_as_handled()
		return
	var action: String = controller.handle(event)
	if action != "":
		get_viewport().set_input_as_handled()
		act(action)


func close_game():
	if not ready_for_input:
		return
	ready_for_input = false
	paused = true
	if diagnostic.active:
		diagnostic.leave(self)
	if hud.page == "play" and mission.hero.hp > 0:
		mission.checkpoint()
	music.silence()
	# AudioServer releases playbacks on a subsequent mix. Keep the loop alive while it drains.
	await get_tree().create_timer(.20, true, false, true).timeout
	get_tree().quit()


func _notification(what):
	if not ready_for_input:
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if hud.page == "title":
			close_game()
		else:
			act("escape")
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close_game()
		return
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if hud.page == "goods":
			hud.panel.cancel()
		if hud.page == "play":
			if mission.hero.hp > 0:
				mission.checkpoint()
			page("pause")
		paused = true
		diagnostic.suspend(true)
	if what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		paused = false
		diagnostic.suspend(false)


func _process(dt):
	if paused:
		return
	if diagnostic.active:
		diagnostic.update(diagnostic.world, diagnostic.mission, options)
		return
	if hud.page == "play":
		diagnostic.update(world, mission, options)
	else:
		diagnostic.hide()
	var fire := 50.
	if world.fires:
		for fx in world.fires:
			fire = minf(fire, mission.hero.position.distance_to(fx.position))
	music.mix(
		dt,
		-16. if mission.navy else (60. if world.town else mission.hero.position.z),
		(mission.story.combat() or mission.navy != null) and hud.page == "play",
		options.volume,
		fire,
		world.town or world.zone.get_meta("residents", false),
		not world.fires.is_empty()
	)
	if hud.page == "cinema":
		director.tick(self, dt)
	elif hud.page == "title":
		intro_time += dt
		title_camera()
		mission.hero.motion.animate(mission.hero, dt, 0.)
	elif hud.page in ["brief", "parley", "market", "council", "scribe", "petition", "decree"]:
		var other = (
			mission.forum.objective(mission)
			if world.town
			else (mission.leader if hud.page == "brief" else mission.enemies[0])
		)
		other.activity = "talk"
		other.motion.animate(other, dt, 0)
		other.motion.body.get_node("Head").rotation.x = .075 * sin(other.motion.timer * 4.4)
		other.motion.arm.rotation.x = .1 + .19 * sin(other.motion.timer * 2.7)
	elif hud.page == "play":
		options.sample(dt, world)
		mission.hud(hud, cam)


func _physics_process(dt):
	if diagnostic.active and not paused:
		diagnostic.mission.simulate(dt, Vector3.ZERO, false, diagnostic.camera)
		return
	if paused or hud.page != "play":
		return
	controller.poll(dt)
	mission.simulate(dt, controller.move, controller.guarding(), cam)
	if hud.page == "play":
		if mission.navy:
			mission.navy.camera(cam, dt)
		else:
			cam.follow(mission.hero, dt)
