local _,F=...
local L={}; F.Localization=L
local function ru(s) return type(s)=='string' and (s:find('\208[\144-\191]') or s:find('\209[\128-\145]') or s:find('\208\129'))~=nil end
L.IsRussian=ru
local function text(s) return type(s)=='string' and s:match('%S') and s or nil end
local function isRU() return not GetLocale or GetLocale()=='ruRU' end
local function localized(...) for i=1,select('#',...) do local s=select(i,...); if ru(s) then return s end end end
local manual={creature={},quest={},item={},spell={}}
-- Descriptive translations for new entities not yet localized in the client/source.
-- These are deliberately identified as unofficial, never presented as Blizzard strings.
local npcs=[=[
210107|Кэкл
222233|Ок'зи
242498|Робот-реагентщик
247237|Берсерк Черной Пасти
248041|Олень Хиджала
248196|Аптекарь Дюрель
248197|Гор'мак
248198|Аза'бек
248199|Бенерис
248200|Физзлфьюз
248201|Павани
248202|Джим'бек
248464|Нимси
248474|Геоскульптор Йип
249220|Гарпия из стаи Червекрылых
249221|Ведьма ветра из стаи Червекрылых
249222|Засадница из стаи Червекрылых
249224|Дитя Тортоллы
249229|Дозорный-страж Скверны
249230|Оскверняющая гончая
250023|Раб Черной Пасти
250027|Охотник за головами Черной Пасти
250283|Нападающий из племени Злобного Плавника
250657|Рат'маэль
251261|Матриарх гиппогрифов
251284|Защитник-гиппогриф
251291|Молодой гиппогриф
251661|Ветробег
251684|Странный отшельник
251905|Зеррил Тихий Ветер
251913|Эйди Трижды Кованая
251918|Бандит нагорья
251991|Талин Мерцающая Нить
251992|Фенн Ясная Погода
251993|Индарий Солнечный Шов
251997|Норвин Олдерман
252068|Ал'Акет Призыватель Бури
252083|Дерек Оддс
252084|Катерина Ли
252376|Эмери Таллгаст
252380|Отесия Ивенгейл
252802|Голодный бандит
252820|Разбойник с большой дороги
253139|Горхак
253140|Молкар
253195|Ал'Акет Проповедник
253272|Некромант из племени Маграм
253394|Трупоед
253524|Кочевник из племени Иглогривых
253526|Череподробитель из племени Иглогривых
254151|Вейн Лунный Взор
254345|Сириэль Ночной Дождь
254560|Заклинатель теней Сумеречного Молота
254596|Ал'Акет Целитель
255347|Душегуб из племени Легаши
255724|Меланори
255769|Громила Красногорья
255772|Зверолов Красногорья
255774|Разведчик Красногорья
255851|Взрослый бледноклык
255891|Грунгл
255894|Хозяин таверны Зизплинк
255895|Гриззек
255898|Мурлок-оракул
255901|Песчаный ползун
255906|Снаргл
256629|Дала Фейрмо
256655|Горг
256728|На'зок
256729|Нина Шурфайр
256730|Стондри Темный Молот
256731|Калси Санден
256732|Алинсия
256733|Фриц Физзл
256734|Даниэль Стичсонг
256735|Мивин Тенеплет
256740|Ящик припасов для наложения чар
256741|Корзина текстильных припасов
256797|Осквернитель Сумеречного Молота
256798|Послушник Сумеречного Молота
256799|Защитник Сумеречного Молота
256952|Налетчик Сумеречного Молота
257003|Ишли Шепот Ветра
257004|Эйса Брайтгаст
257005|Валиена Свифтгейл
257006|Ньяла Яркое Пламя
257008|Бейланн Быстрое Течение
257018|Налейя Таттерменд
257019|Ньясса Свифтдраут
257020|Насаланна Песня Ветра
257021|Халасса Фернбриз
257022|Мессана Крествинд
257024|Мендаласс Таттерменд
257532|Младший провидец повелителей ветра
257901|Буканьер Восточного моря
257910|Мушкетер Восточного моря
257915|Налетчик Восточного моря
257926|Разведчик Фархолда
258306|Бабушка Прялка
258415|Анджела Уорд
258463|Дара
258466|Бораму
258548|Элли Стоунброу
258568|Антонио Болеро
258572|Дани'илл
258588|Огромный рак
259054|Патриарх диких равнин
259250|Альфонс Дюма
259267|Равнинный койот
259433|Оскверненный фанатик
259434|Оскверненный работник
259860|Марта Уэллсворт
259962|Фимбо Гризмитц
260157|Старый снежный барс
260422|Пепельный послушник
260487|Гритта Чамвотер
260562|Мелбин Паудерфьюз
260565|Кор'гар
260566|Физзикс Бумшот
260570|Стич Пинвиззл
260797|Старый кроколиск
260803|Паук нагорья
260804|Скрытень нагорья
261313|Налук
263307|Гадюка лесной поляны
263440|Хамур
264078|Сутара Охотница Равнин
264081|Паук Мрачного Восхода
265944|Уильям Пикман
266881|Па'зула
267000|Пейдж
267308|Мясоед из племени Иглошкурых
267314|Берсерк из племени Иглошкурых
268624|Налетчик из племени Иглошкурых
270667|Жрец Фархолда
270780|Куджо
270892|Гоаз Страж
271346|Лазутчик из клана Драконьей Пасти
271348|Связыватель душ из клана Драконьей Пасти
271351|Возвращатель из клана Драконьей Пасти
271530|Старый вендиго
272646|Миранда Тернер
275322|Патриция Иган
275437|Темный каратель
275662|Разведчица из племени Злобных Хвостов
275663|Прислужница из племени Злобных Хвостов
275703|Молодой плеточник
276003|Малый элементаль льда
276061|Ветхий уборочный голем
276067|Ангус Молотобой
277945|Счастливый путешественник
]=]
local quests=[=[
89013|В хмельном настроении
90854|Кожа для ненастной погоды
91920|Дикие глаза
92553|Пополнение запасов провизии
92754|Новая потребность в защите от темной магии
92755|Таинственный мистицизм
92814|Мне нужен портной
92817|Техника работы с кожей
92818|Большие, нет, ОГРОМНЫЕ железные топоры
93317|Сезон крабов
95121|Вкус моря
95162|Добыча бледноклыков
95697|Меняющиеся вкусы
96026|Шаг второй: больше камня
96874|Это топор позвоночника
96875|Звери Громового хребта
]=]
local function parse(s,t) for id,v in s:gmatch('(%d+)|([^\n]+)') do t[tonumber(id)]=v end end
parse(npcs,manual.creature); parse(quests,manual.quest)
local phrases={
 ['Enchant 2H Weapon - Lesser Agility']='Чары для двуручного оружия — малая ловкость', ['Enchant 2H Weapon - Lesser Strength']='Чары для двуручного оружия — малая сила', ['Enchant 2H Weapon - Strength']='Чары для двуручного оружия — сила', ['Enchant 2H Weapon - Mighty Healing Power']='Чары для двуручного оружия — мощь исцеления', ['Enchant 2H Weapon - Mighty Spell Power']='Чары для двуручного оружия — мощь заклинаний',
 ['Enchant 2H Weapon - Spellblasting']='Чары для двуручного оружия — взрыв заклинаний', ['Enchanted Repellent']='Зачарованное отпугивающее средство',['Scroll: Wrath of the Swarm']='Свиток: гнев роя', ['EZ-Thro Tru-Trigger']='Простой в применении надежный детонатор',['Tru-Trigger Frag Bomb']='Осколочная бомба с надежным детонатором',
 ['Smoking Heart of the Mountain']='Дымящееся сердце горы',['Demon Forged Breastplate']='Выкованный демоном нагрудник',['9-60 Battery Pack']='Аккумуляторный блок 9-60',['Ez-Thro Radiation Bomb']='Простая радиационная бомба',['High-Yield Radiation Bomb']='Мощная радиационная бомба',['Gnomish Weather Machine NYI']='Гномский погодный аппарат (не реализован)',['Drinkable Stratholme Holy Water']='Питьевая святая вода Стратхольма',['Cleansed Felbloom']='Очищенный цветок Скверны',['Draught of Water Walking']='Зелье хождения по воде',
 ['Solid Chest']='Прочный сундук',['Battered Chest']='Побитый сундук',['Tattered Chest']='Потрепанный сундук',['Large Iron Bound Chest']='Большой окованный железом сундук',['Large Solid Chest']='Большой прочный сундук',['Ancient Treasure']='Древнее сокровище',["Knot Thimblejack's Cache"]='Тайник Нота Уздечника',['Dark Coffer']='Темный сейф',['Large Battered Chest']='Большой побитый сундук',["Captain's Chest"]='Сундучок капитана',['Blacksmithing Plans']='Кузнечные чертежи',['Fishing Bobber']='Поплавок',['Large Mithril Bound Chest']='Большой сундук, окованный мифрилом',['an object']='Игровой объект',["Kolkar's Booty"]='Добыча Колкаров',['Gordok Tribute']='Дань Гордоков',
 ['Darkmoon Prize Ticket']='Призовой купон ярмарки Новолуния',["Merchant's Favor"]='Милость торговца',['Deadwood Tribal Beads']='Бусы племени Мертвого Леса',['Carved Centaur Totem']='Резной тотем кентавров',
}
local parts={Boots='Сапоги',Gloves='Перчатки',Handguards='Боевые рукавицы',Gauntlets='Рукавицы',Grips='Перчатки',Mitts='Рукавицы',Leggings='Поножи',Legguards='Набедренники',Legplates='Латные поножи',Pants='Штаны',Trousers='Брюки',Kilt='Килт',Mantle='Оплечье',Pauldrons='Наплечье',Spaulders='Наплечники',Shoulders='Наплечники',Shoulderpads='Наплечники',Epaulets='Эполеты',Treads='Башмаки',Sandals='Сандалии',Stompers='Тяжелые сапоги',Greaves='Наголенники',Sabatons='Латные сапоги'}
local sets={Demonheart='демонического сердца',Manaflare='вспышки маны',Justice='правосудия',Grimstitch='мрачного шва',Grovekeeper='хранителя рощи',Spiritcaller='призывателя духов',["Wildstalker's"]='дикого охотника'}
local function phrase(s)
 if not text(s) then return nil end
 if phrases[s] then return phrases[s] end
 local a,b=s:match('^(%S+) (%S+)$'); if sets[a] and parts[b] then return parts[b]..' '..sets[a] end
 a,b=s:match('^(%S+) of (%S+)$'); if parts[a] and (b=='Conviction' or b=='Glory') then return parts[a]..(b=='Conviction' and ' убежденности' or ' славы') end
 a,b=s:match('^(%a+): (.+)$'); local prefix=({Formula='Формула',Schematic='Схема',Recipe='Рецепт',Plans='Чертеж',Pattern='Выкройка'})[a]; if prefix then local n=phrase(b); if n then return prefix..': '..n end end
