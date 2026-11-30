local ADDON,F=...
local A={state='idle'}
F.Auction=A
local floor,max,min=math.floor,math.max,math.min
local function now() return GetServerTime and GetServerTime() or time() end
local function positive(n) return type(n)=='number' and n>0 and n<math.huge end
local function finite(n) return type(n)=='number' and n>=0 and n<math.huge end
local function key()
    return (GetRealmName and GetRealmName() or '?')..':'..(UnitFactionGroup and UnitFactionGroup('player') or '?')
end
function A.Init()
    ForeverCraftAuctionDB=type(ForeverCraftAuctionDB)=='table' and ForeverCraftAuctionDB or {}
    local db=ForeverCraftAuctionDB
    db.markets=type(db.markets)=='table' and db.markets or {}
    A.db=db
end
function A.Snapshot()
    if not A.db then return nil end
    return A.db.markets[key()]
end
function A.AgeText(seconds)
    if not finite(seconds) then return 'нет даты' end
    if seconds<60 then return 'только что' end
    if seconds<3600 then return floor(seconds/60)..' мин. назад' end
    if seconds<86400 then return floor(seconds/3600)..' ч. назад' end
    return floor(seconds/86400)..' дн. назад'
end
function A.Price(id)
    local snap=A.Snapshot()
    local row=snap and snap.items and snap.items[id]
    if row and positive(row.price) and positive(snap.at) then
        return row.price,max(0,now()-snap.at)/86400,row.stock,row.cheapStock
    end
end
function A.Item(id)
    local snap=A.Snapshot()
    return snap and snap.items and snap.items[id],snap
end
function A.Cooldown()
    return max(0,900-(now()-((A.db and A.db.lastRequest) or 0)))
end
function A.Available()
    return C_AuctionHouse and type(C_AuctionHouse.ReplicateItems)=='function' and type(C_AuctionHouse.GetNumReplicateItems)=='function' and type(C_AuctionHouse.GetReplicateItemInfo)=='function'
end
local function visible(frame)
    if not frame then return false end
    if type(frame.IsVisible)=='function' then return frame:IsVisible() end
    return frame:IsShown()
end
function A.FindFrame()
    if visible(AuctionHouseFrame) then return AuctionHouseFrame end
    if visible(AuctionFrame) then return AuctionFrame end
end
function A.IsOpen()
    -- Frame visibility is independent of the order of interaction and load events.
    return A.FindFrame()~=nil or (A.open==true and not AuctionHouseFrame and not AuctionFrame)
end
local function clock(s) return string.format('%d:%02d',floor(s/60),floor(s%60)) end
function A.Status()
    if A.state=='waiting' then return 'Ожидание аукциона...' end
    if A.state=='reading' then return 'Сканирование: '..floor(100*A.done/max(1,A.total))..'%' end
    if A.message then return A.message end
    local s=A.Snapshot()
    return s and ('Снимок: '..A.AgeText(max(0,now()-s.at))) or 'Нет своего снимка'
end
function A.UpdateButton()
    local b=A.button
    if not b then return end
    local active=A.state=='waiting' or A.state=='reading'
    local cd=A.Cooldown()
    if active then b:SetText(A.state=='waiting' and 'CV: ожидание (отмена)' or ('CV: '..floor(100*A.done/max(1,A.total))..'% (отмена)')); b:Enable()
    elseif not A.Available() then b:SetText('CV: API недоступен'); b:Disable()
    elseif cd>0 then b:SetText('CV: скан через '..clock(cd)); b:Disable()
    else b:SetText('CV: скан аукциона'); b:Enable() end
end
local function clear()
    A.state='idle'; A.stage=nil; A.retry=nil; A.done=0; A.total=0; A.index=nil; A.retryPass=nil
end
function A.Cancel(reason,quiet)
    if A.state=='idle' then return end
    clear(); A.message=reason or 'Скан отменён'
    A.UpdateButton()
    if not quiet then F.Print(A.message..'. Предыдущие цены сохранены.') end
end
-- No new queries while processing. Missing fields are retried from the same local snapshot.
function A.Read(index)
    local ok,_,_,quantity,_,_,_,_,_,_,buyout,_,_,_,_,_,_,id=pcall(C_AuctionHouse.GetReplicateItemInfo,index)
    if not ok or not positive(id) or not finite(buyout) or not positive(quantity) then return false end
    -- Store every item ID, regardless of profession or whether it has a buyout.
    local r=A.stage[id]
    if not r then r={stock=0,cheapStock=0,lots=0,allStock=0,allLots=0}; A.stage[id]=r end
    r.allStock=r.allStock+quantity; r.allLots=r.allLots+1
    if buyout==0 then return true end -- bid-only: present, but no buyout price
    local price=buyout/quantity
    r.stock=r.stock+quantity; r.lots=r.lots+1
    if not r.price or price<r.price then r.price=price; r.cheapStock=quantity
    elseif price==r.price then r.cheapStock=r.cheapStock+quantity end
    return true
