extends RefCounted
# Entirely fictional. Only the alternate route can enter these episodes.
const MAP = {
	"refuge":
	[
		4,
		"sabina",
		17.,
		"caesar",
		"truce",
		["IV   /   ALTERNATIVA · Сабинские горы", "IV   /   ALTERNATIVA · Sabine Hills"],
		[
			"Вымышленная развилка. Получив обе улики, Цезарь отменил заседание. Караул вывел его через сады.",
			"An imagined turn. With both clues in hand Caesar called off the meeting. The watch led him through the gardens."
		],
		[
			"Диктатор жив. В загородный дом прибыли посланники. Вместе с ними в сад проникли люди заговорщиков.",
			"The dictator lives. Envoys have come to the villa. The conspirators’ men slipped into the orchard with them."
		],
		[
			[
				"escort",
				4,
				"Спрячьте свидетеля у виноградника",
				"Hide the witness by the orchard",
				6,
				-9
			],
			["fight", -4, -12, "Отразите налёт на виллу", "Repel the attack on the farm", 4],
			["talk", 3, "Предложите условия Сенату", "Make an offer to the Senate", "resign"]
		]
	],
	"truce":
	[
		5,
		"curia",
		13.,
		"caesar",
		"mutiny",
		["V   /   ALTERNATIVA · Соглашение", "V   /   ALTERNATIVA · Compact"],
		[
			"В этой версии событий Цезарь сложил диктатуру и усыновил Октавия при жизни. Антоний потребовал командование на Востоке.",
			"In this account Caesar resigned the dictatorship and adopted Octavius in his lifetime. Antony demanded the eastern command."
		],
		[
			"Проскрипций нет. Чтобы выдать жалование, придётся договориться с теми, кого вы вчера обвиняли в измене.",
			"There are no proscriptions. To pay the legions you must negotiate with men you accused of treason yesterday."
		],
		[
			[
				"talk",
				4,
				"Договоритесь с представителями Брута",
				"Negotiate with Brutus’ envoys",
				"amnesty"
			],
			["cargo", 6, -12, "Возьмите грамоту об избрании", "Collect the election writ"],
			["drop", -4, 5, "Передайте грамоту легатам", "Deliver the writ to the legates"]
		]
	],
	"mutiny":
	[
		5,
		"sabina",
		9.,
		"octavian",
		"tarsus",
		["V   /   ALTERNATIVA · Мятеж", "V   /   ALTERNATIVA · Mutiny"],
		[
			"Кассий отверг договор. Брут остался в Риме. До Филипп дело не дошло, но ветераны перекрыли дорогу на юг.",
			"Cassius rejected the compact. Brutus stayed in Rome. No battle at Philippi, but veterans block the southern road."
		],
		[
			"Цезарь удалился от дел. Его приёмный сын должен устроить колонии ветеранов. Антоний уже отплыл на Восток.",
			"Caesar has retired. His adopted son must settle the veterans. Antony has already sailed east."
		],
		[
			["order", 0, 2, "Займите оборону у дороги", "Hold the road", 1],
			["guard", 0, -4, "Защитите караван переселенцев", "Protect the settlers", 5, 15],
			["exit", 0, -15, "Откройте дорогу на юг", "Reopen the southern road"]
		]
	]
}
const VOTES = {
	"rescue":
	[
		"Вымысел. Караул у боковой двери ещё может остановить заседание. Прикажете закрыть зал?",
		"Fiction. The side door is still guarded. Shall we close the meeting hall?",
		["Предупредить Цезаря", "Warn Caesar", -1, -2, 2, 1, 0],
		["Пропустить сенаторов", "Admit the senators", 1, 2, 0, -1, 0]
	],
	"resign":
	[
		"Сенат согласится на мир, если вы откажетесь от диктатуры. Кому доверите охрану выборов?",
		"The Senate demands your resignation. Who will protect the elections?",
		["Городским магистратам", "City magistrates", 2, 3, -1, 2, 0],
		["Ветеранам легиона", "Legion veterans", 0, -1, 2, 0, 1]
	],
	"amnesty":
	[
		"Сторонники Брута готовы открыть дорогу к казне в обмен на неприкосновенность. Кому дать гарантии?",
		"Brutus’ friends offer access to the treasury in return for immunity. Whom will you protect?",
		["Всем, кто сложит оружие", "All who lay down arms", 2, 2, -1, 1, 2],
		["Только посланникам", "Only the envoys", 0, -1, 2, -1, 0]
	]
}


static func bridge() -> Array:
	return [
		[
			"Антоний стал наместником Востока. Рим пока связан договором. Клеопатра желает знать, сколько он продержится.",
			"Antony governs the East. Rome is still bound by the compact. Cleopatra wants to know how long it will last."
		],
		[
			"Отсюда обе линии сходятся. Прежние решения меняют доверие, расходы и состав отряда.",
			"The routes now converge. Earlier decisions still affect trust, costs and the strength of the escort."
		]
	]
