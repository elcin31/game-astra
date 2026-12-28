extends RefCounted
# Optional routes end at their own political settlement, before the Principate.
const EAST = ["breakout", "pharos", "treaty"]
const REPUBLIC = ["urns", "consuls"]
const ENDINGS = {
	"capitol":
	[
		["Орёл Помпея", "Pompey’s eagle"],
		[
			"Помпей вернулся в Рим победителем. Цезарь лишился командования и уехал в изгнание. Судьбу его ветеранов решили консулы.",
			"Pompey returned to Rome victorious. Caesar surrendered his command and went into exile. The consuls decided the fate of his veterans."
		]
	],
	"treaty":
	[
		["Два берега", "Two shores"],
		[
			"Антоний удержал море. В Риме сенаторы признали договор с Александрией. Октавиан вернулся частным лицом. За каждым караваном отныне идут суда обоих союзников.",
			"Antony holds the sea. The Senate has recognised the treaty with Alexandria. Octavian returns as a private citizen. Each convoy now sails with escorts from both shores."
		]
	],
	"consuls":
	[
		["Год двух консулов", "A year of two consuls"],
		[
			"На Форуме вывесили имена избранных консулов. Армии присягают им на один год. Октавиан сдал провинции. Вернутся ли легионы к старым вождям, покажут следующие выборы.",
			"The names of the elected consuls hang in the Forum. The armies swear to them for one year. Octavian has surrendered his provinces. Another election will tell if the legions still serve their former chiefs."
		]
	]
}
const MAP = {
	"harbour":
	[
		2,
		"alexandria",
		16.,
		"caesar",
		"cistern",
		["II   /   Печати царской гавани", "II   /   Seals of the royal harbour"],
		[
			"Вы — Цезарь. Пустые кувшины у дворца, а в ведомости полные склады. Вызовите счетоводов к себе или найдите их на причале.",
			"You are Caesar. The palace jars stand empty while your rolls show full stores. Summon the clerks or find them on the quay."
		],
		[
			"Двух людей хватит на два поста. Писец ответит перед Сенатом, разносчик накормит порт, откупщик пополнит казну.",
			"Two clerks can cover two posts. One reports to the Senate, another feeds the dockers, a third collects duties."
		],
		[
			[
				"staff",
				0,
				0,
				"Назначьте двух смотрителей",
				"Appoint two stewards",
				"Tablets",
				"Pail",
				"Linen"
			],
			[
				"take",
				0,
				-9,
				"Сверьте клеймо на последней амфоре",
				"Read the stamp on the last jar",
				"У клейма сколот край. Такие же черепки у колодца. Водоносы продавали запас осаждённых на рынке.",
				"The stamp has a chipped rim. Identical shards lie by the well. Water carriers have sold the garrison reserve at market."
			],
			["talk", 4, "Выслушайте водоноса", "Hear the water carrier", "dues"],
			[
				"exit",
				-4,
				-15,
				"Покажите сапёрам путь к колодцу",
				"Show the engineers the way to the well"
			]
		]
	],
	"petition":
	[
		3,
		"rostra",
		10.,
		"caesar",
		"triumph",
		["III   /   Лишняя строка · 45 до н. э.", "III   /   One line too many · 45 BC"],
		[
			"Цезарь, на вашу трибуну положили две дощечки. В обеих один дом. Писец мог ошибиться, но на сходке уже кричат о подкупе.",
			"Caesar, two tablets lie on your platform. Both list one house. A clerk may have erred, but the assembly is already crying bribery."
		],
		[
			"Моя дочь растит там сына погибшего легионера. Если её не запишут, надел получит чужой человек.",
			"My daughter is raising a dead legionary’s son there. Without her name a stranger will take the lot."
		],
		[
			[
				"escort",
				4,
				"Проведите просителя к писцу",
				"Lead the petitioner to the clerk",
				-4,
				-10
			],
			[
				"take",
				5,
				-13,
				"Поднимите старый список граждан",
				"Check the old citizenship roll",
				"Под свежим воском видно имя отца ребёнка. Соседи готовы поручиться за семью, но за ложное свидетельство их ждёт суд.",
				"The father’s name shows beneath fresh wax. Neighbours will vouch for the family at the risk of prosecution."
			],
			[
				"talk",
				3,
				"Решите, кто ответит за ошибку",
				"Decide liability for the error",
				"register"
			],
			[
				"staff",
				0,
				0,
				"Выберите двух свидетелей переписи",
				"Choose two witnesses to the census",
				"Tablets",
				"Wreath",
				"Tablets"
			]
		]
	],
	"winter":
	[
		6,
		"perusia",
		9.,
		"octavian",
		"brundisium",
		["VI   /   Ключи Перузии · 40 до н. э.", "VI   /   The keys of Perusia · 40 BC"],
		[
			"Вы — Октавиан. Ворота открыты. В списке сдавшихся мой брат значится дважды, солдатом и зачинщиком.",
			"You are Octavian. The gates are open. My brother appears twice on the surrender list, as soldier and as ringleader."
		],
		[
			"Если город останется без мельников, завтра придётся кормить его из наших обозов. Проверьте имена прежде, чем брать заложников.",
			"Without millers we must feed the town from our own wagons. Check their names before taking hostages."
		],
		[
			[
				"take",
				4,
				-11,
				"Прочтите список пленных у ворот",
				"Read the roll of prisoners",
				"Две семьи носят одно имя. У мельника след камня на кисти. У солдата шрам на плече.",
				"Two families share one name. The miller has a crushed hand. The soldier has a scar on his shoulder."
			],
			["escort", 5, "Проведите мельника к свидетелю", "Bring the miller to a witness", 3, 1],
			["talk", 3, "Распорядитесь о выкупе", "Fix the terms of ransom", "miller"]
		]
	],
	"brundisium":
	[
		6,
		"brundisium",
		15.,
		"octavian",
		"basin",
		["VI   /   Брундизий · 40 до н. э.", "VI   /   Brundisium · 40 BC"],
		[
			"Солдаты с двух сторон узнали друг друга у стен Брундизия. Если к вечеру не откроем гавань, переговоры сорвутся.",
			"Soldiers recognised old comrades across the walls at Brundisium. Unless we open the harbour by dusk the talks will fail."
		],
		[
			"Часть кораблей нужна для хлеба. На других придут гребцы. Кого оставить ждать у мола?",
			"Some ships carry grain. Others bring rowers. Who must wait outside the mole?"
		],
		[
			["talk", 3, "Согласуйте порядок разгрузки", "Agree a landing schedule", "berth"],
			[
				"staff",
				0,
				0,
				"Выберите две службы порта",
				"Staff two harbour offices",
				"Tablets",
				"Linen",
				"Planks"
			],
			["exit", 0, -16, "Встретьте послов Антония", "Meet Antony’s envoys"]
		]
	],
	"accounts":
	[
		9,
		"nola",
		11.,
		"augustus",
		"nola",
		["IX   /   Счёт державы · 14 н. э.", "IX   /   A reckoning · AD 14"],
		[
			"Август, из Рима прислали копию сводки о состоянии державы. На полях стоит сумма, которой нет в военной казне.",
			"Augustus, Rome sends a copy of the account of the state. The margin lists a sum missing from the military treasury."
		],
		[
			"Деньги обещаны семьям солдат Вара. Отказаться от обещания легко. Гораздо труднее будет послать их сыновей на Рейн.",
			"That money was promised to the families of Varus’ men. Breaking the promise is easy. Sending their sons to the Rhine will be harder."
		],
		[
			[
				"take",
				4,
				1,
				"Сличите копию со списком семей",
				"Compare the copy with the family roll",
				"Пятнадцать семей ждут уже пятую зиму. Их мужья считаются пропавшими. Пока нет свидетелей, касса не признаёт вдов.",
				"Fifteen families have waited five winters. Their men are missing. Without witnesses the paymasters will not recognise the widows."
			],
			["talk", 3, "Отдайте последнее распоряжение", "Issue your last instruction", "widows"],
			[
				"staff",
				0,
				0,
				"Доверьте копии двум хранителям",
				"Entrust copies to two custodians",
				"Tablets",
				"Wreath",
				"Linen"
			],
			["exit", 0, -4, "Оставьте бумаги Ливии", "Leave the papers with Livia"]
		]
	],
	"names":
	[
		10,
		"germania",
		12.,
		"germanicus",
		"procession",
		["Эпилог   /   Пустой щит · 16 н. э.", "Epilogue   /   The empty shield · AD 16"],
		[
			"Лагерь на Рейне. Уцелевший проводник узнал на обломке щита знак своей центурии. Он может назвать погибших.",
			"Rhine camp. A surviving guide knows the mark on a broken shield. He can name the fallen."
		],
		[
			"Трибуны уже отправили список трофеев в Рим. Осталось решить, чьи имена будут читать дома.",
			"The tribunes have sent the list of spoils to Rome. We must decide whose names will be read back home."
		],
		[
			[
				"escort",
				5,
				"Проводите старого солдата к знаку",
				"Take the veteran to the insignia",
				4,
				-7
			],
			[
				"field",
				-4,
				1,
				"Снимите оттиск знака",
				"Take an impression of the mark",
				"writ",
				"Tablets"
			],
			[
				"talk",
				3,
				"Выберите, кому везти оттиск",
				"Choose a recipient for the imprint",
				"roll"
			],
			["exit", 3, -15, "Догоните обоз Германика", "Catch up with Germanicus’ train"]
		]
	],
	"strait":
	[
		7,
		"boarding",
		7.,
		"antony",
		"actium",
		["VII   /   ALTERNATIVA · Попутный ветер", "VII   /   ALTERNATIVA · A fair wind"],
		[
			"Сигнальщик Вибий служил с людьми обеих эскадр. Сегодня ему предлагают изменить ход боя у Акция.",
			"Vibius the signalman has served with both squadrons. Today he can turn the tide at Actium."
		],
		[
			"Ставки подняты. Передайте знак тому адмиралу, за кем поведёте корабли.",
			"The stakes are set. Signal the admiral whose fleet you will lead."
		],
		[
			["field", 4, 3, "Проверьте натяжение снастей", "Test the rigging", "turn", "Windlass"],
			["talk", 3, "Определите, чей флаг поднять", "Decide whose colours to fly", "fleet_side"]
		]
	],
	"breakout":
	[
		7,
		"boarding",
		13.,
		"antony",
		"pharos",
		["VII   /   ALTERNATIVA · Прорыв", "VII   /   ALTERNATIVA · Breakout"],
		[
			"Ветер разворачивает паруса на юг. Если не выбить центр Агриппы сейчас, караван царицы попадёт под таран.",
			"The wind turns south. Break Agrippa’s centre now or the queen’s convoy will be rammed."
		],
		[
			"Между линиями остались лоцманы. Сбавьте ход у плота, подберите их и выведите флагман из пролива.",
			"Pilots are adrift between the lines. Slow down by their raft, take them aboard and get the flagship out."
		],
		[
			["order", 0, 1, "Соберите охранение", "Form a screen", 1],
			[
				"sea",
				0,
				0,
				"Потопите два корабля и выйдите из пролива",
				"Sink two ships and clear the strait",
				2
			]
		]
	],
	"pharos":
	[
		7,
		"alexandria",
		18.,
		"cleopatra",
		"treaty",
		["VII   /   ALTERNATIVA · Огонь Фароса", "VII   /   ALTERNATIVA · Beacon of Pharos"],
		[
			"Флот Октавиана рассеян, но его передовой отряд успел высадиться. Нельзя дать ему зажечь ложный огонь.",
			"Octavian’s fleet has scattered, but his advance guard has landed. Stop them lighting a false beacon."
		],
		[
			"Греческие лоцманы ждут сигнала. Удержите причал, погасите огонь и выведите лоцмана к кораблям.",
			"The Greek pilots await our signal. Hold the quay, put the fire out and bring the pilot to the ships."
		],
		[
			["guard", 0, -6, "Удержите маячный пост", "Hold the beacon", 4, 13.],
			[
				"field",
				-4,
				3,
				"Наберите воды у цистерны",
				"Draw water at the cistern",
				"fill",
				"Well"
			],
			[
				"field",
				4,
				-9,
				"Погасите ложный огонь",
				"Quench the false beacon",
				"douse",
				"Brazier"
			],
			["escort", 5, "Выведите лоцмана на мол", "Guide the pilot to the mole", 0, 5]
		]
	],
	"treaty":
	[
		7,
		"alexandria",
		11.,
		"antony",
		"",
		["VII   /   ALTERNATIVA · Два берега", "VII   /   ALTERNATIVA · Two shores"],
		[
			"Победа Антония у Акция отрезала Италию от хлеба. Послы Сената впервые готовы торговаться на равных.",
			"Antony’s victory at Actium cuts Italy off from grain. For the first time the Senate’s envoys will bargain as equals."
		],
		[
			"Можно запереть склады и ждать. Но через месяц Рим будет помнить только голод, а не статьи договора.",
			"We could lock the stores and wait. In a month Rome will remember hunger alone, and none of our terms."
		],
		[
			["talk", 3, "Согласуйте цену мира", "Set the price of peace", "grainpeace"],
			["cargo", 5, -11, "Возьмите первую меру зерна", "Collect the first measure of grain"],
			["drop", -4, 2, "Отдайте меру римскому послу", "Present the grain to Rome’s envoy"],
			["exit", 0, -15, "Скрепите договор в гавани", "Ratify the harbour treaty"]
		]
	],
	"ballot":
	[
		8,
		"curia",
		13.,
		"octavian",
		"settlement",
		["VIII   /   ALTERNATIVA · Срок власти", "VIII   /   ALTERNATIVA · Term of office"],
		[
			"Ветераны хотят расплаты за службу. Сенат предлагает деньги в обмен на настоящий отказ от провинций.",
			"The veterans demand pay. The Senate offers funds in exchange for an actual surrender of the provinces."
		],
		[
			"Октавиан, на столе две грамоты. Одна продлит вашу власть. Другая назначит свободные выборы.",
			"Octavian, there are two writs on the table. One extends your powers. The other orders free elections."
		],
		[
			[
				"take",
				3,
				-10,
				"Проверьте условия соглашения",
				"Inspect the articles",
				"Трибуны требуют, чтобы каждый консул отвечал за войско лишь год. Гарнизон уже грозит сорвать голосование.",
				"The tribunes demand that each consul command the army for just one year. The garrison threatens to break up the vote."
			],
			["talk", 3, "Дайте ответ трибунам", "Answer the tribunes", "restore"]
		]
	],
	"urns":
	[
		8,
		"rostra",
		9.,
		"octavian",
		"consuls",
		["VIII   /   ALTERNATIVA · Право голоса", "VIII   /   ALTERNATIVA · The right to vote"],
		[
			"Сторонники единоличной власти идут к помосту. Если сгорят списки, выборы придётся отложить.",
			"Partisans of sole rule are marching on the platform. Burn the rolls and the election must be delayed."
		],
		[
			"Север, спрячь урны, отрази налёт и проведи счётчика к трибунам.",
			"Severus, secure the urns, repel the attack and get the teller to the tribunes."
		],
		[
			["cargo", 4, 1, "Заберите урны для голосования", "Collect the voting urns"],
			["drop", -4, -10, "Укройте урны под портиком", "Stow the urns beneath the portico"],
			["fight", 0, -8, "Разоружите налётчиков", "Disarm the attackers", 4],
			["escort", 4, "Проведите счётчика к трибунам", "Take the teller to the tribunes", 0, 6]
		]
	],
	"consuls":
	[
		8,
		"curia",
		16.,
		"octavian",
		"",
		["VIII   /   ALTERNATIVA · Два кресла", "VIII   /   ALTERNATIVA · Two chairs"],
		[
			"Октавиан, голосование закончилось. Оба консула ждут вас в курии. Перед кем нам отчитаться в расходах?",
			"Octavian, voting has closed. Both consuls await you in the house. Who is to audit our expenditure?"
		],
		[
			"Солдаты готовы присягнуть на год. Но если первый платёж сорвётся, они потребуют вернуть прежнего командующего.",
			"The men will swear for a year. Miss the first payment and they will demand their former commander."
		],
		[
			[
				"talk",
				3,
				"Утвердите порядок контроля казны",
				"Ratify oversight of the treasury",
				"audit"
			],
			[
				"staff",
				0,
				0,
				"Назначьте двух поручителей",
				"Appoint two sureties",
				"Tablets",
				"Wreath",
				"Tablets"
			],
			[
				"exit",
				0,
				-15,
				"Сложите полномочия у кресел консулов",
				"Lay down power before the consuls"
			]
		]
	]
}
const VOTES = {
	"dues":
	[
		"Воду брали в долг, чтобы выкупить пленных. Если взыщете долг, чем платить за братьев?",
		"We borrowed the water to ransom prisoners. If you collect the debt, how can we buy our brothers back?",
		[
			"Простить долг за работу на колодце",
			"Commute the debt to work on the well",
			2,
			0,
			0,
			1,
			-1
		],
		["Взыскать с хозяина склада", "Charge the store owner", -1, 1, 0, 0, 2]
	],
	"register":
	[
		"Писец клянётся, что список принесли уже исправленным. Мне звать соседей или судить его одного?",
		"The clerk swears he received an altered roll. Shall I summon witnesses or bring him alone to trial?",
		["Принять поручительство соседей", "Accept the neighbours’ surety", 2, -1, 0, 1, 0],
		["Проверить все наделы писца", "Audit the clerk’s allotments", 0, 1, 1, 0, 1]
	],
	"miller":
	[
		"Мельник не воевал. Оставьте нам жернова. Я испеку хлеб для ваших солдат.",
		"The miller never fought. Leave us the stones and I will bake for your men.",
		["Отпустить под залог хлеба", "Release him against a grain bond", 2, -1, 1, 1, 0],
		["Назначить денежный выкуп", "Demand payment in coin", -1, 1, 0, 0, 2]
	],
	"berth":
	[
		"Если поставим хлеб впереди, гребцы проведут ночь на рейде. За лишнюю вахту придётся платить.",
		"If grain comes first the rowers must spend a night offshore. They will want extra pay.",
		["Разгрузить хлеб первым", "Land grain first", 2, 0, -1, 1, -1],
		["Принять смену гребцов", "Take on fresh rowers", -1, 0, 2, 0, 0]
	],
	"widows":
	[
		"Пять зим я храню пояс сына. Скажите, сколько ещё мне ждать человека, который видел его смерть?",
		"Five winters I have kept my son’s belt. How long must I wait for a man who saw him die?",
		["Назначить семьям содержание", "Grant the families a pension", 2, -1, 2, 1, -2],
		["Послать писца за свидетельствами", "Send a clerk to find witnesses", 0, 1, -1, 0, 0]
	],
	"roll":
	[
		"Писец оставил место для имени только одного человека. Приложим весь список?",
		"The clerk left room for a single name. Shall we attach the entire roll?",
		["Отправить копии семьям", "Send copies to the families", 2, 0, 1, 1, -1],
		["Отдать подлинник трибуну", "Give the original to the tribune", 0, 1, 0, 1, 0]
	],
	"fleet_side":
	[
		"Слева просят вёсла люди Агриппы. Справа друзья с Востока. Один флаг, Вибий. Второго поднять не успеешь.",
		"Agrippa needs oars on our left. Old friends from the East hail us on the right. One flag, Vibius. There is no time for two.",
		["Держаться Агриппы", "Stand by Agrippa", 0, 1, 0, 0, 0],
		["Прорвать строй за Антония", "Break the line for Antony", 1, -2, 1, 1, 0]
	],
	"grainpeace":
	[
		"Если мы отдадим хлеб даром, купцы откажутся снаряжать следующий караван. Кто оплатит фрахт?",
		"Give away the grain and the merchants will refuse to outfit another convoy. Who pays the freight?",
		["Оплатить первый караван из казны", "Fund the first convoy", 2, 0, 0, 1, -2],
		["Обменять хлеб на ремонт судов", "Trade grain for ship repairs", 0, 1, 1, 0, 1]
	],
	"restore":
	[
		"Откажитесь от командования. Взамен мы выплатим жалование вашим ветеранам и назначим выборы.",
		"Surrender command. We will pay your veterans and call an election.",
		["Сохранить провинции с легионами", "Retain the armed provinces", 0, -1, 2, 0, 0],
		["Передать власть выборным консулам", "Devolve power to elected consuls", 1, 2, -1, 1, 0]
	],
	"audit":
	[
		"Консулы просят ключи от казны. Трибуны требуют сначала огласить расходные книги.",
		"The consuls ask for the treasury keys. The tribunes insist the ledgers be read aloud first.",
		["Огласить счета на Форуме", "Read the accounts in the Forum", 2, -1, 0, 1, 0],
		["Поручить проверку квесторам", "Entrust the audit to quaestors", 0, 2, 0, 0, 1]
	]
}
