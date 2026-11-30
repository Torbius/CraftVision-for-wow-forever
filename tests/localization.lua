local F={}; GetLocale=function()return 'ruRU'end
for line in io.lines('CraftVision/CraftVision.toc') do if line:match('%.lua$') and not line:match('UI.lua$') and not line:match('Auction.lua$') then assert(loadfile('CraftVision/'..line))('CraftVision',F) end end
F.db={recipes={},prices={},vendors={},seen={}};F.Price=function()return 1,'Торговец' end; F.AuctionPrice=function()return 1 end;F.Bags=function()return 0 end
local m={}; local rcount,scount,catcount=0,0,0; local cats={}
local function audit(s) if s:find('нет перевода:',1,true) then m[s]=true end end
for id,p in pairs(F.foreverDB.professions)do F.profID=id;F.skill=120;F.cap=300;F.rows={};F.byID={};F.Catalog.Rebuild();for _,r in ipairs(F.Catalog.Rows())do rcount=rcount+1;assert(F.Localization.IsRussian(r.name),r.name);audit(r.name); for _,c in ipairs(F.RecipeCategoryPath(r)) do assert(F.Localization.IsRussian(c.name),c.name);cats[c.name]=true end;for _,v in ipairs(r.mats)do audit(v.name);assert(F.Localization.IsRussian(v.name),v.name)end;for _,s in ipairs(F.Catalog.SourceLines(r))do audit(s);scount=scount+1; assert(not s:find('Classic data',1,true) and not s:find('Needs an item',1,true) and not s:find('seen in Forever by players',1,true),s)end end; if F.foreverDB.gathering[id] then for _,s in ipairs(F.Catalog.GatherLines(id,120))do audit(s)end end end
local n=0;for s in pairs(m)do n=n+1;print(s)end;for _ in pairs(cats)do catcount=catcount+1 end
assert(n==0, 'Untranslated entity names: '..n)
assert(F.Localization.IsRussian(F.Localization.Name('creature',40,'Kobold Miner')) and not F.Localization.Name('creature',40,'Kobold Miner'):find('нет перевода',1,true))
assert(F.Localization.Name('quest',1578,'Supplying the Front'):find('Снабжение',1,true) or F.Localization.IsRussian(F.Localization.Name('quest',1578,'Supplying the Front')))
assert(F.Localization.Name('creature',123456789,'NPC 123456789'):find('название не указано',1,true))
assert(F.Localization.Name('spell',99999,'Enchant 2H Weapon - Lesser Agility'):find(' *',1,true))
assert(F.Localization.Zone('Durotar',1411)=='Дуротар')
assert(F.Localization.Source('Classic data (CMaNGOS), not confirmed in Forever'):find('не подтверждено',1,true))
print('recipes',rcount,'category labels',catcount,'source lines',scount,'untranslated lines',n)
