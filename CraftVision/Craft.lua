local ADDON,F=...
local C={}; F.Craft=C
local function combat() return InCombatLockdown and InCombatLockdown() end
function C.Professions(includeUnlearned) return F.Professions.List(includeUnlearned) end
function C.Active()
    local T=C_TradeSkillUI
    if not T or F.call(T.IsDataSourceChanging) or (T.IsTradeSkillReady and not F.call(T.IsTradeSkillReady)) or F.call(T.IsTradeSkillLinked) or F.call(T.IsTradeSkillGuild) then return nil end
    local p=F.call(T.GetBaseProfessionInfo)
    if p and p.skillLevel and p.skillLevel>0 then return p.professionID end
end
function C.Restore()
    if not C.native then return end
    if combat() then C.restorePending=true; return end
    local f=C.native; C.native=nil
    f:SetAlpha(C.alpha or 1)
    if C.scale then f:SetScale(C.scale) end
    if C.strata then f:SetFrameStrata(C.strata) end
    if C.mouse~=nil then f:EnableMouse(C.mouse) end
    if f:IsShown() and UpdateUIPanelPositions then pcall(UpdateUIPanelPositions,f) end
    C.restorePending=nil
end
-- A hidden native frame is kept alive only while the recipe page is open.
-- Close it before restoring its layout; the explicit Blizzard button is the exception.
function C.Close(force)
    if not (force or C.native or C.requested or C.closePending) then return true end
    C.requested=nil; C.action=nil
    if combat() then C.closePending=true; return false end
    C.closing=true
    local f=ProfessionsFrame
    if f and f:IsShown() then
        if HideUIPanel then pcall(HideUIPanel,f) end
        if f:IsShown() then pcall(f.Hide,f) end
    end
    local book=ProfessionsBookFrame
    if force and book and book~=f and book:IsShown() then
        if HideUIPanel then pcall(HideUIPanel,book) end
        if book:IsShown() then pcall(book.Hide,book) end
    end
    local closed=not (f and f:IsShown())
    if closed then C.Restore(); C.closePending=nil else C.closePending=true end
    C.closing=nil
    return closed
end
local function squash(f)
    if C.native~=f or C.nativeMode or combat() then return end
    f:SetAlpha(0)
    if f:GetScale()~=.001 then f:SetScale(.001) end
    f:SetFrameStrata("BACKGROUND"); f:EnableMouse(false)
end
function C.Conceal()
    local f=ProfessionsFrame
    if C.closing or C.closePending or combat() or not f or C.nativeMode then return end
    if C.native~=f then
        C.Restore(); C.alpha=f:GetAlpha(); C.scale=f:GetScale(); C.strata=f:GetFrameStrata(); C.mouse=f:IsMouseEnabled(); C.native=f
    end
    if C.hookedFrame~=f then
        C.hookedFrame=f
        f:HookScript("OnShow",squash)
        if hooksecurefunc then pcall(hooksecurefunc,f,"SetScale",function(self,value) if C.native==self and not C.nativeMode and value~=.001 then squash(self) end end) end
    end
    squash(f)
end
-- Only prepare the UI; opening is performed by a real secure spell button.
function C.ProfessionSpell(id)
    if not id then return nil end
    local catalog=F.Professions.catalog[id]
    if id~=186 and F.Professions.Kind(id)~="craft" then return nil end
    local spell=id==186 and 2656 or catalog and catalog[4]
    if not spell then return nil end
    -- Prefer the current rank resolved by the client if available.
    local resolved=F.call(FindSpellOverrideByID,spell)
    if type(resolved)=="number" and resolved>0 then spell=resolved end
    return spell
end
function C.PrepareOpen(id)
    if combat() then return false,'Недоступно в бою' end
    if F.Auction and F.Auction.IsOpen() then return false,'Сначала закрой аукцион' end
    if C.closePending then return false,'Предыдущая профессия ещё закрывается' end
    C.nativeMode=false; C.blocked=nil; C.action='open'; C.requested=id; C.lastOpen='ожидание события'
    if not ProfessionsFrame then
        if type(ProfessionsFrame_LoadUI)=="function" then pcall(ProfessionsFrame_LoadUI)
        else F.call(C_AddOns and C_AddOns.LoadAddOn or LoadAddOn,"Blizzard_Professions") end
    end
    if not ProfessionsFrame then C.requested=nil; C.action=nil; return false,'Модуль профессий недоступен' end
    C.Conceal()
    if C.blocked then C.requested=nil; C.action=nil; C.Close(); return false,'Клиент заблокировал подготовку профессии' end
    return true
