extends RefCounted
# Optional outcomes live under distinct IDs. Old terminal saves are still valid.
const POMPEY = ["reserve", "wedge", "capitol"]
const MAP = {
	"reserve":
	[
		1,
		"pharsalus",
		7.,
		"pompey",
		"wedge",
		["I   /   ALTERNATIVA · Обход", "I   /   ALTERNATIVA · The detour"],
		[
			"Вымысел. Сыграйте утро при Фарсале на стороне Помпея. Отряд Лабиена ищет обход, пока пыль скрывает правое крыло Цезаря.",
			"Fiction. Play the morning of Pharsalus on Pompey’s side. Dust hides Caesar’s right wing as Labienus searches for a way round."
		],
		[
			"Разведчик. Впереди ждут когорты с пилумами. Дай мне время отметить тропу для конницы.",
			"Scout. Cohorts with pila are waiting ahead. Give me time to mark a track for the horse."
		],
		[
			["escort", 4, "Выведите проводника к гребню", "Bring the guide to the ridge", -5, -9],
			[
				"field",
				-4,
				-12,
				"Отметьте брод за резервом",
				"Mark the ford behind the reserve",
				"stake",
				"Groma"
			],
			[
				"take",
				5,
				-4,
				"Подберите приказ на табличке",
				"Recover the order on a tablet",
				"Нахожу на воске четыре черты. Копья четвёртой линии встретят всадников у дороги. Брод пока свободен.",
				"Four strokes on the wax. The fourth line will meet the horsemen on the road. The ford is still open."
			],
			["talk", 3, "Сообщите трибуну об обходе", "Report the detour to the tribune", "ford"]
		]
	],
	"wedge":
	[
		1,
		"pharsalus",
		11.,
		"pompey",
		"capitol",
		["I   /   ALTERNATIVA · Четвёртая линия", "I   /   ALTERNATIVA · The fourth line"],
		[
			"Знамя над бродом видно из долины. Всадники ждут, пока пехота свяжет боем резерв Цезаря.",
			"The standard over the ford can be seen from the valley. The cavalry wait for our infantry to engage Caesar’s reserve."
		],
		[
			"Легат. Закройте дорогу с холма и удержите выход. Сигнал коннице дам, когда увижу орла.",
			"Legate. Block the road down from the hill and hold the crossing. I will signal the cavalry when I see the eagle."
		],
		[
			["order", 0, 2, "Прикажите прикрыть брод", "Order a defence of the ford", 1],
			[
				"guard",
				1,
				-5,
				"Удержите дорогу от когорт Цезаря",
				"Hold the road against Caesar’s cohorts",
				5,
				15.
			],
			["banner", -4, -11, "Возьмите орла на склоне", "Recover the eagle on the slope"],
			["exit", 5, -15, "Подайте сигнал коннице Лабиена", "Signal the cavalry of Labienus"]
		]
	],
	"capitol":
	[
		1,
		"curia",
		13.,
		"pompey",
		"",
		["I   /   ALTERNATIVA · Условия Помпея", "I   /   ALTERNATIVA · Pompey’s terms"],
		[
			"В этой истории конница обошла резерв. Цезарь сдался, получив обещание сохранить жизнь своим солдатам.",
			"In this account the cavalry turned the reserve. Caesar surrendered in return for a promise that his soldiers would live."
		],
		[
			"Рим. Сенаторы уже делят имения побеждённых. В курии ждут человека, который видел, как была дана клятва.",
			"Rome. Senators are already dividing the estates of the defeated. The house awaits a witness to the oath."
		],
		[
			[
				"field",
				4,
				-11,
				"Скрепите показания своей печатью",
				"Seal the testimony with your signet",
				"writ",
				"Tablets"
			],
			[
				"escort",
				3,
				"Проведите свидетеля к сенаторам",
				"Take the witness before the Senate",
				2,
				-8
			],
			["talk", 4, "Подтвердите клятву перед Сенатом", "Reaffirm your pledge to the Senate", "clemency"],
			[
				"field",
				-4,
				4,
				"Выставьте решение Сената у дверей",
				"Post the Senate’s decree at the doors",
				"post",
				"Tablets"
			]
		]
	],
	"surety":
	[
		6,
		"cydnus",
		18.,
		"antony",
		"signals",
		["VI   /   Тарс · Залог капитана", "VI   /   Tarsus · The captain’s bond"],
		[
			"Антоний, писец внёс гребцов в залог за долг капитана. Деньги из Египта ещё в пути. Выслушайте обе стороны.",
			"Antony, a scribe has pledged the rowers against their captain’s debt. The money from Egypt is still at sea. Hear both sides."
		],
		[
			"От решения зависит, кто пойдёт с первым караваном. Охранная грамота позволит свидетелю пройти мимо сборщиков.",
			"Your decision will determine who sails with the first convoy. A safe conduct will get the witness past the collectors."
		],
		[
			[
				"escort",
				4,
				"Проводите гребца к хранителю печати",
				"Escort the rower to the keeper of the seal",
				-5,
				-12
			],
			[
				"take",
				4,
				-4,
				"Сверьте имена с долговой записью",
				"Check the names against the bond",
				"В старой записи заложены снасти. Слово «гребцы» вдавлено в свежий слой воска.",
				"The first record pledges the rigging. The word ‘rowers’ was pressed into fresh wax."
			],
			["talk", 3, "Отдайте приказ о залоге", "Rule on the bond", "bondage"],
			[
				"staff",
				0,
				0,
				"Назначьте двух смотрителей пристани",
				"Assign two quay officials",
				"Linen",
				"Tablets",
				"Pail"
			]
		]
	],
	"basin":
	[
		6,
		"brundisium",
		8.,
		"agrippa",
		"harpax",
		["VI   /   Гавань Юлия · 37 до н. э.", "VI   /   Portus Julius · 37 BC"],
		[
			"Агриппа, шторм сорвал вехи в канале к Лукринскому озеру. Поднимите лот и сравните три промера, пока не вернулся прилив.",
			"Agrippa, the storm tore out the markers in the channel to Lake Lucrinus. Raise the lead and check three soundings before the tide returns."
		],
		[
			"Плотник. Полные суда сядут на мель на трёх локтях. На длинном пути глубже, но там ещё нет сигнальных огней.",
			"Shipwright. At three cubits a laden ship will run aground. The longer route is deeper, but no lamps mark it yet."
		],
		[
			[
				"field",
				2,
				3,
				"Поднимите лот воротом",
				"Raise the lead with the windlass",
				"turn",
				"Windlass"
			],
			["sound", 0, 0, "Промерьте фарватер у трёх вех", "Sound the channel at three stakes"],
			[
				"talk",
				3,
				"Передайте глубины кормчему",
				"Report the depths to the helmsman",
				"channel"
			],
			[
				"exit",
				0,
				-15,
				"Откройте проход учебной эскадре",
				"Open the passage to the training squadron"
			]
		]
	],
	"harpax":
	[
		6,
		"boarding",
		14.,
		"agrippa",
		"naulochus",
		["VI   /   Испытание гарпага", "VI   /   Testing the harpax"],
		[
			"Новый крюк Агриппы цепляется за борт. Если противник перережет канат, абордаж сорвётся.",
			"Agrippa’s new grapnel catches on the rail. If the enemy cut the line there will be no boarding."
		],
		[
			"Старший гребец. Испытаем орудие под нагрузкой. В гавани только одна свободная смена. Реши, на какое судно её поставить.",
			"Head oarsman. We will put the engine under strain. Only one crew is free in the harbour. Decide which ship will get them."
		],
		[
			[
				"field",
				-4,
				3,
				"Укрепите лафет у борта",
				"Brace the mounting by the rail",
				"post",
				"Planks"
			],
			[
				"field",
				4,
				-8,
				"Подтяните учебную цель к борту",
				"Winch the practice target alongside",
				"turn",
				"Windlass"
			],
			[
				"escort",
				3,
				"Покажите кормчему место зацепа",
				"Show the helmsman where the hook caught",
				2,
				-14
			],
			[
				"talk",
				4,
				"Распределите оставшихся гребцов",
				"Assign the remaining oarsmen",
				"rigging"
			]
		]
	],
	"wake":
	[
		7,
		"brundisium",
		17.,
		"antony",
		"",
		["VII   /   ALTERNATIVA · Первый караван", "VII   /   ALTERNATIVA · The first convoy"],
		[
			"Брундизий. Первый караван прибыл из Александрии. На пристани требуют доказать, что договор исполнят обе стороны.",
			"Brundisium. The first convoy from Alexandria has arrived. The quay demands proof that both parties will honour the treaty."
		],
		[
			"Посол. На берегу ждут семьи гребцов. Покажи, на чьё имя записали их плату.",
			"Envoy. The oarsmen’s families wait ashore. Show them the name under which their wages were entered."
		],
		[
			["cargo", 4, -10, "Снимите с судна плату за ремонт", "Unload the payment for repairs"],
			["drop", -4, 0, "Рассчитайтесь с плотниками", "Pay the shipwrights"],
			[
				"field",
				1,
				-6,
				"Поднимите отремонтированный трап",
				"Raise the repaired gangway",
				"turn",
				"Windlass"
			],
			[
				"exit",
				0,
				-15,
				"Пропустите первый караван к Риму",
				"Let the first convoy leave for Rome"
			]
		]
	],
	"arrears":
	[
		8,
		"rostra",
		9.,
		"octavian",
		"",
		["VIII   /   ALTERNATIVA · Первая выплата", "VIII   /   ALTERNATIVA · The first payment"],
		[
			"Прошёл месяц. Консулы впервые платят жалование от имени Республики. Ветераны отказываются снять охрану с кассы.",
			"One month on, the consuls are paying the army in the Republic’s name for the first time. Veterans refuse to leave the pay chest."
		],
		[
			"Счётчик. Если документы останутся в курии, ни один ветеран не поверит, что деньги дошли до нас.",
			"Teller. While those papers stay in the house, not a veteran will believe that we received the money."
		],
		[
			[
				"escort",
				3,
				"Проведите квестора к кассе",
				"Escort the quaestor to the pay chest",
				4,
				-12
			],
			[
				"guard",
				3,
				-8,
				"Удержите кассу до конца расчёта",
				"Hold the chest until the last payment",
				4,
				12.
			],
			["field", -4, 2, "Скрепите расписки печатью", "Seal the receipts", "post", "Tablets"],
			["exit", 0, -15, "Отпустите караул консулов", "Dismiss the consular guard"]
		]
	]
}
const VOTES = {
	"ford":
	[
		"У брода мы потеряем время. Если отвести туда лучников, пехоте придётся дольше держать дорогу.",
		"The ford will cost time. If the archers go with the horse, the infantry must hold the road longer.",
		["Лучников на дорогу", "Cover the road", 0, 0, 1, 0, -1],
		["Лучников к броду", "Cover the ford", 0, 1, 0, 0, 0]
	],
	"clemency":
	[
		"Ты обещал пощадить пленных, Магн. Распространяется ли клятва на их дома и землю?",
		"Magnus, you pledged to spare the prisoners. Does your oath cover their homes and land?",
		["Защитить семьи от конфискаций", "Protect the families", 2, -1, 1, 1, 0],
		["Оставить имения Сенату", "Leave the estates to the Senate", -2, 2, -1, -1, 3]
	],
	"bondage":
	[
		"Капитан не может расплатиться. Кто возьмёт на себя его долг?",
		"The captain cannot pay. Who will assume the debt?",
		["Выкупить расписки из казны", "Redeem the bonds", 2, -1, 0, 1, -1],
		["Взять в залог снасти капитана", "Hold the captain’s rigging", 0, 1, 0, 0, 1]
	],
	"channel":
	[
		"У ближней вехи три локтя, у дальней семь. Короткий путь годится лишь для пустых лодок.",
		"Three cubits by the near stake, seven at the far one. The short passage will take only empty boats.",
		["Осветить глубокий проход", "Light the deep passage", 0, 0, 1, 1, -1],
		["Разгрузить галеры на мели", "Lighten the galleys", 1, 1, 0, 0, 1]
	],
	"rigging":
	[
		"Сменных гребцов хватит на одно судно. Кому они нужнее?",
		"One relief crew remains. Where should they serve?",
		["На флагмане у Навлоха", "On the flagship", 0, 0, 1, 0, 0],
		["На судах охранения", "With the escorts", 1, 0, 0, 1, 0]
	]
}
