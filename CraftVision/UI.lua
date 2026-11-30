local ADDON,F=...
local UI={screen="overview",offset=0,rows={},mode="recipe",sort=4,grouped=true,only=false,collapsed={}}
F.UI=UI
local W,H=1080,672
local GOLD={.89,.73,.42}
local WHITE={.9,.91,.93}
local DIM={.62,.66,.71}
local GREEN={.45,.82,.52}
local WARN={1,.70,.30}
local function skin(frame,r,g,b,a)
    frame:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    frame:SetBackdropColor(r,g,b,a or 1); frame:SetBackdropBorderColor(.31,.29,.24,1)
end
local function panel(parent,x,y,w,h,r,g,b)
    local f=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    f:SetSize(w,h); f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y); skin(f,r,g,b); return f
end
local function label(parent,x,y,w,h,text,color,large,justify)
    local f=parent:CreateFontString(nil,"OVERLAY",large and "GameFontNormalLarge" or "GameFontNormal")
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y); f:SetSize(w,h)
    f:SetJustifyH(justify or "LEFT"); f:SetJustifyV("MIDDLE"); f:SetWordWrap(false)
    f:SetTextColor(unpack(color or WHITE)); f:SetText(text or ""); return f
end
local function button(parent,x,y,w,h,text,fn)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
    b:SetSize(w,h); b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y); skin(b,.13,.15,.18)
    b:SetHighlightTexture("Interface\\Buttons\\WHITE8X8"); b:GetHighlightTexture():SetVertexColor(.75,.6,.3,.13)
    local t=label(b,3,0,w-6,h,text,GOLD,false,"CENTER"); b.text=t
    b:SetScript("OnClick",fn); return b
end
local function edit(parent,x,y,w,h,value,numeric)
    local e=CreateFrame("EditBox",nil,parent,"BackdropTemplate")
    e:SetSize(w,h); e:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y); skin(e,.06,.075,.09)
    e:SetFontObject(GameFontHighlight); e:SetTextInsets(7,7,2,2); e:SetAutoFocus(false)
    if numeric then e:SetNumeric(true); e:SetMaxLetters(5) else e:SetMaxLetters(80) end
    e:SetText(value or ""); e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed",function(self) self:ClearFocus() end); return e
end
local function number(e,default,lo,hi)
    return math.max(lo,math.min(hi,math.floor(tonumber(e:GetText()) or default)))
end
local function price(n) return F.Money(n) end
local function prange(a,b,signed)
    if a==nil then return "нет данных" end
    local fmt=signed and F.SignedMoney or price
    if b==nil or a==b then return fmt(a) end
    return fmt(a).." / "..fmt(b)
end
local function qtyrange(a,b)
    a=tonumber(a) or 1; b=tonumber(b) or a
    if a==b then return tostring(a) end
    return a.."-"..b
end
local function ptext(r)
    if r.p==nil then return "нет данных" end
    return (r.approx and "~" or "")..math.floor(r.p*100+.5).."%"
end
local shades={{.91,.47,.13},{.86,.73,.19},{.26,.65,.36},{.34,.37,.41}}
local function bandtext(r)
    if r.grey then return "Серый с "..r.grey..(r.y and r.o and r.y>r.o and (" / 100% до "..(r.y-1)) or "") end
    return "Нет порогов"
end
local function line(t) return "|cffe5b96b"..t.."|r" end
local function matTooltip(self)
    local m,n=self.mat,self.count
    if not m then return end
    local need=m.qty*n; local miss=math.max(0,need-m.have)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetItemByID(m.id)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Нужно: "..need.."   Есть: "..m.have.."   Купить: "..miss,1,1,1)
    if m.price~=nil then
        GameTooltip:AddLine("Цена за шт.: "..price(m.price),.85,.75,.5)
        GameTooltip:AddLine("Цена на крафт: "..price(m.price*m.qty),.85,.75,.5)
        GameTooltip:AddLine("Цена для выбранного количества: "..price(m.price*need),.85,.75,.5)
        if miss>0 then GameTooltip:AddLine("Докупить: "..price(m.price*miss),.85,.75,.5) end
    else
        GameTooltip:AddLine("Нет цены для расчёта",1,.4,.4)
    end
    if m.source then
        local ageText = m.source=="CraftVision" and F.Auction.AgeText(m.age and m.age*86400)
            or m.age==nil and "возраст неизвестен" or m.age==0 and "сегодня" or (m.age.." дн. назад")
        GameTooltip:AddLine("Источник: "..m.source..((m.source=="Торговец" or m.source=="Вручную" or m.source=="Нет цены") and "" or " / "..ageText),.65,.8,.95)
    end
    if m.source=="CraftVision" then
        local _,_,total,cheap=F.Auction.Price(m.id)
        if total then
            GameTooltip:AddLine("На аукционе: "..total.."   По мин. цене: "..cheap,.7,.9,.7)
            if miss>total then GameTooltip:AddLine("В снимке недостаточно лотов для покупки партии.",1,.7,.25,true)
            elseif miss>cheap then GameTooltip:AddLine("Часть партии может стоить дороже минимальной цены.",1,.7,.25,true) end
        end
    end
    GameTooltip:Show()
end
local function bar(parent,x,y,w,h)
    local b=CreateFrame("Frame",nil,parent); b:SetSize(w,h); b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
    local bg=b:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.15,.17,.20,1)
    b.fill=b:CreateTexture(nil,"ARTWORK"); b.fill:SetPoint("LEFT"); b.fill:SetHeight(h); b.fill:Hide()
    b.width=w; return b
end
local function updateBar(b,r)
    if not r or not r.p or r.p<=0 then b.fill:Hide(); return end
    local c=shades[(r.d or 3)+1] or shades[4]
    b.fill:SetWidth(math.max(1,b.width*r.p)); b.fill:SetColorTexture(c[1],c[2],c[3],1); b.fill:Show()
end
local function makeScale(parent,x,y,w)
    local b=CreateFrame("Frame",nil,parent); b:SetSize(w,55); b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y); b.width=w
    local bg=b:CreateTexture(nil,"BACKGROUND"); bg:SetPoint("TOPLEFT",0,-18); bg:SetSize(w,12); bg:SetColorTexture(.19,.21,.24,1)
    b.parts={}; b.ticks={}
    for i=1,4 do
        local t=b:CreateTexture(nil,"ARTWORK"); t:SetHeight(12); t:Hide(); b.parts[i]=t
        b.ticks[i]=label(b,0,32,42,16,"",DIM,false,"CENTER"); b.ticks[i]:Hide()
        b.ticks[i]:SetTextColor(unpack(shades[i]))
    end
    b.marker=b:CreateTexture(nil,"OVERLAY"); b.marker:SetSize(2,18); b.marker:SetColorTexture(1,1,1,1)
    b.current=label(b,0,0,50,16,"",WHITE,false,"CENTER")
    return b
end
local function drawScale(b,r)
    for i=1,4 do b.parts[i]:Hide(); b.ticks[i]:Hide() end
    b.marker:Hide(); b.current:Hide()
    if not r then b:Hide(); return end
    b:Show()
    local left=math.min(r.at,r.o or r.at); local right=math.max(left+1,r.at,r.grey or r.at+1); if r.grey then right=right+math.max(3,math.floor((right-left)*.06)) end
    local function pos(n) return math.max(0,math.min(b.width,(n-left)/(right-left)*b.width)) end
    local function seg(i,a,z)
        if not a or not z or z<=a then return end
        local x1,x2=pos(a),pos(z); if x2<=x1 then return end
        local t=b.parts[i]; t:ClearAllPoints(); t:SetPoint("TOPLEFT",b,"TOPLEFT",x1,-18); t:SetWidth(x2-x1); local c=shades[i]; t:SetColorTexture(c[1],c[2],c[3],1); t:Show()
    end
    if r.full and r.o and r.y and r.g and r.grey then
        seg(1,r.o,r.y); seg(2,r.y,r.g); seg(3,r.g,r.grey); seg(4,r.grey,right)
    else
        if r.grey then seg(4,r.grey,right) end
    end
    local vals={r.full and r.o or nil,r.full and r.y or nil,r.full and r.g or nil,r.grey}; local last=-100
    for i=1,4 do
        local v=vals[i]
        if v then
            local x=math.max(21,math.min(b.width-21,pos(v)))
            if x-last>=37 or i==4 then
                if i==4 then for j=1,3 do if b.ticks[j]:IsShown() and math.abs((b.ticks[j].fcX or -100)-x)<37 then b.ticks[j]:Hide() end end end
                local t=b.ticks[i]; t:ClearAllPoints(); t:SetPoint("TOPLEFT",b,"TOPLEFT",x-21,-32); t:SetText(tostring(v)); t.fcX=x; t:Show(); last=x
            end
        end
    end
    local x=pos(r.at); b.marker:ClearAllPoints(); b.marker:SetPoint("TOPLEFT",b,"TOPLEFT",math.min(b.width-2,x),-15); b.marker:Show()
    b.current:ClearAllPoints(); b.current:SetPoint("TOPLEFT",b,"TOPLEFT",math.max(0,math.min(b.width-50,x-25)),0); b.current:SetText(tostring(r.at)); b.current:Show()