end
function A.Commit()
    if not A.IsOpen() or A.market~=key() then A.Cancel('Аукцион закрыт'); return end
    local count,priced=0,0; for _,r in pairs(A.stage) do count=count+1; if positive(r.price) then priced=priced+1 end end
    -- A zero-priced/empty snapshot is ambiguous; keep the previous database.
    if priced==0 then A.Cancel('Нет достоверных цен выкупа'); return end
    local total=A.total
    A.db.markets[A.market]={at=A.snapshotAt,items=A.stage,rows=total,count=count,priced=priced,version=2}
    clear(); A.message='Скан завершён: '..total..' лотов / '..count..' предметов / с выкупом: '..priced
    F.Print(A.message)
    A.UpdateButton()
    if #F.rows>0 then F.Reprice() end
    if F.UI then
        if F.UI.frame and F.UI.frame:IsShown() then F.UI.Render() else F.UI.UpdateFreshness(false) end
    end
end
function A.BeginRead()
    if A.state~='waiting' or not A.IsOpen() then return end
    local ok,n=pcall(C_AuctionHouse.GetNumReplicateItems)
    if not ok or not positive(n) or n~=floor(n) then A.Cancel('Пустой или недоступный снимок'); return end
    A.state='reading'; A.total=n; A.done=0; A.index=0; A.stage={}; A.retry={}; A.retryPass=0
    A.snapshotAt=now(); A.deadline=GetTime()+120; A.nextBatch=0
    A.UpdateButton()
