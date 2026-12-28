extends RefCounted
const LINES = {
	"field_action": ["Выполнить работу", "Work here"],
	"wrong_mark": ["Неверный знак. Сверьте порядок.", "Wrong mark. Check the sequence."],
	"watch_alarm":
	[
		"Дозор заметил вас. Писец требует ещё 2 денария.",
		"Spotted. The copyist demands two more denarii."
	],
	"door": ["Открыть или закрыть", "Open or close"],
	"title": ["ГЛАВА I     /     РУБИКОН", "CHAPTER I     /     RUBICON"],
	"date": ["ЯНВАРЬ   •   49 Г. ДО Н. Э.", "JANUARY   •   49 BC"],
	"start": ["Начать поход", "Begin campaign"],
	"new": ["Начать заново", "Restart mission"],
	"confirm":
	[
		"Начать поход заново? Автосохранение будет заменено.",
		"Start over? Your autosave will be replaced."
	],
	"continue": ["Продолжить", "Continue"],
	"settings": ["Настройки", "Settings"],
	"journal": ["Журнал легионера", "Legionary’s journal"],
	"save": ["Сохранить", "Save"],
	"slots": ["Загрузить", "Load"],
	"checkpoint": ["Автосохранение", "Autosave"],
	"slot": ["Слот", "Slot"],
	"empty": ["Пусто", "Empty"],
	"back": ["Назад", "Back"],
	"leave": ["Главное меню", "Main menu"],
	"pause": ["Поход приостановлен", "Campaign paused"],
	"audio": ["Звук", "Sound"],
	"buttons": ["Размер кнопок", "Button scale"],
	"touch": ["Сенсорное управление", "Touch controls"],
	"yes": ["Вкл.", "On"],
	"no": ["Выкл.", "Off"],
	"camera": ["Чувствительность", "Sensitivity"],
	"quality": ["Графика", "Graphics"],
	"language": ["Язык    /    Русский", "Language    /    English"],
	"guide": ["Управление", "Controls"],
	"help":
	[
		"WASD / левый стик — движение     •     Мышь / правый стик — обзор\nЛКМ / X — удар     •     F / Y — сильный удар     •     ПКМ / LT — щит\nПробел / B — уклонение     •     E / A — действие     •     H / ↑ — перевязка\nR / LB — пилум     •     Q / RS — цель     •     1–4 / RB — приказы     •     Esc / Start — пауза\n\nПоднимите щит перед ударом для парирования. Красный знак над врагом предупреждает о замахе. Щит замедляет восстановление сил.",
		"WASD / left stick — move     •     Mouse / right stick — look\nLMB / X — slash     •     F / Y — heavy strike     •     RMB / LT — shield\nSpace / B — evade     •     E / A — interact     •     H / ↑ — bandage\nR / LB — pilum     •     Q / RS — lock     •     1–4 / RB — orders     •     Esc / Start — pause\n\nRaise your shield just before impact to parry. A red sign above an enemy warns of an attack. Lower your shield to recover stamina."
	],
	"camp": ["Лагерь XIII легиона", "Camp of the XIII Legion"],
	"captain": ["Тит Вибий   •   центурион", "Titus Vibius   •   centurion"],
	"deserter": ["Секст   •   беглец", "Sextus   •   deserter"],
	"talk": ["Говорить", "Speak"],
	"light": ["Подать сигнал", "Signal the legion"],
	"take": ["Взять перевязь", "Take bandage"],
	"collect": ["Забрать", "Pick up"],
	"handoff": ["Передать", "Hand over"],
	"examine": ["Осмотреть", "Examine"],
	"measure": ["Измерить глубину", "Sound depth"],
	"continue_route": ["Продолжить путь", "Proceed"],
	"intro":
	[
		"Луций, Цезарь ведёт нас в Аримин. За мостом видели людей со щитами. Ещё вчера они служили Риму, как и мы. Возьми двух солдат или кошель для переговоров. Решай.",
		"Lucius, Caesar marches on Ariminum. Men with shields were seen beyond the bridge. Only yesterday they served Rome, just like us. Take two men or a purse to negotiate. Your choice."
	],
	"men":
	["Пусть двое идут со мной. Прикроем мост.", "Send two men with me. We’ll cover the bridge."],
	"pay":
	[
		"Дай мне двенадцать денариев. Попробую договориться.",
		"Give me twelve denarii. I’ll try to strike a bargain."
	],
	"stand":
	[
		"Стой! Нас бросили без жалованья. Консул назовёт нас трусами, Цезарь — врагами. Дай по четыре денария на брата, и мы уйдём к своим семьям.",
		"Halt! Our officers left us without pay. The consul will call us cowards, Caesar will call us enemies. Four denarii apiece and we go home to our families."
	],
	"fight":
	["С дороги! Я не позволю задержать легион.", "Stand aside! I won’t let you delay the legion."],
	"peace":
	["Держите двенадцать. Оставьте дорогу свободной.", "Take twelve. Leave the road clear."],
	"poor": ["Нужно 12 денариев", "Requires 12 denarii"],
	"q0": ["Получите приказ у центуриона", "Report to the centurion"],
	"q1": ["Перейдите Рубикон и поговорите с Секстом", "Cross the Rubicon and speak to Sextus"],
	"q2": ["Очистите дорогу от противников", "Clear the road of enemies"],
	"q3": ["Подайте сигнал у правого знамени", "Signal at the right standard"],
	"q4": ["Дорога на Аримин открыта", "The road to Ariminum is open"],
	"health": ["Здоровье", "Health"],
	"coins": ["Денарии", "Denarii"],
	"loyalty": ["Верность легиона", "Legion loyalty"],
	"people": ["Народ", "People"],
	"aid": ["Перевязки", "Bandages"],
	"saved": ["Поход сохранён", "Campaign saved"],
	"failed": ["Не удалось сохранить игру", "Could not save game"],
	"lost": ["Вы пали у Рубикона", "Fallen at the Rubicon"],
	"retry": ["С контрольной точки", "Retry checkpoint"],
	"march": ["Жребий брошен", "The die is cast"],
	"win":
	[
		"Сигнал замечен. Колонна XIII легиона движется к Аримину. За эту ночь по обе стороны реки слово «Рим» приобрело разный смысл.",
		"The signal is seen. The column of the XIII Legion advances on Ariminum. Tonight, on the two banks of the river, Rome has come to mean two different things."
	],
	"blood": ["Секст и его люди погибли у дороги.", "Sextus and his men died by the road."],
	"truce": ["Секст с товарищами вернулся домой.", "Sextus and his companions returned home."],
	"history": ["Историческая справка", "Historical note"],
	"fact":
	[
		"В январе 49 г. до н. э. Цезарь с войском вступил из Цизальпийской Галлии в Италию. Плутарх описывает колебания полководца у Рубикона. В собственном рассказе Цезаря о начале войны упомянут переход в Аримин с XIII легионом.\n\nЛуций, Тит, Секст, мост, схватка и реплики созданы для игры. Вид поселения условный.",
		"In January 49 BC Caesar brought troops from Cisalpine Gaul into Italy. Plutarch describes his hesitation at the Rubicon. Caesar’s own account mentions advancing to Ariminum with the Thirteenth Legion.\n\nLucius, Titus, Sextus, the bridge, the skirmish and the dialogue are fictional. The settlement is illustrative."
	],
	"optional":
	[
		"У амфор на левом берегу за мостом осталась перевязь.",
		"Find a spare bandage by the jars on the left beyond the bridge."
	],
	"found": ["Запасная перевязь найдена.", "Spare bandage collected."],
	"o0": ["За мной", "Follow"],
	"o1": ["Держать строй", "Hold"],
	"o2": ["В атаку", "Advance"],
	"o4": ["Отход", "Withdraw"],
	"o5": ["Сомкнуться", "Close ranks"],
	"company_swords": ["Дать отряду мечи", "Issue swords"],
	"company_spears": ["Дать отряду копья", "Issue spears"],
	"bout6": ["Стрельба из лука", "Bow practice"],
	"bout7": ["Бой верхом", "Mounted combat"],
	"task6": ["Атака стреляет по ближайшей цели", "Attack shoots your nearest target"],
	"task7": ["Нанесите удар на скаку", "Strike from horseback"],
	"o3": ["С фланга", "Flank"],
	"tip": ["E   Действие     •     Esc   Меню", "E   Interact     •     Esc   Menu"],
	"meter": ["м", "m"],
	"ally": ["Спутники", "Companions"],
	"city": ["ГЛАВА I     /     АРИМИН", "CHAPTER I     /     ARIMINUM"],
	"onward": ["В Аримин    •    +8 денариев", "March to Ariminum    •    +8 denarii"],
	"ending": ["Конец доступных заданий", "End of available missions"],
	"q5": ["Найдите декуриона у храма", "Find the councillor at the temple"],
	"q6": ["Договоритесь с пекарем на рынке", "Speak to the baker at the market"],
	"q7": ["Доставьте хлеб центуриону", "Bring bread to the centurion"],
	"q8": ["Легион получил хлеб", "The legion has bread"],
	"decurion": ["Гай Руф   •   декурион", "Gaius Rufus   •   town councillor"],
	"appeal":
	[
		"Ваши солдаты уже стучат в двери пекарей. Если разорите город, кто испечёт хлеб завтра? Скажи, за запасы будут платить или мне готовить распоряжение об изъятии?",
		"Your men are already pounding on the bakers’ doors. Strip the town bare and who will bake tomorrow? Will you pay for our stores or shall I issue a requisition order?"
	],
	"charter":
	["Дай слово горожанам. За всё заплатим.", "Give the townsfolk my word. We will pay."],
	"levy":
	[
		"Готовь распоряжение. Нам предстоит долгий путь.",
		"Draw up the order. The march will be long."
	],
	"merchant": ["Авл   •   пекарь", "Aulus   •   baker"],
	"price":
	[
		"Две корзины обойдутся в двенадцать денариев. Или возьми одну за счёт города. Остальное я раздам соседям.",
		"Two baskets will cost twelve denarii. Or take one at the town’s expense. I’ll share the rest with the neighbours."
	],
	"offer":
	[
		"Секст — мой брат. Ты отпустил его у моста, и я продам тебе обе корзины за восемь денариев. Одну город готов отдать даром.",
		"Sextus is my brother. You let him go at the bridge. You can have both baskets for eight denarii, or one at the town’s expense."
	],
	"trade": ["Купить обе корзины", "Buy both baskets"],
	"portion":
	["Взять одну, остальное оставить горожанам", "Take one and leave the rest to the townsfolk"],
	"seize": ["Предъявить приказ и забрать обе корзины", "Show the order and seize both baskets"],
	"grain": ["Корзины с хлебом", "Bread baskets"],
	"deliver": ["Передать хлеб", "Deliver bread"],
	"bread": ["Хлеб для XIII легиона", "Bread for the Thirteenth"],
	"plenty":
	[
		"Двух корзин хватит на весь отряд. Тит выдаёт четыре денария и две перевязи. Дорога на юг открыта.",
		"Two baskets will feed the whole detachment. Titus gives you four denarii and two bandages. The road south lies open."
	],
	"less":
	[
		"Тит делит хлеб на половинные порции. Вы получаете два денария и одну перевязь. Горожане сохранили свои запасы.",
		"Titus puts the men on half rations. You receive two denarii and a bandage. The townsfolk kept their stores."
	],
	"cityfact":
	[
		"Аримин, современный Римини, был римской колонией на Адриатике. Цезарь пишет, что там встретился с бежавшими к нему народными трибунами и принял послание Помпея. Источник — «Записки о гражданской войне», I.8.\n\nТорговля хлебом, семейная связь Секста и Авла, план форума и все диалоги — художественный вымысел.",
		"Ariminum, modern Rimini, was a Roman colony on the Adriatic. Caesar says he met the fugitive tribunes there and received a message from Pompey. Source — Civil War, I.8.\n\nThe sale of bread, Sextus and Aulus’s family connection, the forum layout and all dialogue are fictional."
	],
	"depart":
	[
		"Февраль 49 г. до н. э.   •   Выступить к Корфинию",
		"February 49 BC   •   March to Corfinium"
	],
	"fort": ["ГЛАВА I     /     КОРФИНИЙ", "CHAPTER I     /     CORFINIUM"],
	"javelin": ["Пилум", "Pilum"],
	"rout": ["Они отступают! Не преследовать.", "They are falling back! Do not pursue."],
	"q9": ["Ведите авангард к переправе", "Lead the vanguard to the crossing"],
	"q10": ["Оттесните людей Домиция от моста", "Drive Domitius’s men off the bridge"],
	"q11": ["Займите дальний берег", "Secure the far bank"],
	"q12": ["Переправа взята", "The crossing is secure"],
	"forttitle": ["По дороге на Корфиний", "On the road to Corfinium"],
	"victorytext":
	[
		"Ваши люди удержали мост. Колонна идёт следом. Через несколько дней солдаты Домиция выдадут своего командира. Цезарь отпустит его и других знатных пленников.\n\nНаграда за службу   •   10 денариев",
		"Your men held the bridge. The column follows. In a few days Domitius’s men will turn their commander over to Caesar. Caesar will release him and the other high-ranking prisoners.\n\nPay for service   •   10 denarii"
	],
	"fortfact":
	[
		"В феврале 49 г. до н. э. пять когорт Домиция Агенобарба пытались разобрать мост примерно в трёх римских милях от Корфиния. Авангард Цезаря отбросил их к городу. После сдачи Корфиния Цезарь отпустил знатных пленников. Источник — «Записки о гражданской войне», I.16–23.\n\nИгра сокращает расстояния и численность войск. За корзины с хлебом отряд получает запас пилумов.",
		"In February 49 BC five cohorts of Domitius Ahenobarbus tried to dismantle a bridge about three Roman miles from Corfinium. Caesar’s advance guard drove them back to the town. Caesar released the high-ranking captives after its surrender. Source — Civil War, I.16–23.\n\nDistances and forces are reduced for play. Bread supplies determine the number of pila issued."
	],
	"harbour": ["Март 49 г. до н. э.   •   Брундизий", "March 49 BC   •   Brundisium"],
	"port": ["ГЛАВА I     /     БРУНДИЗИЙ", "CHAPTER I     /     BRUNDISIUM"],
	"porttitle": ["Выход в Адриатику", "Passage to the Adriatic"],
	"q13":
	[
		"Прорвитесь через понтоны к выходу из гавани",
		"Break through the pontoons and leave the harbour"
	],
	"q14": ["Флот вышел в море", "The fleet is at sea"],
	"fleetstop": ["Эскадра   /   Стоять", "Squadron   /   Hold"],
	"fleetgo": ["Эскадра   /   Вперёд", "Squadron   /   Advance"],
	"navhelp":
	[
		"Теперь вы кормчий Помпея. Цезарь пытается запереть нас в гавани. Пробейте проход к открытому морю.\n\nСтик или WASD — ход, задний ход и руль. Свайп — камера. Стоп — ■ или Tab. ЛКМ, X или прицел — выстрел по отмеченной башне. Двух попаданий достаточно. Для тарана разгонитесь и дайте гребцам команду «Быстрее» за 20 метров до препятствия.\n\nПробел, B или » — ускорение. 1, RB или XIII — остановить или отправить вперёд корабли сопровождения.",
		"You now steer for Pompey. Caesar is trying to trap us in the harbour. Break through to open water.\n\nLeft stick or WASD for forward, reverse and helm. Swipe to look. Stop with ■ or Tab. LMB, X or the reticle fires at the marked tower. Two hits will sink it. To ram, get up to speed and urge the rowers on 20 metres before impact.\n\nSpace, B or » triggers a burst of speed. Use 1, RB or XIII to hold or advance your escorts."
	],
	"navkeys":
	[
		"ЛКМ / X   Огонь      •      Пробел / B   Ускорение      •      1 / RB   Эскадра",
		"LMB / X   Fire      •      Space / B   Burst      •      1 / RB   Squadron"
	],
	"ballista": ["Баллиста", "Ballista"],
	"sunk": ["Корабль потерян", "Ship lost"],
	"freedom":
	[
		"Корма миновала последнее заграждение. Впереди Диррахий. Помпей переправляет армию в Грецию, оставляя Италию Цезарю.",
		"The stern clears the last barrier. Dyrrachium lies ahead. Pompey ferries his army to Greece, leaving Italy to Caesar."
	],
	"portfact":
	[
		"По рассказу Цезаря, в Брундизии он пытался перегородить выход из гавани дамбами и плотами. Помпей оснастил торговые суда башнями и метательными машинами. Блокаду завершить не удалось. Источник — «Записки о гражданской войне», I.25–29.\n\nКормчий, два ряда укреплений и манёвры трёх судов придуманы для задания.",
		"Caesar says he tried to block the harbour of Brundisium with moles and rafts. Pompey mounted towers and engines on merchant ships. The blockade was never completed. Source — Civil War, I.25–29.\n\nThe helmsman, two rows of defences and three-ship manoeuvres are fictional."
	],
	"rome": ["Весна 49 г. до н. э.   •   В Рим", "Spring 49 BC   •   Return to Rome"],
	"capital": ["ГЛАВА I     /     РИМ", "CHAPTER I     /     ROME"],
	"q15":
	["Луций, явитесь к писцу у храма Сатурна", "Lucius, report to the clerk at Saturn’s temple"],
	"q16": ["Выслушайте мельника у ростр", "Hear the miller by the Rostra"],
	"q17": ["Отнесите прошение к базилике", "Bring the petition to the basilica"],
	"q18": ["Прошение рассмотрено", "The petition has been heard"],
	"clerk": ["Марк Фабий   •   писец казначейства", "Marcus Fabius   •   treasury clerk"],
	"statement":
	[
		"Трибун Метелл пытался остановить Цезаря у дверей казны. Теперь деньги несут на войну. Луций, ты знаешь нужды солдат. Прежде чем подпишешь расходную табличку, послушай тех, кто остался в городе.",
		"Metellus tried to stop Caesar at the treasury doors. Now the money goes to war. Lucius, you know what soldiers need. Before you sign the tablet, hear those who stayed behind."
	],
	"listen":
	["Пойду к рострам. Вели отложить выплату.", "I’ll go to the Rostra. Hold the payment."],
	"miller": ["Нумерий   •   мельник", "Numerius   •   miller"],
	"request":
	[
		"Мой сын служит с тобой в легионе. Ему обещано жалованье, а его детям нужен хлеб уже сегодня. Дай мне восемь денариев на зерно, и я раздам муку семьям солдат.",
		"My son serves with you in the legion. He is owed wages, but his children need bread today. Give me eight denarii for grain and I’ll distribute flour to the soldiers’ families."
	],
	"ledger": ["Внесу просьбу в табличку.", "I’ll record your petition."],
	"funds":
	[
		"У меня двенадцать денариев. На жалованье нужно восемь, на зерно — столько же. Какой расход я отмечу?",
		"I have twelve denarii. Eight for wages and eight for grain. Which payment shall I enter?"
	],
	"wages": ["Выплатить жалованье", "Pay the soldiers"],
	"breadline": ["Закупить зерно для семей", "Buy grain for the families"],
	"both": ["Добавлю четыре своих. Плати обоим.", "I’ll contribute four. Pay both."],
	"trust":
	[
		"Нужны поддержка народа 3 и 4 личных денария",
		"Requires 3 popular support and 4 personal denarii"
	],
	"records": ["Счета Республики", "Accounts of the Republic"],
	"civic": ["Остаток", "Balance"],
	"resultwages":
	[
		"Солдаты получили обещанное. Нумерий унёс пустой мешок, а на табличке остались имена семей, которым ещё предстоит помочь.",
		"The soldiers received their pay. Numerius left with an empty sack. The names of the families still awaiting help remain on the tablet."
	],
	"resultbreadline":
	[
		"Жернова снова крутятся. Завтра семьи получат муку, но в строю уже спрашивают, кто заплатит за службу.",
		"The millstones turn again. Families will get their flour tomorrow, but the soldiers are asking who will pay them."
	],
	"resultboth":
	[
		"Писец принял твою долю под поручительство горожан. Нумерий получил зерно, а легионеры — жалованье.",
		"The townspeople stood surety for your contribution. Numerius received his grain, and the soldiers their pay."
	],
	"romefact":
	[
		"Плутарх в биографии Цезаря, гл. 35, описывает конфликт у казны между Цезарем и народным трибуном Луцием Цецилием Метеллом. Государственная казна находилась при храме Сатурна.\n\nЛуций вернулся в Рим в гражданской одежде. Прошение, расчёты и полномочия героя вымышлены. План площади условный.",
		"In Life of Caesar 35, Plutarch describes a dispute at the treasury between Caesar and the tribune Lucius Caecilius Metellus. The treasury was kept at the temple of Saturn.\n\nLucius has returned to Rome in civilian clothes. The petition, accounts and his authority are fictional. The forum layout is illustrative."
	],
	"east": ["Лето 48 г. до н. э.   •   Диррахий", "Summer 48 BC   •   Dyrrachium"],
	"plain": ["Август 48 г. до н. э.   •   Фарсал", "August 48 BC   •   Pharsalus"],
	"dyrr": ["ГЛАВА I     /     ДИРРАХИЙ", "CHAPTER I     /     DYRRACHIUM"],
	"phar": ["ГЛАВА I     /     ФАРСАЛ", "CHAPTER I     /     PHARSALUS"],
	"q19": ["Найдите знамя у вала и спасите его", "Recover the standard by the rampart"],
	"q20": ["Отведите знамя за укрепления", "Carry the standard beyond the works"],
	"q21": ["Знамя спасено", "Standard recovered"],
	"q22": ["У метки дайте сигнал четвёртой линии", "Signal the fourth line at the marker"],
	"q23": ["Отразите атаку конницы Помпея", "Repel Pompey’s cavalry"],
	"q24": ["Правый фланг устоял", "The right wing held"],
	"lift": ["Взять знамя", "Take standard"],
	"signal": ["Ввести резерв", "Commit reserves"],
	"standard": ["Знамя у вас. К месту сбора!", "You have the standard. Reach the rally point!"],
	"reserve": ["Резерв вступил в бой", "Reserves committed"],
	"failure": ["Отступление", "Withdrawal"],
	"escapeeast":
	[
		"Знамя снова в строю. Но у Диррахия Помпей отбросил войска Цезаря. Отряд уходит в Фессалию.\n\nПод Фарсалом вам поручено дать сигнал резерву, который должен прикрыть правое крыло от вражеской конницы.",
		"The standard is safe. Yet at Dyrrachium Pompey forced Caesar back. Your unit withdraws to Thessaly.\n\nAt Pharsalus you must signal the reserve that shields the right wing against enemy cavalry."
	],
	"pharsalustitle": ["Фарсал", "Pharsalus"],
	"routed":
	[
		"Всадники отступили. Резерв развернулся против левого крыла Помпея, и вскоре строй противника распался. Побеждённый полководец бежит. Впереди у него путь в Египет.\n\nГлава I   •   Alea Iacta Est   •   +18 денариев",
		"The horsemen withdraw. The reserve turns against Pompey’s left wing. Soon his line breaks. The defeated commander flees, bound for Egypt.\n\nChapter I   •   Alea Iacta Est   •   +18 denarii"
	],
	"eastfact":
	[
		"В 48 г. до н. э. Цезарь потерпел поражение у Диррахия. В решающем сражении у Фарсала его особая четвёртая линия обратила конницу Помпея в бегство. Источник — «Записки о гражданской войне», III.69–74, 88–94.\n\nСпасение конкретного знамени и роль Луция вымышлены. Переход через Адриатику и часть кампаний 49–48 гг. пропущены.",
		"In 48 BC Caesar suffered defeat at Dyrrachium. At Pharsalus his special fourth line put Pompey’s cavalry to flight. Source — Civil War, III.69–74, 88–94.\n\nThe rescue of this standard and Lucius’s role are fictional. The Adriatic crossing and parts of the campaigns of 49–48 BC are omitted."
	],
}
