extends RefCounted
const KEYS = {
	KEY_TAB: "stow",
	KEY_V: "swap",
	KEY_R: "pilum",
	KEY_E: "use",
	KEY_C: "orders",
	KEY_SPACE: "roll",
	KEY_F: "heavy",
	KEY_Q: "lock",
	KEY_H: "heal",
	KEY_1: "o0",
	KEY_2: "o1",
	KEY_3: "o2",
	KEY_4: "o3",
	KEY_5: "o4",
	KEY_6: "o5",
	KEY_J: "journal"
}
const PAD = {
	JOY_BUTTON_DPAD_LEFT: "swap",
	JOY_BUTTON_DPAD_DOWN: "stow",
	JOY_BUTTON_LEFT_SHOULDER: "pilum",
	JOY_BUTTON_A: "use",
	JOY_BUTTON_B: "roll",
	JOY_BUTTON_X: "hit",
	JOY_BUTTON_Y: "heavy",
	JOY_BUTTON_RIGHT_STICK: "lock",
	JOY_BUTTON_RIGHT_SHOULDER: "orders",
	JOY_BUTTON_DPAD_UP: "heal"
}
var view
var cam
var opts
var move := Vector3.ZERO


func handle(e) -> String:
	if e is InputEventJoypadButton:
		view.pad = true
	if e is InputEventKey:
		view.pad = false
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		return "escape"
	if (
		e is InputEventJoypadButton
		and e.pressed
		and (
			e.button_index == JOY_BUTTON_START
			or (e.button_index == JOY_BUTTON_B and view.page != "play")
		)
	):
		return "escape"
	if view.page != "play":
		return ""
	if view.touch(e):
		return ""
	if e is InputEventKey and e.pressed and not e.echo:
		return KEYS.get(e.physical_keycode, "")
	if e is InputEventJoypadButton and e.pressed:
		return PAD.get(e.button_index, "")
	if opts.touch:
		return ""
	if e is InputEventMouseMotion:
		cam.turn(e.relative * opts.sensitivity)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			return "hit"
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.distance = maxf(1.7, cam.distance - .37)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.distance = minf(5.5, cam.distance + .37)
	return ""


func axis(key1, key2):
	return float(Input.is_physical_key_pressed(key1)) - float(Input.is_physical_key_pressed(key2))


func analog(index):
	var raw := Input.get_joy_axis(0, index)
	return raw if absf(raw) > .17 else 0.


func direction() -> Vector3:
	var xy: Vector2 = (
		Vector2(axis(KEY_D, KEY_A), axis(KEY_S, KEY_W)) + Vector2(analog(0), analog(1)) + view.stick
	)
	if view.sailing:
		return Vector3(xy.x, 0, xy.y).limit_length()
	var wanted := Vector3(xy.x, 0, xy.y).limit_length().rotated(Vector3.UP, cam.yaw)
	if not view.sailing:
		if Input.is_key_pressed(KEY_CTRL):
			wanted *= .34
		elif (
			view.sprint
			or Input.is_key_pressed(KEY_SHIFT)
			or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
		):
			wanted *= 1.32
	return wanted


func poll(dt: float):
	cam.turn(Vector2(analog(2), analog(3)) * opts.sensitivity * dt * 830.)
	move = direction()


func guarding():
	return (
		view.held
		or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		or analog(JOY_AXIS_TRIGGER_LEFT) > .4
	)
