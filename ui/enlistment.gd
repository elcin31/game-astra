extends RefCounted
const LINES = {
	"emporium": ["Торговать", "Trade"],
	"commission": ["Выполнить поручение", "Work on commission"],
	"tasks": ["Поручения и карта", "Commissions and map"],
	"inventory": ["Походная сумка", "Marching pack"],
	"map": ["Карта похода", "Campaign map"],
	"yard": ["Учебное поле", "Practice yard"],
	"rematch": ["Повторить бой", "Retry bout"],
	"return_title": ["Главное меню", "Main menu"],
	"bout0": ["I   Парирование и ответ", "I   Parry and counter"],
	"bout1": ["II   Обход щитоносца", "II   Outflank a shield bearer"],
	"bout2": ["III   Дистанция копья", "III   Inside the spear"],
	"bout3": ["IV   Дуэль с ветераном", "IV   Veteran duel"],
	"bout4": ["V   Рывок к лучнику", "V   Rush the archer"],
	"bout5": ["VI   Против троих", "VI   Three against one"],
	"task0":
	[
		"Поднимите щит перед ударом и ответьте",
		"Raise the shield just before impact and strike back"
	],
	"task1": ["Обойдите щит или ударьте тяжёлым клинком", "Circle the shield or use heavy blows"],
	"task2": ["Шагните в сторону и сократите дистанцию", "Sidestep the point and close in"],
	"task3": ["Меняйте ритм ударов и направление шага", "Vary your timing and footwork"],
	"task4": ["Защититесь от стрел и атакуйте с разбега", "Block arrows and attack at a run"],
	"task5": ["Сохраняйте проход для отхода", "Keep a line of retreat open"],
	"overlay": ["Показатели в игре", "In-game counters"],
	"probe": ["Замер в лагере  ·  44 с", "Camp test  ·  44 s"],
	"result": ["Скопировать отчёт", "Copy report"],
	"copied": ["Отчёт скопирован", "Report copied"],
	"probeinfo":
	[
		"Камера у костра. Четыре прохода по 10 секунд с прогревом. Огонь выключен, один костёр, шесть костров, ночной лагерь. Сохранения остаются без изменений.",
		"Four timed views by the fire, 10 seconds each plus warm-up. No fire, one fire, six fires and night camp. Saves are unaffected."
	],
	"pixels": ["Масштаб рендера", "Render scale"],
	"textures": ["Детализация текстур", "Texture detail"],
	"shadows": ["Тени", "Shadows"],
	"leaves": ["Растительность", "Vegetation"],
	"distance": ["Дальность", "View distance"],
	"locals": ["Жители и солдаты лагеря", "Residents and off-duty troops"],
	"particles": ["Огонь и дым", "Fire and smoke"],
	"poses": ["Дальние анимации", "Distant animation"],
	"reflection": ["Блики на воде", "Water highlights"],
	"fx": ["Сглаживание и цвет", "Smoothing and colour"],
	"fps": ["Предел кадров", "Frame limit"],
	"custom2": ["Эффекты и симуляция", "Effects and simulation"],
	"defaults": ["Сбросить уточнения", "Clear overrides"],
	"preset": ["По профилю", "Preset"],
	"stow": ["Убрать или достать оружие", "Stow or draw weapon"],
	"sprint": ["Бег", "Run"],
	"swap": ["Сменить оружие", "Swap weapon"],
	"extras":
	[
		"Shift — спринт, Ctrl — шаг, Tab — убрать оружие, V — сменить клинок. Удар с поднятым щитом наносится щитом.",
		"Shift sprints, Ctrl walks, Tab stows your blade, V changes weapon. Attack while guarding to bash."
	],
	"paths": ["Выберите путь", "Choose a path"],
	"canon": ["Историческая кампания  ·  Луций", "Historical campaign  ·  Lucius"],
	"canoninfo":
	[
		"Приказ у Рубикона и семь эпизодов кампании Цезаря. В морском эпизоде вы ведёте корабль Помпея.",
		"Follow Caesar’s campaign from the Rubicon through seven episodes. Take command of a Pompeian ship in the naval episode."
	],
	"create": ["Путь легионера  ·  XIII", "A legionary’s path  ·  XIII"],
	"createinfo":
	[
		"Создайте гражданина Рима, пройдите обучение у Тита и заслужите доверие солдат.",
		"Create a Roman citizen, train under Titus and earn the trust of your comrades."
	],
	"face": ["Лицо", "Face"],
	"hair": ["Волосы", "Hair"],
	"tint": ["Цвет волос", "Hair colour"],
	"beard": ["Борода", "Beard"],
	"eyes": ["Глаза", "Eyes"],
	"skin": ["Оттенок кожи", "Skin tone"],
	"body": ["Телосложение", "Build"],
	"age": ["Возраст", "Age"],
	"scar": ["Шрам", "Scar"],
	"mark": ["Особая примета", "Feature"],
	"name": ["Имя", "Given name"],
	"family": ["Родовое имя", "Family name"],
	"origin": ["Родина", "Home"],
	"tradejob": ["Занятие семьи", "Background"],
	"origins":
	[
		"Рим|Север Италии|Центр Италии|Юг Италии|Цизальпийская Галлия",
		"Rome|Northern Italy|Central Italy|Southern Italy|Cisalpine Gaul"
	],
	"trades":
	[
		"Сын земледельца|Ремесленник|Семья ветерана|Бывший торговец|Бедная семья|Опытный доброволец",
		"Farmer’s son|Artisan|Veteran’s family|Former merchant|Poor household|Experienced volunteer"
	],
	"citizenship":
	[
		"Во всех вариантах вы уже гражданин Рима. Само место рождения этого права не даёт.",
		"You already hold Roman citizenship. Birthplace alone does not grant it."
	],
	"join": ["Вступить в XIII легион", "Join the Thirteenth"],
	"armoury": ["Снаряжение", "Equipment"],
	"portrait": ["Внешность", "Appearance"],
	"profile": ["Послужной список", "Service record"],
	"strength": ["Сила", "Strength"],
	"endurance": ["Стойкость", "Endurance"],
	"agility": ["Ловкость", "Agility"],
	"blade": ["Меч", "Sword"],
	"shieldskill": ["Защита", "Shield"],
	"throwing": ["Метание", "Throwing"],
	"discipline": ["Дисциплина", "Discipline"],
	"leadership": ["Командование", "Leadership"],
	"renown": ["Репутация", "Reputation"],
	"helm": ["Шлем", "Helmet"],
	"tunic": ["Туника", "Tunic"],
	"mail": ["Кольчуга", "Mail"],
	"belt": ["Пояс", "Belt"],
	"boots": ["Обувь", "Footwear"],
	"cloak": ["Плащ", "Cloak"],
	"mainhand": ["Оружие", "Weapon"],
	"offhand": ["Кинжал", "Dagger"],
	"scutum": ["Щит", "Shield"],
	"item0": ["Без шлема|Бронзовый|Лужёный", "Bare head|Bronze|Tinned"],
	"item1": ["Марена|Охра|Индиго", "Madder|Ochre|Indigo"],
	"item2": ["Железо|Бронзовые кольца", "Iron|Bronze rings"],
	"item3": ["Кожа|С накладками", "Leather|Plated"],
	"item4": ["Калиги|Тёмная кожа", "Caligae|Dark leather"],
	"item5": ["Без плаща|Сагум", "No cloak|Sagum"],
	"item6": ["Гладиус|Короткий меч|Гаста", "Gladius|Short sword|Hasta"],
	"item7": ["Без кинжала|Пугио", "No dagger|Pugio"],
	"item8": ["Скутум|Облегчённый|Парма", "Scutum|Light scutum|Parma"],
	"desc0":
	[
		"Бронзовый шлем защищает виски. Лужёный купол помогает своим узнать вас в строю.",
		"Bronze protects the temples. A tinned helmet helps comrades recognise you."
	],
	"desc1":
	[
		"Шерстяная туника под кольчугой. Цвет указывает, в какой группе вы тренировались.",
		"A wool tunic beneath the mail. Colour identifies your training group."
	],
	"desc2":
	[
		"Гибкие ряды колец сохраняют подвижность корпуса.",
		"Flexible rows of rings let the torso turn."
	],
	"desc3":
	[
		"Ремень распределяет вес ножен и походного снаряжения.",
		"The belt distributes the weight of the scabbard and kit."
	],
	"desc4":
	["Подбитая подошва держит дорогу во время марша.", "Hobnails provide traction on the march."],
	"desc5":
	[
		"В походе согревает плечи. В бою его легко заметить.",
		"Warm on the march and visible in a fight."
	],
	"desc6":
	[
		"Меч удобен в тесноте. Гаста бьёт дальше, её основной удар колющий.",
		"Swords suit close quarters. The hasta extends your reach and favours thrusts."
	],
	"desc7":
	[
		"Запасной клинок на поясе. Пригодится в тесной схватке.",
		"A reserve blade on the belt for close fighting."
	],
	"desc8":
	[
		"Тяжёлый скутум держит удар. Лёгкий щит удобнее при смене позиции.",
		"The scutum absorbs blows. A light shield helps you reposition."
	],
	"inspect": ["Повернуть  ·  тяните по модели", "Drag across the model to rotate"],
	"zoom": ["Лицо  /  В полный рост", "Face  /  Full length"],
	"ready": ["Применить", "Apply"],
	"worn": ["Состояние комплекта", "Kit condition"],
	"exp": ["Опыт", "Experience"],
	"trustoff": ["Доверие Тита", "Titus’s trust"],
	"newrank": ["Новое назначение", "New assignment"],
	"recruit": ["Присяга XIII легиону", "Joining the Thirteenth"],
	"oath":
	[
		"Цезарь ждёт нас к рассвету. Вот твой щит, возьми оружие. Прежде чем идти к реке, найди Гая у знамени. Он покажет, как остаться в живых.",
		"Caesar expects us by dawn. Take this shield and your weapon. Find Gaius by the standard before marching to the river. He will show you how to stay alive."
	],
	"kit": ["Принять снаряжение и приказ", "Accept the kit and orders"],
	"past": ["Я знаю толк в зерне. Проверю запасы.", "I know grain. I can check the stores."],
	"past1": ["Я починю пряжки в нашей палатке.", "I can mend our tent mates’ buckles."],
	"past2": ["Отец учил меня держать строй.", "My father taught me to hold the line."],
	"past3": ["Доверь мне счёт вестовых денег.", "Let me account for the messengers’ pay."],
	"past4":
	[
		"Мы делились последним. Возьму дежурство.",
		"We shared what little we had. I will stand watch."
	],
	"past5":
	["Я уже ходил в поход. Поставь меня в дозор.", "I have marched before. Put me on watch."],
	"partner": ["Гай Флавий   •   легионер", "Gaius Flavius   •   legionary"],
	"training":
	[
		"Сегодня я твой противник. Держись в двух шагах, лицом ко мне. Подними щит, когда замахнусь. После удара отпусти защиту и ответь мечом. По-настоящему бить не стану.",
		"Today I am your opponent. Face me from two paces. Raise your shield as I wind up. Then drop your guard and strike back. I will pull my blows."
	],
	"spar": ["Встать в стойку", "Take your stance"],
	"drill0": ["Представьтесь центуриону", "Report to the centurion"],
	"drill1": ["Познакомьтесь с Гаем у знамени", "Meet Gaius by the standard"],
	"drill2": ["Подойдите к Гаю и закройтесь щитом", "Approach Gaius and block his strike"],
	"drill3": ["Ответьте Гаю ударом меча", "Strike back at Gaius"],
	"drill4": ["Доложите об учении Титу", "Report back to Titus"],
	"trained":
	["Учение окончено. Вернитесь к центуриону.", "Drill complete. Report back to the centurion."],
	"duties":
	[
		"Назначения за первую главу отражают доверие командира. Это условная игровая карьера.",
		"Chapter I assignments reflect your commander’s trust. The progression is fictional."
	],
	"outfitlocked": ["Снаряжение выдаст Тит в лагере.", "Titus issues your kit in camp."],
	"customfact":
	[
		"Служба вашего легионера и его назначения вымышлены.",
		"Your legionary’s service and assignments are fictional."
	],
	"repair": ["Починить комплект  ·  2 денария", "Repair kit  ·  2 denarii"],
	"nomoney": ["Нужно 2 денария", "Requires 2 denarii"],
	"reverse": ["Инверсия по вертикали", "Invert vertical look"],
	"shake": ["Тряска камеры", "Camera shake"],
	"opacity": ["Непрозрачность", "Opacity"],
	"southpaw": ["Джойстик справа", "Right-hand joystick"],
	"adjust": ["Управление и камера", "Controls and camera"],
	"advanced": ["Графика подробно", "Graphics options"],
	"monitor": ["Диагностика", "Diagnostics"]
}
