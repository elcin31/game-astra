extends RefCounted
# Fictional witnesses react to reconstructed proclamations. No verbatim quotations.
const SCENES = {
	"tarsus":
	[
		[
			"Глашатай. Царица Египта на Кидне! Судьи, оставьте проход к пристани.",
			"Herald. The queen of Egypt is on the Cydnus! Magistrates, clear a path to the quay."
		],
		[
			"Гребец. Господин, я нёс этот мешок от трапа. Сборщик у ворот вернул его с новой печатью.",
			"Rower. Sir, I carried that purse from the gangway. The collector at the gate gave it back with a new seal."
		],
		[
			"Счетовод. В реестре шесть фунтов. Если мы не сойдёмся в весе, недостачу запишут на капитана.",
			"Reckoner. Six pounds in the manifest. Any shortage will be charged to our captain."
		],
		[
			"Посол. Царица ждёт вашего ответа. Весы у воды. Можете проверить серебро до переговоров.",
			"Envoy. The queen awaits your answer. The balance is by the river. Weigh the silver before the talks if you wish."
		]
	],
	"perusia":
	[
		[
			"Трибун. За рвом требуют хлеба. Шесть корзин прошли заставу. Обратно принесли шесть пустых бирок.",
			"Tribune. They want bread across the ditch. Six baskets passed the watch. All I got back was six blank tallies."
		],
		[
			"Носильщик. Раздай у ворот, я назову каждого, кто взял каравай. Больше никто не встанет в очередь дважды.",
			"Porter. Hand it out at the gate. I can name every man who took a loaf. No one will stand in line twice."
		],
		[
			"Мельник. А кто не может дойти до ворот? Дай хлеб моим работникам. До темноты печь накормит и лежачих.",
			"Miller. And those who cannot reach the gate? Feed my hands. By dusk the oven will feed the bedridden too."
		],
		[
			"Трибун. Осталась одна корзина. Сам отнеси и приведи носильщика. Завтра он назовёт имена.",
			"Tribune. We have one basket left. Take it yourself and bring the porter out. Tomorrow he will give us the names."
		]
	],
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
	],
	"will":
	[
		[
			"Хранитель. Сад за Тибром завещан народу. Каменщик уже выламывает в стене проход.",
			"Keeper. The gardens across the Tiber were left to the people. A mason is cutting a gate in the wall."
		],
		[
			"Ветеран. А триста сестерциев каждому? Хлебник согласен ждать до нон. Потом придёт за жерновом.",
			"Veteran. What about the three hundred sesterces each? The baker will wait until the Nones. Then he takes my millstone."
		],
		[
			"Писец. В сундуке копия завещания. Чтобы исполнить его, наследнику придётся продать собственную землю.",
			"Scribe. A copy of the will is in the chest. To honour it, the heir may have to sell his own land."
		],
		[
			"Хранитель. Гай, отнеси ларец к трибунам или всадникам. Первые запишут имена, вторые откроют кредит.",
			"Keeper. Gaius, take the chest to the tribunes or the equites. One will list the names, the other can extend credit."
		]
	],
	"capitol":
	[
		[
			"Пленный. Помпей, я привёл к тебе сына. Под Фарсалом он стоял напротив меня, под орлом Цезаря.",
			"Prisoner. Pompey, I brought my son. At Pharsalus he stood across from me under Caesar’s eagle."
		],
		[
			"Сенатор. Ты поручишься за него домом. Кто поручится за всю когорту?",
			"Senator. You can pledge your house for him. Who can stand surety for a whole cohort?"
		],
		[
			"Свидетель. У брода они сложили оружие, услышав твоё слово. Я держал узду твоего коня.",
			"Witness. They laid down their arms at the ford on your word. I was holding your horse."
		],
		[
			"Пленный. Дай мне копию клятвы с твоей печатью. До утра стража трижды сменится.",
			"Prisoner. Give me a copy of the oath with your seal. The guard will change three times before dawn."
		]
	],
	"surety":
	[
		[
			"Писец. У капитана в залоге были парус и два каната. Смотри, как светел воск над этой строкой.",
			"Clerk. The captain pledged a sail and two ropes. See how pale the wax is over that line."
		],
		[
			"Гребец. Теперь там имя моего брата. Он уже третий день спит под скамьёй, чтобы его не нашли.",
			"Oarsman. It has my brother’s name now. He’s slept under the bench for three days to avoid them."
		],
		[
			"Заимодавец. Пусть Антоний забирает снасти. Спросите у кормчего, как он выйдет из гавани.",
			"Creditor. Let Antony take the rigging. Ask the helmsman how he plans to leave port."
		],
		[
			"Писец. У печатника хранится вторая запись. Проводите туда гребца, пока наш судья ещё на берегу.",
			"Clerk. The keeper of the seal has a second copy. Walk the oarsman there while our judge is still ashore."
		]
	],
	"brundisium":
	[
		[
			"Привратник. Сверху я узнал походку брата. Он в войске Антония. Мать думает, что мы оба в Галлии.",
			"Gatekeeper. From the wall I knew my brother by his walk. He serves Antony. Mother thinks we are both in Gaul."
		],
		[
			"Пекарь. Дайте мне открыть ворота на ширину телеги. К вечеру два войска будут есть из одной печи.",
			"Baker. Let me open the gates one cart wide. By evening one oven will feed both armies."
		],
		[
			"Лоцман. Я могу впустить в гавань только одну вереницу судов. Другим до утра стоять на якоре.",
			"Pilot. I can guide one line of ships through the harbour. The rest must ride at anchor till morning."
		],
		[
			"Привратник. Октавиан, назови первый груз. Я вывешу знак на башне, а брат передаст ответ.",
			"Gatekeeper. Octavian, name the first cargo. I’ll hang the signal on the tower. My brother will send the reply."
		]
	],
	"basin":
	[
		[
			"Кормчий. Агриппа, вчера на рассвете я провёл лодку тем проходом. В полдень её пришлось тащить волоком.",
			"Helmsman. Agrippa, at dawn yesterday I took a boat through that channel. At noon I had to drag her back."
		],
		[
			"Мерщик. Линь соскочил с ворота. Когда я достал груз, в углублении был серый песок.",
			"Surveyor. The line slipped off the drum. When I recovered the lead, its hollow was full of grey sand."
		],
		[
			"Плотник. На мели у меня ещё два целых весла. За новым килем придётся идти в лес.",
			"Shipwright. I have two sound oars left on the bank. For a new keel we would have to go to the forest."
		],
		[
			"Кормчий. Поднимите лот и промерьте три места. По первому знаку я поведу туда учебные суда.",
			"Helmsman. Raise the lead and sound three places. At your signal I’ll take the training ships through."
		]
	],
	"harpax":
	[
		[
			"Плотник. Железо держит. Вчера у меня под ногами вырвало доску вместе с кольцом.",
			"Shipwright. The iron held. Yesterday the plank under my feet tore away with the ring."
		],
		[
			"Кормчий. Если нас потянет бортом, первая же волна захлестнёт нижний ряд.",
			"Helmsman. If we are pulled broadside, the first wave will swamp the lower bank."
		],
		[
			"Гребец. Дайте нам канат подлиннее. Успеем убрать вёсла, пока крюк в полёте.",
			"Rower. Give us a longer rope. We can ship the oars while the hook is in the air."
		],
		[
			"Плотник. Агриппа, сначала укрепим настил. Ворот потянет мишень, когда дадите знак.",
			"Shipwright. Agrippa, brace the deck first. The winch can draw in the target on your signal."
		]
	],
	"marble":
	[
		[
			"Подрядчик. Мрамор привезён, Август. На новом форуме даже мальчишки знают имена полководцев.",
			"Builder. The marble arrived, Augustus. Even the boys know the generals’ names in the new forum."
		],
		[
			"Водонос. Они читают надписи, пока стоят с кувшинами. Из четырёх фонтанов воду дают два.",
			"Carrier. They read while they queue with their jars. Only two of the four fountains run."
		],
		[
			"Сосед. А у нас вчера горела лавка. Я бегал к реке, пока хозяин ломал крышу.",
			"Neighbour. A shop burned in our street yesterday. I ran to the river while the owner tore off the roof."
		],
		[
			"Подрядчик. Счета открыты. Вот плата за камень. А эту строку велел оставить пустой смотритель.",
			"Builder. My accounts are open. Here is the price of stone. The overseer told me to leave this line blank."
		]
	],
	"nola":
	[
		[
			"Домоправитель. Ливия велела оседлать двух коней. Второй всадник повезёт копию письма.",
			"Steward. Livia ordered two horses saddled. A second rider will carry a copy of the letter."
		],
		[
			"Гонец. У ворот ждут люди из города. С утра они спрашивают, выходил ли Август в сад.",
			"Messenger. Men from town wait by the gate. All morning they have asked if Augustus walked in the garden."
		],
		[
			"Свидетель. Я видел его перстень в руках писца. Больше я под присягой ничего не скажу.",
			"Witness. I saw his signet in the scribe’s hands. I will swear to nothing more."
		],
		[
			"Домоправитель. Проведите гонца мимо толпы. Никто не должен сломать печать в дороге.",
			"Steward. Get the messenger past the crowd. No one must break the seal on the road."
		]
	]
}