end
function A.Step()
    if not A.IsOpen() then A.Cancel('Аукцион закрыт'); return end
    local t=GetTime()
    if t>A.deadline then A.Cancel('Истекло время сканирования'); return end
    if A.state~='reading' or t<A.nextBatch then return end
    local ok,n=pcall(C_AuctionHouse.GetNumReplicateItems)
    if not ok or n~=A.total then A.Cancel('Снимок изменился'); return end
    if A.index<A.total then
        local last=min(A.index+300,A.total)
        local frameStart=debugprofilestop and debugprofilestop()
        while A.index<last do
            if A.Read(A.index) then A.done=A.done+1 else A.retry[#A.retry+1]=A.index end
            A.index=A.index+1
            if frameStart and debugprofilestop()-frameStart>=4 then break end
        end
    elseif #A.retry>0 then
        if A.retryPass>=3 then A.Cancel('Неполные данные лотов: '..#A.retry); return end
        local last=min(A.retryIndex and A.retryIndex+299 or 300,#A.retry)
        A.retryIndex=A.retryIndex or 1; A.retryNext=A.retryNext or {}
        for i=A.retryIndex,last do
            if A.Read(A.retry[i]) then A.done=A.done+1 else A.retryNext[#A.retryNext+1]=A.retry[i] end
        end
        A.retryIndex=last+1
        if A.retryIndex>#A.retry then
            A.retry=A.retryNext; A.retryNext=nil; A.retryIndex=nil; A.retryPass=A.retryPass+1; A.nextBatch=t+.5
        end
    end
    if A.index>=A.total and #A.retry==0 then A.Commit() end
end
function A.Start()
    if not A.db then A.Init() end
    if A.state~='idle' then A.Cancel('Скан отменён'); return end
    if not A.IsOpen() then F.Print('Сначала открой аукцион.'); return end
    if not A.Available() then F.Print('API полного сканирования недоступен.'); return end
    if A.Cooldown()>0 then F.Print('Повторный скан через '..clock(A.Cooldown())); return end
    if C_AuctionHouse.IsThrottledMessageSystemReady then
        local ok,ready=pcall(C_AuctionHouse.IsThrottledMessageSystemReady)
        if ok and ready==false then F.Print('Аукцион занят другим запросом. Попробуй после его завершения.'); return end
    end
    A.message=nil; A.market=key(); A.state='waiting'; A.deadline=GetTime()+45
    A.retryIndex=nil; A.retryNext=nil
    A.issuing=true
    local ok,err=pcall(C_AuctionHouse.ReplicateItems)
    A.issuing=false
    if not ok then A.Cancel('Запрос отклонён: '..tostring(err)); return end
    A.db.lastRequest=now(); A.UpdateButton()
end
function A.Hook()
    if A.hooked or not A.Available() or not hooksecurefunc then return end
    local ok=pcall(hooksecurefunc,C_AuctionHouse,'ReplicateItems',function()
        if A.db then A.db.lastRequest=now() end
        if not A.issuing and A.state~='idle' then A.Cancel('Другой аддон запросил снимок') end
        A.UpdateButton()
    end)
    A.hooked=ok
end
function A.BuildButton()
    if not A.IsOpen() then return end
    local parent=A.FindFrame()
    if not A.button then
        -- Separate overlay: avoids clipping or being covered by the AH portrait/title layers.
        local b=CreateFrame('Button','CraftVisionAuctionScanButton',UIParent,'UIPanelButtonTemplate')
        b:SetSize(208,23); b:SetFrameStrata('FULLSCREEN_DIALOG'); b:SetFrameLevel(100); b:SetClampedToScreen(true)
        b:SetScript('OnClick',A.Start)
        b:SetScript('OnEnter',function(self)
            GameTooltip:SetOwner(self,'ANCHOR_BOTTOMLEFT'); GameTooltip:AddLine('CraftVision - цены аукциона')
            GameTooltip:AddLine(A.Status(),1,1,1,true)
            local s=A.Snapshot()
            if s then GameTooltip:AddLine('Последний снимок: '..A.AgeText(max(0,now()-s.at))..' / '..s.count..' предметов',.75,.85,.75,true) end
            GameTooltip:AddLine('Полный снимок по нажатию. Повтор не ранее 15 мин.',.85,.75,.5,true)
            GameTooltip:AddLine('Во время скана не запускай другой поиск. Повторный клик отменяет обработку.',.85,.75,.5,true); GameTooltip:Show()
        end)
        b:SetScript('OnLeave',function() GameTooltip:Hide() end)
        A.button=b
    end
    if A.anchor~=parent or not A.anchored then
        A.button:ClearAllPoints()
        if parent then A.button:SetPoint('BOTTOMRIGHT',parent,'BOTTOMRIGHT',-24,9)
        else A.button:SetPoint('TOP',UIParent,'TOP',0,-100) end
        A.anchor=parent; A.anchored=true
    end
    A.button:Show(); A.UpdateButton()
end
function A.Diagnostics()
    local frame=A.FindFrame()
    local name=frame==AuctionHouseFrame and frame and 'AuctionHouseFrame' or frame==AuctionFrame and frame and 'AuctionFrame' or 'нет'
    return 'Окно: '..name..'; событие: '..tostring(A.open)..'; API: '..tostring(not not A.Available())..'; кнопка: '..tostring(A.button and A.button:IsShown() or false)..'; интервал: '..clock(A.Cooldown())..'; '..A.Status()
end
local events=CreateFrame('Frame')
for _,event in ipairs({'ADDON_LOADED','AUCTION_HOUSE_SHOW','AUCTION_HOUSE_CLOSED','REPLICATE_ITEM_LIST_UPDATE','PLAYER_INTERACTION_MANAGER_FRAME_SHOW','PLAYER_INTERACTION_MANAGER_FRAME_HIDE'}) do pcall(events.RegisterEvent,events,event) end
local function opened()
    A.open=true; A.Hook(); A.BuildButton()
    if C_Timer and C_Timer.After then C_Timer.After(.2,function() if A.open then A.BuildButton() end end) end
end
local function closed()
    A.open=false; A.Cancel('Аукцион закрыт',true)
    if A.button then A.button:Hide() end
end
events:SetScript('OnEvent',function(_,event,arg)
    if event=='ADDON_LOADED' then if arg==ADDON then A.Init(); A.Hook() end; if A.open then A.BuildButton() end
    elseif event=='AUCTION_HOUSE_SHOW' then opened()
    elseif event=='AUCTION_HOUSE_CLOSED' then closed()
    elseif event=='REPLICATE_ITEM_LIST_UPDATE' then
        if A.state=='reading' then A.Cancel('Получен другой снимок') else A.BeginRead() end
    elseif Enum and Enum.PlayerInteractionType and arg==Enum.PlayerInteractionType.Auctioneer then
        if event=='PLAYER_INTERACTION_MANAGER_FRAME_SHOW' then opened() else closed() end
    end
end)
local elapsed=0
events:SetScript('OnUpdate',function(_,dt)
    if A.state~='idle' then A.Step() end
    elapsed=elapsed+dt
    if elapsed>=.25 then
        elapsed=0
        if A.IsOpen() then A.Hook(); A.BuildButton()
        elseif A.button and A.button:IsShown() then A.button:Hide() end
    end
end)
