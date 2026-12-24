extends RefCounted
# Optional prologues for the strategic routes. No rewards on skip or replay.
const TAKES = {
	"onward":
	[
		"ARIMINVM",
		[
			"В Аримине трибуны уже ждут Цезаря. Войско просит зерна, но городу тоже предстоит пережить зиму.",
			"The tribunes await Caesar at Ariminum. The army needs grain, but the town must survive the winter."
		],
		[
			"Купите хлеб у пекаря или потребуйте реквизиции. Цена этого решения станет ясна у Корфиния.",
			"Buy supplies at the bakery or demand a levy. The cost of this choice will be felt at Corfinium."
		]
	],
	"depart":
	[
		"CORFINIVM",
		[
			"Домицию приказано оставить город. Вместо отступления его когорты разбирают мост.",
			"Domitius has orders to leave the town. Instead his cohorts are tearing up the bridge."
		],
		[
			"До подхода наших сил удержите переправу. Метните пилум прежде, чем сойдутся щиты.",
			"Hold the crossing until help arrives. Throw your pilum before the shields meet."
		]
	],
	"embark":
	[
		"BRVNDISIVM",
		[
			"Теперь вы кормчий Помпея. У мола растут заграждения. К ночи выхода может уже не быть.",
			"You now command a Pompeian ship. The barrier by the pier grows longer. By nightfall the passage could be closed."
		],
		[
			"Держите нос к выходу. Бейте по понтонам. По вашему сигналу корабли охранения остановятся или пойдут следом.",
			"Point the bow towards open water. Target the rafts. Your escorts will halt or follow on your signal."
		]
	],
	"rome":
	[
		"ROMA",
		[
			"Помпей ушёл за Адриатику. Цезарь вернулся в Рим, где народный трибун преградил путь к казне.",
			"Pompey is across the Adriatic. Back in Rome, a tribune has barred Caesar’s way to the treasury."
		],
		[
			"Писец просит выслушать тех, кого коснётся указ. Не все прошения можно удовлетворить.",
			"The clerk asks you to hear those affected by the decree. There is too little to satisfy everyone."
		]
	],
	"east":
	[
		"DYRRHACHIVM",
		[
			"Под Диррахием войско Помпея прорвало наши укрепления. На дороге к морю остался орёл.",
			"At Dyrrachium Pompey broke through our lines. The eagle lies on the coast road."
		],
		[
			"Заберите его и отходите. Победа здесь уже невозможна.",
			"Recover the eagle and withdraw. The day is lost."
		]
	],
	"plain":
	[
		"PHARSALVS",
		[
			"Помпей выставил конницу на левом крыле. Цезарь снимает когорты с третьей линии.",
			"Pompey masses his horsemen on the left. Caesar draws cohorts from the third line."
		],
		[
			"Займите место в резерве. Ударьте по всадникам, когда они начнут обход.",
			"Take your place in reserve. Strike the horsemen as they begin to turn our flank."
		]
	]
}


static func open(g, id: String):
	var state = g.mission.story.saga
	if not state or id in state.seen:
		return
	var data = TAKES[id]
	var lang = int(g.options.english)
	g.director.begin(g, id, data[0], [data[1][lang], data[2][lang]], g.mission.leader)
