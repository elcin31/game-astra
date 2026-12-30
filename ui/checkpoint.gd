extends RefCounted
const Book = preload("res://game/books/catalog.gd")
const Mandate = preload("res://game/mandate.gd")
const Archive = preload("res://game/legacy.gd")


# A transition record still describes the departed roster. Use the same
# destination and role resolution as launch() before presenting the save.
static func describe(data: Dictionary, ui) -> Array:
	var saga: Dictionary = data.get("saga", {})
	var name: String = data.get("service", {}).get("name", "")
	var en = int(ui.options.english)
	var id: String = data.get("destination", saga.get("place", ""))
	var entry := Book.scene(id)
	var role := Mandate.identity(saga.get("mode", "line"), id)
	if role:
		name = Archive.ROLES[role][en]
	if not name:
		name = "Lucius" if en else "Луций"
	if entry.is_empty():
		return [name, ui.word("q" + str(data.stage)), ""]
	var step: int = 0 if data.has("destination") else saga.step
	var count: int = entry[8].size()
	var progress = "%d/%d" % [step + 1, count]
	if saga.get("done", false):
		progress = "Complete" if en else "Завершено"
	elif step < count and not data.has("destination"):
		match entry[8][step][0]:
			"staff":
				progress += (
					"   ·   "
					+ ("Posts " if en else "Посты ")
					+ str(saga.get("posts", []).size())
					+ "/2"
				)
			"sound":
				progress += (
					"   ·   "
					+ ("Depths " if en else "Вехи ")
					+ str(saga.get("soundings", []).size())
					+ "/3"
				)
	return [name, entry[5][en], progress]


static func button(ui, id: String, prefix: String, data: Dictionary):
	var summary = describe(data, ui)
	var text: String = prefix + "   ·   " + summary[0] + "\n" + summary[1]
	if summary[2]:
		text += "   ·   " + summary[2]
	var control = ui.button(id, text)
	control.custom_minimum_size.y = 68
	control.add_theme_font_size_override("font_size", 19)
	return control
