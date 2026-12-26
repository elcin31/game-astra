extends RefCounted
# Fictional witnesses react to reconstructed proclamations. No verbatim quotations.
const SCENES = {
	"nile":
	[
		[
			"Посланник. Царице не пройти к дворцу. На лестницах люди Ахиллы.",
			"Envoy. The queen cannot reach the palace. Achillas has men on the stairs."
		],
		[
			"Лодочник. Тогда пойдём с воды. Вон тот причал ещё наш.",
			"Boatman. Then we come by water. That landing is still ours."
		],
		[
			"Пекарь. И хлеб для гарнизона там же. Если он попадёт в огонь, останемся без пайка.",
			"Baker. The garrison grain is there too. If it burns we lose our rations."
		],
		[
			"Посланник. Сначала решите, кому доверить ворота. Мои люди ждут.",
			"Envoy. First decide who guards the gate. My men are waiting."
		]
	],
	"triumph":
	[
		[
			"Глашатай. Слушайте предложение Цезаря о наделах для отслуживших свой срок.",
			"Herald. Hear Caesar’s proposal for the allotment of land to the discharged soldiers."
		],
		[
			"Сенатор. А тот, чью землю вы раздаёте, где ему искать правды?",
			"Senator. And the man whose land you divide, where will he seek justice?"
		],
		[
			"Ветеран. Мне сулили землю, когда я перешёл Рубикон. Пять зим я не видел дома.",
			"Veteran. They promised me a farm when I crossed the Rubicon. Five winters away from home."
		],
		[
			"Глашатай. Если платить из казны, её придётся открыть сегодня. Писец ждёт решения.",
			"Herald. If the treasury is to pay, we must open it today. The clerk awaits a decision."
		]
	],
	"ides":
	[
		[
			"Секретарь. Сенат заседает в курии Помпея. Просителям велено ждать снаружи.",
			"Secretary. The Senate sits in Pompey’s Curia. Petitioners must wait outside."
		],
		[
			"Привратник. Один из них назвал себя другом Брута. Сказал, что принесёт прошение.",
			"Doorkeeper. One claimed to be a friend of Brutus. He said he had a petition."
		],
		[
			"Раб писца. Я подобрал у двери свиток. На воске остался след кольца.",
			"Clerk’s servant. I found a roll by the door. A ring has left a mark in the wax."
		],
		[
			"Секретарь. Ищите у входа. Никого не задерживать без улики.",
			"Secretary. Search the entrance. Detain no one without evidence."
		]
	],
	"pact":
	[
		[
			"Легат. Под Бононией заключён союз троих. А в Риме уже вешают списки.",
			"Legate. Three men have allied near Bononia. In Rome the lists are going up."
		],
		[
			"Квестор. Войскам нужно жалование. Антоний хочет общей кассы.",
			"Quaestor. The men need their pay. Antony wants a common treasury."
		],
		[
			"Вольноотпущенник. В списке имя моего патрона. Вчера у него ужинал сам легат.",
			"Freedman. My patron’s name is on that list. The legate dined with him yesterday."
		],
		[
			"Легат. Сперва деньги для похода. Потом отыщите список и проверьте печать.",
			"Legate. First the money for the campaign. Then find that list and check the seal."
		]
	],
	"donations":
	[
		[
			"Глашатай. В Александрию ушли послы. В Риме требуют объявить войну Клеопатре.",
			"Herald. Envoys have sailed for Alexandria. Rome is calling for war against Cleopatra."
		],
		[
			"Сенатор. А если за её кораблями мы встретим легионы Антония?",
			"Senator. And if beyond her ships we meet Antony’s legions?"
		],
		[
			"Сборщик. За первую эскадру город заплатил. На вторую нет ни асса.",
			"Collector. The city has paid for one squadron. Not an as remains for another."
		],
		[
			"Глашатай. Передайте сторонникам Октавиана смету. Пусть назовут источник денег.",
			"Herald. Take the estimates to Octavian’s supporters. Ask where the money will come from."
		]
	],
	"settlement":
	[
		[
			"Глашатай. Октавиан обращается к Сенату. Он предлагает вернуть ведение дел Сенату и народу.",
			"Herald. Octavian addresses the Senate. He offers to return the conduct of affairs to the Senate and people."
		],
		[
			"Сенатор. Если полководец сложит полномочия, кто ответит за войска на границе?",
			"Senator. If the commander lays down his powers, who will answer for the frontier armies?"
		],
		[
			"Писец. В проекте ему на десять лет поручают провинции с большей частью легионов.",
			"Clerk. The motion entrusts him for ten years with the provinces that hold most of the legions."
		],
		[
			"Глашатай. Остаётся решить, чьи люди будут проверять провинциальные сборы.",
			"Herald. It remains to decide whose agents will audit the provincial revenues."
		]
	],
	"accession":
	[
		[
			"Глашатай. Консулы принесли присягу Тиберию. Теперь слово за сенаторами.",
			"Herald. The consuls have sworn allegiance to Tiberius. Now the senators will speak."
		],
		[
			"Сенатор. Он просит разделить бремя власти. Какую часть он оставляет нам?",
			"Senator. He asks that we share the burden of power. Which part does he leave to us?"
		],
		[
			"Гонец. Письмо с Рейна. Солдаты отказываются служить сверх срока.",
			"Courier. A letter from the Rhine. The men refuse to serve beyond their term."
		],
		[
			"Глашатай. Сначала ответ легионам. Дорога на север займёт недели.",
			"Herald. Answer the legions first. The road north takes weeks."
		]
	],
	"procession":
	[
		[
			"Глашатай. В этот майский день Рим встречает Германика и его солдат.",
			"Herald. On this day in May, Rome welcomes Germanicus and his soldiers."
		],
		[
			"Писец. Тех, кто не вернулся, записать под знаменем их легиона.",
			"Clerk. Record those who never came home beneath the standard of their legion."
		],
		[
			"Ветеран. Я узнал на древке зарубку. Её оставил мой брат до похода Вара.",
			"Veteran. I know that notch in the staff. My brother cut it before Varus marched."
		],
		[
			"Глашатай. Дорогу орлу! До храма его пронесут те, кто прошёл за Рейн.",
			"Herald. Make way for the eagle. Those who crossed the Rhine shall carry it to the temple."
		]
	]
}
