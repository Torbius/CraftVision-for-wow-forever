local ADDON, F = ...
F.rows = {}
F.byID = {}
F.colors = { [0]="|cffff9933", [1]="|cffffff33", [2]="|cff55cc66", [3]="|cff999999" }
local floor, ceil, min, max = math.floor, math.ceil, math.min, math.max
local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a,b,c,d,e,f,g,h,i,j,k,l = pcall(fn, ...)
    if ok then return a,b,c,d,e,f,g,h,i,j,k,l end
end
F.call = call
local function positive(v) return type(v)=="number" and v>0 and v<math.huge end
local function valid(v) return type(v)=="number" and v>=0 and v<math.huge end
function F.Init()
    ForeverCraftDB = type(ForeverCraftDB)=="table" and ForeverCraftDB or {}
    F.db = ForeverCraftDB
    for _, k in ipairs({"prices","vendors","seen","recipes","collapsedCategories"}) do
        if type(F.db[k])~="table" then F.db[k]={} end
    end
    if F.db.showUnlearned==nil then F.db.showUnlearned=true end
    if F.db.auto==nil then F.db.auto=true end
    if F.db.minimap==nil then F.db.minimap=true end
    if type(F.db.mapAngle)~="number" then F.db.mapAngle=225 end
    if type(F.db.ageLimit)~="number" or F.db.ageLimit<1 or F.db.ageLimit>30 then F.db.ageLimit=1 end
