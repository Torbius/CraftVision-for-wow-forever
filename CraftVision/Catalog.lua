local ADDON,F=...
local C={}; F.Catalog=C
local L=F.Localization
local data=F.foreverDB or {}; local professions=data.professions or {}
local function valid(n) return type(n)=='number' and n>=0 and n<math.huge end
local function pos(n) return valid(n) and n>0 end
local function text(v) return type(v)=='string' and v:match('%S') and v or nil end
local function safe(v) return tostring(v or ''):gsub('|','||') end
local function first(t,...) if type(t)~='table' then return nil end; for i=1,select('#',...) do local k=select(i,...); if t[k]~=nil then return t[k] end end end
function C.Profession(id) return professions[id] end
function C.Raw(id,spell) local p=professions[id]; return p and p.recipes and p.recipes[spell] end
function C.Bands(id) local r=C.Raw(F.scanProfID or F.profID,id); local s=r and r.skill; if type(s)=='table' and valid(s.orange) and valid(s.yellow) and valid(s.green) and valid(s.grey) and s.orange<=s.yellow and s.yellow<=s.green and s.green<=s.grey then return s.orange,s.yellow,s.green,s.grey,'ForeverDB.net' end end
local function recipeName(r) return L.Name('spell',r.spellId,r.name) end
local categories={Blacksmithing='Кузнечное дело',Alchemy='Алхимия',Enchanting='Наложение чар',Engineering='Инженерное дело',Leatherworking='Кожевничество',Tailoring='Портняжное дело',Mining='Горное дело',Herbalism='Травничество',Skinning='Снятие шкур',Fishing='Рыбная ловля',Cooking='Кулинария',['First Aid']='Первая помощь',Camping='Лагерь',['Smelted Bars']='Переплавка', ['Mail Chestguards']='Кольчужные нагрудники', ['Inert Enchanting Rods']='Заготовки жезлов'}
local extraCategories={["Agility Food"]="Еда на ловкость",["Ammo Pouches"]="Подсумки",["Ammunition"]="Боеприпасы",["Amulet Enchants"]="Чары для амулетов",["Armor Food"]="Еда на броню",["Armor Kits"]="Накладки на броню",["Attack Power Food"]="Еда на силу атаки",["Bags"]="Сумки",["Bandages"]="Бинты",["Belts"]="Пояса",["Boots Enchants"]="Чары для обуви",["Bracer Enchants"]="Чары для наручей",["Bracers"]="Наручи",["Chest Enchants"]="Чары для нагрудников",["Cloak Enchants"]="Чары для плащей",["Cloaks"]="Плащи",["Cloth Headgear"]="Тканевые головные уборы",["Combat Prowess Food"]="Боевая еда",["Consumable Devices"]="Расходуемые устройства",["Curatives"]="Лечебные средства",["Curios"]="Диковинки",["Daggers"]="Кинжалы",["Delightful Drinks"]="Особые напитки",["Devices"]="Устройства",["Draughts"]="Напитки",["Dressed for the Occasion"]="Праздничная одежда",["Elixirs"]="Эликсиры",["Everyday Meals"]="Обычная еда",["Explosives"]="Взрывчатка",["Fireworks"]="Фейерверки",["Fisherman's Delights"]="Рыбные блюда",["Fist Weapons"]="Кистевое оружие",["Flasks"]="Настои",["Gadgets"]="Приспособления",["Glove Enchants"]="Чары для перчаток",["Gloves"]="Перчатки",["Greater Transmutations"]="Великие трансмутации",["Healing Potions"]="Лечебные зелья",["Hoods"]="Капюшоны",["Intellect Food"]="Еда на интеллект",["Leather Belts"]="Кожаные пояса",["Leather Boots"]="Кожаная обувь",["Leather Bracers"]="Кожаные наручи",["Leather Chestguards"]="Кожаные нагрудники",["Leather Gauntlets"]="Кожаные перчатки",["Leather Headgear"]="Кожаные головные уборы",["Leather Helmets"]="Кожаные шлемы",["Leather Legguards"]="Кожаные поножи",["Leather Pauldrons"]="Кожаные наплечники",["Leggings"]="Поножи",["Lesser Transmutations"]="Малые трансмутации",["Mail Belts"]="Кольчужные пояса",["Mail Boots"]="Кольчужная обувь",["Mail Bracers"]="Кольчужные наручи",["Mail Gauntlets"]="Кольчужные перчатки",["Mail Headgear"]="Кольчужные головные уборы",["Mail Helmets"]="Кольчужные шлемы",["Mail Legguards"]="Кольчужные поножи",["Mail Pauldrons"]="Кольчужные наплечники",["Miscellaneous"]="Разное",["Miscellaneous Cuisines"]="Прочие блюда",["Off-Hand Enchants"]="Чары для левой руки",["Off-Hands"]="Предметы в левую руку",["One-Handed Axes"]="Одноручные топоры",["One-Handed Maces"]="Одноручное дробящее",["One-Handed Swords"]="Одноручные мечи",["Parts"]="Детали",["Pets and Guardians"]="Питомцы и стражи",["Plate Belts"]="Латные пояса",["Plate Boots"]="Латная обувь",["Plate Bracers"]="Латные наручи",["Plate Chestguards"]="Латные нагрудники",["Plate Gauntlets"]="Латные перчатки",["Plate Headgear"]="Латные головные уборы",["Plate Helmets"]="Латные шлемы",["Plate Legguards"]="Латные поножи",["Plate Pauldrons"]="Латные наплечники",["Polearms"]="Древковое оружие",["Potions"]="Зелья",["Quivers"]="Колчаны",["Ranged Weapons"]="Оружие дальнего боя",["Reagents"]="Реагенты",["Recovery Potions"]="Зелья восстановления",["Relics"]="Реликвии",["Robes and Vests"]="Одеяния и жилеты",["Runed Enchanting Rods"]="Рунические жезлы",["SEASON OF DISCOVERY"]="Сезон открытий",["Scopes"]="Прицелы",["Shield Enchants"]="Чары для щитов",["Shields"]="Щиты",["Shirts"]="Рубашки",["Shoes"]="Обувь",["Soothing Drinks"]="Успокаивающие напитки",["Spaulders"]="Наплечники",["Specialty Bags"]="Специальные сумки",["Spell Damage Food"]="Еда на урон заклинаний",["Stamina Food"]="Еда на выносливость",["Staves"]="Посохи",["Strength Food"]="Еда на силу",["Thrown"]="Метательное оружие",["Two-Handed Axes"]="Двуручные топоры",["Two-Handed Maces"]="Двуручное дробящее",["Two-Handed Swords"]="Двуручные мечи",["Two-Handed Weapon Enchants"]="Чары для двуручного оружия",["Wands"]="Жезлы",["Weapon Enchants"]="Чары для оружия",["Weapon Oils"]="Масла для оружия",["Weapon Stones"]="Точила",["Winter Veil Treats"]="Угощения Зимнего Покрова",["Wizard Oils"]="Волшебные масла"}
for k,v in pairs(extraCategories) do categories[k]=v end
function L.Category(name,id) return categories[name] or (L.IsRussian(name) and name) or (not L.IsRU() and text(name)) or ("Прочие рецепты"..(id and " #"..id or "")) end
-- Use one canonical taxonomy for both live and offline recipes.
local function family(name)
    if not name then return nil end
    if name:match('^One%-Handed') or name:match('^Two%-Handed') or name=='Daggers' or name=='Fist Weapons' or name=='Polearms' or name=='Staves' or name=='Thrown' or name=='Ranged Weapons' then return 'weapon','Оружие',10 end
    if name:match('^Mail ') or name:match('^Plate ') or name:match('^Leather ') or name:match('^Cloth ') or name=='Shields' then return 'armor','Доспехи',20 end
    if name=='Reagents' or name=='Parts' or name=='Inert Enchanting Rods' then return 'materials','Материалы',30 end
    return nil
