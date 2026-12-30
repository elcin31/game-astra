extends RefCounted
const Market = preload("res://game/market.gd")
const Jobs = preload("res://game/errands.gd")
const LABELS = {
	"vigilia":
	[
		"Хлеб ночной смене",
		"Bread for the night watch",
		"Пекарь. Возьмите корзину у печи и отнесите к дальнему стапелю.",
		"Baker. Take the basket from the oven to the far slipway.",
		"Гребцы накормлены. У Навлоха они быстрее восстановят силы.",
		"The crew has eaten. They recover faster at Naulochus."
	],
	"freight":
	[
		"Заплата для паруса",
		"A patch for the sail",
		"Хлеботорговец. У лекаря есть лён. Принесите ему отрез для нашего шкипера.",
		"Grain merchant. Bring a bolt of linen to the physician for our master.",
		"Лекарь передал лён на судно. В Навлохе вас ждёт запасная смена гребцов.",
		"The physician sends the cloth aboard. A relief crew awaits at Naulochus."
	],
	"marks":
	[
		"Заём под залог",
		"A secured loan",
		"Писец. На краю площади лежит старая закладная. Посмотрите, не заложен ли дом дважды.",
		"Clerk. Check the old bond across the square. Has the house been pledged twice?",
		"Второй заём вычеркнут рукой кредитора. Хозяину вернут ключи.",
		"The creditor has crossed out the second loan. The owner gets his keys back."
	],
	"bond":
	[
		"Клин для жернова",
		"A wedge for the mill",
		"Сторож. От балки у дороги отщепите клин для жернова. Без него колесо не пойдёт.",
		"Guard. Cut a wedge from the timber by the road or the mill will not turn.",
		"Мельница снова работает. В Брундизии будет больше полбы.",
		"The mill turns again. Brundisium will have more spelt."
	],
	"pilots":
	[
		"Уксус для гребцов",
		"Vinegar for the rowers",
		"Бронник. У воды дурной привкус. Передайте кузнецу уксус для питья.",
		"Armourer. The water tastes foul. Bring vinegar to the smith for the men’s drink.",
		"Кузнец разлил кислое питьё по флягам гребцов.",
		"The smith shares out the sour drink among the oarsmen."
	],
	"ration":
	[
		"Дополнительный паёк",
		"An extra ration",
		"Пекарь. У причала дети грузчиков. Купите полбу у Авла и передайте лодочнику.",
		"Baker. The porters’ children are on the quay. Buy spelt from Aulus for the boatman.",
		"Лодочник делит полбу на четыре порции. Дети получат ужин.",
		"The boatman portions out four suppers."
	],
	"vineyard":
	[
		"Граница участка",
		"Boundary dispute",
		"Сосед. Моя мать купила землю ещё до войны. Проверьте запись у старой межи.",
		"Neighbour. Mother bought this plot before the war. Check the deed by the old boundary.",
		"На воске сохранилась мера участка. Вы возвращаете семье полосу виноградника.",
		"The wax still bears the measure. A strip of vines goes back to the family."
	],
	"wax":
	[
		"Неизвестный наследник",
		"Unknown heir",
		"Горожанин. Брат оставил сына в Галлии. Найдите его имя в списке на краю площади.",
		"Citizen. My brother left a son in Gaul. Find his name on the roll at the edge of the square.",
		"Имя мальчика в списке. Дядя берёт его под опеку.",
		"The boy is listed. His uncle agrees to be guardian."
	],
	"exilefood":
	[
		"Ночь за стенами",
		"Beyond the walls",
		"Беглец. Мы бежали без воды. Наполните мех у колодца до смены караула.",
		"Fugitive. We left without water. Fill a skin at the well before the watch changes.",
		"Караван уходит с водой. Проводник оставляет вам перевязку.",
		"The caravan has water. The guide leaves a dressing."
	],
	"rowing":
	[
		"Холст для вёсел",
		"For the oars",
		"Гребец. Ладони в крови. Достаньте полотно у лекаря и передайте старшему на пристани.",
		"Oarsman. Our hands are bleeding. Get linen from the medic for the overseer on the quay.",
		"Старший обматывает рукояти вёсел. Отряд получает запас ткани.",
		"The overseer wraps the grips. The crew leaves you some linen."
	],
	"quay":
	[
		"Пропавший ящик",
		"The missing chest",
		"Грузчик. Подать взяли дважды. Найдите клеймо на ящике у южных лавок.",
		"Porter. They charged us twice. Look for the seal on the chest by the southern stalls.",
		"На крышке две отметки одной таможни. Сборщик возвращает лишнее.",
		"Two stamps from one office. The collector refunds the overcharge."
	],
	"quarry":
	[
		"Цена ремонта",
		"Cost of repairs",
		"Каменщик. Товарища придавило плитой. Достаньте лекарство и передайте десятнику.",
		"Mason. A slab fell on my friend. Get medicine for the foreman.",
		"Рабочий дышит ровнее. Бригада откладывает деньги для его семьи.",
		"The mason breathes more easily. His crew sets aside a purse for his family."
	],
	"oathroll":
	[
		"Два оттиска",
		"Two seals",
		"Секретарь. Сверьте печать на моём экземпляре с оттиском у входа.",
		"Clerk. Check the seal on my copy against the impression by the entrance.",
		"Трещина одна и та же. Запись примут в архив.",
		"The same flaw in both. The record will be filed."
	],
	"ferry":
	[
		"Для отставших",
		"For the stragglers",
		"Плотник. Обоз потерял последние доски. Пройдите вдоль берега к запасному настилу.",
		"Carpenter. The train lost its last boards. Walk along the bank to the spare planks.",
		"Настил годится для носилок. Раненых понесут по двое.",
		"The planks will do for stretchers. Two men can carry each casualty."
	],
	"letter":
	[
		"Печать на воске",
		"Seal on the wax",
		"У входа в палатку лежит письмо. Доставьте его часовому до выступления.",
		"Collect the letter by the tent and take it to the sentry before departure.",
		"Дом жив. Часовой узнаёт руку матери и отдаёт вам дорожные деньги.",
		"His mother is alive. He recognises her hand and pays your expenses."
	],
	"bread":
	[
		"Хлеб для раненых",
		"Bread for the wounded",
		"Узнайте у пекаря, кому нужна еда. Купите порцию полбы у Авла и отнесите её к охране.",
		"Ask the baker who needs food. Buy spelt from Aulus and take it to the guard.",
		"Страж делит полбу между ранеными. За неё заплатит община.",
		"The guard shares it among the wounded. The town pays."
	],
	"ledger":
	[
		"Исчезнувший груз",
		"Missing consignment",
		"Проверьте счёт у южных лавок. Сверьте печать с записью старейшины на севере.",
		"Check the tally at the southern stalls and compare it with the elder’s seal in the north.",
		"Клейма совпали. Вора нет, возчик отвёз зерно к другим воротам.",
		"The seals match. The carter delivered to another gate."
	],
	"pila":
	[
		"Связка дротиков",
		"Spare javelins",
		"Заберите у обоза пилумы и доставьте к переправе, пока сдерживают охрану.",
		"Take the javelins from the train to the crossing while the guard is distracted.",
		"В переднем ряду оставили один пилум для вас.",
		"The front rank kept a javelin for you."
	],
	"petitioners":
	[
		"Имена должников",
		"Names on the roll",
		"Получите жалобу у входа на форум и передайте её писцу. Обещание дать зерно заметят граждане.",
		"Collect a petition by the Forum entrance and file it with the clerk. Citizens remember the promise of grain.",
		"Писец вписал ещё три семьи. Имя поручителя теперь знают на площади.",
		"The clerk enrols three families. Your name is known in the square."
	],
	"watch":
	[
		"Последняя смена",
		"Last watch",
		"Возьмите пароль в лагере и пройдите к оставленному дозору на левом краю.",
		"Collect the watchword in camp and reach the exposed left picket.",
		"По паролю вас пропустили. Часть дозора успела отойти.",
		"The picket accepts the word. Several men escape."
	],
	"line":
	[
		"Место в строю",
		"Place in the line",
		"Примите распоряжение у правого крыла и укажите место сбора у резерва.",
		"Receive orders on the right wing and mark the rally point near the reserve.",
		"Резерв собран. Товарищи делятся дротиками.",
		"The reserve gathers and shares its javelins."
	]
}
var shop := -1
var g