end
function F.Print(s) print("|cffe5b96bCraftVision|r: "..tostring(s)) end
function F.Money(v)
    if not valid(v) then return "нет цены" end
    v=floor(v+0.5)
    local function coin(n,kind)
        return n.."|TInterface\\MoneyFrame\\UI-"..kind.."Icon:12:12:2:0|t"
    end
    local parts={}
    if v>=10000 then parts[#parts+1]=coin(floor(v/10000),"Gold") end
    if floor(v%10000/100)>0 then parts[#parts+1]=coin(floor(v%10000/100),"Silver") end
    if v%100>0 or #parts==0 then parts[#parts+1]=coin(v%100,"Copper") end
    return table.concat(parts,"  ")
end
function F.SignedMoney(v)
    if type(v)~="number" or v~=v or math.abs(v)==math.huge then return "нет данных" end
    local rounded=floor(math.abs(v)+.5)
    return (rounded==0 and "" or v<0 and "-" or "+")..F.Money(rounded)
end
function F.ItemName(id)
    local n = call(C_Item and C_Item.GetItemNameByID,id) or call(C_Item and C_Item.GetItemInfo,id) or call(GetItemInfo,id)
    if F.Localization then
        local raw=F.Catalog and F.Catalog.ItemName(id)
        if n or raw or (F.RussianNames and F.RussianNames.item[id]) then return F.Localization.Name("item",id,raw or n) end
    end
    return n or ("Предмет #"..id)
end
function F.Bags(id)
    return call(C_Item and C_Item.GetItemCount,id,false) or call(GetItemCount,id,false) or 0
end
function F.Price(id)
    local manual=F.db.prices[id]
    if valid(manual) then return manual,"Вручную" end
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    local ah,age,source
    if F.Auction and F.Auction.Snapshot() then
        ah,age=F.Auction.Price(id); source="CraftVision"
    else
        ah=call(api and api.GetAuctionPriceByItemID, ADDON,id)
        age=call(api and api.GetAuctionAgeByItemID,ADDON,id); source="Auctionator"
    end
    local vendor=call(api and api.GetVendorPriceByItemID, ADDON,id)
    if not positive(vendor) then vendor=nil end
    local observed=F.db.vendors[id]
    if positive(observed) then vendor=observed end
    if positive(ah) and (not vendor or ah<vendor) then
        return ah,source,valid(age) and age or nil
    end
    if vendor then return vendor,"Торговец" end
    return nil,"Нет цены"
end
function F.AuctionPrice(id)
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    local ah,age,source
    if F.Auction and F.Auction.Snapshot() then
        ah,age=F.Auction.Price(id); source="CraftVision"
    else
        ah=call(api and api.GetAuctionPriceByItemID, ADDON,id)
        age=call(api and api.GetAuctionAgeByItemID,ADDON,id); source="Auctionator"
    end
    if positive(ah) then return ah,source,valid(age) and age or nil end
    return nil,source or "Нет цены",valid(age) and age or nil
end
function F.ScanMerchant()
    for index=1,(call(GetMerchantNumItems) or 0) do
        local link=call(GetMerchantItemLink,index)
        local id=link and tonumber(link:match("item:(%d+)"))
        local _,_,price,qty,available,_,extended=call(GetMerchantItemInfo,index)
        if id and positive(price) and positive(qty) and not extended and available==-1 then
            F.db.vendors[id]=price/qty
        end
    end
end
-- Only infer a threshold from consecutive observed skill levels, not a guessed range.
function F.Observe(id,s,d)
    if not valid(s) or not valid(d) or d>3 then return end
    local t=F.db.seen[id] or {}; F.db.seen[id]=t
    t[s]=d
end
local function boundary(t,d)
    if not t then return nil end
    local result
    for s,c in pairs(t) do
        if type(s)=="number" and c==d and type(t[s-1])=="number" and t[s-1]<d then
            if result and result~=s then return nil end
            result=s
        end
    end
    return result
end
-- Optional external database; read-only, never mutates another addon's tables.
function F.Bands(id,info,skill)
    local su=SkillUpForever and SkillUpForever.API
    local a=call(su and su.RecipeSkill,id)
    local o,y,g,grey,src
    if F.Catalog then o,y,g,grey,src=F.Catalog.Bands(id) end
    if not src and type(a)=="table" and valid(a.orange) and valid(a.yellow) and valid(a.green) and valid(a.grey) then
        o,y,g,grey=a.orange,a.yellow,a.green,a.grey; src="SkillUp Forever"
    elseif not src then
        local api=BestSkillUpAPI
        local r=call(api and api.FindRecipe,id)
        if type(r)=="table" and valid(r[5]) and valid(r[6]) and valid(r[7]) and valid(r[8]) then
            o,y,g,grey=r[5],r[6],r[7],r[8]; src="BestSkillUp"
        end
    end
    if not src then
        local b=F.thresholds and F.thresholds[id]
        if b and info.maxTrivialLevel==b[4] then
            o,y,g,grey=b[1],b[2],b[3],b[4]; src="База Forever 26.11"
        end
    end
    local t=F.db.seen[id]
    local ly,lg,lgrey=boundary(t,1),boundary(t,2),boundary(t,3)
    y,g,grey=ly or y,lg or g,lgrey or grey
    if ly or lg or lgrey then src=src and (src.." + наблюдения") or "Наблюдения" end
    if positive(info.maxTrivialLevel) then grey=info.maxTrivialLevel end
    if grey and positive(info.maxTrivialLevel) then src=src and (src.." / API") or "API игры" end
    -- If the external thresholds contradict the live colour, keep only reliable data.
    local d=info.relativeDifficulty
    local consistent = y and grey and y<=grey and (not g or (y<=g and g<=grey)) and (not o or o<=y)
    if consistent and d~=nil then
        if (d==0 and skill>=y) or ((d==1 or d==2) and (skill<y or skill>=grey)) or (d==3 and skill<grey) then consistent=false end
        if g and ((d==1 and skill>=g) or (d==2 and skill<g)) then consistent=false end
    end
    if grey and d~=nil and ((d==3 and skill<grey) or (d<3 and skill>=grey)) then
        grey=nil; consistent=false
    end
    if not consistent then o,y,g=nil,nil,nil; src=grey and "API игры" or nil end
    return o,y,g,grey,src,not not consistent
end
function F.Chance(r,s,cap,live)
    if s>=cap then return 0 end
    if live and s==r.at then
        if r.d==3 or r.canSkillUp==false then return 0 end
        if r.d==0 then return 1 end
    end
    if r.grey and s>=r.grey then return 0 end
    if r.full and r.y and r.grey then
        if s<r.y then return 1 end
        if r.grey<=r.y then return 0 end
        return max(0,min(1,(r.grey-s)/(r.grey-r.y)))
    end
    if live and s==r.at then
        if r.d==1 then return .75,true end
        if r.d==2 then return .25,true end
    end
    return nil
end
function F.Cost(mats,complete,n,missingOnly)
    if not complete then return nil end
    local cost=0
    for _,m in ipairs(mats) do
        local qty=m.qty*n
        if missingOnly then qty=max(0,qty-m.have) end
        if qty>0 then
            if m.price==nil then return nil end
            cost=cost+qty*m.price
        end
    end
    return cost
end
function F.OutputValue(r,n)
    if type(r)=='table' and positive(r.output) then
        local unit,source,age=F.AuctionPrice(r.output)
        local qtyMin=max(1,tonumber(r.madeMin) or 1)
        local qtyMax=max(qtyMin,tonumber(r.madeMax) or qtyMin)
        local t={item=r.output,source=source,age=age,unit=unit,qtyMin=qtyMin,qtyMax=qtyMax}
        if positive(unit) then
            t.oneMin=unit*qtyMin; t.oneMax=unit*qtyMax
            local crafts=max(1,tonumber(n) or 1)
            t.totalMin=t.oneMin*crafts; t.totalMax=t.oneMax*crafts
        end
        return t
    end
end
local function materials(id)
    local s=call(C_TradeSkillUI.GetRecipeSchematic,id,false)
    if type(s)~="table" or type(s.reagentSlotSchematics)~="table" then return {},false end
    local mats,by={},{}
    local complete=true
    for _,slot in ipairs(s.reagentSlotSchematics) do
        local basic=Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic
        local required=slot.required or (basic~=nil and slot.reagentType==basic)
        if required then
            local n=slot.quantityRequired
            local list=slot.reagents or {}
            -- Don't silently underprice recipes with alternative or currency reagents.
            local item=#list==1 and list[1].itemID
            if not positive(n) or not positive(item) then complete=false
            else
                if not by[item] then
                    local p,src,age=F.Price(item)
                    by[item]={id=item,qty=0,price=p,source=src,age=age,have=F.Bags(item)}
                    mats[#mats+1]=by[item]
                end
                by[item].qty=by[item].qty+n
            end
        elseif slot.required==nil and (basic==nil or slot.reagentType==nil) then
            complete=false
        end
    end
    if #mats==0 and not call(C_TradeSkillUI.HasNoReagentCost,id) then complete=false end
    return mats,complete,s
end
-- Category metadata is read only while the corresponding profession is active.
-- Store a plain-data path in each recipe so offline browsing never queries a different profession.
function F.CategoryPath(id, cache)
    local path,seen={},{}
    while positive(id) and not seen[id] and #path<16 do
        seen[id]=true
        local cat=cache[id]
        if cat==nil then
            local v=call(C_TradeSkillUI and C_TradeSkillUI.GetCategoryInfo,id)
            cat=type(v)=="table" and v or false; cache[id]=cat
        end
        if not cat then break end
        if type(cat.name)=="string" and cat.name:match("%S") then
            table.insert(path,1,{id=id,name=cat.name,order=tonumber(cat.uiOrder)})
        end
        id=cat.parentCategoryID
    end
    return path
end
local function outputSlot(id)
    if not positive(id) then return nil end
    local _,_,_,slot=call(C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant,id)
    -- Only armor slots: weapons keep the native weapon categories.
    local slots={INVTYPE_HEAD=true,INVTYPE_SHOULDER=true,INVTYPE_CHEST=true,INVTYPE_ROBE=true,INVTYPE_WRIST=true,INVTYPE_HAND=true,INVTYPE_WAIST=true,INVTYPE_LEGS=true,INVTYPE_FEET=true,INVTYPE_CLOAK=true}
    if slot=="INVTYPE_ROBE" then slot="INVTYPE_CHEST" end
    if slot and slots[slot] and type(_G[slot])=="string" and _G[slot]:match("%S") then return slot,_G[slot] end
end
function F.Scan()
    local T=C_TradeSkillUI
    if not T then return false,"API профессий недоступен" end
    if call(T.IsDataSourceChanging) or (T.IsTradeSkillReady and not call(T.IsTradeSkillReady)) then return false,"Ожидание данных профессии" end
    if call(T.IsTradeSkillLinked) or call(T.IsTradeSkillGuild) then return false,"Открой собственную профессию" end
    local info=call(T.GetBaseProfessionInfo)
    if not info or not positive(info.professionID) or not positive(info.skillLevel) or not positive(info.maxSkillLevel) then return false,"Открой окно профессии" end
    local ids=call(T.GetAllRecipeIDs)
    if not ids or #ids==0 then return false,"Нет загруженных рецептов" end
    local rows,by={},{}
    local categories={}; local scanStates={}; local missing=0
    F.scanProfID=info.professionID
    for recipeOrder,id in ipairs(ids) do
        local ri=call(T.GetRecipeInfo,id)
        if type(ri)=="table" and type(ri.learned)=="boolean" then scanStates[id]=ri.learned else missing=missing+1 end
        if ri and ri.learned and not ri.isDummyRecipe and not ri.isGatheringRecipe and not ri.isSalvageRecipe and not ri.isRecraft and not ri.disabled then
            local s=info.skillLevel
            F.Observe(id,s,ri.relativeDifficulty)
            local o,y,g,grey,src,full=F.Bands(id,ri,s)
            local mats,complete,schematic=materials(id)
            local catID=ri.categoryID
            local path=F.CategoryPath(catID,categories)
            local cat=path[#path]
            local slot,slotName=outputSlot(schematic and schematic.outputItemID)
            local r={categoryID=catID,category=cat and cat.name,categoryPath=path,recipeOrder=recipeOrder,gameDifficulty=tonumber(ri.difficulty),gameItemLevel=tonumber(ri.itemLevel),slot=slot,slotName=slotName,id=id,name=(type(ri.name)=="string" and ri.name:match("%S") and ri.name) or ("#"..id),icon=ri.icon or 134400,at=s,d=ri.relativeDifficulty,
                canSkillUp=ri.canSkillUp,o=o,y=y,g=g,grey=grey,source=src,full=full,mats=mats,complete=complete,
                gain=max(1,tonumber(ri.numSkillUps) or 1),output=schematic and schematic.outputItemID,
                madeMin=schematic and schematic.quantityMin, madeMax=schematic and schematic.quantityMax}
            r.cost=F.Cost(mats,complete,1,false)
            r.p,r.approx=F.Chance(r,s,info.maxSkillLevel,true)
            if r.cost and r.p and r.p>0 and info.maxSkillLevel>s then r.per=r.cost/(r.p*min(r.gain,info.maxSkillLevel-s)) end
            rows[#rows+1]=r; by[id]=r
        end
    end
    F.scanProfID=nil
    if #rows==0 then return false,"Нет изученных производственных рецептов" end
    local confirmed=call(T.GetBaseProfessionInfo)
    if call(T.IsDataSourceChanging) or not confirmed or confirmed.professionID~=info.professionID or confirmed.skillLevel~=info.skillLevel then return false,"Профессия изменилась при чтении" end
    F.rows,F.byID=rows,by
    F.skill,F.cap=info.skillLevel,info.maxSkillLevel
    F.prof=(type(info.professionName)=="string" and info.professionName:match("%S") and info.professionName) or info.parentProfessionName or "Профессия"
    F.profID=info.professionID; F.modifier=info.skillModifier or 0
    F.SaveRecipes(scanStates,missing==0)
    return true
end
-- Fallback for older snapshots: keep the old leaf name without guessing its parent.
local function recipePath(r)
    if type(r.catalogPath)=="table" and #r.catalogPath>0 then return r.catalogPath end
    if type(r.categoryPath)=="table" and #r.categoryPath>0 then return r.categoryPath end
    local name=type(r.category)=="string" and r.category:match("%S") and r.category or "Без категории"
    return {{id=r.categoryID or 0,name=name}}
end
local function pathKey(path)
    local key=""
    for _,cat in ipairs(path) do key=key.."/"..tostring(cat.id) end
    return key
end
function F.CategorySlots(rows)
    local slots={}
    for _,r in ipairs(rows) do
        if r.slot and r.slotName then
            local k=pathKey(recipePath(r)); local a=slots[k] or {}; slots[k]=a; a[r.slot]=true
        end
    end
    local split={}
    for k,a in pairs(slots) do local n=0; for _ in pairs(a) do n=n+1 end; if n>1 then split[k]=true end end
    return split
end
function F.RecipeCategoryPath(r,split)
    local path=recipePath(r)
    if F.Localization and F.Localization.Category then
        local localized={}
        for i,c in ipairs(path) do localized[i]={id=c.id,name=F.Localization.Category(c.name,c.id),order=c.order} end
        path=localized
    end
    if split and split[pathKey(path)] and r.slot and r.slotName then
        local p={}; for i,c in ipairs(path) do p[i]=c end
        p[#p+1]={id="slot:"..r.slot,name=r.slotName}; return p
    end
    return path
end
function F.ExpandRecipePath(r,collapsed,split)
    local key=""
    for _,cat in ipairs(F.RecipeCategoryPath(r,split)) do key=key.."/"..tostring(cat.id); collapsed[key]=nil end
end
function F.GroupRecipes(rows,collapsed,searching,split)
    local root={children={},map={},recipes={},count=0}
    for _,r in ipairs(rows) do
        local node,key=root,""
        for _,cat in ipairs(F.RecipeCategoryPath(r,split)) do
            key=key.."/"..tostring(cat.id)
            local child=node.map[key]
            if not child then
                child={key=key,name=cat.name,order=cat.order,children={},map={},recipes={},count=0,learned=0}
                node.map[key]=child; node.children[#node.children+1]=child
            end
            child.count=child.count+1; if r.learnState=="learned" or not r.learnState then child.learned=child.learned+1 end; node=child
        end
        node.recipes[#node.recipes+1]=r
    end
    local flat={}
    local function walk(node,depth)
        table.sort(node.children,function(a,b)
            local ao,bo=a.order or math.huge,b.order or math.huge
            if ao~=bo then return ao<bo end
            if a.name~=b.name then return a.name<b.name end
            return a.key<b.key
        end)
        for _,child in ipairs(node.children) do
            local closed=not searching and collapsed[child.key]==true
            flat[#flat+1]={header=true,key=child.key,name=child.name,count=child.count,learned=child.learned,depth=depth,closed=closed}
            if not closed then walk(child,depth+1) end
        end
        for _,r in ipairs(node.recipes) do flat[#flat+1]=r end
    end
    walk(root,0); return flat
end
local function copyTree(v)
    if type(v)~="table" then return v end
    local t={}; for k,x in pairs(v) do t[k]=copyTree(x) end; return t
end
function F.SaveRecipes(states,complete)
    if not F.prof or not F.skill or not F.cap or #F.rows==0 then return end
    local key=tostring(F.profID or F.prof)
    local rows={}
    for _,original in ipairs(F.rows) do
        local r={}; for k,v in pairs(original) do if k~="raw" and k~="learnState" and k~="catalogPath" then r[k]=copyTree(v) end end; rows[#rows+1]=r
        r.cost=nil; r.per=nil; r.raw=nil; r.learnState=nil
        for _,m in ipairs(r.mats) do m.price=nil; m.source=nil; m.age=nil; m.have=nil end
    end
    local at=GetServerTime and GetServerTime() or time()
    F.db.recipes[key]={rows=rows,prof=F.prof,profID=F.profID,skill=F.skill,cap=F.cap,modifier=F.modifier,at=at,states=states,complete=complete}
    F.db.lastProfession=key; F.recipeAt=at
end
function F.LoadRecipes(key)
    key=key or F.db.lastProfession
    local c=key and F.db.recipes[key]
    if type(c)~="table" or (c.profID and tostring(c.profID)~=tostring(key)) or type(c.rows)~="table" or #c.rows==0 or not positive(c.skill) or not positive(c.cap) then return false end
    F.rows=copyTree(c.rows); F.byID={}
    for _,r in ipairs(F.rows) do F.byID[r.id]=r end
    F.prof,F.profID,F.skill,F.cap,F.modifier,F.recipeAt=c.prof,c.profID,c.skill,c.cap,c.modifier,c.at
    F.db.lastProfession=key
    F.Reprice()
    return true
end
function F.Reprice()
    for _,r in ipairs(F.rows) do
        for _,m in ipairs(r.mats) do m.price,m.source,m.age=F.Price(m.id); m.have=F.Bags(m.id) end
        r.cost=F.Cost(r.mats,r.complete,1,false)
        r.per=(r.cost and r.p and r.p>0 and positive(r.gain) and type(F.cap)=="number" and type(F.skill)=="number" and F.cap>F.skill) and r.cost/(r.p*min(r.gain,F.cap-F.skill)) or nil
    end
end
-- Expected-cost model: learned recipes only; fixed unit prices; one point per success.
-- No speculative future probabilities for recipes without a consistent yellow/grey range.
function F.Plan(rows,start,goal,cap)
    goal=max(start,min(cap,floor(goal)))
    local steps,shopping,total={}, {},0
    local s=start
    while s<goal do
        local best,bestCost,bestP
        for _,r in ipairs(rows) do
            if r.cost~=nil and r.gain==1 then
                local p,approx=F.Chance(r,s,cap,s==start)
                if p and p>0 and not approx then
                    local c=r.cost/p
                    if not bestCost or c<bestCost or (c==bestCost and r.id<best.id) then best,bestCost,bestP=r,c,p end
                end
            end
        end
        if not best then break end
        local last=steps[#steps]
        if not last or last.r.id~=best.id then last={r=best,from=s,to=s,expected=0,cost=0}; steps[#steps+1]=last end
        s=s+1; last.to=s; last.expected=last.expected+1/bestP; last.cost=last.cost+bestCost; total=total+bestCost
    end
    local rounded=0
    for _,step in ipairs(steps) do
        step.count=ceil(step.expected-1e-9)
        rounded=rounded+step.count*step.r.cost
        for _,m in ipairs(step.r.mats) do
            local a=shopping[m.id] or {id=m.id,qty=0,price=m.price,source=m.source,have=m.have}
            a.qty=a.qty+step.count*m.qty; shopping[m.id]=a
        end
    end
    local missing=0
    for _,m in pairs(shopping) do missing=missing+max(0,m.qty-m.have)*m.price end
    return {steps=steps,shopping=shopping,total=total,rounded=rounded,missing=missing,reached=s,goal=goal}
end

-- Only current learned recipes, with actual live colour and non-missing cost.
-- Sort by craft cost, then expected cost per point, then ID for a stable tie.
function F.Best(rows)
    local orange,yellow,fallback
    local function better(a,b)
        if not b then return true end
        if a.cost~=b.cost then return a.cost<b.cost end
        if a.per~=b.per then return (a.per or math.huge)<(b.per or math.huge) end
        return a.id<b.id
    end
    for _,r in ipairs(rows) do
        if valid(r.cost) and r.p and r.p>0 then
            if r.p==1 and not r.approx and better(r,orange) then orange=r end
            if r.d==1 and r.p<1 then
                if r.p>=.75 and better(r,yellow) then yellow=r end
                if r.p<.75 and better(r,fallback) then fallback=r end
            end
        end
    end
    return orange,yellow,fallback
end
function F.Freshness(rows,limit)
    local t={fresh=0,stale=0,unknown=0,missing=0,oldest=0,auction=0}
    local seen={}
    for _,r in ipairs(rows) do
        if r.p==nil or r.p>0 then
            for _,m in ipairs(r.mats) do
                if not seen[m.id] then
                    seen[m.id]=true
                    if m.price==nil then t.missing=t.missing+1
                    elseif m.source=="Auctionator" or m.source=="CraftVision" then
                        t.auction=t.auction+1
                        if not valid(m.age) then t.unknown=t.unknown+1
                        else
                            t.oldest=max(t.oldest,m.age)
                            if m.age>=limit then t.stale=t.stale+1 else t.fresh=t.fresh+1 end
                        end
                    end
                end
            end
        end
    end
    return t
end