end
local function categoryPath(cat)
    local p,seen={},{}; local originalName=type(cat)=="table" and cat.name
    while type(cat)=='table' and cat.id and not seen[cat.id] and #p<16 do
        seen[cat.id]=true; table.insert(p,1,{id=cat.id,name=L.Category(cat.name,cat.id),order=cat.order}); cat=cat.parent
    end
    -- The profession itself is already shown in the window title.
    if #p>1 then table.remove(p,1) end
    local key,name,order=family(originalName)
    if key then table.insert(p,1,{id='cv:'..key,name=name,order=order}) end
    return p
end
local itemNames={}
for _,p in pairs(professions) do for _,r in pairs(p.recipes or {}) do
    local function remember(x) if type(x)=='table' and pos(x.itemId) and text(x.name) and (not itemNames[x.itemId] or L.IsRussian(x.name)) then itemNames[x.itemId]=x.name end end
    remember(r.makes); for _,m in ipairs(r.reagents or {}) do remember(m) end; for _,m in ipairs((r.learnedFrom or {}).recipeItems or {}) do remember(m) end
end end
function C.ItemName(id) return itemNames[id] end
local marketMemo
local function materials(raw)
    local result,by={},{}; local complete=type(raw.reagents)=='table' and #raw.reagents>0
    for _,m in ipairs(raw.reagents or {}) do
        local item=first(m,'itemId','itemID','id'); local qty=first(m,'count','quantity','qty')
        if pos(item) and pos(qty) then
            if not by[item] then local entry=marketMemo and marketMemo[item]; if not entry then local price,source,age=F.Price(item); entry={price=price,source=source,age=age,have=F.Bags(item)}; if marketMemo then marketMemo[item]=entry end end; by[item]={id=item,qty=0,price=entry.price,source=entry.source,age=entry.age,have=entry.have,name=L.Name('item',item,m.name)}; result[#result+1]=by[item] end
            by[item].qty=by[item].qty+qty
        else complete=false end
    end
    return result,complete
end
local function difficulty(s,skill)
    if not s or not valid(s.orange) or not valid(s.yellow) or not valid(s.green) or not valid(s.grey) or s.orange>s.yellow or s.yellow>s.green or s.green>s.grey or skill<s.orange then return nil end
    if skill<s.yellow then return 0 elseif skill<s.green then return 1 elseif skill<s.grey then return 2 else return 3 end
end
local function fromRaw(raw,skill,cap,status)
    local s=raw.skill or {}; local path=categoryPath(raw.category); local cat=path[#path]; local mats,complete=materials(raw); local makes=raw.makes or {}
    local r={id=raw.spellId,name=recipeName(raw),icon=raw.icon and (tonumber(raw.icon) or tonumber(raw.icon:match('/(%d+)%.webp')) or 134400) or 134400,categoryID=cat and cat.id,category=cat and cat.name,categoryPath=path,at=skill,d=difficulty(s,skill),o=s.orange,y=s.yellow,g=s.green,grey=s.grey,source='ForeverDB.net',mats=mats,complete=complete,gain=1,output=makes.itemId,madeMin=makes.min or makes.count,madeMax=makes.max or makes.count,learnState=status,raw=raw,catalogOnly=true}
    r.full=valid(r.o) and valid(r.y) and valid(r.g) and valid(r.grey) and r.o<=r.y and r.y<=r.g and r.g<=r.grey
    if not r.full then r.o,r.y,r.g,r.grey=nil,nil,nil,nil end
    r.cost=F.Cost(mats,complete,1,false)
    -- Hypothetical skill colours are display-only; catalog records never enter planner/craft.
    if r.full and r.d~=nil and cap>0 then r.p=F.Chance(r,skill,cap,false); r.approx=true end
    if r.cost and r.p and r.p>0 and cap>skill then r.per=r.cost/r.p end
    return r
end
local function spellKnown(id)
    return F.call(IsPlayerSpell,id)==true or F.call(IsSpellKnown,id)==true or F.call(C_SpellBook and C_SpellBook.IsSpellKnown,id)==true
end
function C.Rebuild()
    local p=professions[F.profID]; local rows,by={},{}; local skill,cap=F.skill or 0,F.cap or 0
    local snapshot=F.db and F.db.recipes and F.db.recipes[tostring(F.profID)]
    local verified=not F.browseUnlearned and type(snapshot)=='table' and type(snapshot.states)=='table' and snapshot.states or {}
    local active=not F.browseUnlearned and F.Craft and F.Craft.Active()==F.profID and F.profID~=nil and ProfessionsFrame and ProfessionsFrame:IsShown()
    local T=C_TradeSkillUI or {}
    if not F.browseUnlearned then
        for _,r in ipairs(F.rows) do
            r.learnState='learned'; r.raw=C.Raw(F.profID,r.id)
            if L.IsRU() and not L.IsRussian(r.name) then r.name=L.Name('spell',r.id,r.raw and r.raw.name or r.name) end
            -- Keep native data for crafting, but use the same category tree as the catalog.
            r.catalogPath=r.raw and categoryPath(r.raw.category) or nil
            rows[#rows+1]=r; by[r.id]=r
        end
    end
    marketMemo={}
    for id,raw in pairs(p and p.recipes or {}) do
        if not by[id] then
            local status='unchecked'
            local ri=active and F.call(T.GetRecipeInfo,id)
            if F.browseUnlearned then status='unlearned'
            elseif type(ri)=='table' and ri.learned==true then status='learned'
            elseif type(ri)=='table' and ri.learned==false then status=raw.speculation and 'unchecked' or 'unlearned'
            elseif verified[id]==true or spellKnown(id) then status='learned'
            elseif not raw.speculation and verified[id]==false then status='unlearned' end
            local r=fromRaw(raw,skill,cap,status)
            r.catalogPath=r.categoryPath
            rows[#rows+1]=r; by[id]=r
        end
    end
    marketMemo=nil
    C.rows,C.byID=rows,by; C.id=F.profID
end
-- Unknown is not the same as unlearned; neither can enter the live craft list.
function C.Required(r)
    local raw=r.raw; local src=raw and raw.learnedFrom and raw.learnedFrom.sources
    return src and tonumber(src.learnAtSkill) or r.o
end
function C.Visible(r,showUnknown)
    return r.learnState=='learned' or showUnknown==true
end
function C.Stats(rows)
    local a={learned=0,unlearned=0,unchecked=0,total=0}
    for _,r in ipairs(rows or {}) do a.total=a.total+1; local k=r.learnState or 'unchecked'; a[k]=(a[k] or 0)+1 end
    return a
end
function C.Rows() return C.id==F.profID and C.rows or F.rows end
function C.Get(id) return C.id==F.profID and C.byID and C.byID[id] or F.byID[id] end
function C.Count(id)
    local p=professions[id]; if not p then return nil end
    local total=0; for _ in pairs(p.recipes or {}) do total=total+1 end
    if C.id==id and C.rows then
        local n=0; for _,r in ipairs(C.rows) do if r.learnState=='learned' and p.recipes[r.id] then n=n+1 end end
        if n>0 or F.db and F.db.recipes and F.db.recipes[tostring(id)] then return n,total end
    end
    local cache=F.db and F.db.recipes and F.db.recipes[tostring(id)]; if not cache then return nil,total end
    local n,seen=0,{}; for _,r in ipairs(cache.rows or {}) do if p.recipes[r.id] and not seen[r.id] then n=n+1; seen[r.id]=true end end
    for spell,learned in pairs(cache.states or {}) do if learned and p.recipes[spell] and not seen[spell] then n=n+1; seen[spell]=true end end
    return n,total
end
function C.State(r) if not r then return '' end; return r.learnState=='learned' and 'Изучен' or r.learnState=='unchecked' and 'Не проверен' or 'Не изучен' end
local function sourceBuckets(r)
    local l=r.raw and r.raw.learnedFrom or {}; local s=l.sources or {}
    return l,s
end
local buckets={{'trainer','trainers','Наставники'},{'vendor','vendors','Торговцы'},{'quest','quests','Задания'},{'drop','drops','Добыча'}}
local function list(v)
    if type(v)~='table' then return {} end
    if #v>0 then return v end
    if v.name or v.npcId or v.questId or v.itemId then return {v} end
    local a={}; for _,x in pairs(v) do if type(x)=='table' then if #x>0 then for _,y in ipairs(x) do if type(y)=='table' then a[#a+1]=y end end else a[#a+1]=x end end end
    return a
end
local function group(s,b) return list(s[b[1]] or s[b[2]]) end
function C.HasSource(r,kind)
    if kind=='all' then return true end
    local l,s=sourceBuckets(r)
    if kind=='automatic' then return l.automatic==true end
    for _,way in ipairs(s.ways or {}) do if way==kind then return true end end
    if kind=='auction' then for _,item in ipairs(list(l.recipeItems)) do local id=first(item,'itemId','id'); if pos(id) and F.AuctionPrice(id) then return true end end; return false end
    for _,b in ipairs(buckets) do if b[1]==kind then return #group(s,b)>0 or (kind=='trainer' and l.trainer~=nil and l.trainer~=false) end end
    return false
end
local function fmtSource(x)
    local original=first(x,'name','from','npcName','questName','creatureName','title')
    local n
    if x.kind=='world drop' then n='Мировая добыча'
    elseif x.questId then n=L.Name('quest',x.questId,original)
    elseif x.kind=='object' then n=L.Name('object',x.objectId,original)
    else n=L.Name('creature',x.npcId or x.id,original) end
    local loc=type(x.location)=='table' and x.location or x
    local z=first(loc,'zone','zoneName') or x.zone; local xcoord,ycoord=loc.x,loc.y
    local out=safe(n)
    if text(z) or loc.mapId or x.mapId then out=out..' — '..safe(L.Zone(z,loc.mapId or x.mapId)) elseif x.kind=='drop' or x.kind=='object' then out=out..' — место не указано' end
    if valid(xcoord) and valid(ycoord) then out=out..string.format(' (%.1f, %.1f)',xcoord,ycoord) end
    local side=x.faction or x.side; if text(side) then out=out..' / '..safe(({alliance='Альянс',horde='Орда',both='Обе фракции',neutral='Нейтральная'})[side:lower()] or 'Фракция не уточнена') end
    local price=first(x,'pricePerItem','price','cost','trainerCost'); if valid(price) and (price>0 or not x.costs or #x.costs==0) then out=out..' / '..F.Money(price) end
    for _,c in ipairs(x.costs or {}) do out=out..' / '..safe(L.Currency(c))..' ×'..safe(c.amount) end
    if x.limitedStock then out=out..' / ограниченный запас' end
    if x.inferred then out=out..' / предполагаемый наставник' end
    if valid(x.chancePercent) then out=out..' / '..x.chancePercent..'% (по базе)' end
    if type(x.creatureLevels)=='table' then out=out..' / ур. '..table.concat(x.creatureLevels,'–') end
    if x.seenInForever==true then out=out..' |cff73ca85[Forever]|r' elseif x.seenInForever==false then out=out..' |cffffb567[Classic / не подтверждён]|r' end
    if x.kind and x.seenInForever==nil then out=out..' / источник не уточнён' end
    if x.notOnListPlayersSaw then out=out..' / не замечено в продаже' end
    if text(x.source) then out=out..'\n  '..safe(L.Source(x.source)) end
    return out
end
function C.SourceLines(r)
    local out={}; if not r or not r.raw then return {'Источник получения не найден в локальной базе.'} end
    local raw=r.raw; local l,s=sourceBuckets(r); local function add(v) out[#out+1]=v end
    add(C.State(r)); if r.learnState~='unchecked' and not F.browseUnlearned and not (F.UI and F.UI.live) then add('Состояние по данным персонажа; для сверки открой профессию.') elseif r.learnState=='unchecked' then add('Сверь профессию, чтобы определить состояние изучения.') end
    if valid(s.learnAtSkill) then add('Требуемый навык: '..s.learnAtSkill) elseif valid(raw.skill and raw.skill.orange) then add('Начальный порог: '..raw.skill.orange) end
    if valid(raw.requiredLevel) then add('Требуемый уровень: '..raw.requiredLevel) end
    if l.automatic then add('Изучается автоматически') end
    local tuition=s.trainerCost or (type(l.trainer)=='table' and l.trainer.cost); if valid(tuition) then add('Обучение: '..F.Money(tuition)); if s.trainerCostSource then add(safe(L.Source(s.trainerCostSource))) end end
    if s.reputationFactionId then add('Требование репутации: # '..safe(s.reputationFactionId)) end
    for _,b in ipairs(buckets) do
        local a=group(s,b); if #a>0 then add('\n|cffe5b96b'..b[3]..'|r'); for _,x in ipairs(a) do add(fmtSource(x)) end end
    end
    local items=list(l.recipeItems); if #items==0 and type(s.recipeItem)=='table' then items={s.recipeItem} end
    if #items>0 then add('\n|cffe5b96bПредметы для изучения|r') end
    for _,item in ipairs(items) do
        local id=first(item,'itemId','id'); local name=pos(id) and (F.call(C_Item and C_Item.GetItemNameByID,id) or F.call(GetItemInfo,id)) or nil
        add(safe(L.Name('item',id,item.name or name))..(pos(id) and ' (#'..id..')' or ''))
        if pos(id) then local p=F.AuctionPrice(id); add('Аукцион: '..F.Money(p)) end
    end
    if type(l.recipeItemsHidden)=='table' and #l.recipeItemsHidden>0 then add('Некоторые предметы рецептов скрыты сервером.') end
    if raw.speculation then add('|cffffb567Доступность рецепта не подтверждена.|r') end
    if not l.automatic and #(s.ways or {})==0 then add('Подробный источник пока отсутствует.') end
    if raw.speculation and type(raw.speculationReasons)=='table' then for _,v in ipairs(raw.speculationReasons) do add(safe(L.Speculation(v))) end end
    add('\n'..L.Note); add(L.Credit)
    return out
end
function C.GatherLines(id,skill)
    local g=data.gathering and data.gathering[id]; if not g then return {} end
    local a={'|cffe5b96bРекомендуемые зоны|r'}
    local function zone(z) return L.Zone(z.name or z.zone,z.mapId) end
    for _,b in ipairs(g.bestZones or {}) do
        if skill>=b.fromSkill and skill<=b.toSkill then local names={}; for _,z in ipairs(b.zones or {}) do names[#names+1]=zone(z) end; a[#a+1]=b.fromSkill..'–'..b.toSkill..': '..table.concat(names,', ') end
    end
    if g.nodes then a[#a+1]='\n|cffe5b96bРесурсы и минимальный навык|r'; for _,n in ipairs(g.nodes) do local item=n.item or {}; local name=L.Name('item',item.itemId,item.name or n.name); local p=item.itemId and F.AuctionPrice(item.itemId); a[#a+1]=(skill>=n.skill and '|cff73ca85' or '|cff9fa6ae')..safe(name)..'|r — '..n.skill..' / '..F.Money(p); local names={}; for i,z in ipairs(n.topZones or {}) do if i<=3 then names[#names+1]=zone(z) end end; if #names>0 then a[#a+1]='  '..table.concat(names,', ') end end
    elseif id==356 then for _,z in ipairs(g.zones or {}) do if type(z.skill)=='number' and z.skill<=skill then a[#a+1]=zone(z)..' — навык '..z.skill..' / без срывов '..tostring(z.noEscapeSkill or '?'); for i,m in ipairs(z.loot or {}) do if i<=3 then a[#a+1]='  '..safe(L.Name('item',m.itemId,m.name))..' / '..F.Money(m.itemId and F.AuctionPrice(m.itemId)) end end end end
    elseif id==393 then for _,z in ipairs(g.zones or {}) do if type(z.skill)=='table' and z.skill.min<=skill then a[#a+1]=zone(z)..' — навык '..z.skill.min..'–'..z.skill.max end end end
    a[#a+1]='\nТочки и зоны могут опираться на Classic; не все подтверждены в Forever.'; a[#a+1]=L.Note; a[#a+1]=L.Credit; return a
end
function C.Build() return data.build or 'нет базы' end
