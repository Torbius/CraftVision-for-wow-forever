local ADDON,F=...
local P={}; F.Professions=P
-- Canonical profession skill-line IDs, localized fallback names and stable icons.
local catalog={
 [164]={"Кузнечное дело","Blacksmithing","Trade_BlackSmithing",2018}, [171]={"Алхимия","Alchemy","Trade_Alchemy",2259},
 [333]={"Наложение чар","Enchanting","Trade_Engraving",7411}, [202]={"Инженерное дело","Engineering","Trade_Engineering",4036},
 [165]={"Кожевничество","Leatherworking","Trade_LeatherWorking",2108}, [197]={"Портняжное дело","Tailoring","Trade_Tailoring",3908},
 [186]={"Горное дело","Mining","Trade_Mining",2575,"mining"}, [182]={"Травничество","Herbalism","Trade_Herbalism",2366,"gather"},
 [393]={"Снятие шкур","Skinning","INV_Misc_Pelt_Wolf_01",8613,"gather"}, [356]={"Рыбная ловля","Fishing","Trade_Fishing",7620,"gather",true},
 [185]={"Кулинария","Cooking","INV_Misc_Food_15",2550,"craft",true}, [129]={"Первая помощь","First Aid","Spell_Holy_SealOfSacrifice",3273,"craft",true}}
