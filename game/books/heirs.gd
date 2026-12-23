extends RefCounted
const MAP = {
	"pact":
	[
		5,
		"curia",
		15.,
		"octavian",
		"philippi",
		["V   /   Второй триумвират · 43 до н. э.", "V   /   Second Triumvirate · 43 BC"],
		[
			"После Мутины погибли оба консула. У Октавиана легионы, но без Антония ему не одолеть Брута и Кассия.",
			"Both consuls died after Mutina. Octavian has the legions but needs Antony to defeat Brutus and Cassius."
		],
		[
			"Союз с Антонием и Лепидом узаконен. На Форуме выставлены проскрипционные списки.",
			"The alliance with Antony and Lepidus has legal force. Proscription lists have gone up in the Forum."
		],
		[
			["talk", 4, "Обсудите условия с людьми Антония", "Meet Antony’s negotiators", "pact"],
			[
				"take",
				-6,
				-10,
				"Проверьте список конфискаций",
				"Check the confiscation list",
				"Имя Цицерона уже переписано на другие таблички. У двери ждёт его вольноотпущенник.",
				"Cicero’s name is already on other tablets. His freedman waits by the door."
			],
			[
				"escort",
				3,
				"Проведите вольноотпущенника к выходу",
				"Lead the freedman to safety",
				4,
				6
			]
		]
	],
	"philippi":
	[
		5,
		"philippi",
		8.,
		"antony",
		"tarsus",
		["V   /   Филиппы · 42 до н. э.", "V   /   Philippi · 42 BC"],
		[
			"Антоний ведёт людей через болота, чтобы обойти Кассия. На другом крыле Брут теснит Октавиана.",
			"Antony moves through the marsh to outflank Cassius. On the other wing Brutus presses Octavian."
		],
		[
			"Держите проход до подхода второй линии. Обоз должен пересечь насыпь.",
			"Keep the causeway open until the second line arrives. The baggage train must cross."
		],
		[
			["order", -5, 1, "Отдайте приказ наступать", "Order an advance", 2],
			["guard", -3, -6, "Удержите насыпь", "Hold the causeway", 5, 15],
			[
				"banner",
				3,
				-15,
				"Верните орла из разорённого лагеря",
				"Retrieve the eagle from camp"
			],
			["exit", -4, 5, "Отведите когорту к своим", "Regroup with the main force"]
		]
	],
	"tarsus":
	[
		6,
		"alexandria",
		16.,
		"antony",
		"perusia",
		["VI   /   Тарс · 41 до н. э.", "VI   /   Tarsus · 41 BC"],
		[
			"Брут и Кассий мертвы. На Востоке Антоний вызвал Клеопатру в Тарс, требуя объяснить её действия в войне.",
			"Brutus and Cassius are dead. In the East, Antony has summoned Cleopatra to Tarsus to account for her conduct in the war."
		],
		[
			"Послы привезли реестр судов. Царица предлагает помощь на своих условиях.",
			"The ambassadors bring a register of ships. The queen offers help on her own terms."
		],
		[
			[
				"take",
				6,
				-4,
				"Изучите список судов на набережной",
				"Study the register of ships",
				"Для похода нужны гребцы, пшеница и серебро. Царица предлагает зерно и экипажи.",
				"The campaign needs oarsmen, wheat and silver. The queen offers grain and crews."
			],
			["talk", 3, "Заключите соглашение с Египтом", "Negotiate with Egypt", "east"]
		]
	],
	"perusia":
	[
		6,
		"perusia",
		18.,
		"octavian",
		"naulochus",
		["VI   /   Перузия · 41–40 до н. э.", "VI   /   Perusia · 41–40 BC"],
		[
			"Земельные конфискации привели к войне в Италии. Луций Антоний заперт в Перузии.",
			"Land seizures have led to war in Italy. Lucius Antonius is trapped in Perusia."
		],
		[
			"Прежде чем примем капитуляцию, проведите жителей через линию осады.",
			"Before the surrender, lead the townspeople through the siege lines."
		],
		[
			[
				"cargo",
				-5,
				3,
				"Возьмите припасы в осадном лагере",
				"Collect provisions from the siege camp"
			],
			["drop", 4, -11, "Оставьте хлеб у ворот", "Leave bread by the gates"],
			["escort", 4, "Выведите горожанина за вал", "Lead the townsman outside", -4, 7]
		]
	],
	"naulochus":
	[
		6,
		"boarding",
		12.,
		"agrippa",
		"donations",
		["VI   /   Навлох · 36 до н. э.", "VI   /   Naulochus · 36 BC"],
		[
			"Секст Помпей контролирует подвоз хлеба с Сицилии. Агриппа подготовил флот в гавани Юлия.",
			"Sextus Pompey controls grain shipments from Sicily. Agrippa has trained a fleet at Portus Julius."
		],
		[
			"Держите нос к выходу. Клавиша удара выпускает снаряд, уклонение даёт ускорение для тарана.",
			"Keep the bow towards the exit. Attack fires the ballista. Dodge orders a burst of speed for ramming."
		],
		[
			["talk", 3, "Назначьте сигналы для эскадры", "Arrange squadron signals", "sails"],
			[
				"sea",
				0,
				0,
				"Потопите два корабля и выйдите в море",
				"Sink two ships and reach open water",
				2
			]
		]
	],
	"donations":
	[
		6,
		"curia",
		10.,
		"octavian",
		"actium",
		["VI   /   Рим · 34–32 до н. э.", "VI   /   Rome · 34–32 BC"],
		[
			"В Александрии Антоний объявил о разделе восточных земель. Октавиан делает спор достоянием Сената.",
			"In Alexandria Antony distributed eastern territories. Octavian brings the dispute before the Senate."
		],
		[
			"Италия клянётся Октавиану. Формально войну объявят Клеопатре.",
			"Italy swears loyalty to Octavian. Formally, war will be declared on Cleopatra."
		],
		[
			["talk", 4, "Соберите голоса в Сенате", "Win support in the Senate", "oath"],
			["exit", -3, -16, "Вручите повестки консулам", "Deliver the summons to the consuls"]
		]
	],
	"actium":
	[
		7,
		"boarding",
		13.,
		"agrippa",
		"grapples",
		["VII   /   Акций · 31 до н. э.", "VII   /   Actium · 31 BC"],
		[
			"Флот Антония выходит из Амбракийского залива. Лёгкие корабли Агриппы заняли открытое море.",
			"Antony sails out of the Ambracian Gulf. Agrippa’s lighter ships hold the open sea."
		],
		[
			"Не давайте тяжёлым судам сомкнуть строй. Выведите из боя три корабля и пробейтесь к флагману.",
			"Keep the heavy ships apart. Disable three vessels and press on to the flagship."
		],
		[
			["order", 0, 1, "Дайте приказ атаковать", "Signal the attack", 2],
			[
				"sea",
				0,
				0,
				"Выведите из строя три судна и прорвитесь",
				"Sink three ships and break through",
				3
			]
		]
	],
	"grapples":
	[
		7,
		"boarding",
		15.,
		"agrippa",
		"fall",
		["VII   /   Акций · Абордаж", "VII   /   Actium · Boarding"],
		[
			"Клеопатра прошла через брешь. Антоний последовал за ней. Здесь бой продолжается.",
			"Cleopatra slipped through a gap. Antony followed her. The battle here goes on."
		],
		[
			"Крюки держат. Переходите по настилу и завладейте кормой.",
			"The grapples hold. Cross the planks and take the stern."
		],
		[
			["banner", -4, 3, "Поднимите штандарт", "Raise the standard"],
			["fight", 3, -9, "Захватите палубу противника", "Seize the enemy deck", 4],
			["exit", 5, -16, "Отправьте людей на берег", "Order the landing"]
		]
	],
	"fall":
	[
		7,
		"alexandria",
		17.,
		"octavian",
		"settlement",
		["VII   /   Падение Александрии · 30 до н. э.", "VII   /   Fall of Alexandria · 30 BC"],
		[
			"Октавиан вошёл в Александрию. Антоний покончил с собой, за ним последовала Клеопатра.",
			"Octavian entered Alexandria. Antony took his own life. Cleopatra followed."
		],
		[
			"Дворец опечатан. Египет переходит под власть Рима. Горожане просят защитить зернохранилища.",
			"The palace is sealed. Egypt comes under Roman rule. The city seeks protection for the granaries."
		],
		[
			[
				"escort",
				4,
				"Сопроводите хранителя складов",
				"Escort the keeper of the stores",
				6,
				-14
			],
			["talk", 3, "Определите судьбу зерна", "Settle the grain levy", "egypt"]
		]
	]
}
const VOTES = {
	"pact":
	[
		"Антоний требует общей казны. Лепид предлагает пока ограничиться совместным походом.",
		"Antony wants a common treasury. Lepidus proposes a joint campaign for now.",
		["Разделить расходы", "Share the costs", 0, -1, 1, 2, -2],
		["Сохранить отдельные кассы", "Keep separate accounts", 0, 1, 0, -1, 2]
	],
	"east":
	[
		"Клеопатра требует гарантий снабжения Египта. Что пообещать взамен?",
		"Cleopatra seeks security for Egyptian supplies. What can we promise?",
		["Охранять суда царицы", "Escort the queen’s ships", 1, -1, 0, 2, -2],
		["Предложить торговый договор", "Offer a trade agreement", 0, 1, 0, 1, 1]
	],
	"sails":
	[
		"Гребцы устали. Сменить их до боя или положиться на охранение?",
		"The rowers are exhausted. Replace them or rely on our escorts?",
		["Нанять свежую смену", "Hire a relief crew", 0, 0, 1, 0, -2],
		["Усилить охранение", "Reinforce the escorts", 0, 0, 0, 0, 0]
	],
	"oath":
	[
		"Клятва Италии принесёт людей и деньги. Кто заплатит за постройку кораблей?",
		"Italy’s oath will bring men and money. Who pays for the ships?",
		["Обложить имущих", "Tax the wealthy", 1, -2, 1, 0, 3],
		["Занять у союзников", "Borrow from allies", 0, 1, 0, -1, 1]
	],
	"egypt":
	[
		"Зерно необходимо Риму и Александрии. На чьи нужды пойдут первые поставки?",
		"Both Rome and Alexandria need grain. Who receives the first shipments?",
		["Сначала накормить город", "Feed Alexandria first", 2, -1, 0, 2, 0],
		["Наполнить закрома Рима", "Fill Rome’s stores", 1, 2, 0, -1, 2]
	]
}
