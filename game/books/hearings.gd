extends RefCounted
# Fictional witnesses react to reconstructed proclamations. No verbatim quotations.
const SCENES = {
	"harbour":
	[
		[
			"Счётчик. Цезарь, я сам принимал эти амфоры. Вчера в каждой было по восемь конгиев.",
			"Clerk. Caesar, I counted the jars myself. Yesterday each held eight congii."
		],
		[
			"Водонос. Так разбейте одну. Услышите, как звенит в ней пустота.",
			"Carrier. Break one open. Hear the sound of an empty jar."
		],
		[
			"Откупщик. Мне заплатили за вывоз черепков. Я знать не знаю, куда ушла вода.",
			"Collector. They paid me to cart off shards. I have no idea where the water went."
		],
		[
			"Счётчик. Лишь на два поста хватит стражи. Кого из нас вы оставите у складов?",
			"Clerk. The guard can cover two posts. Which of us will you leave at the stores?"
		]
	],
	"petition":
	[
		[
			"Писец. Цезарь, две семьи явились за одним и тем же домом. И обе с вашей печатью.",
			"Clerk. Caesar, two families have come to claim the same house. Both bear your seal."
		],
		[
			"Проситель. У моей дочери сын на руках. Кому идти в суд за младенца?",
			"Petitioner. My daughter holds a son in her arms. Who can plead in court for a baby?"
		],
		[
			"Сосед. Я служил с его отцом. Пусть покажут дощечку, на которой стёрли имя.",
			"Neighbour. I served with his father. Show me the tablet where the name was scraped away."
		],
		[
			"Писец. Тогда идёмте вместе. Я принесу список, а вы выслушаете обоих.",
			"Clerk. Let us go together. I shall bring the roll so you can hear both claims."
		]
	],
	"winter":
	[
		[
			"Трибун. Октавиан, город открыл ворота. Теперь все, кто держал меч, называют себя ремесленниками.",
			"Tribune. Octavian, the city has opened its gates. Every man who held a sword now calls himself a craftsman."
		],
		[
			"Караульный. На мельнице один старик. Он даже рукоять не обхватит.",
			"Sentry. The mill holds one old man. His hand cannot even close around a hilt."
		],
		[
			"Мельник. Брат носит то же имя. За его войну я уже отдал двух сыновей.",
			"Miller. My brother bears the same name. I have already given two sons to his war."
		],
		[
			"Трибун. Свидетель ждёт у вала. Ваша воля, Октавиан. Прикажете сверить имена?",
			"Tribune. A witness waits by the wall. Shall we compare the names, Octavian?"
		]
	],
	"accounts":
	[
		[
			"Писец. Август, я счёл поступления дважды. Почему в сводке на пятнадцать долей больше?",
			"Clerk. Augustus, I added the receipts twice. Why do the accounts show fifteen extra shares?"
		],
		[
			"Посыльный. Это семьи людей Вара. Каждую осень они приходят за ответом.",
			"Messenger. They belong to the families of Varus’ men. They come every autumn for an answer."
		],
		[
			"Ветеран. Я мог бы назвать их поимённо. Но я видел, как они уходили, а не как погибли.",
			"Veteran. I can name them all. But I saw them march out. I never saw them die."
		],
		[
			"Писец. Внести эти семьи в список сегодня? С вашей печатью деньги выдадут сразу.",
			"Clerk. Shall I enter the families today? With your seal they will be paid at once."
		]
	],
	"names":
	[
		[
			"Трибун. Мы не увезём в Рим каждую щепку из этого леса. Выбирай, что грузить.",
			"Tribune. We cannot take every splinter of this forest to Rome. Choose what to load."
		],
		[
			"Караульный. Он третий день чистит обломок щита. На нём ни буквы.",
			"Sentry. He has spent three days cleaning a broken shield. There is no writing on it."
		],
		[
			"Ветеран. Вон три зарубки. Так мы метили щиты в нашей центурии. Дай мне воск, я покажу.",
			"Veteran. See the three cuts? That was the mark of our century. Give me wax and I will show you."
		],
		[
			"Трибун. Хорошо. Приведи его к знамени и сделай оттиск, пока не выступили.",
			"Tribune. Very well. Take him to the standard and make an impression before we march."
		]
	],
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
