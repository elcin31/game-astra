extends RefCounted
# Chapter, district, local hour, commander, successor, intertitles and objectives.
const MAP = {
	"nile":
	[
		2,
		"alexandria",
		10.,
		"caesar",
		"cistern",
		["II   /   Александрия · 48–47 до н. э.", "II   /   Alexandria · 48–47 BC"],
		[
			"Помпей убит до нашего прибытия. Брат и сестра оспаривают престол Птолемеев.",
			"Pompey was murdered before we landed. Brother and sister dispute the Ptolemaic throne."
		],
		[
			"Царица добилась встречи с Цезарем. Пока двор спорит, люди Ахиллы идут к гавани.",
			"The queen secured an audience with Caesar. While the court argues, Achillas marches on the port."
		],
		[
			["talk", 3, "Примите посланника Клеопатры", "Receive Cleopatra’s envoy", "court"],
			["cargo", 6, 2, "Заберите зерно у причала", "Collect grain on the quay"],
			["drop", -5, -5, "Доставьте зерно дворцовой страже", "Supply the palace guard"],
			[
				"guard",
				0,
				-6,
				"Удержите квартал вместе со стражей",
				"Defend the palace district",
				4,
				18
			],
			["exit", 5, -15, "Передайте порт союзникам", "Hand the port to our allies"]
		]
	],
	"africa":
	[
		3,
		"thapsus",
		14.,
		"caesar",
		"hispania",
		["III   /   Тапс · 46 до н. э.", "III   /   Thapsus · 46 BC"],
		[
			"Клеопатра удержала престол. После победы над Фарнаком Цезарь высадился в Африке.",
			"Cleopatra secured her throne. After defeating Pharnaces, Caesar landed in Africa."
		],
		[
			"Войско Сципиона на равнине. Сигнал к атаке ещё не дан. Выставьте охранение.",
			"Scipio is on the plain. The advance has yet to sound. Post the pickets."
		],
		[
			["order", -4, 0, "Прикажите отряду держать рубеж", "Order the detachment to hold", 1],
			["fight", 0, -10, "Сбейте заслон на дороге", "Break the roadblock", 3],
			["exit", 3, -16, "Займите покинутый вал", "Secure the abandoned rampart"]
		]
	],
	"hispania":
	[
		3,
		"munda",
		16.,
		"caesar",
		"survey",
		["III   /   Мунда · 45 до н. э.", "III   /   Munda · 45 BC"],
		[
			"Сыновья Помпея собрали в Испании новое войско.",
			"Pompey’s sons have raised another army in Hispania."
		],
		[
			"Стрелки над дорогой. Дайте отряду обойти их, сами прикройте наступление.",
			"Bowmen above the road. Send your men around them and cover their approach."
		],
		[
			["order", 2, 3, "Отдайте приказ обойти с фланга", "Issue a flanking order", 3],
			["fight", 0, -10, "Выбейте стрелков с высоты", "Drive the archers off the ridge", 5],
			["banner", -5, -15, "Поднимите трофейное знамя", "Take the captured colours"],
			["exit", 4, 5, "Вернитесь в лагерь со знаменем", "Return to camp with the standard"]
		]
	],
	"triumph":
	[
		3,
		"curia",
		13.,
		"caesar",
		"ides",
		["III   /   Рим · 45–44 до н. э.", "III   /   Rome · 45–44 BC"],
		[
			"Триумф после испанского похода разделил Рим. В процессии несли трофеи гражданской войны.",
			"The Spanish triumph divided Rome. The spoils of a civil war passed through its streets."
		],
		[
			"Из речи диктатора. Одной победы мало. Какая жизнь ждёт ветеранов за воротами лагеря?",
			"The dictator addresses the house. Victory alone is not enough. What awaits veterans outside the camp?"
		],
		[
			["talk", 4, "Выслушайте ходатая ветеранов", "Hear the veterans’ petition", "lands"],
			["escort", 3, "Сопроводите писца к трибуне", "Escort the clerk to the dais", 0, -15],
			[
				"take",
				5,
				-12,
				"Осмотрите забытую записку",
				"Inspect the discarded note",
				"По дороге к портику Помпея укажут на человека в белом. Подписи нет.",
				"On the way to Pompey’s portico they will point to a man in white. No signature."
			]
		]
	],
	"ides":
	[
		4,
		"curia",
		9.,
		"caesar",
		"funeral",
		["IV   /   Мартовские иды · 44 до н. э.", "IV   /   The Ides of March · 44 BC"],
		[
			"15 марта. Сенаторы собираются в курии Помпея. У дверей ждут просители.",
			"15 March. Senators gather at Pompey’s curia. Petitioners wait by the doors."
		],
		[
			"Кто-то просит отвести Антония в сторону. Он не должен войти в зал вместе с Цезарем.",
			"Someone wants Antony drawn aside. He is not to enter the meeting with Caesar."
		],
		[
			[
				"take",
				-5,
				3,
				"Сверьте печать на свитке",
				"Check the seal on the scroll",
				"На воске след второго перстня. Письмо вскрывали.",
				"A second signet left an impression in the wax. The letter was opened."
			],
			[
				"take",
				5,
				-11,
				"Найдите спрятанный клинок",
				"Find the hidden blade",
				"За скамьёй ножны. Клинка нет. Время истекает.",
				"An empty scabbard behind the bench. Time is short."
			],
			["talk", 3, "Предупредите караул", "Warn the guard", "warning"]
		]
	],
	"will":
	[
		4,
		"curia",
		17.,
		"octavian",
		"pact",
		["IV   /   Завещание · 44 до н. э.", "IV   /   The will · 44 BC"],
		[
			"Цезарь убит заговорщиками. После похорон толпа требует расплаты. Антоний ведёт переговоры с Сенатом.",
			"The conspirators have killed Caesar. After the funeral the crowd cries out for vengeance. Antony negotiates with the Senate."
		],
		[
			"В завещании назван наследник. Гай Октавий вернулся из Аполлонии и принял имя Цезаря.",
			"The will names an heir. Gaius Octavius has returned from Apollonia and taken Caesar’s name."
		],
		[
			[
				"cargo",
				-5,
				0,
				"Заберите ларец с завещанием",
				"Recover the chest containing the will"
			],
			["drop", 4, -11, "Передайте ларец свидетелям", "Present the chest to the witnesses"],
			[
				"talk",
				4,
				"От имени Октавиана распорядитесь долей",
				"Dispose of Octavian’s share",
				"bequest"
			]
		]
	]
}
# Response consequences use public support, Senate, legions, political trust and the treasury.
const VOTES = {
	"court":
	[
		"Клеопатра просит провести её людей в царский квартал. Кому доверить склады?",
		"Cleopatra asks for passage into the royal district. Who will secure the stores?",
		["Египетским союзникам", "Egyptian allies", 2, 0, 0, 2, -2],
		["Римской страже", "Roman guard", 0, 1, 1, -1, 1]
	],
	"lands":
	[
		"Ветераны требуют земель. Есть пустующие участки, но казне придётся оплатить межевание.",
		"The veterans claim land. There are vacant plots, but surveying costs money.",
		["Оплатить наделы", "Fund the allotments", 1, 0, 2, 1, -3],
		["Оставить землю общинам", "Leave it to the towns", 2, 2, -1, 0, 1]
	],
	"warning":
	[
		"Доклад опоздал. Из курии доносятся крики. Кого вывести из толпы?",
		"Too late. Cries come from the curia. Who must be led to safety?",
		["Спасти посланника", "Protect the messenger", 1, 0, 0, 1, 0],
		["Увести свидетелей в Сенат", "Bring witnesses to the Senate", 0, 2, 0, 0, 0]
	],
	"bequest":
	[
		"Римлянам обещаны деньги. Антоний удерживает имущество Цезаря. Откуда взять средства?",
		"Rome was promised a bequest. Antony holds Caesar’s assets. How shall we pay?",
		["Продать личное имущество", "Sell private property", 2, 0, 0, 1, -2],
		["Занять у всадников", "Borrow from the equites", 1, 1, 0, -1, 2]
	]
}