end
local function sortedShopping(items)
    local a={}; for _,m in pairs(items) do a[#a+1]=m end
    table.sort(a,function(x,y) return F.ItemName(x.id)<F.ItemName(y.id) end); return a
end
local function operationRows()
    return F.Professions.Rows(F.rows,F.profID,UI.operation)
end
local function catalogRows() return F.Professions.Rows(F.Catalog.Rows(),F.profID,UI.operation) end
local function selectedRecipe() return F.Catalog.Get(UI.selected) end
local function getRows()
    local result={}
    local lower=strlower or string.lower; local q=lower(UI.search:GetText())
    local all=catalogRows(); local split=F.CategorySlots(all); UI.categorySplit=split
    if not UI.collapsed._initialized then
        local leaves={}
        for _,r in ipairs(all) do
            local key=""; for _,cat in ipairs(F.RecipeCategoryPath(r,split)) do key=key.."/"..tostring(cat.id) end
            if key~="" then leaves[key]=leaves[key] or false; if r.learnState=="learned" then leaves[key]=true end end
        end
        for key,learned in pairs(leaves) do if not learned then UI.collapsed[key]=true end end
        UI.collapsed._initialized=true
    end
    for _,r in ipairs(all) do
        local matches=q=="" or lower(r.name):find(q,1,true) or (r.raw and lower(r.raw.nameEn or r.raw.name):find(q,1,true))
        if not matches then
            for _,cat in ipairs(F.RecipeCategoryPath(r,split)) do if lower(cat.name):find(q,1,true) then matches=true; break end end
        end
        local stateOK=F.Catalog.Visible(r,F.db.showUnlearned or F.browseUnlearned)
        local source=({'all','trainer','vendor','drop','quest','auction','automatic'})[UI.sourceFilter or 1]
        if stateOK and matches and F.Catalog.HasSource(r,source) then result[#result+1]=r end
    end
    UI.matchCount=#result
    table.sort(result,function(a,b)
        local al,bl=a.learnState=='learned',b.learnState=='learned'
        if al~=bl then return al end
        if not al and UI.sort==4 then
            local ar,br=F.Catalog.Required(a) or math.huge,F.Catalog.Required(b) or math.huge
            if ar~=br then return ar<br end
        end
        local aa,bb
        if UI.sort==1 then aa,bb=a.per or math.huge,b.per or math.huge
        elseif UI.sort==2 then aa,bb=a.cost or math.huge,b.cost or math.huge
        elseif UI.sort==3 then aa,bb=lower(a.name),lower(b.name)
        else
            local ad,bd=a.gameDifficulty or math.huge,b.gameDifficulty or math.huge
            if ad~=bd then return ad<bd end
            local ag,bg=a.grey or -1,b.grey or -1
            if ag~=bg then return ag>bg end
            local ai,bi=a.gameItemLevel or -1,b.gameItemLevel or -1
            if ai~=bi then return ai>bi end
            aa,bb=lower(a.name),lower(b.name)
        end
        if aa==bb then return a.id<b.id end
        return aa<bb
    end)
    return F.GroupRecipes(result,UI.collapsed,q~="",split)
end
local function freshnessText()
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    local own=F.Auction and F.Auction.Snapshot()
    local t=F.Freshness(F.rows,F.db.ageLimit)
    if not own and not api then return "Нет цен. Открой аукцион и нажми CV: скан аукциона или /cv scan.",true end
    local age=own and F.Auction.AgeText(math.max(0,GetServerTime()-own.at)) or nil
    local prefix=own and ("Аукцион: "..age.." / "..tostring(own.count or 0).." предметов / ") or "Auctionator / "
    if t.stale>0 or t.unknown>0 or t.missing>0 then
        return prefix.."Обнови цены: "..t.stale.." старых / "..t.unknown.." без даты / "..t.missing.." без цены",true
    end
    if own and GetServerTime()-own.at>=F.db.ageLimit*86400 then return prefix.."Обнови аукцион",true end
    if #F.rows==0 then return prefix.."Каталог без снимка персонажа",not own end
    if t.auction==0 then return prefix.."Нет аукционных цен в расчёте",false end
    return prefix..t.fresh.." реаг. с актуальными ценами",false
end
function UI.UpdateFreshness(notify)
    if not F.db then return end
    local msg,warn=freshnessText()
    if UI.status then
        UI.status:SetText(msg..((UI.screen=="overview" or UI.screen=="gather") and "" or UI.live and not UI.lastError and "  /  В игре" or (F.recipeAt and "  /  Рецепты: "..F.Auction.AgeText(math.max(0,GetServerTime()-F.recipeAt)) or "  /  Нет снимка рецептов")))
        UI.status:SetTextColor(unpack(warn and WARN or GREEN))
        if UI.screen=="recipes" and UI.openError then UI.status:SetText(UI.openError); UI.status:SetTextColor(unpack(WARN)) end
    end
    if UI.mapBadge then UI.mapBadge:SetShown(warn) end
    local now=GetTime and GetTime() or 0
    if notify and warn and #F.rows>0 and (not UI.lastWarning or now-UI.lastWarning>=1800) then
        UI.lastWarning=now; F.Print(msg..(msg:find("скан аукциона",1,true) and "" or ". Открой аукцион и нажми CV: скан аукциона."))
    end
    return msg,warn
end
local function selectBest(r)
    if not r then return end
    UI.sourceFilter=1; UI.search:SetText(""); if UI.grouped then F.ExpandRecipePath(r,UI.collapsed,F.CategorySlots(operationRows())) end; UI.offset=0; UI.selected=r.id; UI.mode="recipe"; UI.Render(true)
    for i,row in ipairs(UI.filtered or {}) do
        if row.id==r.id then UI.offset=math.floor((i-1)/#UI.rows)*#UI.rows; UI.Render(true); break end
    end
end
local function renderBest()
    local a,b,c=F.Best(operationRows())
    local cards=UI.bestCards
    local used=0
    local function fill(r,heading)
        if not r then return end
        used=used+1; local card=cards[used]
        card:ClearAllPoints(); card:SetPoint("TOPLEFT",UI.bestPanel,"TOPLEFT",0,-(used-1)*152)
        card.heading:SetText(heading); card.recipe=r
        card.icon:SetTexture(r.icon); card.open.recipe=r
        card.name:SetText((F.colors[r.d] or "")..r.name.."|r")
        card.stats:SetText("Шанс: "..ptext(r).."    1 крафт: "..price(r.cost))
        card.per:SetText("За 1 очко: "..price(r.per)); card.range:SetText(bandtext(r)); updateBar(card.bar,r); card:Show()
    end
    fill(a,"100%")
    fill(b or c,b and "От 75%" or "Ниже 75%")
    for i=used+1,#cards do cards[i].recipe=nil; cards[i].open.recipe=nil; cards[i]:Hide() end
    UI.bestNote:Hide()
    UI.bestHint:ClearAllPoints(); UI.bestHint:SetPoint("TOPLEFT",UI.bestPanel,"TOPLEFT",2,-(used*152+8))
    UI.bestHint:SetText(used==0 and "Нет подходящих изученных рецептов с известной ценой." or "Минимальная стоимость одного крафта. ~ означает оценку шанса.")
end

local function makeMatRow(i)
    local row=CreateFrame("Button",nil,UI.detailChild,"BackdropTemplate")
    row:SetSize(374,42); row:SetPoint("TOPLEFT",UI.detailChild,"TOPLEFT",0,-(24+(i-1)*46))
    skin(row,.085,.10,.125); row:SetBackdropBorderColor(.18,.20,.23,1)
    row.icon=row:CreateTexture(nil,"ARTWORK"); row.icon:SetSize(32,32); row.icon:SetPoint("LEFT",5,0)
    row.name=label(row,44,3,208,17,"",WHITE)
    row.countText=label(row,256,3,110,17,"",DIM,false,"RIGHT")
    row.sub=label(row,44,23,142,15,"",DIM)
    row.cost=label(row,190,23,176,15,"",GOLD,false,"RIGHT")
    row:SetScript("OnEnter",matTooltip); row:SetScript("OnLeave",function() GameTooltip:Hide() end)
    return row
end
local function renderReagents(r,n)
    local count=r and #r.mats or 0
    UI.matHeading:SetShown(r~=nil)
    if r then UI.matHeading:SetText("Реагенты                         Есть / нужно") end
    for i=1,count do
        local m=r.mats[i]; local row=UI.matRows[i] or makeMatRow(i); UI.matRows[i]=row
        local need=m.qty*n; local miss=math.max(0,need-m.have)
        row.mat,row.count=m,n
        row.icon:SetTexture(F.call(C_Item and C_Item.GetItemIconByID,m.id) or F.call(GetItemIcon,m.id) or 134400)
        local matName=F.ItemName(m.id); row.name:SetText(matName==("Предмет #"..m.id) and F.Localization.Name("item",m.id,m.name) or matName); row.countText:SetText(m.have.." / "..need)
        row.countText:SetTextColor(unpack(miss>0 and WARN or GREEN))
        row.sub:SetText("1 шт.: "..price(m.price))
        local warning=""
        if miss>0 and m.source=="CraftVision" then
            local _,_,total,cheap=F.Auction.Price(m.id)
            if total and (miss>total or (cheap and miss>cheap)) then warning="~ " end
        end
        row.cost:SetText("Всего: "..warning..price(m.price and m.price*need))
        row:Show()
    end
    for i=count+1,#UI.matRows do UI.matRows[i]:Hide() end
    return r and (24+count*46) or 0
end
local function summaryOutput(r,n,totalCost)
    local out=F.OutputValue(r,n)
    local sale=out and out.unit
    UI.summary.sale:SetText(sale and price(sale) or "нет цены")
    UI.summary.sale:SetTextColor(unpack(sale and GOLD or DIM))
    UI.outputCaption:SetText(out and ("Выход: "..qtyrange(out.qtyMin*n,out.qtyMax*n).." шт.  /  без комиссии") or "Нет предмета для продажи")
    if not sale or totalCost==nil then
        UI.summary.delta:SetText("нет данных"); UI.summary.delta:SetTextColor(unpack(DIM)); return
    end
    local low=out.totalMin-totalCost; local high=out.totalMax-totalCost
    UI.summary.delta:SetText(prange(low,high,true))
    UI.summary.delta:SetTextColor(unpack(high<0 and {1,.45,.45} or low>0 and GREEN or low==0 and high==0 and DIM or WARN))
end
function UI.UpdateCraftControls()
    if not UI.craftButton then return end
    local page=UI.screen=="recipes"
    local visible=page and UI.mode=="recipe"
    local r=selectedRecipe()
    local state=page and not F.browseUnlearned and F.Craft.Controls(r and not r.catalogOnly and r or nil,UI.requestedID) or nil
    if UI.syncButton then
        UI.syncButton:SetShown(page and not F.browseUnlearned)
        if state then
            UI.syncButton.text:SetText(UI.requestedID and "Загрузка..." or state.active and "Обновить рецепты" or state.spell and "Сверить рецепты" or "Окно Blizzard")
            if state.active and not UI.requestedID or (not state.spell and not UI.requestedID) then UI.syncButton:Enable() else UI.syncButton:Disable() end
            UI.syncButton.text:SetTextColor(unpack((state.active or state.canOpen or not state.spell) and GOLD or DIM))
        end
    end
    UI.craftInfo:SetShown(visible and r~=nil)
    if F.browseUnlearned or (r and r.catalogOnly) then
        UI.craftButton:Hide(); UI.craftAll:Hide()
        UI.craftInfo:SetText(r and (F.Catalog.State(r)..(r.learnState=='learned' and '. Сверь профессию для крафта.' or '. См. вкладку «Источники».')) or 'Профессия не изучена')
        UI.craftInfo:SetTextColor(unpack(DIM)); return state
    end
    UI.craftButton:SetShown(visible and r~=nil)
    UI.craftAll:SetShown(visible and r~=nil and state and state.active)
    if not state or not visible then return state end
    local message=state.message
    if UI.openError and not state.active and not UI.requestedID then message=UI.openError end
    UI.craftInfo:SetText(message)
    UI.craftInfo:SetTextColor(unpack(state.canCraft and GREEN or DIM))
    UI.craftButton.text:SetText(UI.operation=="smelt" and "Выплавить 1" or "Создать 1")
    UI.craftButton.text:SetTextColor(unpack(state.canCraft and GOLD or DIM))
    UI.craftButton:Disable() -- actual action is the independent secure overlay
    UI.craftAll.text:SetText(state.secondary)
    local fallback=not UI.requestedID and (state.active or not state.spell)
    if fallback then UI.craftAll:Enable() else UI.craftAll:Disable() end
    UI.craftAll.text:SetTextColor(unpack((fallback or state.canOpen) and GOLD or DIM))
    return state
end
function UI.RenderDetails(reset)
    if not UI.frame or not UI.detail then return end
    local lines={}; local r=selectedRecipe(); local n=number(UI.amount,1,1,9999)
    UI.copyText=""
    local recipeMode=UI.mode=="recipe"
    local routeMode=UI.mode=="route"
    local bestMode=UI.mode=="best"
    local sourceMode=UI.mode=="sources"
    UI.bestPanel:SetShown(bestMode)
    local matHeight=renderReagents(nil,1)
    UI.detailScroll:SetShown(not bestMode)
    UI.copyButton:SetShown((recipeMode and r~=nil) or routeMode)
    UI.UpdateCraftControls()
    UI.amount:SetShown(recipeMode and r~=nil); UI.amountLabel:SetShown(recipeMode and r~=nil); UI.amountLabel:SetText(r and r.catalogOnly and "Кол-во:" or "Крафтов:")
    UI.target:SetShown(routeMode); UI.targetLabel:SetShown(routeMode)
    UI.scale:SetShown(recipeMode and r~=nil)
    UI.scaleCaption:SetShown(recipeMode and r~=nil)
    UI.summary:SetShown(recipeMode and r~=nil)
    UI.outputCaption:SetShown(recipeMode and r~=nil)
    UI.detailScroll:ClearAllPoints()
    UI.detailScroll:SetPoint("TOPLEFT",UI.right,"TOPLEFT",12,recipeMode and (not r and -45 or r.catalogOnly and -296 or -328) or sourceMode and -40 or -80)
    UI.detailScroll:SetPoint("BOTTOMRIGHT",UI.right,"BOTTOMRIGHT",-30,12)
    UI.sourceTab:SetBackdropColor(sourceMode and .24 or .13,sourceMode and .20 or .15,sourceMode and .13 or .18,1)
    UI.recipeTab:SetBackdropColor(recipeMode and .24 or .13,recipeMode and .20 or .15,recipeMode and .13 or .18,1)
    UI.routeTab:SetBackdropColor(routeMode and .24 or .13,routeMode and .20 or .15,routeMode and .13 or .18,1)
    UI.bestTab:SetBackdropColor(bestMode and .24 or .13,bestMode and .20 or .15,bestMode and .13 or .18,1)
    if bestMode then UI.detailTitle:SetText("Лучшие крафты"); renderBest(); if UI.SyncSecure then UI.SyncSecure() end; return end
    if sourceMode then
        UI.detailTitle:SetText(r and r.name or "Источники получения")
        lines=F.Catalog.SourceLines(r)
        if r and r.raw and r.raw.url then UI.copyText=r.raw.url end
        if not F.browseUnlearned and not UI.live then table.insert(lines,1,"Для проверки изученных рецептов нажми «Сверить рецепты» в верхней панели.") end
        UI.copyButton:SetShown(not not (r and r.raw and r.raw.url))
        UI.copyButton.text:SetText("Ссылка")
    elseif UI.mode=="route" then
        UI.copyButton.text:SetText("Покупки")
        UI.detailTitle:SetText("Маршрут прокачки")
        if not F.skill then lines={"Открой окно своей профессии."}
        else
            local goal=number(UI.target,F.cap,F.skill,F.cap)
            local plan=F.Plan(operationRows(),F.skill,goal,F.cap)
            lines[#lines+1]=line(F.skill.." -> "..goal).."   Достигнет: "..plan.reached
            lines[#lines+1]="Ожидаемая стоимость: "..price(plan.total)
            lines[#lines+1]="С округлением крафтов: "..price(plan.rounded)
            lines[#lines+1]="Докупить (с учётом сумок): "..price(plan.missing)
            if plan.reached<goal then lines[#lines+1]="|cffff9966Маршрут неполный: нужны рецепты, цены или пороги навыка.|r" end
            if goal==F.skill then lines[#lines+1]="Цель уже достигнута или совпадает с текущим навыком." end
            lines[#lines+1]="\n"..line("Рецепты по порядку")
            for i,s in ipairs(plan.steps) do
                lines[#lines+1]=i..". "..s.from.."-"..s.to.." / "..s.r.name.."\n    ~"..s.count.." крафт. / "..price(s.count*s.r.cost)
            end
            lines[#lines+1]="\n"..line("Список покупок")
            local copy={}
            for _,m in ipairs(sortedShopping(plan.shopping)) do
                local missing=math.max(0,m.qty-m.have)
                lines[#lines+1]=F.ItemName(m.id).."  "..m.qty.." / есть "..m.have.."\n    Купить: "..missing.." / "..price(missing*m.price)
                if missing>0 then copy[#copy+1]=F.ItemName(m.id).." x"..missing end
            end
            UI.copyText=table.concat(copy,"\n")
            lines[#lines+1]="\n|cff9fa6aeРасчёт приблизительный: среднее число попыток, без гарантии. Только изученные рецепты с +1 и известными порогами; цены фиксированы, обучение и перепродажа не учтены.|r"
        end
    else
        UI.copyButton.text:SetText("Покупки")
        UI.detailTitle:SetText(r and ((r.learnState~="learned" and "|cffb4bac4" or F.colors[r.d] or "|cffe5b96b")..r.name.."|r") or "Выбери рецепт")
        if not r then lines={"Нет подходящих рецептов. Включи показ неизученных, сбрось поиск или сверяй рецепты с игрой в верхней панели."}; renderReagents(nil,1)
        else
            drawScale(UI.scale,r)
            local limit=r.grey and tostring(r.grey) or "нет данных"
            local req=F.Catalog.Required(r)
            UI.scaleCaption:SetText(r.catalogOnly and ("Навык: "..(req or "?").."  /  Серый с: "..limit) or ("Шанс: "..ptext(r).."  /  Серый с: "..limit..(r.full and "" or "  /  неполные пороги")))
            local totalCost=F.Cost(r.mats,r.complete,n,false)
            UI.summary.cost:SetText(price(r.cost))
            UI.summary.total:SetText(price(totalCost))
            UI.summary.buy:SetText(price(F.Cost(r.mats,r.complete,n,true)))
            UI.summary.per:SetText(r.catalogOnly and "—" or price(r.per))
            summaryOutput(r,n,totalCost)
            matHeight=renderReagents(r,n)
            local copy={}
            for _,m in ipairs(r.mats) do
                local miss=math.max(0,m.qty*n-m.have)
                if miss>0 then copy[#copy+1]=F.ItemName(m.id).." x"..miss end
            end
            UI.copyText=table.concat(copy,"\n")
            if r.catalogOnly then lines[#lines+1]="|cffffb567"..F.Catalog.State(r)..". Стоимость ориентировочная; крафт недоступен без сверки и изучения.|r" end
            if r.raw then lines[#lines+1]=F.Localization.Note; lines[#lines+1]=F.Localization.Credit end
            if not r.complete then lines[#lines+1]="|cffff9966Неполный состав реагентов.|r" end
            if r.approx then lines[#lines+1]="|cff9fa6ae~ Шанс приблизительный (по цвету).|r" end
            if not r.full then lines[#lines+1]="|cff9fa6aeЧасть порогов отсутствует. Для маршрута нужны точные границы.|r" end

        end
    end
    if F.modifier and F.modifier~=0 then lines[#lines+1]="\n|cff9fa6aeБонус навыка: "..F.modifier..". Точная поправка порогов для бонусов пока не проверена.|r" end
    UI.detail:ClearAllPoints(); UI.detail:SetPoint("TOPLEFT",UI.detailChild,"TOPLEFT",0,-matHeight)
    UI.detail:SetText(table.concat(lines,"\n"))
    UI.detailChild:SetHeight(math.max(1,matHeight+UI.detail:GetStringHeight()+8))
    if reset then UI.detailScroll:SetVerticalScroll(0) end
    if UI.SyncSecure then UI.SyncSecure() end
end
function UI.Render(reset)
    if not UI.frame or not UI.counter then return end
    if UI.screen=="overview" then UI.RenderOverview(); UI.UpdateFreshness(false); return elseif UI.screen=="gather" then UI.RenderGather(); UI.UpdateFreshness(false); return end
    local data=getRows(); UI.filtered=data
    local maxOffset=math.max(0,#data-#UI.rows)
    UI.offset=math.max(0,math.min(UI.offset,maxOffset))
    local chosen=false
    for _,r in ipairs(data) do if not r.header and r.id==UI.selected then chosen=true; break end end
    if not chosen then UI.selected=nil; for _,r in ipairs(data) do if not r.header then UI.selected=r.id; break end end end
    if UI.profSwitch then UI.profSwitch:SetShown(true) end
    UI.title:SetText(F.prof and (F.prof..(UI.operation=="smelt" and " / Переплавка" or UI.operation=="camp" and " / Лагерь" or UI.operation=="other" and " / Другие рецепты" or "").."  |cffe5b96b"..F.skill.." / "..F.cap.."|r") or "Выбери профессию")
    UI.UpdateFreshness(false)
    local sortnames={"За +1","За крафт","По имени","По навыку"}
    UI.sortButton.text:SetText(sortnames[UI.sort])
    UI.unknownCheck:SetChecked(F.db.showUnlearned or F.browseUnlearned)
    if F.browseUnlearned then UI.unknownCheck:Disable() else UI.unknownCheck:Enable() end
    UI.sourceFilterButton.text:SetText(({"Все источники","Наставники","Торговцы","Добыча","Задания","Аукцион","Автоматически"})[UI.sourceFilter or 1])
    local stats=F.Catalog.Stats(catalogRows())
    UI.counter:SetText("Изучено: "..(stats.unchecked>0 and (stats.learned>0 and "≥"..stats.learned or "?") or tostring(stats.learned)).." / "..stats.total.."  |  "..(stats.unchecked>0 and ("Не проверено: "..stats.unchecked) or ("Не изучено: "..stats.unlearned)))
    UI.listCount:SetText("Найдено: "..(UI.matchCount or 0).."  /  "..(#data>0 and (UI.offset+1).."–"..math.min(#data,UI.offset+#UI.rows) or "0"))
    UI.emptyHint:SetShown(#data==0)
    UI.emptyHint:SetText(stats.learned==0 and not F.db.showUnlearned and not F.browseUnlearned and "Изученные рецепты ещё не найдены.\nСверь рецепты или включи показ неизученных." or "Нет рецептов по выбранным фильтрам.")
    for i,b in ipairs(UI.rows) do
        local r=data[i+UI.offset]
        b.recipe=r
        if r and r.header then
            b:Show(); b.icon:Hide(); b.name:SetText(""); b.bands:SetText("")
            local indent=math.min(5,r.depth or 0)*14
            b.groupName:ClearAllPoints(); b.groupName:SetPoint("TOPLEFT",b,"TOPLEFT",9+indent,0); b.groupName:SetWidth(470-indent)
            b.groupName:SetText((r.closed and "+  " or "-  ")..r.name); b.groupName:Show()
            b.groupCount:SetText((F.db.showUnlearned or F.browseUnlearned) and (tostring(r.learned or 0).." / "..r.count) or tostring(r.count)); b.groupCount:Show()
            b.chance:SetText(""); updateBar(b.bar,nil); b.cost:SetText(""); b.per:SetText(""); b:SetBackdropColor(.22,.19,.13,1)
        elseif r then
            b:Show(); b.groupName:Hide(); b.groupCount:Hide(); b.icon:Show(); b.icon:SetTexture(r.icon); b.icon:SetDesaturated(r.learnState~="learned"); b.name:SetText((r.learnState~="learned" and "|cff9fa6ae" or F.colors[r.d] or "|cffffffff")..r.name.."|r")
            local indent=UI.grouped and math.min(4,#F.RecipeCategoryPath(r,UI.categorySplit))*10 or 0
            b.icon:ClearAllPoints(); b.icon:SetPoint("LEFT",5+indent,0)
            b.name:ClearAllPoints(); b.name:SetPoint("TOPLEFT",b,"TOPLEFT",37+indent,-1); b.name:SetWidth(218-indent)
            b.bands:ClearAllPoints(); b.bands:SetPoint("TOPLEFT",b,"TOPLEFT",37+indent,-17); b.bands:SetWidth(218-indent)
            local req=F.Catalog.Required(r)
            b.bands:SetText(r.catalogOnly and F.Catalog.State(r)..(req and " / навык "..req or "") or bandtext(r))
            b.chance:SetText(r.catalogOnly and "—" or ptext(r)); updateBar(b.bar,not r.catalogOnly and r or nil)
            b.cost:SetText(price(r.cost)); b.per:SetText(r.catalogOnly and "—" or price(r.per)); b.per:SetTextColor(unpack(not r.catalogOnly and r.per and GREEN or DIM))
            if r.id==UI.selected then b:SetBackdropColor(.23,.205,.14,1)
            elseif i%2==0 then b:SetBackdropColor(.105,.12,.15,1)
            else b:SetBackdropColor(.085,.1,.125,1) end
        else b:Hide() end
    end
    UI.RenderDetails(reset)
end
function UI.Refresh()
    if not F.db then return end
    if UI.screen=="overview" then UI.RenderOverview(); UI.UpdateFreshness(false); return elseif UI.screen=="gather" then UI.RenderGather(); UI.UpdateFreshness(false); return end
    if UI.requestedID and F.Craft.Active()~=UI.requestedID then
        UI.live=false; F.Reprice(); F.Catalog.Rebuild(); UI.Render(); UI.status:SetText("Загрузка профессии..."); return
    end
    local old=F.profID
    UI.live=not F.browseUnlearned and F.Craft.Active()==F.profID and F.profID~=nil and ProfessionsFrame and ProfessionsFrame:IsShown() or false
    if not F.browseUnlearned and #F.rows==0 and not UI.live and F.profID then F.LoadRecipes(tostring(F.profID)) end
    if UI.live then
        local hadRows=#F.rows>0
        local ok,msg=F.Scan(); UI.lastError=not ok and msg or nil
        if ok then if not hadRows then UI.revealLearned=true end; F.Craft.requested=nil; UI.requestedID=nil; if F.Craft.action=="open" then F.Craft.action=nil; F.Craft.lastOpen="active" end; UI.openError=nil end
        F.Craft.Conceal()
        if ok and (old~=F.profID or UI.target:GetText()=="") then
            UI.target:SetText(tostring(F.cap)); UI.offset=0; UI.selected=nil
        elseif not ok then F.Reprice() end
    else F.Reprice() end
    F.Catalog.Rebuild()
    if UI.revealLearned then local all=catalogRows(); local split=F.CategorySlots(all); for _,r in ipairs(all) do if r.learnState=="learned" then F.ExpandRecipePath(r,UI.collapsed,split) end end; UI.revealLearned=nil end
    if F.cap and UI.target:GetText()=="" then UI.target:SetText(tostring(F.cap)) end
    UI.Render()
    UI.UpdateFreshness(true)
    if UI.lastError and UI.live then UI.status:SetText(UI.lastError.." / показан последний снимок (если есть)") end
    if UI.requestedID then UI.status:SetText("Загрузка профессии / "..(UI.lastError or "ожидание данных")) end
    if UI.openError then UI.status:SetText(UI.openError); UI.status:SetTextColor(unpack(WARN)) end
    UI.SyncSecure()
end
local function copyDialog()
    if not UI.copyText or UI.copyText=="" then F.Print("Нет данных для копирования."); return end
    if not UI.copy then
        local p=CreateFrame("Frame",nil,UI.frame,"BackdropTemplate"); p:SetSize(510,340); p:SetPoint("CENTER"); p:SetFrameStrata("DIALOG"); skin(p,.08,.095,.12)
        label(p,14,8,440,30,"Копирование / Ctrl+C",GOLD,true)
        button(p,464,10,32,26,"X",function() p:Hide() end)
        local sf=CreateFrame("ScrollFrame",nil,p,"UIPanelScrollFrameTemplate"); sf:SetPoint("TOPLEFT",p,"TOPLEFT",14,-48); sf:SetPoint("BOTTOMRIGHT",p,"BOTTOMRIGHT",-34,14)
        local e=CreateFrame("EditBox",nil,sf); e:SetMultiLine(true); e:SetAutoFocus(false); e:SetFontObject(GameFontHighlight); e:SetWidth(440); e:SetHeight(260)
        e:SetScript("OnEscapePressed",function() p:Hide() end); sf:SetScrollChild(e)
        UI.copy=p; p.edit=e
    end
    UI.copy:Show(); UI.copy.edit:SetText(UI.copyText); local _,count=UI.copyText:gsub("\n","\n"); UI.copy.edit:SetHeight(math.max(260,(count+1)*22)); UI.copy.edit:SetFocus(); UI.copy.edit:HighlightText()
end
function UI.Build()
    if UI.frame then return end
    local f=CreateFrame("Frame","CraftVisionFrame",UIParent,"BackdropTemplate")
    f:SetSize(W,H); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); skin(f,.055,.065,.08)
    f:SetMovable(true); f:EnableMouse(true)
    UI.frame=f
    local head=panel(f,1,1,W-2,52,.09,.105,.13); head:EnableMouse(true); head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart",function() f:StartMoving() end)
    head:SetScript("OnDragStop",function() f:StopMovingOrSizing(); local a,_,b,x,y=f:GetPoint(1); F.db.pos={a,b,x,y} end)
    label(head,14,5,200,22,"CRAFTVISION",GOLD,true)
    label(head,14,28,220,18,"ПРОФЕССИИ  /  0.6.2",DIM)
    UI.title=label(head,245,7,625,36,"",WHITE,true)
    UI.profSwitch=button(head,875,11,150,28,"Все профессии",function() if UI.screen=="recipes" and UI.operation~="craft" then UI.OpenGather(F.profID) else UI.ShowOverview() end end)
    button(head,W-44,10,30,30,"X",function() f:Hide() end)
    UI.status=label(f,16,55,835,24,"",DIM)
    local body=CreateFrame("Frame",nil,f); body:SetAllPoints(f); UI.body=body
    UI.search=edit(body,16,87,146,28,"",false)
    local hint=label(UI.search,7,0,132,28,"Поиск рецепта",DIM)
    UI.searchHint=hint
    UI.search:SetScript("OnTextChanged",function() hint:SetShown(UI.search:GetText()==""); UI.offset=0; if not UI.settingPage then UI.Render(true) end end)
    UI.syncButton=button(body,864,55,200,24,"Сверить рецепты",function() if F.Craft.Active()==F.profID then UI.Refresh() else UI.OpenNative() end end)
    local check=CreateFrame("CheckButton",nil,body,"UICheckButtonTemplate"); check:SetSize(24,24); check:SetPoint("TOPLEFT",body,"TOPLEFT",169,-89); check:SetHitRectInsets(0,-190,0,0)
    UI.unknownCheck=check; label(body,195,87,180,28,"Показывать неизученные\nрецепты",WHITE)
    check:SetScript("OnClick",function(self) F.db.showUnlearned=not not self:GetChecked(); UI.offset=0; UI.Render(true) end)
    check:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_TOP"); GameTooltip:AddLine("Показывать неизученные рецепты"); GameTooltip:AddLine("Также показывает записи, состояние которых ещё не проверено.",.8,.8,.8,true); GameTooltip:Show() end)
    check:SetScript("OnLeave",function() GameTooltip:Hide() end)
    UI.sortButton=button(body,385,87,95,28,"По навыку",function() UI.sort=UI.sort%4+1; UI.offset=0; UI.Render(true) end)
    UI.sourceFilterButton=button(body,486,87,138,28,"Все источники",function() UI.sourceFilter=(UI.sourceFilter or 1)%7+1; UI.offset=0; UI.Render(true) end)
    UI.recipeTab=button(body,638,87,68,28,"Рецепт",function() UI.mode="recipe"; UI.RenderDetails(true) end)
    UI.sourceTab=button(body,712,87,94,28,"Источники",function() UI.mode="sources"; UI.RenderDetails(true) end)
    UI.routeTab=button(body,812,87,74,28,"Маршрут",function() UI.mode="route"; UI.RenderDetails(true) end)
    UI.bestTab=button(body,892,87,76,28,"Лучшие",function() UI.mode="best"; UI.RenderDetails(true) end)
    UI.copyButton=button(body,974,87,90,28,"Покупки",copyDialog)
    local left=panel(body,16,126,608,476,.065,.078,.097)
    label(left,8,3,260,24,"Рецепт / предел навыка",DIM)
    label(left,264,3,66,24,"Шанс",DIM,false,"RIGHT")
    label(left,336,3,126,24,"1 крафт",DIM,false,"RIGHT")
    label(left,470,3,126,24,"За 1 очко",DIM,false,"RIGHT")
    UI.emptyHint=label(left,30,160,548,90,"",DIM,true,"CENTER"); UI.emptyHint:SetWordWrap(true); UI.emptyHint:Hide()
    left:EnableMouseWheel(true); left:SetScript("OnMouseWheel",function(_,d) UI.offset=UI.offset-d*3; UI.Render() end)
    for i=1,12 do
        local b=CreateFrame("Button",nil,left,"BackdropTemplate"); b:SetSize(596,35); b:SetPoint("TOPLEFT",left,"TOPLEFT",6,-(28+(i-1)*36)); skin(b,.085,.1,.125)
        b:SetBackdropBorderColor(.15,.16,.18,1)
        b:SetHighlightTexture("Interface\\Buttons\\WHITE8X8"); b:GetHighlightTexture():SetVertexColor(.75,.6,.3,.1)
        b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetSize(26,26); b.icon:SetPoint("LEFT",5,0)
        b.name=label(b,37,1,218,16,"",WHITE)
        b.bands=label(b,37,17,218,15,"",DIM)
        b.groupName=label(b,9,0,470,35,"",GOLD); b.groupName:Hide()
        b.groupCount=label(b,490,0,96,35,"",DIM,false,"RIGHT"); b.groupCount:Hide()
        b.chance=label(b,256,0,68,21,"",WHITE,false,"CENTER")
        b.bar=bar(b,259,23,62,5)
        b.cost=label(b,330,0,126,35,"",GOLD,false,"RIGHT")
        b.per=label(b,464,0,126,35,"",GREEN,false,"RIGHT")
        b:SetScript("OnClick",function(self) if self.recipe then
            if self.recipe.header then if UI.search:GetText()~="" then return end; UI.collapsed[self.recipe.key]=not UI.collapsed[self.recipe.key] or nil
            else UI.selected=self.recipe.id; UI.mode=self.recipe.catalogOnly and "sources" or "recipe" end
            UI.Render(true)
        end end)
        b:SetScript("OnEnter",function(self) local r=self.recipe; if not r or r.header then return end; GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:AddLine(r.name,1,.82,.4,true); GameTooltip:AddLine(F.Catalog.State(r).." / ID: "..r.id); if r.name:find(" *",1,true) then GameTooltip:AddLine(F.Localization.Note,.8,.8,.8,true); if r.raw and r.raw.nameEn then GameTooltip:AddLine("Оригинал: "..r.raw.nameEn,.8,.8,.8,true) end end; if r.raw and #(r.raw.sameNameRecipes or {})>0 then GameTooltip:AddLine("В базе есть другие рецепты с таким названием.",.8,.8,.8,true) end; local req=F.Catalog.Required(r); if req then GameTooltip:AddLine("Требуемый навык: "..req) end; if r.raw and r.raw.speculation then GameTooltip:AddLine("Доступность в Forever не подтверждена",1,.7,.3,true) end; GameTooltip:Show() end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        b:EnableMouseWheel(true); b:SetScript("OnMouseWheel",function(_,d) UI.offset=UI.offset-d*3; UI.Render() end)
        UI.rows[i]=b
    end
    local right=panel(body,638,126,426,476,.065,.078,.097)
    UI.right=right
    UI.detailTitle=label(right,12,6,402,28,"Выбери рецепт",GOLD,true)
    local titleHit=CreateFrame("Frame",nil,right); titleHit:SetAllPoints(UI.detailTitle); titleHit:EnableMouse(true)
    titleHit:SetScript("OnEnter",function(self) local r=selectedRecipe(); if not r then return end; GameTooltip:SetOwner(self,"ANCHOR_TOP"); GameTooltip:AddLine(r.name,1,.82,.4,true); GameTooltip:AddLine("ID: "..r.id); GameTooltip:Show() end)
    titleHit:SetScript("OnLeave",function() GameTooltip:Hide() end)
    UI.amountLabel=label(right,12,38,70,24,"Крафтов:",DIM); UI.amount=edit(right,82,37,68,26,"1",true)
    UI.targetLabel=label(right,12,38,78,24,"Цель:",DIM); UI.target=edit(right,90,37,80,26,"",true)
    UI.scaleCaption=label(right,12,69,400,22,"",WHITE)
    UI.scale=makeScale(right,18,94,390)
    UI.summary=panel(right,12,150,402,92,.085,.10,.125)
    label(UI.summary,8,3,94,16,"1 крафт",DIM); UI.summary.cost=label(UI.summary,8,17,188,15,"",GOLD,false,"LEFT")
    label(UI.summary,208,3,82,16,"Все крафты",DIM); UI.summary.total=label(UI.summary,208,17,186,15,"",GOLD,false,"LEFT")
    label(UI.summary,8,31,94,16,"За 1 очко",DIM); UI.summary.per=label(UI.summary,8,45,188,15,"",GREEN,false,"LEFT")
    label(UI.summary,208,31,82,16,"Докупить",DIM); UI.summary.buy=label(UI.summary,208,45,186,15,"",GOLD,false,"LEFT")
    label(UI.summary,8,59,188,16,"Аукцион / 1 шт.",DIM); UI.summary.sale=label(UI.summary,8,73,188,15,"",GOLD,false,"LEFT")
    label(UI.summary,208,59,186,16,"Разница за партию",DIM); UI.summary.delta=label(UI.summary,208,73,186,15,"",WHITE,false,"LEFT")
    UI.outputCaption=label(right,12,244,402,16,"",DIM)
    UI.craftInfo=label(right,12,262,402,30,"",DIM); UI.craftInfo:SetWordWrap(true)
    UI.craftButton=button(right,12,294,144,28,"Создать 1",function() end)
    UI.craftAll=button(right,162,294,252,28,"Окно Blizzard",function() UI.OpenNative() end)
    local scroll=CreateFrame("ScrollFrame",nil,right,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",right,"TOPLEFT",12,-328); scroll:SetPoint("BOTTOMRIGHT",right,"BOTTOMRIGHT",-30,12)
    local child=CreateFrame("Frame",nil,scroll); child:SetSize(376,1); scroll:SetScrollChild(child)
    local detail=child:CreateFontString(nil,"OVERLAY","GameFontHighlight"); detail:SetPoint("TOPLEFT",child,"TOPLEFT",0,0); detail:SetWidth(374); detail:SetJustifyH("LEFT"); detail:SetJustifyV("TOP"); detail:SetWordWrap(true); detail:SetSpacing(4)
    UI.detail,UI.detailChild,UI.detailScroll=detail,child,scroll
    UI.matRows={}; UI.matHeading=label(child,0,0,374,20,"Реагенты",GOLD); UI.matHeading:Hide()
    UI.bestPanel=CreateFrame("Frame",nil,right); UI.bestPanel:SetPoint("TOPLEFT",right,"TOPLEFT",12,-40); UI.bestPanel:SetSize(402,423)
    UI.bestCards={}
    for i=1,2 do
        local card=panel(UI.bestPanel,0,(i-1)*152,402,144,.085,.10,.125)
        card.heading=label(card,10,4,382,21,"",shades[i],true)
        card.icon=card:CreateTexture(nil,"ARTWORK"); card.icon:SetSize(32,32); card.icon:SetPoint("TOPLEFT",10,-30)
        card.name=label(card,50,27,342,24,"",WHITE)
        card.stats=label(card,50,51,342,21,"",GOLD)
        card.bar=bar(card,10,75,382,6)
        card.per=label(card,10,86,235,22,"",GREEN)
        card.range=label(card,10,109,240,22,"",DIM)
        card.open=button(card,263,100,129,32,"Подробнее",function(self) selectBest(self.recipe) end)
        UI.bestCards[i]=card
    end
    UI.bestNote=label(UI.bestPanel,2,308,398,42,"",WARN); UI.bestNote:SetWordWrap(true)
    UI.bestHint=label(UI.bestPanel,2,355,398,62,"",DIM); UI.bestHint:SetWordWrap(true)
    UI.bestPanel:Hide()
    UI.amount:SetScript("OnTextChanged",function() UI.RenderDetails() end)
    UI.target:SetScript("OnTextChanged",function() if UI.mode=="route" then UI.RenderDetails() end end)
    UI.counter=label(body,16,606,350,18,"",DIM)
    UI.listCount=label(body,16,625,350,16,"",DIM)
    button(body,370,611,46,26,"<",function() UI.offset=UI.offset-#UI.rows; UI.Render() end)
    button(body,422,611,46,26,">",function() UI.offset=UI.offset+#UI.rows; UI.Render() end)
    button(body,474,611,72,26,"Свернуть",function() for _,r in ipairs(catalogRows()) do local key=""; for _,cat in ipairs(F.RecipeCategoryPath(r,UI.categorySplit)) do key=key.."/"..tostring(cat.id); UI.collapsed[key]=true end end; UI.offset=0; UI.Render(true) end)
    button(body,552,611,72,26,"Раскрыть",function() for k in pairs(UI.collapsed) do if k~="_initialized" then UI.collapsed[k]=nil end end; UI.offset=0; UI.Render(true) end)
    UI.openRecipeButton=button(body,638,611,195,26,"Окно Blizzard",function() UI.OpenNative() end)
    button(body,841,611,223,26,"Скан аукциона",function() F.Auction.Start() end)
    local credit=label(f,16,642,1048,22,"База: "..F.Catalog.Build().."  /  Данные: ForeverDB.net — https://foreverdb.net",DIM,false,"CENTER")
    local creditBtn=CreateFrame("Button",nil,f); creditBtn:SetAllPoints(credit); creditBtn:SetScript("OnClick",function() local previous=UI.copyText; UI.copyText="https://foreverdb.net"; copyDialog(); UI.copyText=previous end)
    UI.BuildOverview(f)
    UI.BuildSecure()
    UI.BuildGather(f)
    if F.db.pos then local p=F.db.pos; f:ClearAllPoints(); f:SetPoint(p[1],UIParent,p[2],p[3],p[4]) end
    if UISpecialFrames then table.insert(UISpecialFrames,"CraftVisionFrame") end
    f:SetScript("OnShow",function(self)
        local scale=math.min(1,(UIParent:GetWidth()-20)/W,(UIParent:GetHeight()-20)/H)
        self:SetScale(math.max(.2,scale)); UI.Refresh()
    end)
    f:SetScript("OnHide",function()
        UI.wantOpen=false
        if UI.requestedID and not F.Craft.nativeMode then UI.cancelledID=UI.requestedID; UI.cancelledAt=GetTime() end
        UI.requestedID=nil
        if not F.Craft.nativeMode then F.Craft.Close(UI.screen=="recipes") end
        UI.live=false
        UI.SyncSecure()
    end)
    f:Hide()
end
function UI.BuildOverview(f)
    local ov=panel(f,16,87,1048,515,.065,.078,.097); UI.overview=ov
    label(ov,14,7,1018,28,"Мои профессии",GOLD,true)
    label(ov,14,36,1018,22,"Выбери профессию, чтобы открыть её рецепты и расчёты.",DIM)
    local scroll=CreateFrame("ScrollFrame",nil,ov,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",ov,"TOPLEFT",14,-65); scroll:SetPoint("BOTTOMRIGHT",ov,"BOTTOMRIGHT",-28,12)
    local child=CreateFrame("Frame",nil,scroll); child:SetSize(1004,1); scroll:SetScrollChild(child)
    UI.overviewChild=child; UI.overviewScroll=scroll; UI.profCards={}; UI.groupLabels={}
    local foot=CreateFrame("Frame",nil,f); foot:SetAllPoints(f); UI.overviewFoot=foot
    button(foot,16,611,195,26,"Окно Blizzard",function() UI.OpenNative(true) end)
    button(foot,841,611,223,26,"Скан аукциона",function() F.Auction.Start() end)
    ov:Hide(); foot:Hide()
end
function UI.RenderOverview()
    if not UI.overview then return end
    UI.body:Hide(); if UI.gatherPanel then UI.gatherPanel:Hide() end; UI.overview:Show(); UI.overviewFoot:Show(); UI.profSwitch:Hide()
    UI.title:SetText("Обзор профессий"); UI.profSwitch.text:SetText("Все профессии")
    local groups={{name="Основные",items={}},{name="Вторичные",items={}},{name="Не изучены",items={}}}
    for _,prof in ipairs(F.Craft.Professions(true)) do
        local g=groups[not prof.learned and 3 or prof.secondary and 2 or 1]
        g.items[#g.items+1]=prof
    end
    local y,i=0,0
    for j,g in ipairs(groups) do
        local h=UI.groupLabels[j]
        if not h then h=label(UI.overviewChild,0,0,996,22,"",GOLD,true); UI.groupLabels[j]=h end
        h:ClearAllPoints(); h:SetPoint("TOPLEFT",UI.overviewChild,"TOPLEFT",0,-y); h:SetText(g.name.."  /  "..#g.items); h:Show(); y=y+28
        if #g.items==0 then y=y+8 end
        for k,prof in ipairs(g.items) do
            i=i+1; local card=UI.profCards[i]
            if not card then
                card=button(UI.overviewChild,0,0,492,78,"",function(self)
                    if self.prof then UI.OpenProfession(self.prof.id) end
                end)
                card.icon=card:CreateTexture(nil,"ARTWORK"); card.icon:SetSize(42,42); card.icon:SetPoint("TOPLEFT",10,-10)
                card.name=label(card,62,7,310,23,"",WHITE,true)
                card.rank=label(card,378,7,104,23,"",GOLD,false,"RIGHT")
                card.progress=bar(card,62,34,420,8)
                card.hint=label(card,62,47,420,23,"",DIM)
                UI.profCards[i]=card
            end
            card.prof=prof; card:ClearAllPoints(); card:SetPoint("TOPLEFT",UI.overviewChild,"TOPLEFT",((k-1)%2)*502,-(y+math.floor((k-1)/2)*86))
            card.icon:SetTexture(prof.icon); card.icon:SetDesaturated(not prof.learned)
            card.name:SetText(prof.name); card.name:SetTextColor(unpack(prof.learned and WHITE or DIM))
            card.rank:SetText(prof.learned and (prof.skill.." / "..(prof.cap>0 and prof.cap or "-")) or "")
            local progress=prof.cap>0 and math.min(1,prof.skill/prof.cap) or 0
            if progress>0 then card.progress.fill:SetWidth(math.max(1,420*progress)); card.progress.fill:SetColorTexture(.72,.55,.26,1); card.progress.fill:Show() else card.progress.fill:Hide() end
            card.hint:SetText(prof.learned and (prof.kind=="mining" and "Сбор руды / переплавка" or prof.gathering and "Сбор ресурсов" or "Открыть рецепты") or "Не изучена / посетить наставника")
            if prof.learned and prof.source=="cache" then card.hint:SetText("Последний сохранённый навык") end
            if prof.learned and prof.skill==0 then card.rank:SetText("Нет данных") end
            local learned,total=F.Catalog.Count(prof.id)
            if total then card.hint:SetText((prof.learned and "Рецепты: "..(learned or "?") or "Не изучена / каталог: 0").." / "..total) end
            if prof.learned or total then card:Enable() else card:Disable() end; card:Show()
        end
        y=y+math.ceil(#g.items/2)*86+10
    end
    for j=i+1,#UI.profCards do UI.profCards[j]:Hide() end
    UI.overviewChild:SetHeight(math.max(1,y))
    UI.overviewScroll:UpdateScrollChildRect()
end
function UI.ShowOverview()
    UI.Build(); UI.wantOpen=false
    if UI.requestedID then UI.cancelledID=UI.requestedID; UI.cancelledAt=GetTime() end
    UI.requestedID=nil; UI.openError=nil; UI.screen="overview"; UI.mode="recipe"; UI.operation=nil; F.browseUnlearned=false; UI.gatherID=nil
    F.Craft.nativeMode=false; F.Craft.Close(true); UI.live=false; UI.lastError=nil
    UI.frame:Show(); UI.RenderOverview(); UI.UpdateFreshness(false)
    UI.overviewScroll:SetVerticalScroll(0); UI.SyncSecure()
end
function UI.RecipePage(id,mode,operation)
    local p=F.Professions.Get(id); F.browseUnlearned=p and not p.learned or false
    UI.grouped=true; UI.sourceFilter=1
    if F.profID~=id then UI.settingPage=true; UI.search:SetText(""); UI.settingPage=nil end
    UI.gatherID=nil; UI.operation=operation or (F.Professions.Kind(id)=="mining" and "smelt" or F.Professions.Kind(id)=="gather" and "camp" or "craft"); UI.screen="recipes"; UI.mode=mode or "recipe"; UI.selected=nil; UI.offset=0
    local key=tostring(id)..":"..UI.operation..":catalog2"; if type(F.db.collapsedCategories[key])~="table" then F.db.collapsedCategories[key]={} end; UI.collapsed=F.db.collapsedCategories[key]
    UI.overview:Hide(); UI.overviewFoot:Hide(); UI.gatherPanel:Hide(); UI.body:Show(); UI.profSwitch:Show(); UI.routeTab:SetShown(UI.operation=="craft" or UI.operation=="smelt"); UI.bestTab:SetShown(UI.operation=="craft" or UI.operation=="smelt"); UI.profSwitch.text:SetText(UI.operation~="craft" and "К профессии" or "Все профессии"); if UI.operation=="camp" or UI.operation=="other" then UI.mode="recipe" end; UI.only=false
    if F.browseUnlearned then
        F.rows,F.byID={},{}; F.prof,F.profID,F.skill,F.cap,F.recipeAt=p.name,id,0,0,nil
    elseif F.profID~=id or #F.rows==0 then
        if not F.LoadRecipes(tostring(id)) then
            F.rows,F.byID={},{}; F.prof,F.profID,F.skill,F.cap,F.recipeAt=nil,nil,nil,nil,nil
            for _,prof in ipairs(F.Craft.Professions()) do if prof.id==id then F.prof,F.profID,F.skill,F.cap=prof.name,id,prof.skill,prof.cap; break end end
        end
    end
    if F.browseUnlearned then UI.routeTab:Hide(); UI.bestTab:Hide() end
    if p and p.learned then F.prof,F.profID,F.skill,F.cap=p.name,id,p.skill>0 and p.skill or F.skill,p.cap>0 and p.cap or F.cap end
    F.Catalog.Rebuild(); UI.target:SetText(F.cap and tostring(F.cap) or "")
end
function UI.OpenNative(book)
    if InCombatLockdown and InCombatLockdown() then F.Print("Недоступно в бою"); return end
    UI.wantOpen=false; UI.requestedID=nil; UI.cancelledID=nil; F.Craft.nativeMode=true
    if not book and F.Craft.Active()==F.profID and ProfessionsFrame and ProfessionsFrame:IsShown() then
        F.Craft.Restore(); UI.frame:Hide(); return
    end
    F.Craft.Close(true); F.Craft.nativeMode=true; UI.frame:Hide()
    UI.nativeBookCall=true
    if type(ToggleProfessionsBook)=="function" then pcall(ToggleProfessionsBook) else F.Print("Открой книгу заклинаний и выбери профессию.") end
    UI.nativeBookCall=nil
end
-- Independent secure overlay: no protected child/anchor on the movable custom frame.
function UI.BuildSecure()
    if UI.secure or (InCombatLockdown and InCombatLockdown()) then return end
    local host=CreateFrame("Frame",nil,UIParent); host:SetAllPoints(UIParent)
    local b=CreateFrame("Button","CraftVisionSecureSpell",host,"SecureActionButtonTemplate,BackdropTemplate")
    UI.secure=b; b:SetFrameStrata("DIALOG"); b:SetFrameLevel(200); b:RegisterForClicks("LeftButtonDown","LeftButtonUp"); b:SetAttribute("useOnKeyDown",false)
    skin(b,.13,.15,.18); b.text=label(b,3,0,100,26,"",GOLD,false,"CENTER"); b:Hide()
    if RegisterStateDriver then RegisterStateDriver(host,"visibility","[combat] hide; show") end
    b:SetScript("PreClick",function(self,button,down)
        if down then return end
        if InCombatLockdown and InCombatLockdown() then return end
        local id=self.fcSpell; local mode=self.fcMode
        if not id or not UI.frame:IsShown() or UI.screen~="recipes" or (mode=="craft" and UI.mode~="recipe") then self:SetAttribute("type",nil); return end
        if mode=="open" then
            local state=F.Craft.Controls(F.byID[UI.selected],UI.requestedID)
            if F.profID~=self.fcProfession or not state.canOpen or state.spell~=id then self:SetAttribute("type",nil); return end
            UI.openError=nil; UI.requestedID=F.profID; UI.openStarted=GetTime()
            local ok,msg=F.Craft.PrepareOpen(F.profID)
            if not ok then UI.requestedID=nil; UI.openError=msg; self:SetAttribute("type",nil) end
        elseif mode=="craft" then
            local r=F.byID[UI.selected]
            if not r or r.id~=id or F.profID~=self.fcProfession or not F.Craft.CanCraft(r) then self:SetAttribute("type",nil); return end
            F.Craft.action="craft"; F.Craft.blocked=nil; F.Craft.lastCraft="secure spell click"
        end
    end)
    b:SetScript("PostClick",function(self,button,down)
        if down then return end
        if C_Timer and C_Timer.After then C_Timer.After(.25,function() if UI.frame:IsShown() then UI.Refresh() end end) end
    end)
    local tick=CreateFrame("Frame",nil,UIParent); local elapsed=0
    tick:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt; if elapsed<.05 then return end; elapsed=0; UI.SyncSecure()
    end)
end
function UI.SyncSecure()
    if InCombatLockdown and InCombatLockdown() then return end
    if not UI.secure then UI.BuildSecure() end
    local b=UI.secure; if not b then return end
    local target,id,mode
    local active=F.profID~=nil and F.Craft.Active()==F.profID and ProfessionsFrame and ProfessionsFrame:IsShown()
    if UI.frame:IsShown() and UI.screen=="recipes" then
        if UI.requestedID and UI.openStarted and GetTime()-UI.openStarted>6 then
            UI.requestedID=nil; F.Craft.requested=nil; F.Craft.action=nil
            if not active then F.Craft.Close(); UI.openError="Не удалось открыть профессию. Используй окно Blizzard." end
            UI.Refresh(); return
        end
        local state=UI.UpdateCraftControls()
        if state and state.canOpen then target=UI.syncButton; id=state.spell; mode="open"
        elseif state and state.canCraft and UI.mode=="recipe" then local r=F.byID[UI.selected]; target=UI.craftButton; id=r and r.id; mode="craft" end
    end
    if not target or not id or not target:IsVisible() then if b:IsShown() then b:Hide() end; if b.fcSpell then b:SetAttribute("type",nil); b.fcSpell=nil end; return end
    local x,y=target:GetLeft(),target:GetTop(); if not x or not y then b:Hide(); return end
    local scale=target:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local w,h=target:GetWidth(),target:GetHeight()
    if b.fcSpell~=id or b.fcMode~=mode or b.fcProfession~=F.profID or b:GetAttribute("type")~="spell" then
        b:SetAttribute("spell",id); b:SetAttribute("type","spell"); b.fcSpell=id; b.fcMode=mode; b.fcProfession=F.profID
    end
    if b.fcX~=x or b.fcY~=y or b.fcScale~=scale or b.fcW~=w or b.fcH~=h then
        b:ClearAllPoints(); b:SetScale(scale); b:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x,y); b:SetSize(w,h); b.text:SetSize(w-6,h)
        b.fcX,b.fcY,b.fcScale,b.fcW,b.fcH=x,y,scale,w,h
    end
    b.text:SetText(target.text:GetText()); b.text:SetTextColor(unpack(GOLD)); b:Show()
end
function UI.BuildGather(f)
    local g=panel(f,16,87,1048,515,.065,.078,.097); UI.gatherPanel=g
    g.icon=g:CreateTexture(nil,"ARTWORK"); g.icon:SetSize(52,52); g.icon:SetPoint("TOPLEFT",22,-22)
    g.name=label(g,90,19,900,30,"",GOLD,true)
    g.rank=label(g,90,53,900,24,"",WHITE)
    g.progress=bar(g,90,83,900,10)
    g.description=label(g,22,120,990,50,"",DIM); g.description:SetWordWrap(true)
    g.section=label(g,22,184,990,26,"Доступные операции",GOLD,true)
    g.smelt=button(g,22,222,315,40,"Переплавка руды",function() UI.OpenProfession(UI.gatherID,nil,"smelt") end)
    g.camp=button(g,22,274,315,40,"Лагерные рецепты",function() UI.OpenProfession(UI.gatherID,nil,"camp") end)
    g.other=button(g,352,222,315,40,"Другие рецепты",function() UI.OpenProfession(UI.gatherID,nil,"other") end)
    g.help=label(g,22,314,990,26,"",DIM); g.help:SetWordWrap(true)
    local scroll=CreateFrame("ScrollFrame",nil,g,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",g,"TOPLEFT",22,-346); scroll:SetPoint("BOTTOMRIGHT",g,"BOTTOMRIGHT",-30,12)
    local child=CreateFrame("Frame",nil,scroll); child:SetSize(970,1); scroll:SetScrollChild(child)
    local detail=child:CreateFontString(nil,"OVERLAY","GameFontHighlight"); detail:SetPoint("TOPLEFT"); detail:SetWidth(960); detail:SetJustifyH("LEFT"); detail:SetWordWrap(true); detail:SetSpacing(4)
    g.resourceScroll,g.resourceChild,g.resources=scroll,child,detail
    g:Hide()
end
function UI.RenderGather()
    local p=F.Professions.Get(UI.gatherID); if not p then return end
    local g=UI.gatherPanel; UI.overview:Hide(); UI.body:Hide(); g:Show(); UI.overviewFoot:Show(); UI.profSwitch:Show(); UI.profSwitch.text:SetText("Все профессии")
    UI.title:SetText(p.name); g.icon:SetTexture(p.icon); g.name:SetText(p.name)
    g.rank:SetText(p.skill>0 and ("Навык: "..p.skill.." / "..p.cap) or "Навык пока не получен")
    if p.cap>0 and p.skill>0 then g.progress.fill:SetWidth(math.max(1,g.progress.width*math.min(1,p.skill/p.cap))); g.progress.fill:SetColorTexture(.72,.55,.26,1); g.progress.fill:Show() else g.progress.fill:Hide() end
    local desc={[186]="Добывай руду из месторождений. Переплавка - отдельная операция у горна.",[182]="Собирай травы в игровом мире. Навык растёт при сборе подходящих растений.",[393]="Снимай шкуры с подходящих существ. Навык растёт при снятии шкур.",[356]="Лови рыбу в игровом мире. Навык растёт при рыбной ловле."}
    g.description:SetText(desc[p.id] or "Сбор ресурсов выполняется в игровом мире.")
    g.smelt:SetShown(p.kind=="mining")
    local hasCamp=F.Professions.HasCamp(p.id); g.camp:SetShown(hasCamp); local hasOther=F.Professions.HasOther(p.id); g.other:SetShown(hasOther); g.section:SetShown(p.kind=="mining" or hasCamp or hasOther)
    -- Camp navigation is not a craft action. Only learned recipes appear on the separate page.
    g.camp:ClearAllPoints(); g.camp:SetPoint("TOPLEFT",g,"TOPLEFT",22,p.kind=="mining" and -274 or -222)
    g.help:SetText("Сбор ресурсов не включается в стоимость крафта.")
    g.resources:SetText(table.concat(F.Catalog.GatherLines(p.id,p.skill),"\n")); g.resourceChild:SetHeight(math.max(1,g.resources:GetStringHeight()+12)); g.resourceScroll:UpdateScrollChildRect()
end
function UI.OpenGather(id)
    UI.Build(); UI.wantOpen=false; if UI.requestedID then UI.cancelledID=UI.requestedID; UI.cancelledAt=GetTime() end; UI.requestedID=nil; F.Craft.Close(true); UI.live=false; UI.operation=nil; UI.gatherID=id; UI.screen="gather"; UI.mode="recipe"; F.browseUnlearned=false
    UI.frame:Show(); UI.RenderGather(); UI.UpdateFreshness(false); UI.SyncSecure()
end
function UI.OpenProfession(id,mode,operation)
    UI.Build()
    if not id then UI.ShowOverview(); return end
    local p=F.Professions.Get(id)
    if not p or (not p.learned and not F.Catalog.Profession(id)) then F.Print("Данные профессии не получены"); return end
    if p.gathering and not operation then UI.OpenGather(id); return end
    UI.cancelledID=nil; UI.cancelledAt=nil; UI.openError=nil; UI.openStarted=nil
    UI.requestedID=nil; F.Craft.nativeMode=false; F.Craft.craftBlocked=nil
    if F.Craft.Active()~=id then F.Craft.Close() end
    UI.RecipePage(id,mode,operation); UI.frame:Show(); UI.Refresh(); UI.SyncSecure()

end
function UI.Show() UI.ShowOverview() end
function UI.Toggle()
    if UI.frame and UI.frame:IsShown() then UI.frame:Hide(); return end
    UI.ShowOverview()
end
function UI.Activate() UI.ShowOverview() end
function UI.MapPosition()
    if not UI.map or not Minimap then return end
    local angle=math.rad(F.db.mapAngle)
    local x,y=math.cos(angle),math.sin(angle)
    local rx,ry=Minimap:GetWidth()/2+4,Minimap:GetHeight()/2+4
    UI.map:ClearAllPoints(); UI.map:SetPoint("CENTER",Minimap,"CENTER",x*rx,y*ry)
end
function UI.BuildMinimap()
    if UI.map or not Minimap then return end
    local b=CreateFrame("Button","CraftVisionMinimapButton",Minimap)
    UI.map=b; b:SetSize(32,32); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(Minimap:GetFrameLevel()+8)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp"); b:RegisterForDrag("LeftButton")
    local icon=b:CreateTexture(nil,"ARTWORK"); icon:SetSize(19,19); icon:SetPoint("CENTER",0,1); icon:SetTexture("Interface\\Icons\\Trade_BlackSmithing"); icon:SetTexCoord(.08,.92,.08,.92)
    local ring=b:CreateTexture(nil,"OVERLAY"); ring:SetSize(54,54); ring:SetPoint("TOPLEFT",0,0); ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    UI.mapBadge=label(b,19,-4,15,18,"!",WARN,true,"CENTER"); UI.mapBadge:Hide()
    b:SetScript("OnClick",function(self,key)
        if self.dragged then self.dragged=false; return end
        if key=="RightButton" then
            UI.Build(); local id=F.profID; if id then UI.OpenProfession(id,"best") else UI.ShowOverview() end
        else UI.Toggle() end
    end)
    b:SetScript("OnDragStart",function(self)
        self.dragged=true
        self:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition(); local scale=Minimap:GetEffectiveScale(); local cx,cy=Minimap:GetCenter()
            if cx and cy and scale>0 then
                x,y=x/scale-cx,y/scale-cy
                local atan2=math.atan2 or atan2
                if atan2 then F.db.mapAngle=math.deg(atan2(y,x))
                elseif x~=0 then F.db.mapAngle=math.deg(math.atan(y/x))+(x<0 and 180 or 0)
                else F.db.mapAngle=y>=0 and 90 or 270 end
                UI.MapPosition()
            end
        end)
    end)
    b:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil); C_Timer.After(.1,function() self.dragged=false end) end)
    b:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:AddLine("CraftVision",.89,.73,.42)
        GameTooltip:AddLine("ЛКМ: окно / ПКМ: лучшие крафты",1,1,1); GameTooltip:AddLine("Перетащи для перемещения",.7,.7,.7)
        local msg,warn=freshnessText(); local c=warn and WARN or GREEN; GameTooltip:AddLine(msg,c[1],c[2],c[3],true); GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    UI.MapPosition(); b:SetShown(F.db.minimap)
    if Minimap.HookScript then Minimap:HookScript("OnSizeChanged",UI.MapPosition) end
end
local pending=false
local function schedule(delay,open)
    if open then UI.wantOpen=true end
    if pending then return end
    pending=true
    C_Timer.After(delay or .25,function()
        pending=false
        local want=UI.wantOpen; UI.wantOpen=false
        if want and UI.live and F.db.auto and not F.Craft.nativeMode and not F.Craft.closing then
            local id=F.Craft.Active()
            if id then
                UI.Build(); if UI.screen~="recipes" or F.profID~=id then UI.RecipePage(id) end
                UI.frame:Show(); UI.Refresh()
            end
        elseif UI.frame and UI.frame:IsShown() then UI.Refresh()
        elseif UI.live then F.Scan() end
    end)
end
local events=CreateFrame("Frame")
for _,event in ipairs({"ADDON_LOADED","PLAYER_LOGIN","TRADE_SKILL_SHOW","TRADE_SKILL_LIST_UPDATE","TRADE_SKILL_CLOSE","TRADE_SKILL_DATA_SOURCE_CHANGED","SKILL_LINES_CHANGED","SPELLS_CHANGED","BAG_UPDATE_DELAYED","GET_ITEM_INFO_RECEIVED","AUCTION_HOUSE_CLOSED","MERCHANT_SHOW","MERCHANT_UPDATE","PLAYER_REGEN_ENABLED","ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN","UNIT_SPELLCAST_SUCCEEDED","UPDATE_BINDINGS"}) do pcall(events.RegisterEvent,events,event) end
local lastBook=-100
local function bookOpened()
    if not F.db or not F.db.auto or UI.nativeBookCall then return end
    local now=GetTime(); if now-lastBook<.3 then return end; lastBook=now
    UI.wantOpen=false
    if UI.frame and UI.frame:IsShown() then F.Craft.Close(true); UI.frame:Hide() else UI.ShowOverview() end
end
local function hookBook()
    if type(hooksecurefunc)=="function" and type(ToggleProfessionsBook)=="function" and not UI.bookHook then
        UI.bookHook=pcall(hooksecurefunc,"ToggleProfessionsBook",bookOpened)
    end
    if ProfessionMicroButton and not UI.microHook then
        ProfessionMicroButton:HookScript("OnClick",bookOpened); UI.microHook=true
    end
end
local function bindings()
    if InCombatLockdown and InCombatLockdown() then return end
    if not GetBindingKey or not SetOverrideBindingClick or not ClearOverrideBindings then return end
    if not UI.bindButton then
        UI.bindButton=CreateFrame("Button","CraftVisionBookBinding",UIParent)
        UI.bindButton:SetScript("OnClick",UI.Toggle)
    end
    ClearOverrideBindings(UI.bindButton)
    if F.db.auto then for _,key in ipairs({GetBindingKey("TOGGLEPROFESSIONBOOK")}) do SetOverrideBindingClick(UI.bindButton,true,key,"CraftVisionBookBinding") end end
end
local registeredAPI
local function registerAuctionator()
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    if not api or registeredAPI==api or type(api.RegisterForDBUpdate)~="function" then return end
    local ok=pcall(api.RegisterForDBUpdate,ADDON,function()
        -- A partial search may trigger this as well: do not claim a full scan happened.
        if UI.frame and UI.frame:IsShown() then schedule(.4)
        elseif #F.rows>0 then F.Reprice(); UI.UpdateFreshness(false) end
    end)
    if ok then registeredAPI=api end
end
events:SetScript("OnEvent",function(_,event,arg,arg2)
    if event=="ADDON_LOADED" then
        if arg==ADDON then F.Init(); registerAuctionator() elseif F.db and arg=="Auctionator" then registerAuctionator() end
        if F.db then hookBook() end
        return
    end
    if not F.db then return end
    if event=="PLAYER_LOGIN" then
        F.LoadRecipes(); UI.BuildMinimap(); registerAuctionator(); hookBook(); bindings()
        if C_Timer.NewTicker and not UI.freshTicker then
            UI.freshTicker=C_Timer.NewTicker(60,function()
                if #F.rows>0 or UI.screen=="recipes" then
                    F.Reprice(); F.Catalog.Rebuild()
                    if UI.frame and UI.frame:IsShown() then UI.Render(); UI.UpdateFreshness(true)
                    else UI.UpdateFreshness(false) end
                else UI.UpdateFreshness(false) end
            end)
        end
    elseif event=="TRADE_SKILL_SHOW" then
        if F.Craft.closing or F.Craft.closePending then return end
        if UI.cancelledID and GetTime()-(UI.cancelledAt or 0)<5 and (UI.screen=="overview" or UI.screen=="gather" or not (UI.frame and UI.frame:IsShown())) then
            local id=F.Craft.Active()
            if id==UI.cancelledID then UI.cancelledID=nil; F.Craft.Close(true); return end
        end
        UI.live=true; UI.lastError=nil; if not F.Craft.nativeMode and (F.Craft.requested or F.db.auto) then F.Craft.Conceal() end; schedule(.25,not F.Craft.nativeMode and not F.Craft.requested)
    elseif event=="TRADE_SKILL_CLOSE" then
        UI.live=false; UI.lastError=nil; UI.wantOpen=false
        if not F.Craft.closing then F.Craft.Restore(); schedule(.1) end
    elseif event=="PLAYER_REGEN_ENABLED" then if F.Craft.closePending then F.Craft.Close(true) elseif F.Craft.restorePending then F.Craft.Restore() end; bindings(); schedule(.2)
    elseif event=="UPDATE_BINDINGS" then bindings()
    elseif event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
        if arg==ADDON then
            local stage=F.Craft.action; F.Craft.RecordBlock(arg2 or event)
            if stage=="open" then
                local failedID=UI.requestedID; UI.requestedID=nil; UI.openError="Клиент заблокировал открытие. Открой профессию из книги заклинаний."; UI.live=false
                C_Timer.After(0,function() if not UI.requestedID and F.profID==failedID and UI.openError then F.Craft.Close(); if UI.frame and UI.frame:IsShown() then UI.Refresh() end end end)
            elseif stage=="craft" then F.Craft.craftBlocked=true; schedule(.1) end
            F.Print("Защищённое действие заблокировано ("..tostring(stage or "interface").."). /cv craftstatus")
        end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then if arg=="player" and UI.live then if F.Craft.action=="craft" then F.Craft.lastCraft="spell succeeded"; F.Craft.action=nil end; schedule(.3) end
    elseif event=="MERCHANT_SHOW" or event=="MERCHANT_UPDATE" then F.ScanMerchant(); schedule(.2)
    else schedule(.3) end
end)
SLASH_CRAFTVISION1="/cv"
SLASH_CRAFTVISION2="/craftvision"
SLASH_CRAFTVISION3="/fc"
SLASH_CRAFTVISION4="/forevercraft"
SlashCmdList.CRAFTVISION=function(msg)
    if not F.db then F.Init() end
    local cmd,rest=(msg or ""):match("^%s*(%S*)%s*(.-)%s*$"); cmd=cmd:lower()
    if cmd=="price" then
        local id,p=rest:match("^(%d+)%s+(%d+)$"); id,p=tonumber(id),tonumber(p)
        if id and id>0 and p and p<1e12 then F.db.prices[id]=p; F.Print("Цена #"..id..": "..price(p)); if UI.frame then UI.Refresh() end
        else F.Print("Формат: /cv price ID цена_в_меди") end
    elseif cmd=="clear" then
        local id=tonumber(rest); if id then F.db.prices[id]=nil; if UI.frame then UI.Refresh() end; F.Print("Ручная цена удалена: #"..id) end
    elseif cmd=="auto" then F.db.auto=not F.db.auto; bindings(); F.Print("Автооткрытие: "..(F.db.auto and "вкл" or "выкл"))
    elseif cmd=="minimap" then F.db.minimap=not F.db.minimap; UI.BuildMinimap(); if UI.map then UI.map:SetShown(F.db.minimap) end
    elseif cmd=="scan" then F.Auction.Start()
    elseif cmd=="catalogstatus" then local p=F.Catalog.Profession(F.profID); F.Print("База: "..F.Catalog.Build().." / записей: "..#F.Catalog.Rows().." / профессия: "..tostring(p and p.slug or F.profID))
    elseif cmd=="craftstatus" then F.Print(F.Craft.Diagnostics())
    elseif cmd=="profstatus" then
        for _,p in ipairs(F.Professions.List(true)) do F.Print(p.id.." / "..p.name.." / "..(p.learned and (p.skill.."/"..p.cap.." / "..(p.source or "нет источника")) or "не обнаружена").." / "..p.kind) end
    elseif cmd=="scanstatus" then
        F.Print(F.Auction.Diagnostics())
        local snap=F.Auction.Snapshot(); if snap then F.Print("Предметов: "..snap.count.." / с выкупом: "..(snap.priced or snap.count).." / лотов: "..snap.rows) end
    elseif cmd=="item" then
        local id=tonumber(rest) or tonumber(rest:match("item:(%d+)"))
        if not id or id<=0 or id~=math.floor(id) then F.Print("/cv item ID (или ссылка на предмет)")
        else
            local row,snap=F.Auction.Item(id)
            if not snap then F.Print("Нет своего снимка аукциона")
            elseif not row then F.Print(F.ItemName(id)..": нет в снимке")
            else F.Print(F.ItemName(id)..": "..price(row.price).." / лотов: "..(row.allLots or row.lots).." / с выкупом: "..row.lots) end
        end
    elseif cmd=="age" then
        local n=tonumber(rest)
        if n and n==math.floor(n) and n>=1 and n<=30 then F.db.ageLimit=n; F.Print("Напоминать о ценах старше или равных "..n.." дн."); if UI.frame then UI.Refresh() end
        else F.Print("/cv age 1-30 (дней)") end
    elseif cmd=="reset" then F.db.pos=nil; if UI.frame then UI.frame:ClearAllPoints(); UI.frame:SetPoint("CENTER") end
    elseif cmd=="debug" then
        F.Print("live="..tostring(UI.live).."; recipes="..#F.rows.."; skill="..tostring(F.skill).."; cap="..tostring(F.cap).."; error="..tostring(UI.lastError))
        local r=F.byID[UI.selected]; if r then F.Print("recipe="..r.id.."; colour="..tostring(r.d).."; grey="..tostring(r.grey).."; full="..tostring(r.full).."; reagents="..#r.mats.."; cost="..tostring(r.cost)) end
    elseif cmd=="help" then F.Print("/cv - окно; /cv auto - автооткрытие; /cv reset - позиция; /cv price ID медь - цена; /cv clear ID - удалить цену; /cv debug - диагностика; /cv minimap - кнопка; /cv age 1-30 - срок цен в днях; /cv scan - скан; /cv scanstatus - статус; /cv item ID - цена предмета; /cv craftstatus - диагностика крафта; /cv profstatus - диагностика профессий.")
    else
        UI.Toggle()
    end
end
