extends RefCounted
const MAP = {
	"settlement":
	[
		8,
		"curia",
		11.,
		"octavian",
		"marble",
		["VIII   /   Январь · 27 до н. э.", "VIII   /   January · 27 BC"],
		[
			"Октавиан вернулся в Рим триумфатором. Войска ждут расчёта. Сенаторы гадают, что останется от их власти.",
			"Octavian has returned in triumph. His soldiers want their pay. Senators wonder what powers they will retain."
		],
		[
			"Слова для Сената. Я возвращаю вам ведение дел. Оставьте мне на время лишь провинции, где стоят легионы.",
			"A speech to the Senate. I return affairs of state to you. Entrust me for a time with the provinces that need legions."
		],
		[
			[
				"talk",
				3,
				"Предложите Сенату раздел полномочий",
				"Propose a division of powers",
				"mandate"
			],
			[
				"take",
				5,
				-12,
				"Примите постановление Сената",
				"Receive the senatorial decree",
				"Сенат нарекает Октавиана Августом. Принципат складывался постепенно, республиканские магистратуры сохранились.",
				"The Senate grants Octavian the name Augustus. The Principate evolved gradually. Republican magistracies remained."
			],
			["exit", 0, -16, "Выйдите к ожидающим гражданам", "Address the waiting citizens"]
		]
	],
	"marble":
	[
		8,
		"augusta",
		15.,
		"augustus",
		"aqueduct",
		["VIII   /   Рим Августа · 2 до н. э.", "VIII   /   Augustan Rome · 2 BC"],
		[
			"Открыт новый форум с храмом Марса Мстителя. Бывшие фронтовики и строители занимают очередь к чиновникам.",
			"The new forum and temple of Mars Ultor have opened. Veterans and builders queue to meet the magistrates."
		],
		[
			"Походы обходятся дорого. Городским кварталам нужны вода и ночная охрана.",
			"Campaigns are costly. Rome’s districts need water and a night watch."
		],
		[
			[
				"take",
				-6,
				1,
				"Проверьте счёт строительной артели",
				"Audit the builders’ accounts",
				"Подрядчик получил всю сумму, а воду подвели лишь к двум фонтанам. Остаток возвращён в казну.",
				"The contractor took full payment but supplied just two fountains. The unspent funds return to the treasury."
			],
			["talk", 4, "Выберите городскую реформу", "Set an urban priority", "reform"],
			["exit", 5, -15, "Проводите посыльного на Рейн", "Dispatch a courier to the Rhine"]
		]
	],
	"saltus":
	[
		8,
		"germania",
		16.,
		"augustus",
		"accounts",
		["VIII   /   Тевтобургский лес · 9 н. э.", "VIII   /   Teutoburg Forest · AD 9"],
		[
			"Вар ведёт три легиона к зимним квартирам. Арминий покинул колонну под предлогом сбора союзников.",
			"Varus is leading three legions to winter quarters. Arminius has left the column, ostensibly to gather allies."
		],
		[
			"Мы отрезаны. Не стойте на месте. Спасите донесение, пусть хотя бы на Рейне узнают о засаде.",
			"We are cut off. Keep moving. Get the dispatch through before the ambush reaches the Rhine."
		],
		[
			[
				"take",
				-5,
				-4,
				"Найдите сумку гонца",
				"Search the courier’s bag",
				"Вар ранен. От строя остались отдельные отряды. Путь назад ещё открыт.",
				"Varus is wounded. Only scattered detachments remain. The way back is still open."
			],
			["escape", 5, 8, "Уходите с донесением на юг", "Escape south with the dispatch", 5]
		]
	],
	"nola":
	[
		9,
		"nola",
		17.,
		"augustus",
		"witnesses",
		["IX   /   Нола · август 14 н. э.", "IX   /   Nola · August AD 14"],
		[
			"Три легиона Вара погибли. Тиберий укрепил границу и разделил полномочия с приёмным отцом.",
			"Varus lost all three legions. Tiberius secured the frontier and shared authority with his adoptive father."
		],
		[
			"Август тяжело болен. Из спальни вынесли запечатанные наставления. Ливия велит вызвать Тиберия.",
			"Augustus is gravely ill. Sealed instructions arrive from his chamber. Livia summons Tiberius."
		],
		[
			["escort", 4, "Сопроводите вестника Ливии", "Accompany Livia’s messenger", -4, -14],
			[
				"talk",
				3,
				"Определите порядок оглашения письма",
				"Decide how to announce the letter",
				"letter"
			],
			[
				"cargo",
				5,
				-8,
				"Заберите запечатанные таблички",
				"Take custody of the sealed tablets"
			],
			["drop", -5, 6, "Передайте завещание сопровождающим", "Deliver the will to the escort"]
		]
	],
	"accession":
	[
		9,
		"curia",
		10.,
		"tiberius",
		"rhine",
		["IX   /   Рим · сентябрь 14 н. э.", "IX   /   Rome · September AD 14"],
		[
			"19 августа Август умер в Ноле. Консулы и командиры присягнули Тиберию. Теперь слово за Сенатом.",
			"Augustus died at Nola on 19 August. The consuls and commanders swore to Tiberius. Now the Senate speaks."
		],
		[
			"Сенаторы просят принять всю тяжесть управления. На Рейне и в Паннонии войска требуют сократить сроки службы.",
			"Senators urge Tiberius to bear the full burden of office. On the Rhine and in Pannonia soldiers demand shorter service."
		],
		[
			[
				"talk",
				4,
				"Примите полномочия и ответьте войскам",
				"Accept office and answer the troops",
				"stipend"
			],
			["exit", 1, -16, "Передайте распоряжение Германику", "Send instructions to Germanicus"]
		]
	],
	"rhine":
	[
		10,
		"germania",
		10.,
		"germanicus",
		"causeway",
		["Эпилог   /   За Рейном · 15–16 н. э.", "Epilogue   /   Beyond the Rhine · AD 15–16"],
		[
			"Германик восстановил дисциплину. Походы против Арминия привели римлян на место гибели легионов Вара.",
			"Germanicus restored order. Campaigns against Arminius brought the Romans to the site of Varus’ defeat."
		],
		[
			"Предайте останки товарищей земле. За валом ищите орла, утраченного шесть лет назад.",
			"Bury our comrades. Beyond the rampart, look for the eagle lost six years ago."
		],
		[
			[
				"take",
				-5,
				1,
				"Соберите останки у насыпи",
				"Gather remains by the mound",
				"По словам Тацита, Германик первым положил дёрн на могильный холм.",
				"Tacitus reports that Germanicus laid the first turf on the burial mound."
			],
			[
				"fight",
				3,
				-12,
				"Откройте проход через укрепления",
				"Force a passage through the defences",
				5
			],
			["banner", 3, -16, "Разыщите орла легиона", "Recover a legionary eagle"],
			["exit", 0, 6, "Вынесите орла к переправе", "Bring the eagle back to the crossing"]
		]
	],
	"procession":
	[
		10,
		"augusta",
		11.,
		"germanicus",
		"",
		["Эпилог   /   Триумф · 26 мая 17 н. э.", "Epilogue   /   Triumph · 26 May AD 17"],
		[
			"Тиберий отозвал Германика. Рим встречает победителя. Вместе с ним в колеснице едут его дети.",
			"Tiberius recalled Germanicus. Rome welcomes him in triumph. His children ride with him in the chariot."
		],
		[
			"За Рейном не осталось новой провинции. Вернулись знамёна. Семьям погибших пора назвать имена.",
			"There is no new province beyond the Rhine. The standards have come home. It is time to read the names of the fallen."
		],
		[
			["banner", 3, 4, "Примите возвращённого орла", "Receive the recovered eagle"],
			[
				"exit",
				0,
				-16,
				"Пронесите орла к храму Марса",
				"Carry the eagle to the temple of Mars"
			]
		]
	]
}
const VOTES = {
	"mandate":
	[
		"Сенат уступает вам командование в неспокойных провинциях. Кому доверите проверку сборов?",
		"The Senate grants you the troubled provinces. Who will supervise the revenues?",
		["Сенатской комиссии", "Senatorial commission", 1, 3, -1, 1, 1],
		["Своим уполномоченным", "Personal agents", 0, -1, 2, -1, 3]
	],
	"reform":
	[
		"На всё денег не хватит. Какое дело поручить городским магистратам?",
		"Funds are limited. What should the magistrates undertake?",
		["Проложить водовод", "Build an aqueduct", 3, 0, 0, 1, -2],
		["Набрать ночную стражу", "Recruit a night watch", 1, 0, 2, 0, 0]
	],
	"letter":
	[
		"Печать императора ещё цела. Кто должен первым услышать его волю?",
		"The imperial seal is intact. Who should first hear the emperor’s will?",
		["Сенат при свидетелях", "Senate before witnesses", 1, 2, 0, 1, 0],
		["Командиры преторианцев", "Praetorian officers", 0, -1, 2, 0, 0]
	],
	"stipend":
	[
		"Ветераны требуют увольнения. На Рейне Германик ждёт решения о выплатах.",
		"Veterans demand discharge. Germanicus awaits a ruling on pay.",
		["Выплатить из казны", "Pay from the treasury", 1, -1, 3, 1, -3],
		["Поручиться перед войсками", "Guarantee future payment", 0, 2, -1, -1, 0]
	]
}