func tr2(ru, en):
	return en if g.options.english else ru


func open(game, id):
	g = game
	var m = g.mission
	var s = m.story
	var ui = g.hud
	var lang := int(g.options.english)
	if id in ["inventory", "emporium", "repair"]:
		shop = -1
		if id == "emporium":
			shop = m.vendor()
			if shop < 0:
				return
		elif id == "repair":
			if ui.page != "journal" or not s.service or s.stage not in [5, 6, 7, 15, 16, 17]:
				return
			shop = Market.JOURNAL
		ui.start("goods")
		ui.panel.setup(g, shop)
	elif id == "tasks":
		ui.start(id)
		ui.label(tr2("Поручения", "Commissions"), 30, true, ui.GOLD)
		ui.label(m.arc.goal(m, lang == 1) if m.arc else ui.word("q" + str(s.stage)), 21)
		var list = Jobs.available(s)
		if not list:
			ui.label(tr2("Здесь нет новых поручений.", "No commissions in this area."))
		for key in list:
			var done = s.cargo.jobs.get(key, 0) == 2
			ui.label(LABELS[key][4 + lang if done else 2 + lang], 18)
			ui.button(
				"track_" + key,
				(
					("✓  " if done else "◆  " if s.cargo.tracking == key else "")
					+ LABELS[key][lang]
					+ "    ·    "
					+ str(Jobs.ROWS[key][3])
				),
				not done
			)
		if s.cargo.tracking:
			ui.button("track_", tr2("Следить за основной целью", "Track main objective"))
		ui.button("map")
		ui.button("pause", "back")
	elif id == "map":
		ui.start(id)
		ui.label(tr2("Путь XIII легиона", "Route of the Thirteenth"), 27, true, ui.GOLD)
		var names = (
			[
				["Рубикон", "Аримин", "Корфиний", "Брундизий", "Рим", "Диррахий", "Фарсал"],
				[
					"Rubicon",
					"Ariminum",
					"Corfinium",
					"Brundisium",
					"Rome",
					"Dyrrachium",
					"Pharsalus"
				]
			][lang]
			. duplicate()
		)
		var place = 0
		for stage in [5, 9, 13, 15, 19, 22]:
			if s.stage >= stage:
				place += 1
		names[place] = "◆ " + names[place]
		ui.label(m.arc.title(lang == 1) if m.arc else "   ›   ".join(names), 17)
		if not m.navy:
			var map = preload("res://ui/map.gd").new()
			map.m = m
			map.custom_minimum_size = Vector2(650, 320)
			ui.panel.add_child(map)
			ui.label(
				tr2(
					"Белый · вы      Золото · цель      Синий · торговец      Зелёный · поручение",
					"White · you     Gold · goal     Blue · trader     Green · commission"
				),
				16
			)
		ui.button("tasks")
		ui.button("pause", "back")
	elif id == "commission":
		var key = Jobs.nearby(m)
		if key == "":
			return
		var ok = Jobs.step(m, key)
		if m.unsaved:
			return
		g.page("play")
		ui.toast(
			(
				LABELS[key][4 + lang if s.cargo.jobs.get(key, 0) == 2 else 2 + lang]
				if ok
				else tr2(
					"Нет нужного товара. Проверьте поручение и посетите лавку.",
					"Missing supplies. Check the commission and visit a merchant."
				)
			)
		)
	elif id.begins_with("track_"):
		s.cargo.tracking = id.trim_prefix("track_")
		if m.checkpoint():
			g.page("play")
	elif ui.page == "goods":
		ui.panel.command(id)
