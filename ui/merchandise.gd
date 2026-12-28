extends RefCounted
# Catalogue keys and serialised equipment indices stay independent of display names.
const LABELS = {
	"ensis":
	[
		"Короткий меч",
		"Short sword",
		"Для быстрых ударов в тесном строю.",
		"A quick blade for close ranks."
	],
	"hasta":
	[
		"Гаста",
		"Hasta",
		"Длинное копьё для удержания дистанции.",
		"A long spear to keep an enemy at bay."
	],
	"pugio":
	["Пугио", "Pugio", "Запасной кинжал на поясе легионера.", "A reserve dagger worn at the belt."],
	"galea":
	[
		"Лужёный шлем",
		"Tinned helmet",
		"Щёчные пластины крепятся на шарнирах.",
		"Hinged cheek guards frame the face."
	],
	"hamata":
	[
		"Кольчуга",
		"Bronze mail",
		"Панцирь из плотно сплетённых бронзовых колец.",
		"Close-woven rings of bronze protect the torso."
	],
	"parma":
	[
		"Парма",
		"Parma",
		"Круглый щит с усиленным центром.",
		"A round shield with a reinforced boss."
	],
	"levis":
	[
		"Лёгкий скутум",
		"Light scutum",
		"Облегчённый щит для подвижного боя.",
		"A lighter shield for mobile fighting."
	],
	"far":
	[
		"Полба",
		"Spelt",
		"Полевой паёк. Восстанавливает до 55 ед. сил.",
		"A field ration. Restores up to 55 stamina."
	],
	"sal":
	[
		"Пилум",
		"Pilum",
		"Метательный дротик. Пополняет запас на один.",
		"One throwing spear for the next engagement."
	],
	"linum":
	[
		"Льняное полотно",
		"Linen cloth",
		"Один отрез даёт одну перевязку.",
		"One bolt makes a single dressing."
	],
	"acetum":
	[
		"Лекарство",
		"Medicine",
		"Снадобье восстанавливает до 35 ед. здоровья.",
		"Restores up to 35 health when taken."
	],
	"sagum":
	[
		"Сагум",
		"Sagum",
		"Шерстяной плащ с бронзовой застёжкой.",
		"A woollen cloak with a bronze clasp."
	],
	"tunica":
	[
		"Туника индиго",
		"Indigo tunic",
		"Прочная туника для походной службы.",
		"A durable tunic for the march."
	],
	"caligae":
	[
		"Тёмные калиги",
		"Dark caligae",
		"Кожаная обувь для долгих переходов.",
		"Dark leather marching sandals."
	],
	"cingulum":
	[
		"Пояс с накладками",
		"Plated belt",
		"Воинский пояс с металлическими бляхами.",
		"A military belt faced with metal plates."
	],
	"repair":
	[
		"Ремонт комплекта",
		"Kit repair",
		"Мастер поправит кольца и заменит ремни.",
		"The smith mends the rings and replaces straps."
	]
}
const VENDORS = [
	["Оружейник", "Bladesmith"],
	["Бронник", "Armourer"],
	["Обоз", "Provisions"],
	["Лекарь", "Medic"],
	["Портной", "Clothier"]
]
const ERRORS = {
	"empty": ["Нет в сумке", "None in pack"],
	"few": ["В сумке меньше товара", "Not enough in pack"],
	"poor": ["Не хватает денариев", "Not enough denarii"],
	"equipped": ["Сначала снимите предмет", "Remove it before selling"],
	"sold": ["Распродано", "Sold out"],
	"low": ["Не хватает товара в лавке", "Not enough in stock"],
	"full": ["Сумка полна", "Pack is full"],
	"rank": ["Нужна поддержка легиона", "Legion support required"],
	"vendor": ["Другой торговец", "Wrong merchant"],
	"capacity": ["Превышен лимит", "Capacity reached"],
	"intact": ["Комплект исправен", "Kit in good order"],
	"rested": ["Силы восстановлены", "Full stamina"],
	"healthy": ["Здоровье полное", "Full health"],
	"quiver": ["Пилумов достаточно", "Pilum supply full"],
	"stale": ["Условия изменились", "Offer changed"],
	"write": ["Нет записи. Обмен отменён", "Save failed. Trade cancelled"],
	"invalid": ["Недоступно", "Unavailable"]
}
const NOTICE = {
	"buy": ["Покупка", "Purchased"],
	"sell": ["Продажа", "Sold"],
	"wear": ["Надето", "Equipped"],
	"remove": ["Снято", "Removed"],
	"use": ["Использовано", "Used"],
	"repair": ["Комплект починен", "Kit restored"]
}
