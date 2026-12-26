extends RefCounted
# Each new episode owns its own step numbers. Existing v4 checkpoint IDs remain stable.
const MAP = {
	"cistern":
	[
		2,
		"alexandria",
		18.1,
		"caesar",
		"africa",
		["II   /   Солёная вода · 47 до н. э.", "II   /   Brackish water · 47 BC"],
		[
			"Ночью солдаты нашли в цистернах солёную воду. В квартале вспыхнул склад канатов.",
			"The soldiers tasted salt in the cisterns. A rope store is burning nearby."
		],
		[
			"Лодочник. Там, под мостовой, есть пресная жила. Дайте мне людей с заступами.",
			"Boatman. There is fresh water under the paving. Lend me men with spades."
		],
		[
			[
				"field",
				-4,
				3,
				"Раскопайте колодец у колоннады",
				"Dig a well by the colonnade",
				"dig",
				"Well"
			],
			[
				"field",
				-4,
				3,
				"Поднимите ведро из колодца",
				"Draw water from the well",
				"fill",
				"Well"
			],
			[
				"field",
				5,
				-10,
				"Залейте огонь у склада канатов",
				"Douse the rope store fire",
				"douse",
				"Crate"
			],
			["talk", 5, "Решите, кому достанется вода", "Decide who gets the water", "spring"],
			["escort", 4, "Доведите лодочника до причала", "Bring the boatman to the quay", 6, 4]
		]
	],
	"survey":
	[
		3,
		"sabina",
		10.,
		"caesar",
		"triumph",
		["III   /   Межа · 45 до н. э.", "III   /   The boundary · 45 BC"],
		[
			"Ветерану отвели землю. На восковой табличке участок пуст. На земле собирают виноград.",
			"A veteran has been awarded an empty plot. The wax tablet shows no vines. The tenants are harvesting grapes."
		],
		[
			"Землемер. Вон тот столб передвинули. Поставь грому у дороги, и я покажу старую межу.",
			"Surveyor. That post has been moved. Set the groma by the road and I will show you the old boundary."
		],
		[
			[
				"field",
				1,
				3,
				"Установите грому у дороги",
				"Set the groma by the road",
				"stake",
				"Groma"
			],
			[
				"field",
				-5,
				-7,
				"Проверьте западную межу",
				"Check the western boundary",
				"stake",
				"Groma"
			],
			[
				"field",
				5,
				-7,
				"Восстановите восточную межу",
				"Restore the eastern boundary",
				"stake",
				"Groma"
			],
			["talk", 3, "Выслушайте землемера", "Hear the surveyor", "vines"],
			[
				"field",
				1,
				-14,
				"Прибейте решение к межевому столбу",
				"Post the ruling at the boundary",
				"post",
				"Tablets"
			]
		]
	],
	"funeral":
	[
		4,
		"rostra",
		16.3,
		"antony",
		"will",
		["IV   /   Похоронный костёр · март 44 до н. э.", "IV   /   The pyre · March 44 BC"],
		[
			"Цезарь убит в курии Помпея. На Форуме собирают скамьи для погребального костра.",
			"Caesar was killed in the Curia of Pompey. The crowd is piling benches into a pyre on the Forum."
		],
		[
			"Лавочник. Я закрыл лавку, но дочь осталась у ростр. Выведи её, пока не загорелась кровля!",
			"Shopkeeper. I barred the shop, but my child is still by the rostra. Get my family out before the roof catches!"
		],
		[
			[
				"field",
				-5,
				4,
				"Снимите венок со скамьи",
				"Fetch the wreath from the bench",
				"wreath",
				"Wreath"
			],
			[
				"field",
				1,
				-12,
				"Возложите венок у ростр",
				"Lay the wreath by the rostra",
				"offer",
				"Crate"
			],
			[
				"escort",
				5,
				"Выведите семью лавочника от огня",
				"Lead the family away from the fire",
				-4,
				6
			],
			["talk", 4, "Ответьте дозорным на Форуме", "Answer the Forum watch", "torches"]
		]
	],
	"passage":
	[
		5,
		"perusia",
		20.1,
		"octavian",
		"philippi",
		["V   /   Имена на воске · 43 до н. э.", "V   /   Names in wax · 43 BC"],
		[
			"Под защитой триумвиров можно провести только одного человека. Дозор уже у ворот.",
			"The triumvirs’ pass will protect just one traveller. A patrol is already at the gate."
		],
		[
			"Переписчик. По дороге идёт караул. Держись в стороне от фонаря, пока я переписываю пропуск.",
			"Copyist. The watch is walking the road. Keep out of the lamplight while I copy the pass."
		],
		[
			[
				"field",
				-5,
				2,
				"Возьмите пропуск у писца",
				"Pick up the copyist’s pass",
				"writ",
				"Tablets"
			],
			[
				"field",
				4,
				-11,
				"Пройдите мимо фонаря к воротам",
				"Slip past the lantern to the gate",
				"sneak",
				"Brazier"
			],
			["talk", 5, "Назовите имя беглеца", "Name the fugitive", "exile"],
			[
				"escort",
				5,
				"Выведите беглеца через задний двор",
				"Guide the fugitive through the yard",
				-4,
				6
			]
		]
	],
	"signals":
	[
		6,
		"cydnus",
		18.6,
		"antony",
		"perusia",
		["VI   /   Огни Кидна · 41 до н. э.", "VI   /   Lights of the Cydnus · 41 BC"],
		[
			"Три причала отвечают трём отрядам. Ошибка в сигналах оставит зерновозы без охраны.",
			"Each quay answers to a different squadron. A false signal will leave the grain ships unguarded."
		],
		[
			"Кормчий. Запомни порядок огней. Сначала у канатов, потом у амфор, последним у воды.",
			"Helmsman. Light the beacon by the ropes first, the one by the jars next, the riverside last."
		],
		[
			[
				"field",
				0,
				3,
				"Зажгите огни по порядку · I → II → III",
				"Light the beacons in order · I → II → III",
				"code",
				"Brazier"
			],
			[
				"order",
				4,
				-8,
				"Прикажите охране держать пристань",
				"Order the guard to hold the quay",
				1
			],
			[
				"escort",
				4,
				"Сопроводите кормчего на погрузку",
				"Escort the helmsman to the loading bay",
				-5,
				4
			]
		]
	],
	"beach":
	[
		7,
		"cydnus",
		7.5,
		"agrippa",
		"fall",
		["VII   /   После Акция · 31 до н. э.", "VII   /   After Actium · 31 BC"],
		[
			"К берегу прибило обломки. Из экипажа таранившего нас корабля выжили гребцы.",
			"Wreckage has washed ashore. Rowers survived the ship that rammed us."
		],
		[
			"Лекарь. Быстрее, неси полотно с парусов. Свои и чужие здесь лежат вперемешку.",
			"Physician. Bring sailcloth quickly. Friend and foe lie together here."
		],
		[
			[
				"field",
				5,
				2,
				"Разрежьте парус на перевязки",
				"Cut the sail into dressings",
				"linen",
				"Crate"
			],
			[
				"field",
				-5,
				-8,
				"Перевяжите раненого гребца",
				"Bandage the wounded oarsman",
				"aid",
				"Wreath"
			],
			["talk", 4, "Узнайте, что видел гребец", "Question the oarsman", "oars"],
			["guard", 2, -5, "Удержите место высадки", "Hold the landing site", 4, 12.],
			[
				"escort",
				5,
				"Помогите раненому добраться до лодки",
				"Help the casualty reach the boat",
				5,
				4
			]
		]
	],
	"asylum":
	[
		7,
		"sabina",
		15.,
		"octavian",
		"settlement",
		["VII   /   ALTERNATIVA · Убежище", "VII   /   ALTERNATIVA · Sanctuary"],
		[
			"Спасённый при Акции гребец привёл семьи моряков Антония к усадьбе. Ветераны требуют выдать их.",
			"The oarsman rescued at Actium has led the sailors’ families to an estate. Veterans demand their surrender."
		],
		[
			"Староста. Здесь есть заброшенные наделы. Отдадим их семьям, если Рим оплатит посев.",
			"Steward. There are abandoned plots here. Let the families settle if Rome will pay for seed."
		],
		[
			["talk", 3, "Решите судьбу поселенцев", "Decide the settlers’ future", "refugees"],
			["order", 0, 2, "Постройте охрану у усадьбы", "Form ranks at the estate", 5],
			["guard", 0, -6, "Защитите поселение", "Defend the settlement", 5, 14.],
			[
				"field",
				-4,
				-11,
				"Отметьте границу убежища",
				"Mark the sanctuary boundary",
				"stake",
				"Groma"
			]
		]
	],
	"aqueduct":
	[
		8,
		"augusta",
		13.,
		"augustus",
		"saltus",
		["VIII   /   Вода для Субуры · 2 до н. э.", "VIII   /   Water for the Subura · 2 BC"],
		[
			"После смотра городских счетов рабочие нашли отвод к частной вилле. В уличном бассейне сухо.",
			"The accounts led the workmen to a private diversion. The public basin stands dry."
		],
		[
			"Водопроводчик. Перекрой отвод, затем подними затвор. Я останусь у бассейна.",
			"Pipe fitter. Close the diversion and raise the sluice. I will wait at the basin."
		],
		[
			[
				"field",
				5,
				-4,
				"Перекройте отвод к вилле",
				"Close the private diversion",
				"turn",
				"Windlass"
			],
			[
				"field",
				-4,
				-12,
				"Поднимите затвор водовода",
				"Raise the aqueduct gate",
				"turn",
				"Windlass"
			],
			["field", 0, 2, "Наполните уличный бассейн", "Fill the street basin", "flow", "Well"],
			["talk", 3, "Решите, как взыскать недоимку", "Settle the unpaid levy", "pipes"]
		]
	],
	"watchfire":
	[
		8,
		"rostra",
		21.,
		"augustus",
		"saltus",
		["VIII   /   Ночной обход · 2 до н. э.", "VIII   /   Night rounds · 2 BC"],
		[
			"Нанятые городом сторожа ищут источник дыма. На площади пахнет горелым маслом.",
			"The new ward watch is looking for the source of the smoke. The square smells of burning oil."
		],
		[
			"Сторож. Отправь людей к выходам. Вода у ростр. Больше всего боюсь за соседнюю лавку.",
			"Watchman. Send men to the exits. Water is near the rostra. I fear for the next shop."
		],
		[
			["order", 2, 4, "Поставьте стражу у выхода", "Station the watch at the exit", 1],
			[
				"field",
				-4,
				-10,
				"Наберите воды у ростр",
				"Draw water beside the rostra",
				"fill",
				"Well"
			],
			[
				"field",
				5,
				2,
				"Потушите лавку торговца маслом",
				"Put out the fire in the oil shop",
				"douse",
				"Crate"
			],
			[
				"escort",
				3,
				"Передайте смену у караульни",
				"Escort your relief to the watch post",
				6,
				-14
			]
		]
	],
	"witnesses":
	[
		9,
		"nola",
		17.1,
		"tiberius",
		"accession",
		["IX   /   Семь печатей · 14 н. э.", "IX   /   Seven seals · AD 14"],
		[
			"Август умер в Ноле. Перед дорогой в Рим писец пересчитывает печати на копиях распоряжений.",
			"Augustus has died in Nola. Before the journey to Rome the clerk checks the seals on the orders."
		],
		[
			"Писец. Сверь метки с дощечкой свидетеля. Ошибёшься, и придётся запечатать свиток заново.",
			"Clerk. Check the marks against the witness tablet. Make a mistake and we must reseal the roll."
		],
		[
			[
				"field",
				-4,
				1,
				"Получите табличку с образцом",
				"Take the witness tablet",
				"writ",
				"Tablets"
			],
			[
				"field",
				1,
				-6,
				"Найдите печать свидетеля",
				"Find the witness seal",
				"seal",
				"Tablets"
			],
			[
				"escort",
				4,
				"Проводите свидетеля к конвою",
				"Bring the witness to the convoy",
				2,
				-15
			],
			["talk", 3, "Отправьте гонцов с известием", "Dispatch the messengers", "couriers"]
		]
	],
	"causeway":
	[
		10,
		"germania",
		9.,
		"germanicus",
		"procession",
		["Эпилог   /   Дорога домой · 16 н. э.", "Epilogue   /   The way home · AD 16"],
		[
			"Ливень унёс настил. Обоз с ранеными отстал, а авангард уже вышел к реке.",
			"Rain has swept the planks away. The wounded trail behind while the vanguard reaches the river."
		],
		[
			"Плотник. Старые сваи выдержат. Нужны доски, два крепления и люди, чтобы провести обоз.",
			"Carpenter. The old piles will hold. Bring timber and two fastenings, then guide the train across."
		],
		[
			[
				"field",
				5,
				4,
				"Подберите связку досок",
				"Lift the bundled planks",
				"timber",
				"Planks"
			],
			[
				"field",
				0,
				-2,
				"Уложите настил над промоиной",
				"Lay planks across the washout",
				"bridge",
				"Planks"
			],
			[
				"field",
				-2,
				-4,
				"Закрепите настил на сваях",
				"Secure the planks to the piles",
				"turn",
				"Windlass"
			],
			["escort", 4, "Проведите плотника к реке", "Bring the carpenter to the river", 1, -15],
			[
				"order",
				0,
				-13,
				"Соберите отряд перед возвращением",
				"Reform the column for the return",
				5
			]
		]
	]
}
const VOTES = {
	"spring":
	[
		"Лодочник просит открыть колодец жителям. Стража хочет оставить у него караул.",
		"The boatman asks for public access. The guard wants exclusive use.",
		["Открыть дворы для горожан", "Let the townspeople in", 2, 0, 0, 1, 0],
		["Наполнить фляги легионеров", "Fill legionary flasks", 0, 0, 2, 0, 0]
	],
	"vines":
	[
		"Старые корни ещё живы. Чей урожай заберёт обоз?",
		"The old roots still live. Whose harvest will the wagons carry?",
		["Оставить лозы арендаторам", "Leave the vines to the tenants", 2, 0, 0, 1, 0],
		["Передать урожай ветеранам", "Give the harvest to the veterans", 0, 1, 2, -1, 1]
	],
	"torches":
	[
		"Толпа уходит с факелами к домам заговорщиков. Где поставить людей?",
		"The crowd is carrying torches to the conspirators’ homes. Where do we post men?",
		["Прикрыть жилые улицы", "Guard the residential streets", 2, 0, 0, 1, 0],
		["Охранять архив", "Protect the archive", 0, 2, 1, 0, 1]
	],
	"exile":
	[
		"У писца один пропуск. Какой долг важнее?",
		"The copyist has one pass. Which obligation comes first?",
		["Укрыть семью ветерана", "Shelter a veteran’s family", 1, 0, 2, 0, 0],
		["Спасти писца со списками", "Save the clerk and the lists", 0, 2, 0, 2, 0]
	],
	"oars":
	[
		"Гребец знает тайный причал. Сдержим слово, данное раненым?",
		"The rower knows a hidden inlet. Will we honour our word to the wounded?",
		["Отпустить под честное слово", "Release them on parole", 2, 0, 0, 2, 0],
		["Зачислить в резерв флота", "Enlist them in the fleet reserve", 0, 1, 2, -1, 2]
	],
	"refugees":
	[
		"Кто даст беженцам зерно до первого урожая?",
		"Who feeds the refugees until their first harvest?",
		["Выделить запасы казны", "Release state stores", 2, 0, 1, 1, -2],
		["Позвать соседние общины", "Call on neighbouring towns", 1, 2, 0, 0, 0]
	],
	"pipes":
	[
		"Владелец виллы предлагает оплатить работы в обмен на молчание.",
		"The villa owner offers to pay for repairs in return for silence.",
		["Огласить счета перед народом", "Publish the accounts", 2, -1, 0, 1, 0],
		["Принять возмещение", "Accept restitution", 0, 2, 0, -1, 3]
	],
	"couriers":
	[
		"На дороге толпа. Как донести весть до Рима, не вызвав давки?",
		"Crowds block the road. How do we get word to Rome without a crush?",
		["Разослать копии по общинам", "Send copies to the towns", 2, 1, 0, 1, 0],
		["Доверить письмо одному всаднику", "Trust a single rider", 0, 0, 2, 0, 1]
	]
}
