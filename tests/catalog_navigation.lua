-- UI integration test using lightweight frame and game API stubs.
local F={}; unpack=unpack or table.unpack; SlashCmdList={}; UISpecialFrames={}
local function frame(parent)
 local x={parent=parent,shown=true,enabled=true,width=100,height=20,scripts={},attrs={},value=''}
 local methods={}
 function methods:SetSize(w,h) self.width=w; self.height=h end
 function methods:SetWidth(w) self.width=w end; function methods:SetHeight(h) self.height=h end
 function methods:GetWidth() return self.width end; function methods:GetHeight() return self.height end
 function methods:SetScript(k,v) self.scripts[k]=v end
 function methods:HookScript() end
 function methods:Show() if not self.shown then self.shown=true; if self.scripts.OnShow then self.scripts.OnShow(self) end end end
 function methods:Hide() if self.shown then self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end end
 function methods:SetShown(v) if v then self:Show() else self:Hide() end end
 function methods:IsShown() return self.shown end
 function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
 function methods:SetText(v) self.value=v end; function methods:GetText() return self.value end
 function methods:SetChecked(v) self.checked=v end; function methods:GetChecked() return self.checked end
 function methods:Enable() self.enabled=true end; function methods:Disable() self.enabled=false end
 function methods:GetStringHeight() return 20 end
 function methods:CreateFontString() return frame(self) end; function methods:CreateTexture() return frame(self) end
 function methods:GetHighlightTexture() return frame(self) end
 function methods:GetEffectiveScale() return 1 end; function methods:GetScale() return 1 end
 function methods:GetLeft() return 100 end; function methods:GetTop() return 100 end
 function methods:SetAttribute(k,v) self.attrs[k]=v end; function methods:GetAttribute(k) return self.attrs[k] end
 function methods:GetAlpha() return 1 end; function methods:GetFrameStrata() return 'HIGH' end; function methods:IsMouseEnabled() return true end
 return setmetatable(x,{__index=function(_,k) if methods[k] then return methods[k] end; if k:match('^[A-Z]') then return function() end end end})
end
UIParent=frame(); UIParent:SetSize(1920,1080); GameTooltip=frame()
function CreateFrame(_,_,parent) return frame(parent) end
function GetLocale() return 'ruRU' end
function GetServerTime() return 123456 end; function GetTime() return 100 end
function InCombatLockdown() return false end
C_SkillInfo={GetSkillLineInfoByID=function(id) if id==164 then return {rank=120,maxRank=150,name='Кузнечное дело'} elseif id==185 then return {rank=26,maxRank=75,name='Кулинария'} end end}
for line in io.lines('CraftVision/CraftVision.toc') do if line:match('%.lua$') and not line:match('Auction.lua$') then assert(loadfile('CraftVision/'..line))('CraftVision',F) end end
F.Init(); F.Auction={Snapshot=function() end,IsOpen=function() return false end,AgeText=function() return 'сегодня' end}
F.Price=function() return 10,'Test',0 end; F.AuctionPrice=function() return 5,'Test',0 end; F.Bags=function() return 99 end
local known,unknown,bookOnly
for id,r in pairs(F.foreverDB.professions[164].recipes) do if not r.speculation and r.category and r.category.name=='Mail Legguards' then if not known then known=id elseif not unknown then unknown=id elseif not bookOnly then bookOnly=id end end end
assert(known and unknown and bookOnly)
IsPlayerSpell=function(id) return id==bookOnly end
local UI=F.UI; UI.OpenProfession(164)
assert(F.profID==164 and #F.rows==0 and #F.Catalog.Rows()==506)
assert(F.Catalog.Get(bookOnly).learnState=='learned' and F.Catalog.Get(bookOnly).catalogOnly)
assert(F.Catalog.Get(unknown).learnState=='unchecked')
assert(UI.unknownCheck:GetChecked() and UI.matchCount==506 and UI.syncButton:IsShown())
assert(UI.secure.fcMode=='open')
UI.mode='sources'; UI.Render(true); assert(UI.secure.fcMode=='open')
UI.unknownCheck:SetChecked(false); UI.unknownCheck.scripts.OnClick(UI.unknownCheck)
assert(UI.matchCount==1 and F.Catalog.Visible(F.Catalog.Get(bookOnly),false))
UI.unknownCheck:SetChecked(true); UI.unknownCheck.scripts.OnClick(UI.unknownCheck); assert(UI.matchCount==506)
-- Native client becomes available and returns explicit positive/negative evidence.
ProfessionsFrame=frame(); C_TradeSkillUI={GetBaseProfessionInfo=function() return {professionID=164,skillLevel=120,maxSkillLevel=150,professionName='Кузнечное дело'} end, GetAllRecipeIDs=function() return {known,unknown} end,GetRecipeInfo=function(id) if id==known then return {name='Проверенный рецепт',learned=true,relativeDifficulty=0,categoryID=999} elseif id==unknown then return {learned=false} end end, GetRecipeSchematic=function() return {outputItemID=123,quantityMin=1,quantityMax=1,reagentSlotSchematics={{required=true,quantityRequired=2,reagents={{itemID=456}}}}} end, GetCraftableCount=function() return 2 end}
UI.mode='recipe'; UI.Refresh(); assert(#F.rows==1 and F.Catalog.Get(known)==F.byID[known])
assert(F.Catalog.Get(unknown).learnState=='unlearned'); assert(F.db.recipes['164'].states[unknown]==false)
assert(F.RecipeCategoryPath(F.Catalog.Get(known))[1].id==F.RecipeCategoryPath(F.Catalog.Get(unknown))[1].id)
assert(F.RecipeCategoryPath(F.Catalog.Get(known))[2].id==F.RecipeCategoryPath(F.Catalog.Get(unknown))[2].id)
UI.selected=known; UI.Render(true); assert(UI.craftButton:IsShown() and UI.secure.fcMode=='craft')
UI.selected=unknown; UI.RenderDetails(true); assert(not UI.craftButton:IsShown() and not UI.secure:IsShown())
UI.mode='sources'; UI.RenderDetails(true); assert(not UI.secure:IsShown())
ProfessionsFrame:Hide(); UI.Refresh(); assert(F.Catalog.Get(unknown).learnState=='unlearned')
UI.OpenProfession(185); assert(F.profID==185 and #F.rows==0 and #F.Catalog.Rows()==132 and UI.matchCount==132)
print('UI navigation tests: cold start, spell evidence, checkbox, categories, sync, craft gate, cached state, profession switch OK')