end
local zones={['Alterac Mountains']='Альтеракские горы',['Arathi Highlands']='Нагорье Арати',Ashenvale='Ясеневый лес',Azshara='Азшара',['Burning Steppes']='Пылающие степи',Darkshore='Темные берега',Desolace='Пустоши',['Dun Morogh']='Дун Морог',Durotar='Дуротар',Duskwood='Сумеречный лес',['Dustwallow Marsh']='Пылевые топи',['Eastern Plaguelands']='Восточные Чумные земли',['Elwynn Forest']='Элвиннский лес',Felwood='Оскверненный лес',Feralas='Фералас',['Hillsbrad Foothills']='Предгорья Хилсбрада',['Loch Modan']='Лок Модан',Mulgore='Мулгор',['Redridge Mountains']='Красногорье',Riverglades='Речные поляны',Silithus='Силитус',['Silverpine Forest']='Серебряный бор',['Stonetalon Mountains']='Когтистые горы',['Stranglethorn Vale']='Тернистая долина',['Swamp of Sorrows']='Болото Печали',Tanaris='Танарис',Teldrassil='Тельдрассил',['The Barrens']='Степи',['The Hinterlands']='Внутренние земли',['Thousand Needles']='Тысяча Игл',['Thunder Bluff']='Громовой Утес',['Tirisfal Glades']='Тирисфальские леса',["Un'Goro Crater"]='Кратер Ун’Горо',Undercity='Подгород',['Western Plaguelands']='Западные Чумные земли',Westfall='Западный Край',Wetlands='Болотина',Winterspring='Зимние Ключи',Badlands='Бесплодные земли',['Blasted Lands']='Выжженные земли',['Deadwind Pass']='Перевал Мертвого Ветра',['Searing Gorge']='Тлеющее ущелье',Orgrimmar='Оргриммар',Ironforge='Стальгорн',['Stormwind City']='Штормград',Darnassus='Дарнас',['Mount Hyjal']='Гора Хиджал',Kalimdor='Калимдор',['Eastern Kingdoms']='Восточные королевства',["Shen'dralas"]='Шен’дралас',['Zephras Isle']='Остров Зефрис',['Moonglade']='Лунная поляна'}
local function questie(kind,id)
 if not id then return nil end
 local lib=LibQuestieDB; local entity=lib and lib[({creature='Npc',quest='Quest',item='Item',object='Object'})[kind]]
 return entity and F.call(entity.name,id)