end
function C.RecordBlock(action)
    C.blocked=action or 'UNKNOWN()'; C.blockStage=C.action or 'interface'; C.lastOpen=C.action=='open' and 'blocked' or C.lastOpen
    if C.action=='craft' then C.lastCraft='blocked' end
    C.action=nil; C.requested=nil
end
function C.Count(r)
    if C.closing or C.closePending or not r or r.catalogOnly or F.browseUnlearned or not F.profID or C.Active()~=F.profID or not (ProfessionsFrame and ProfessionsFrame:IsShown()) then return nil,'Профессия не активна' end
    local T=C_TradeSkillUI
    local info=F.call(T.GetRecipeInfo,r.id)
    if not info or not info.learned or info.disabled then return nil,'Рецепт недоступен' end
    if type(r.output)~="number" or r.output<=0 or not r.complete then return nil,'Для этого рецепта используй окно Blizzard' end
    local n=F.call(T.GetCraftableCount,r.id)
    if type(n)~='number' or n<0 then return nil,'Игра не сообщила доступное количество' end
    return math.floor(n)
end
function C.CanCraft(r)
    if combat() then return false,'Недоступно в бою' end
    if (UnitCastingInfo and UnitCastingInfo('player')) or (UnitChannelInfo and UnitChannelInfo('player')) then return false,'Дождись завершения текущего действия' end
    if C.craftBlocked then return false,'Крафт заблокирован; используй окно Blizzard' end
    local n,reason=C.Count(r)
    if not n or n<1 then return false,reason or 'Недостаточно реагентов' end
    return true
end
-- State shared by the ordinary UI and secure overlay. A cached recipe is never a live craft.
function C.Controls(r, pending)
    local active=F.profID~=nil and C.Active()==F.profID and ProfessionsFrame and ProfessionsFrame:IsShown() and not C.closing and not C.closePending
    local state={active=not not active,canCraft=false}
    if pending then state.message="Загрузка профессии..."; state.secondary="Загрузка..."; return state end
    if not active then
        state.spell=C.ProfessionSpell(F.profID)
        state.secondary=state.spell and "Открыть профессию" or "Окно Blizzard"
        state.message="Просмотр сохранённых рецептов. Для крафта открой профессию."
        if combat() then state.message="Открытие профессии недоступно в бою."
        elseif F.Auction and F.Auction.IsOpen() then state.message="Для крафта сначала закрой аукцион."
        elseif C.closePending then state.message="Ожидание закрытия предыдущей профессии." end
        state.canOpen=state.spell~=nil and not combat() and not C.closePending and not (F.Auction and F.Auction.IsOpen())
        return state
    end
    state.secondary="Серия в Blizzard"
    if not r then state.message="Выбери рецепт из списка."; return state end
    local n,reason=C.Count(r); state.count=n
    if C.craftBlocked then state.message="Клиент заблокировал крафт. Используй окно Blizzard."
    elseif n==nil then state.message=reason or "Крафт недоступен."
    elseif n==0 then state.message="Можно создать: 0. Не хватает реагентов или условий."
    else
        local ok,why=C.CanCraft(r); state.canCraft=ok==true
        state.message=ok and ("Можно создать: "..n) or (why or "Крафт недоступен.")
    end
    return state
end
function C.Diagnostics()
    return 'active='..tostring(C.Active())..'; cached='..tostring(F.profID)..'; requested='..tostring(C.requested)..'; native='..tostring(ProfessionsFrame and ProfessionsFrame:IsShown())..'; concealed='..tostring(C.native~=nil)..'; professions='..#C.Professions()..'; openResult='..tostring(C.lastOpen)..'; craftResult='..tostring(C.lastCraft)..'; blocked='..tostring(C.blocked)..'; stage='..tostring(C.blockStage)..'; action='..tostring(C.action)
end