P.catalog=catalog
local function text(v) return type(v)=="string" and v:match("%S") and v or nil end
local function num(v) return type(v)=="number" and v>=0 and v or nil end
local function known(id) return F.call(IsPlayerSpell,id)==true or F.call(C_SpellBook and C_SpellBook.IsSpellKnown,id)==true or F.call(IsSpellKnown,id)==true end
function P.Kind(id) return catalog[id] and (catalog[id][5] or "craft") or "craft" end
function P.List(all)
 local entries,skillEvidence={},{}; local T=C_TradeSkillUI or {}; local S=C_SkillInfo or {}; local ru=not GetLocale or GetLocale()=="ruRU"
 local function put(id,name,icon,rank,cap,source,learned)
  if type(id)~="number" or id<=0 then return end
  local c=catalog[id]; if not c and not text(name) then return end
  local e=entries[id] or {id=id,skill=0,cap=0,learned=false,kind=P.Kind(id),secondary=c and c[6] or false}; entries[id]=e
  e.name=(ru and c and c[1]) or text(name) or e.name or (c and c[ru and 1 or 2]); e.icon=icon and icon~=0 and icon~=134400 and icon~="" and icon or e.icon or (c and "Interface\\Icons\\"..c[3])
  if learned and (not e.learned or ((num(rank) or 0)>0 and (e.source~="C_SkillInfo" or source=="C_SkillInfo"))) then e.learned=true; e.skill=num(rank) or 0; e.cap=num(cap) or 0; e.source=source end
  e.gathering=e.kind~="craft"
 end
 -- Use the independent skill API first, regardless of whether the tradeskill UI is open.
 for id,c in pairs(catalog) do
  local s=F.call(S.GetSkillLineInfoByID,id)
  if type(s)=="table" and not s.isHeader then skillEvidence[id]=num(s.rank); if (num(s.rank) or 0)>0 then put(id,s.name,nil,s.rank,s.maxRank,"C_SkillInfo",true) end end
 end
 for i=1,(F.call(S.GetNumSkillLines) or 0) do
  local s=F.call(S.GetSkillLineInfo,i)
  if type(s)=="table" and not s.isHeader and catalog[s.skillID] and (num(s.rank) or 0)>0 then
   skillEvidence[s.skillID]=s.rank; put(s.skillID,s.name,nil,s.rank,s.maxRank,"C_SkillInfo",true)
  end
 end
 if GetProfessions and GetProfessionInfo then
  local slots={F.call(GetProfessions)}
  for i=1,7 do local index=slots[i]; if type(index)=="number" and index>0 then
   local name,icon,rank,cap,_,_,id=F.call(GetProfessionInfo,index)
   if type(id)=="number" and (text(name) or catalog[id]) and (num(rank) or 0)>0 then put(id,name,icon,rank,cap,"GetProfessionInfo",true); if not catalog[id] then entries[id].secondary=i>2 end end
  end end
 end
 for id,c in pairs(catalog) do
  local info=F.call(T.GetProfessionInfoBySkillLineID,id); local e=entries[id]
  if type(info)=="table" and (num(info.skillLevel) or 0)>0 and not (e and e.learned) then put(id,info.professionName,nil,info.skillLevel,info.maxSkillLevel,"TradeSkillUI",true) end
  e=entries[id]
  if not (e and e.learned) then
   local cache=F.db and F.db.recipes and F.db.recipes[tostring(id)]
   if known(c[4]) or (skillEvidence[id]==nil and type(cache)=="table" and (num(cache.skill) or 0)>0 and not (type(info)=="table" and num(info.skillLevel)==0)) then
    put(id,nil,nil,cache and cache.skill,cache and cache.cap,cache and "cache" or "spell",true)
   end
  end
  if all or entries[id] then put(id,nil,nil,nil,nil,nil,false) end
 end
 local out={}; for _,e in pairs(entries) do if e.learned or all then out[#out+1]=e end end
 table.sort(out,function(a,b) if a.learned~=b.learned then return a.learned==true end; if a.secondary~=b.secondary then return not a.secondary end; return a.name<b.name end)
 return out
end
function P.Get(id) for _,p in ipairs(P.List(true)) do if p.id==id then return p end end end
-- Known smelting spell IDs plus category and localized spell name fallback.
local smelt={[2657]=true,[2658]=true,[2659]=true,[3304]=true,[3307]=true,[3308]=true,[3569]=true,[10097]=true,[10098]=true,[14891]=true,[16153]=true,[22967]=true,[1213638]=true,[1249637]=true,[1306126]=true}
local campIDs={[186]={1230161,1263071,1262975},[182]={1229705,1262980,1263070},[393]={1229517,1262985,1262982},[356]={1229745,1262998,1262990}}
function P.HasCamp(id)
 local p=F.Catalog and F.Catalog.Profession(id); for _,r in pairs(p and p.recipes or {}) do if r.campTier then return true end end
 local cache=F.db and F.db.recipes and F.db.recipes[tostring(id)]
 for _,r in ipairs(cache and cache.rows or {}) do if P.Operation(id,r)=="camp" then return true end end
 for _,spell in ipairs(campIDs[id] or {}) do if known(spell) then return true end end
 return false
end
local function lower(s) return (strlower or string.lower)(s or "") end
function P.Operation(id,r)
 if P.Kind(id)=="craft" then return "craft" end
 if r.raw and r.raw.campTier then return "camp" end
 if id==186 then
  local cat,name=lower(r.category),lower(r.name)
  if smelt[r.id] or cat:find("smelt",1,true) or name:find("smelt",1,true) or cat:find("выплав",1,true) or cat:find("переплав",1,true) or name:find("выплав",1,true) or name:find("переплав",1,true) or (r.name or ""):find("Выплав",1,true) or (r.name or ""):find("Переплав",1,true) or (r.category or ""):find("Слитки",1,true) then return "smelt" end
 end
 for _,spell in ipairs(campIDs[id] or {}) do if r.id==spell then return "camp" end end
 local cat=lower(r.category)
 if cat:find("camp",1,true) or cat:find("лагер",1,true) or (r.category or ""):find("Лагер",1,true) or (r.category or ""):find("Лагерь",1,true) then return "camp" end
 -- On gather-only skills the known crafting recipes are camp features; leave unfamiliar mining recipes separate.
 return id==186 and "other" or "camp"
end
function P.HasOther(id)
 local p=F.Catalog and F.Catalog.Profession(id); for _,r in pairs(p and p.recipes or {}) do if P.Operation(id,{id=r.spellId,name=r.name,category=r.category and r.category.name,raw=r})=="other" then return true end end
 local cache=F.db and F.db.recipes and F.db.recipes[tostring(id)]
 for _,r in ipairs(cache and cache.rows or {}) do if P.Operation(id,r)=="other" then return true end end
 return false
end
function P.Rows(rows,id,operation)
 if not operation or operation=="craft" then return rows end
 local out={}; for _,r in ipairs(rows) do if P.Operation(id,r)==operation then out[#out+1]=r end end; return out
end