end
local function native(kind,id)
 if type(id)~='number' then return nil end
 if kind=='item' then return F.call(C_Item and C_Item.GetItemNameByID,id) or F.call(GetItemInfo,id) end
 if kind=='spell' then return F.call(C_Spell and C_Spell.GetSpellName,id) or F.call(GetSpellInfo,id) end
 if kind=='quest' then return F.call(C_QuestLog and C_QuestLog.GetTitleForQuestID,id) end
end
local labels={creature='Существо',quest='Задание',item='Предмет',spell='Рецепт',object='Объект',currency='Валюта'}
function L.Name(kind,id,provided)
 local game=native(kind,id); if not isRU() then return text(game) or text(provided) or ((labels[kind] or 'Запись')..' #'..tostring(id or '?')) end
 local lookup=F.RussianNames and F.RussianNames[kind]
 local q=questie(kind,id)
 local n=localized(game,provided,q,lookup and lookup[id]); if n then return n end
 n=(manual[kind] and manual[kind][id]) or phrase(provided or game); if n then return n..' *' end
 local raw=text(provided) or text(game); local base=(labels[kind] or 'Запись')..(id and ' #'..id or '')
 if raw and not raw:match('^NPC %d+$') and not raw:match('^Quest %d+$') and not raw:match('^#%d+$') then return base..' (нет перевода: '..raw..')' end
 return base..' (название не указано)'
end
function L.Zone(name,id)
 if not isRU() then return text(name) or 'Зона не указана' end
 local map=type(id)=='number' and F.call(C_Map and C_Map.GetMapInfo,id)
 return localized(name,type(map)=='table' and map.name) or zones[name] or (text(name) and 'Зона (нет перевода: '..name..')') or 'Зона не указана'
end
function L.Currency(c)
 local v=F.call(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo,c.id)
 return localized(type(v)=='table' and v.name,c.name) or L.Name(c.type=='item' and 'item' or 'currency',c.id,c.name)
end
function L.Source(s)
 if not text(s) then return nil end
 if ru(s) then return s end
 local a=s:lower()
 if a:find('inferred',1,true) then return 'Предполагаемый источник: подтверждения именно у этого наставника пока нет.' end
 if a:find('classic',1,true) and a:find('not confirmed',1,true) then
  if a:find('players priced',1,true) then return 'Стоимость обучения взята из Classic; в Forever фактическая цена может отличаться.' end
  if a:find('lunar festival',1,true) then return 'Данные Classic: задание Лунного фестиваля пока не найдено в клиенте Forever; других источников нет.' end
  return 'Данные Classic (CMaNGOS); не подтверждено в Forever.'
 end
 if a:find('reputation discount',1,true) then return 'Цена подтверждена в Forever; указана без скидки за репутацию.' end
 if a:find('seen in forever',1,true) or a:find('seen in wow forever',1,true) then return 'Подтверждено наблюдениями игроков Forever.' end
 return 'Происхождение данных требует уточнения.'
end
function L.Speculation(s)
 if type(s)~='string' then return 'Причина не уточнена.' end
 if s:find('Needs an item',1,true) then return 'Требуется предмет, отсутствующий в клиенте Forever; изготовление может быть недоступно.' end
 if s:find('A leftover copy',1,true) then return 'Оставшаяся копия рецепта: существует другой рецепт с таким же названием; способ изучения не подтвержден.' end
 if s:find('Season of Discovery item',1,true) then return 'Предмет Сезона открытий остался в файлах клиента; доступность в Forever не подтверждена.' end
 return ru(s) and s or 'Причина недоступности требует уточнения.'
end
L.Credit='Данные: ForeverDB.net — https://foreverdb.net'
L.Note='* Неофициальный перевод; название может отличаться от игрового.'
L.Phrases=phrases
L.Zones=zones
L.Manual=manual
L.Phrase=phrase
L.Localized=localized
L.IsRU=isRU
