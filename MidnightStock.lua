local ADDON = "MidnightStock"
-- itemID, English fallback, character target, shared reserve, crafting tier
local defaults = {
    {241326, "Flask of the Shattered Sun",          10,  40, 2},
    {241324, "Flask of the Blood Knights",          10,  40, 2},
    {241322, "Flask of the Magisters",              10,  40, 2},
    {241288, "Potion of Recklessness",              40, 200, 2},
    {241308, "Light's Potential",                   20, 100, 2},
    {271887, "Liquid Luster",                       20, 100, 2},
    {271884, "Concentrated Silvermoon Health Potion",40, 200, 2},
    {242275, "Royal Roast",                         20, 100},
    {243734, "Thalassian Phoenix Oil",              10,  50, 2},
    {259085, "Void-Touched Augment Rune",           20, 100},
}
local db, character, panel, items
local bankOpen, ahOpen, pending, generation = false, false, false, 0
local status, counts = "", {}
local translations={
    ["EXIBIÇÃO"]={en="DISPLAY",es="PANTALLA"},
    ["Cor de destaque"]={en="UI Accent Color",es="Color de acento"},
    ["Escala da janela"]={en="Window Scale",es="Escala de ventana"},
    ["MINIMAPA"]={en="MINIMAP",es="MINIMAPA"},
    ["Mostrar botão do minimapa"]={en="Show minimap button",es="Mostrar botón del minimapa"},
    ["Restaurar escala"]={en="Reset scale",es="Restablecer escala"},
    ["Roxo"]={en="Purple",es="Morado"},
    ["Turquesa"]={en="Teal",es="Turquesa"},
    ["Nenhum"]={en="None",es="Ninguno"},
    ["Aguardando inventário."]={en="Waiting for inventory.",es="Esperando el inventario."},
    ["Lista pendente. Feche a AH ou use /mstock sync."]={en="Update pending. Close the AH or use /mstock sync.",es="Actualización pendiente. Cierra la subasta o usa /mstock sync."},
    [" itens a comprar"]={en=" items to buy",es=" objetos por comprar"},
    ["Aguardando o fim do combate."]={en="Waiting for combat to end.",es="Esperando el fin del combate."},
    ["Aguardando personagem."]={en="Waiting for character.",es="Esperando al personaje."},
    ["Inventário indisponível. Lista anterior preservada."]={en="Inventory unavailable. Previous list kept.",es="Inventario no disponible. Se conserva la lista anterior."},
    ["Falha no Auctionator. Use /mstock sync."]={en="Auctionator error. Use /mstock sync.",es="Error de Auctionator. Usa /mstock sync."},
    ["Ative o Auctionator para publicar a lista."]={en="Enable Auctionator to publish the list.",es="Activa Auctionator para publicar la lista."},
    [" • Abra o banco para confirmar."]={en=" • Open the bank to confirm.",es=" • Abre el banco para confirmar."},
    ["Ativos: "]={en="Active: ",es="Activos: "},
    ["Clique esquerdo: abrir ou fechar"]={en="Left-click to open or close",es="Clic izquierdo para abrir o cerrar"},
    ["Clique direito: recalcular"]={en="Right-click to recalculate",es="Clic derecho para recalcular"},
    ["Arraste para reposicionar"]={en="Drag to move",es="Arrastra para mover"},
    ["Consumíveis"]={en="Consumables",es="Consumibles"},
    ["Item ID, link ou arraste da bolsa"]={en="Item ID, link or drag from bags",es="ID, enlace o arrastra desde la bolsa"},
    ["Item"]={en="Item",es="Objeto"},
    ["Bolsas"]={en="Bags",es="Bolsas"},
    ["Banco"]={en="Bank",es="Banco"},
    ["Warband"]={en="Warband",es="Banda"},
    ["Meta"]={en="Target",es="Meta"},
    ["Reserva"]={en="Reserve",es="Reserva"},
    ["Comprar"]={en="Buy",es="Comprar"},
    ["Editando "]={en="Editing ",es="Editando "},
    ["\n\nSet vazio. Adicione um item por ID, link ou arraste da bolsa."]={en="\n\nEmpty set. Enter an item ID, paste a link or drag an item from your bags.",es="\n\nConjunto vacío. Introduce un ID, pega un enlace o arrastra un objeto de la bolsa."},
    ["Alterações pendentes. Clique em Salvar."]={en="Unsaved changes. Click Save.",es="Cambios pendientes. Pulsa Guardar."},
    ["Meta ativa: "]={en="Active target: ",es="Meta activa: "},
    ["   Reserva: "]={en="   Reserve: ",es="   Reserva: "},
    ["Fora da lista ativa"]={en="Not on the active list",es="Fuera de la lista activa"},
    ["Remover"]={en="Remove",es="Quitar"},
    ["Nome do novo set"]={en="New set name",es="Nuevo conjunto"},
    ["Editar: "]={en="Edit: ",es="Editar: "},
    ["Desativar"]={en="Deactivate",es="Desactivar"},
    ["Ativar"]={en="Activate",es="Activar"},
    ["Salve ou desfaça as alterações antes de mudar de set."]={en="Save or undo your changes before switching.",es="Guarda o deshaz los cambios antes de continuar."},
    ["  (ativo)"]={en="  (active)",es="  (activo)"},
    ["|cffff5555Erro: "]={en="|cffff5555Error: ",es="|cffff5555Error: "},
    ["digite o nome do novo set."]={en="enter a name for the new set.",es="escribe el nombre del nuevo conjunto."},
    ["use um nome sem barras verticais."]={en="remove vertical bars from the name.",es="quita las barras verticales del nombre."},
    ["esse nome já existe."]={en="that name is already in use.",es="ese nombre ya existe."},
    [". Clique em Ativar para usá-lo."]={en=". Click Activate to use it.",es=". Pulsa Activar para usarlo."},
    ["Criar vazio"]={en="Create empty",es="Crear vacío"},
    ["Duplicar"]={en="Duplicate",es="Duplicar"},
    ["Use um Item ID ou link válido."]={en="Enter a valid item ID or link.",es="Introduce un ID o enlace válido."},
    ["Esse item já está na lista."]={en="This item is already on the list.",es="Este objeto ya está en la lista."},
    ["Carregando item…"]={en="Loading item…",es="Cargando objeto…"},
    ["Item indisponível. Tente novamente."]={en="Item unavailable. Try again.",es="Objeto no disponible. Inténtalo de nuevo."},
    ["+ Adicionar"]={en="+ Add",es="+ Añadir"},
    ["Lista padrão"]={en="Restore list",es="Restaurar lista"},
    ["Excluir o set %s da conta?\n\n%s\n\nEsta ação não pode ser desfeita."]={en="Delete the set %s from the account?\n\n%s\n\nThis cannot be undone.",es="¿Eliminar el conjunto %s de la cuenta?\n\n%s\n\nEsta acción es irreversible."},
    ["Excluir"]={en="Delete",es="Eliminar"},
    ["Cancelar"]={en="Cancel",es="Cancelar"},
    ["Set excluído: "]={en="Deleted set: ",es="Conjunto eliminado: "},
    ["|cffff7777Excluir set|r"]={en="|cffff7777Delete set|r",es="|cffff7777Eliminar set|r"},
    ["Nenhum personagem usa este set."]={en="No characters use this set.",es="Ningún personaje usa este conjunto."},
    ["Será removido de "]={en="This will remove it from ",es="Se quitará de "},
    [" e mais "]={en=" and ",es=" y otros "},
    ["Comprar considera todos os sets ativos."]={en="Buy includes all active sets.",es="Comprar incluye todos los conjuntos activos."},
    ["Desfazer"]={en="Undo",es="Deshacer"},
    ["Salvar"]={en="Save",es="Guardar"},
    ["Preencha metas e reservas de 0 a 9999."]={en="Enter targets and reserves from 0 to 9999.",es="Introduce metas y reservas de 0 a 9999."},
    ["Set salvo: "]={en="Saved set: ",es="Conjunto guardado: "},
    ["NOVOS PERSONAGENS"]={en="NEW CHARACTERS",es="PERSONAJES NUEVOS"},
    ["Cada personagem pode usar qualquer combinação de sets.\nDesmarque todos para suspender as compras."]={en="Each character can use any combination of sets.\nUncheck all sets to pause shopping.",es="Cada personaje puede combinar conjuntos.\nDesmárcalos todos para suspender las compras."},
    ["Personagem"]={en="Character",es="Personaje"},
    ["Sets ativos"]={en="Active sets",es="Conjuntos activos"},
    ["Atribuições"]={en="Assignments",es="Asignaciones"},
    ["Sets ("]={en="Sets (",es="Conjuntos ("},
    ["Salvo • "]={en="Saved • ",es="Guardado • "},
    ["  |cffffd463(você)|r"]={en="  |cffffd463(you)|r",es="  |cffffd463(tú)|r"},
    ["Reino desconhecido"]={en="Unknown realm",es="Reino desconocido"},
    ["Alterações salvas automaticamente. O Auctionator acompanha o personagem conectado."]={en="Changes saved automatically. Auctionator follows the current character.",es="Los cambios se guardan automáticamente. Auctionator usa el personaje conectado."},
    ["Sets"]={en="Sets",es="Conjuntos"},
    ["Abra o painel fora de combate."]={en="Open the panel outside combat.",es="Abre el panel fuera de combate."},
    ["Ícone oculto. Use /mstock minimap para mostrar."]={en="Icon hidden. Use /mstock minimap to show it.",es="Icono oculto. Usa /mstock minimap para mostrarlo."},
    ["Ícone visível."]={en="Icon shown.",es="Icono visible."},
    ["Use /mstock set ItemID meta reserva (0–9999). IDs em /mstock status."]={en="Use /mstock set ItemID target reserve (0–9999). IDs in /mstock status.",es="Usa /mstock set ItemID meta reserva (0–9999). IDs en /mstock status."},
    ["Item em vários sets. Edite o set desejado em /mstock."]={en="Item in multiple sets. Edit the desired set in /mstock.",es="Objeto en varios conjuntos. Edita el conjunto deseado en /mstock."},
    ["%d %s • %d + %d + %d / %d + %d • comprar %d"]={en="%d %s • %d + %d + %d / %d + %d • buy %d",es="%d %s • %d + %d + %d / %d + %d • comprar %d"},
    ["/mstock • /mstock status • /mstock sync • /mstock set ItemID meta reserva"]={en="/mstock • /mstock status • /mstock sync • /mstock set ItemID target reserve",es="/mstock • /mstock status • /mstock sync • /mstock set ItemID meta reserva"},
    ["Configurações"]={en="Settings",es="Configuración"},
    ["Idioma da interface"]={en="Interface language",es="Idioma de la interfaz"},
    ["Automático (WoW)"]={en="Automatic (WoW)",es="Automático (WoW)"},
    ["Idioma em uso: "]={en="Current language: ",es="Idioma actual: "},
    ["A escolha vale para todos os personagens. Os nomes dos itens e dos sets não mudam."]={en="Applies to all characters. Item and set names stay the same.",es="Se aplica a todos los personajes. Los nombres de objetos y conjuntos se mantienen."},
}
local function language()
    local code=db and db.language
    if code=="pt" or code=="en" or code=="es" then return code end
    local client=GetLocale():sub(1,2)
    return (client=="es" or client=="pt") and client or "en"
end
local function T(key)
    local row=translations[key]
    return row and row[language()] or key
end
local function say(message)
    print("|cff8cdffeMidnightStock|r " .. message)
end

local targets, reserves
local function membership(ch)
    if not ch.assigned then
        ch.assigned={[db.defaultSet]=true}
        if ch.setID and db.sets[ch.setID] then ch.assigned[ch.setID]=true end
        ch.setID=nil
    end
    return ch.assigned
end

local function activeNames(ch)
    local names={}
    local assigned=membership(ch or character)
    if assigned[db.defaultSet] then names[1]="Default" end
    for id=1,db.serial do
        if id~=db.defaultSet and assigned[id] and db.sets[id] then
            names[#names+1]=db.sets[id].name
        end
    end
    return #names>0 and table.concat(names," + ") or T("Nenhum")
end

local function identify(guid,ch)
    local saved=CharacterInfoDB and CharacterInfoDB.characters and CharacterInfoDB.characters[guid]
    if saved then
        ch.name,ch.realm,ch.class=saved.name or ch.name,saved.realm or ch.realm,saved.classFile or ch.class
    end
    if guid==UnitGUID("player") then
        if UnitName then ch.name=UnitName("player") end
        if GetRealmName then ch.realm=GetRealmName() end
        if UnitClass then ch.class=select(2,UnitClass("player")) end
    elseif not ch.name and GetPlayerInfoByGUID then
        local _,class,_,_,_,name,realm=GetPlayerInfoByGUID(guid)
        if name then
            ch.name,ch.class=name,class
            ch.realm=realm and realm~="" and realm or GetRealmName()
        end
    end
end

local function rebuild()
    local assigned=membership(character)
    items,targets,reserves={},{},{}
    local function include(set)
        for _,item in ipairs(set.items) do
            local key=item[1]
            if targets[key]==nil then items[#items+1]=item end
            targets[key]=math.max(targets[key] or 0,set.targets[key] or item[3])
            reserves[key]=math.max(reserves[key] or 0,set.reserves[key] or item[4])
        end
    end
    for id=1,db.serial do
        if assigned[id] and db.sets[id] then include(db.sets[id]) end
    end
end

local function newSet(name, source, amounts, stock)
    db.serial = db.serial + 1
    local set = {name=name, items={}, targets={}, reserves={}}
    for i,item in ipairs(source) do
        set.items[i] = item
        set.targets[item[1]] = amounts[item[1]] or item[3]
        set.reserves[item[1]] = stock and stock[item[1]] or item[4]
    end
    db.sets[db.serial] = set
    return db.serial
end

local function migrateSets()
    if db.layered then return end
    local old=db.defaultSet
    local base
    for index,set in pairs(db.sets) do
        set.reserves={}
        for _,item in ipairs(set.items) do
            set.reserves[item[1]]=db.reserves[item[1]] or item[4]
        end
        if set.name:lower()=="default" then set.name="Default #" .. index end
        if set.name=="Raid" and #set.items==#defaults then
            local match=true
            for i,d in ipairs(defaults) do
                if set.items[i][1]~=d[1] or set.targets[d[1]]~=d[3] or set.reserves[d[1]]~=d[4] then match=false end
            end
            if match then base=index end
        end
    end
    db.defaultSet=base or newSet("Default",defaults,{})
    db.sets[db.defaultSet].name="Default"
    for _,ch in pairs(db.characters) do
        ch.setID=ch.setID or old
        if ch.setID==db.defaultSet then ch.setID=nil end
    end
    db.layered=true
end

local function initialize()
    local guid = UnitGUID("player")
    if not guid then return false end
    MidnightStockDB = MidnightStockDB or {}
    db = MidnightStockDB
    status=T("Aguardando inventário.")
    db.characters = db.characters or {}
    db.warbank = db.warbank or {}
    db.reserves = db.reserves or {}
    if not db.sets then
        db.sets, db.serial = {}, 0
        db.defaultSet = newSet("Raid", defaults, {})
    end
    migrateSets()
    db.characters[guid] = db.characters[guid] or {bank = {}}
    character = db.characters[guid]
    if not character.migrated then
        local legacy = character.targets or {}
        local custom = character.items ~= nil
        for _,item in ipairs(defaults) do
            if legacy[item[1]] and legacy[item[1]] ~= item[3] then custom=true end
        end
        if custom then
            local name = UnitName and UnitName("player") or guid
            character.setID = newSet(name .. " #" .. (db.serial+1),character.items or defaults,legacy,db.reserves)
        end
        character.items, character.targets, character.migrated = nil,nil,true
    end
    identify(guid,character)
    rebuild()
    return true
end

local function locked(kind)
    return C_Bank and C_Bank.FetchBankLockedReason and Enum and Enum.BankType
        and Enum.BankType[kind] and C_Bank.FetchBankLockedReason(Enum.BankType[kind]) ~= nil
end

-- GetItemCount returns cumulative totals. Subtract nested sources exactly once.
-- Cache only bank contents, never bags. Closed banks may return bag counts only.
local function measure()
    local personalLocked = bankOpen and locked("Character")
    local warLocked = bankOpen and locked("Account")
    local result, provisional = {}, false
    for _, item in ipairs(items) do
        local id = item[1]
        local bag = C_Item.GetItemCount(id, false, false, false, false)
        local own = C_Item.GetItemCount(id, true, false, true, false)
        local all = C_Item.GetItemCount(id, true, false, true, true)
        if not bag or not own or not all or own < bag or all < own then
            return nil
        end
        local bank, war = own - bag, all - own
        if not bankOpen or personalLocked then
            provisional = provisional or character.bank[id] == nil
            bank = character.bank[id] or bank
        end
        if not bankOpen or warLocked then
            provisional = provisional or db.warbank[id] == nil
            war = db.warbank[id] or war
        end
        result[id] = {
            bags = bag, bank = bank, war = war,
            buy = math.max(0, targets[id] + reserves[id] - bag - bank - war),
        }
    end
    -- Commit only after the entire snapshot passes validation.
    if bankOpen then
        for id, values in pairs(result) do
            if not personalLocked then character.bank[id] = values.bank end
            if not warLocked then db.warbank[id] = values.war end
        end
    end
    return result, provisional or personalLocked or warLocked
end

local function readList(api, name)
    local ok, list = pcall(api.GetShoppingListItems, ADDON, name)
    if ok then return list end
    -- Auctionator v1 raises an error for a missing list. Other errors must
    -- never be mistaken for permission to replace an existing list.
    if not tostring(list):find("List does not exist", 1, true) then error(list) end
end

local function same(a, b)
    if not a or #a ~= #b then return false end
    local seen = {}
    for _, term in ipairs(a) do seen[term] = (seen[term] or 0) + 1 end
    for _, term in ipairs(b) do
        if not seen[term] or seen[term] == 0 then return false end
        seen[term] = seen[term] - 1
    end
    return true
end

local function publish(api, force)
    local wanted = {}
    for _, item in ipairs(items) do
        local id = item[1]
        if counts[id].buy > 0 then
            local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or item[2]
            wanted[#wanted+1] = api.ConvertToSearchString(ADDON, {
                searchString = name, isExact = true, categoryKey = "",
                tier = item[5], quantity = counts[id].buy,
            })
        end
    end
    local name = db.listName or ADDON
    local previous = readList(api, name)
    if not db.listName then
        local suffix = 1
        while previous do
            suffix = suffix + 1
            name = ADDON .. " " .. suffix
            previous = readList(api, name)
        end
    end
    if not same(previous, wanted) then
        -- CreateShoppingList triggers ListImportFinished, which can start a
        -- search. Do not interrupt a purchase or change the current AH tab.
        if ahOpen and not force then
            return T("Lista pendente. Feche a AH ou use /mstock sync.")
        end
        api.CreateShoppingList(ADDON, name, wanted)
        db.listName = name
    end
    return name .. " • " .. #wanted .. T(" itens a comprar")
end

local function redraw()
    if not panel or not panel:IsShown() then return end
    panel.footer:SetText(status)
    for id, row in pairs(panel.rows) do
        local c = counts[id]
        for _, key in ipairs({"bags", "bank", "war", "buy"}) do
            row[key]:SetText(c and tostring(c[key]) or "—")
        end
    end
end

local function sync(force)
    if InCombatLockdown() then
        pending = true
        status = T("Aguardando o fim do combate.")
    elseif not character and not initialize() then
        status = T("Aguardando personagem.")
    else
        pending = false
        local ok, current, provisional = pcall(measure)
        local api = Auctionator and Auctionator.API and Auctionator.API.v1
        if not ok or not current then
            status = T("Inventário indisponível. Lista anterior preservada.")
        else
            counts = current
            if api and api.CreateShoppingList and api.GetShoppingListItems and api.ConvertToSearchString then
                local success, result = pcall(publish, api, force)
                status = success and result or T("Falha no Auctionator. Use /mstock sync.")
                if force and not success then say(tostring(result)) end
            else
                status = T("Ative o Auctionator para publicar a lista.")
            end
            if provisional then status = status .. T(" • Abra o banco para confirmar.") end
        end
    end
    redraw()
end

local function queue()
    generation = generation + 1
    local token = generation
    C_Timer.After(0.45, function()
        if token == generation then sync(false) end
    end)
end

local iconPath = [[Interface\AddOns\MidnightStock\Icon.tga]]
local launcher, iconLib
local function setupMinimap()
    if launcher then return end
    db.minimap = db.minimap or {minimapPos=215}
    local config=db.minimap
    local function click(_,button)
        if button=="RightButton" then
            sync(false)
            say(status)
        else
            SlashCmdList.MIDNIGHTSTOCK("")
        end
    end
    local function tooltip(t)
        t:AddLine("MidnightStock",.5,.88,1)
        t:AddLine(T("Ativos: ") .. activeNames(),1,.84,.4)
        t:AddLine(status,1,1,1)
        t:AddLine(T("Clique esquerdo: abrir ou fechar"),.8,.8,.8)
        t:AddLine(T("Clique direito: recalcular"),.8,.8,.8)
        t:AddLine(T("Arraste para reposicionar"),.8,.8,.8)
    end
    if C_AddOns and C_AddOns.LoadAddOn and not (LibStub and LibStub("LibDBIcon-1.0",true)) then
        pcall(C_AddOns.LoadAddOn,"LibDBIcon-1.0")
    end
    iconLib=LibStub and LibStub("LibDBIcon-1.0",true)
    local broker=LibStub and LibStub("LibDataBroker-1.1",true)
    if iconLib and broker then
        launcher=broker:NewDataObject(ADDON,{
            type="launcher",label=ADDON,icon=iconPath,OnClick=click,OnTooltipShow=tooltip,
        })
        iconLib:Register(ADDON,launcher,config)
        return
    end
    -- Keep the button usable in a standalone installation.
    iconLib=nil
    local b=CreateFrame("Button","MidnightStockMinimapButton",Minimap)
    launcher=b
    b:SetSize(30,30)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(Minimap:GetFrameLevel()+8)
    b:SetNormalTexture(iconPath)
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:RegisterForDrag("LeftButton")
    local function position()
        local a=math.rad(config.minimapPos or 215)
        b:ClearAllPoints()
        b:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*Minimap:GetWidth()/2,math.sin(a)*Minimap:GetHeight()/2)
    end
    b:SetScript("OnDragStart",function()
        b:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            local scale=Minimap:GetEffectiveScale()
            config.minimapPos=math.deg(math.atan2(y/scale-cy,x/scale-cx))
            position()
        end)
    end)
    b:SetScript("OnDragStop",function() b:SetScript("OnUpdate",nil) end)
    b:SetScript("OnClick",click)
    b:SetScript("OnEnter",function()
        GameTooltip:SetOwner(b,"ANCHOR_LEFT")
        tooltip(GameTooltip)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    position()
    b:SetShown(not config.hide)
end

local events = CreateFrame("Frame")
for _, event in ipairs({
    "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "BAG_UPDATE_DELAYED",
    "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED",
    "PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED", "BANK_TABS_CHANGED",
    "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED",
}) do events:RegisterEvent(event) end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        if initialize() and Minimap then setupMinimap() end
    elseif event == "PLAYER_REGEN_ENABLED" and not pending then return
    elseif event == "BANKFRAME_OPENED" then bankOpen = true
    elseif event == "BANKFRAME_CLOSED" then bankOpen = false
    elseif event == "AUCTION_HOUSE_SHOW" then ahOpen = true
    elseif event == "AUCTION_HOUSE_CLOSED" then ahOpen = false end
    -- A quick withdrawal followed by closing the bank can beat the timer.
    -- Snapshot settled bags while bank data is still available.
    if bankOpen and character and event == "BAG_UPDATE_DELAYED" and not InCombatLockdown() then
        pcall(measure)
    end
    queue()
end)

local function valid(n)
    return n and n >= 0 and n <= 9999 and n == math.floor(n)
end

local skin
if EllesmereUI and EllesmereUI.RegisterSkin then
    EllesmereUI.RegisterSkin(ADDON,function(S) skin=S end)
end

local function makePanel()
    local f = CreateFrame("Frame", "MidnightStockWindow", UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(900, 642)
    f:SetScale(db.scale or 1)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    table.insert(UISpecialFrames, f:GetName())
    local S=skin
    if S then
        S.Shell(f,{bottomBar=55})
        if f.Inset then S.Inset(f.Inset) end
        if f.CloseButton then S.CloseButton(f.CloseButton) end
    end
    local bound={}
    local function bind(widget,key)
        if translations[key] then bound[widget]=key end
        widget:SetText(T(key))
    end
    local function label(parent, text, x, y, width, font, align)
        local l = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
        l:SetPoint("TOPLEFT", x, y)
        l:SetWidth(width)
        l:SetJustifyH(align or "LEFT")
        bind(l,text)
        if S then S.Font(l,.91,.93,.96) end
        return l
    end
    local function tabButton(text,x,w,fn)
        -- Draw only text and an underline, independent of button skins.
        local b=CreateFrame("Frame",nil,f)
        b:EnableMouse(true)
        b:SetPoint("TOPLEFT",x,-30)
        b:SetSize(w,26)
        local caption=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        caption:SetPoint("CENTER")
        bind(caption,text)
        if S then S.Font(caption) end
        local bar=b:CreateTexture(nil,"ARTWORK")
        bar:SetPoint("BOTTOMLEFT")
        bar:SetPoint("BOTTOMRIGHT")
        bar:SetHeight(2)
        local selected,hover=false,false
        local function draw()
            local v=(selected or hover) and 1 or .7
            caption:SetTextColor(v,v,v)
            bar:SetShown(selected)
        end
        function b:Select(on) selected=on draw() end
        function b:Tint(r,g,blue) bar:SetColorTexture(r,g,blue,1) end
        b:SetScript("OnEnter",function() hover=true draw() end)
        b:SetScript("OnLeave",function() hover=false draw() end)
        b:SetScript("OnMouseUp",function(self,key)
            if key=="LeftButton" and self:IsMouseOver() and not selected then fn() end
        end)
        return b
    end
    local function button(parent, text, x, y, w, fn)
        local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT", x, y)
        b:SetSize(w, 26)
        bind(b,text)
        b:SetScript("OnClick", fn)
        if S then
            S.Button(b)
            S.StateButtonLabel(b)
            if b:GetFontString() then S.Font(b:GetFontString()) end
        end
        return b
    end
    local function edit(parent, x, y, w, numeric)
        local e = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
        e:SetSize(w, 26)
        e:SetPoint("TOPLEFT", x, y)
        e:SetAutoFocus(false)
        if numeric then e:SetNumeric(true) e:SetMaxLetters(4) end
        e:SetScript("OnEscapePressed", e.ClearFocus)
        e:SetScript("OnEnterPressed", e.ClearFocus)
        if S then S.EditBox(e,{padInput=true}) end
        return e
    end
    label(f, "MidnightStock", 14, -5, 220, "GameFontNormal")
    local page=CreateFrame("Frame",nil,f)
    page:SetPoint("TOPLEFT",0,-37)
    page:SetPoint("BOTTOMRIGHT")
    local heading=label(page, UnitName("player") .. "   /   "..T("Consumíveis"), 20, -38, 400, "GameFontNormalLarge")
    local banner=label(page, "", 310, -39, 563, "GameFontNormal", "RIGHT")
    banner:SetTextColor(.45,1,.55)
    banner:SetWordWrap(false)
    local editing
    local input = edit(page, 26, -115, 270)
    label(page, "Item ID, link ou arraste da bolsa", 26, -145, 340, "GameFontHighlightSmall")
    local message = label(page, "", 430, -122, 446, "GameFontNormal")
    f.footer = label(page, "", 20, -527, 858, "GameFontNormal")
    local cols = {0, 330, 398, 466, 540, 608, 680}
    for i, title in ipairs({"Item", "Bolsas", "Banco", "Warband", "Meta", "Reserva", "Comprar"}) do
        label(page, title, 20+cols[i], -172, i==1 and 320 or 68, "GameFontNormal", i==1 and "LEFT" or "CENTER")
    end
    local scroll = CreateFrame("ScrollFrame", nil, page, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -194)
    scroll:SetSize(830, 320)
    local body = CreateFrame("Frame", nil, scroll)
    body:SetSize(830, 320)
    scroll:SetScrollChild(body)
    if S and scroll.ScrollBar then S.ScrollBar(scroll.ScrollBar) end
    local empty=label(body,"",15,-117,800,"GameFontNormalLarge","CENTER")
    local pool, order, request = {}, {}, 0
    local function layout()
        if #order==0 then
            empty:SetText(T("Editando ") .. editing.name .. T("\n\nSet vazio. Adicione um item por ID, link ou arraste da bolsa."))
            empty:Show()
        else
            empty:Hide()
        end
        for i, row in ipairs(order) do
            row.frame:ClearAllPoints()
            row.frame:SetPoint("TOPLEFT", 0, -(i-1)*32)
            if S then row.bg:SetColorTexture(1,1,1,i%2==1 and .065 or .018)
            else row.bg:SetColorTexture(.16,.35,.48, i%2==1 and .29 or .12) end
        end
        body:SetHeight(math.max(320,#order*32))
        scroll:SetVerticalScroll(math.min(scroll:GetVerticalScroll(), math.max(0,#order*32-320)))
    end
    local function dirty()
        f.changed=true
        message:SetText(T("Alterações pendentes. Clique em Salvar."))
    end
    local function createRow()
        local r = CreateFrame("Frame", nil, body)
        r:SetSize(830,32)
        local row = {frame=r, bg=r:CreateTexture(nil,"BACKGROUND")}
        row.bg:SetAllPoints()
        local icon = CreateFrame("Button", nil, r)
        icon:SetPoint("LEFT",4,0)
        icon:SetSize(26,26)
        icon:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetItemByID(row.item[1])
            local id=row.item[1]
            GameTooltip:AddLine("Item ID " .. id)
            if targets[id] then
                GameTooltip:AddLine(T("Meta ativa: ") .. targets[id] .. T("   Reserva: ") .. reserves[id])
            else
                GameTooltip:AddLine(T("Fora da lista ativa"))
            end
            GameTooltip:Show()
        end)
        icon:SetScript("OnLeave",function() GameTooltip:Hide() end)
        row.icon = icon
        row.name = label(r,"",36,-9,294)
        row.name:SetWordWrap(false)
        row.target = edit(r,cols[5]+12,-3,48,true)
        row.reserve = edit(r,cols[6]+12,-3,48,true)
        for _, field in ipairs({row.target,row.reserve}) do
            field:SetScript("OnTextChanged",function(_,user) if user then dirty() end end)
        end
        for key,index in pairs({bags=2,bank=3,war=4,buy=7}) do
            row[key] = label(r,"—",cols[index],-9,68,nil,"CENTER")
        end
        row.buy:SetTextColor(.45,1,.55)
        button(r,"Remover",750,-3,78,function()
            f.rows[row.item[1]]=nil
            for i,v in ipairs(order) do
                if row==v then table.remove(order,i) break end
            end
            r:Hide()
            layout()
            dirty()
        end)
        pool[#pool+1]=row
        return row
    end
    local function append(item,target,reserve)
        local id = item[1]
        local row
        for _,v in ipairs(pool) do if not v.frame:IsShown() then row=v break end end
        row = row or createRow()
        row.item=item
        row.name:SetText((item[5] and "|cffffcd55R"..item[5].."|r  " or "")..item[2])
        row.icon:SetNormalTexture(C_Item.GetItemIconByID(id) or 134400)
        if S then S.SquareIcon(row.icon:GetNormalTexture(),row.icon) end
        row.target:SetText(tostring(target))
        row.reserve:SetText(tostring(reserve))
        for _,key in ipairs({"bags","bank","war","buy"}) do row[key]:SetText("—") end
        row.frame:Show()
        f.rows[id]=row
        order[#order+1]=row
    end
    local function reset(list, standard)
        f.changed=false
        request=request+1
        for _,row in ipairs(order) do row.frame:Hide() end
        order,f.rows={},{}
        for _,item in ipairs(list) do
            local id=item[1]
            append(item, standard and item[3] or editing.targets[id], standard and item[4] or editing.reserves[id])
        end
        input:SetText("")
        message:SetText("")
        layout()
        scroll:SetVerticalScroll(0)
        redraw()
    end
    local picker, defaultButton, deleteButton, restoreButton
    local nameBox = edit(page, 322, -63, 153)
    nameBox:SetMaxLetters(24)
    label(page,"Nome do novo set",322,-91,155,"GameFontHighlightSmall")
    local function refreshSet()
        f.editing=editing
        deleteButton:SetEnabled(editing~=db.sets[db.defaultSet])
        local isDefault=editing==db.sets[db.defaultSet]
        restoreButton:SetShown(isDefault)
        message:SetWidth(isDefault and 272 or 446)
        banner:SetText(T("Ativos: ") .. activeNames())
        picker:SetText(T("Editar: ") .. editing.name .. "  v")
        for id,set in pairs(db.sets) do
            if set==editing then
                defaultButton:SetText(character.assigned[id] and T("Desativar") or T("Ativar"))
            end
        end
        nameBox:SetText("")
        reset(editing.items,false)
    end
    function f:load()
        editing=db.sets[character.lastEdited]
        if not editing then
            editing=db.sets[db.defaultSet]
            for id=1,db.serial do
                if character.assigned[id] and id~=db.defaultSet and db.sets[id] then editing=db.sets[id] break end
            end
        end
        refreshSet()
        self.showSets()
    end
    local function switch(id)
        character.lastEdited=id
        editing=db.sets[id]
        refreshSet()
    end
    local function canSwitch()
        if f.changed then
            message:SetText(T("Salve ou desfaça as alterações antes de mudar de set."))
            return false
        end
        return true
    end
    picker = button(page,"",20,-63,280,function(self)
        if not canSwitch() then return end
        MenuUtil.CreateContextMenu(self,function(_,root)
            for i=1,db.serial do
                local id=i
                local set=db.sets[id]
                if set then
                    local suffix=(character.assigned[id]) and T("  (ativo)") or ""
                    root:CreateRadio(set.name .. suffix,function() return editing==set end,
                        function() switch(id) end)
                end
            end
        end)
    end)
    local function nameError(reason)
        message:SetText(T("|cffff5555Erro: ") .. reason .. "|r")
        nameBox:SetFocus()
        nameBox:HighlightText()
    end
    local function create(copy)
        local name=nameBox:GetText():match("^%s*(.-)%s*$")
        if name=="" then return nameError(T("digite o nome do novo set.")) end
        if name:find("|",1,true) then return nameError(T("use um nome sem barras verticais.")) end
        for _,set in pairs(db.sets) do
            if set.name:lower()==name:lower() then return nameError(T("esse nome já existe.")) end
        end
        if not canSwitch() then return end
        nameBox:ClearFocus()
        local id=newSet(name,copy and editing.items or {},editing.targets,editing.reserves)
        switch(id)
        message:SetText(T("Editando ") .. editing.name .. T(". Clique em Ativar para usá-lo."))
        input:SetFocus()
    end
    button(page,"Criar vazio",490,-63,108,function() create(false) end)
    button(page,"Duplicar",604,-63,102,function() create(true) end)
    defaultButton=button(page,"",715,-63,162,function()
        if not canSwitch() then return end
        for id,set in pairs(db.sets) do
            if set==editing then
                if character.assigned[id] then character.assigned[id]=nil else character.assigned[id]=true end
                rebuild()
                break
            end
        end
        refreshSet()
        sync(false)
        message:SetText(T("Ativos: ") .. activeNames())
    end)

    f:SetScript("OnHide",function() request=request+1 end)
    local function submit()
        request=request+1
        local token=request
        local text=input:GetText()
        local id=tonumber(text:match("item:(%d+)") or text:match("^%s*(%d+)%s*$"))
        if not id or id<1 or id>2147483647 or not C_Item.DoesItemExistByID(id) then
            message:SetText(T("Use um Item ID ou link válido.")) return
        end
        if f.rows[id] then message:SetText(T("Esse item já está na lista.")) return end
        message:SetText(T("Carregando item…"))
        Item:CreateFromItemID(id):ContinueOnItemLoad(function()
            if token~=request or not f:IsShown() then return end
            local name=C_Item.GetItemNameByID(id)
            if not name then message:SetText(T("Item indisponível. Tente novamente.")) return end
            local tier=C_TradeSkillUI.GetItemReagentQualityByItemInfo(id)
            local item={id,name,1,0,tier and tier>0 and tier or nil}
            for _,v in ipairs(defaults) do if v[1]==id then item=v break end end
            append(item,editing.targets[id] or item[3],editing.reserves[id] or item[4])
            layout()
            scroll:SetVerticalScroll(math.max(0,#order*32-320))
            input:SetText("")
            input:ClearFocus()
            dirty()
            redraw()
        end)
    end
    local function drop()
        local kind,id=GetCursorInfo()
        if kind=="item" and id then ClearCursor() input:SetText(tostring(id)) submit() end
    end
    input:SetScript("OnReceiveDrag",drop)
    input:SetScript("OnMouseUp",drop)
    input:SetScript("OnEnterPressed",submit)
    if ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink",function(link)
            if page:IsVisible() and input:HasFocus() and link then input:SetText(link) end
        end)
    end
    button(page,"+ Adicionar",308,-115,110,submit)
    restoreButton=button(page,"Lista padrão",715,-115,162,function()
        if editing~=db.sets[db.defaultSet] then return end
        reset(defaults,true)
        dirty()
    end)
    StaticPopupDialogs["MIDNIGHTSTOCK_DELETE_SET"]={
        text=T("Excluir o set %s da conta?\n\n%s\n\nEsta ação não pode ser desfeita."),
        button1=T("Excluir"), button2=T("Cancelar"), timeout=0, whileDead=true, hideOnEscape=true,
        OnAccept=function(_,data)
            if not data or data.id==db.defaultSet or db.sets[data.id]~=data.set then return end
            if editing~=data.set or not page:IsVisible() or not canSwitch() then return end
            for _,ch in pairs(db.characters) do
                membership(ch)[data.id]=nil
                if ch.lastEdited==data.id then ch.lastEdited=nil end
            end
            db.sets[data.id]=nil
            rebuild()
            f:load()
            sync(false)
            message:SetText(T("Set excluído: ") .. data.set.name)
        end,
    }
    deleteButton=button(page,"|cffff7777Excluir set|r",20,-560,128,function()
        if editing==db.sets[db.defaultSet] or not canSwitch() then return end
        local id
        for key,set in pairs(db.sets) do if set==editing then id=key break end end
        if not id then return end
        local names={}
        for guid,ch in pairs(db.characters) do
            if membership(ch)[id] then
                identify(guid,ch)
                names[#names+1]=(ch.name or guid)..(ch.realm and " - "..ch.realm or "")
            end
        end
        table.sort(names)
        local info=T("Nenhum personagem usa este set.")
        if #names>0 then
            local limit=math.min(8,#names)
            info=T("Será removido de ")..table.concat(names,", ",1,limit)
            if #names>limit then info=info..T(" e mais ")..(#names-limit) end
        end
        StaticPopup_Show("MIDNIGHTSTOCK_DELETE_SET",editing.name,info,{id=id,set=editing})
    end)
    label(page,"Comprar considera todos os sets ativos.",162,-567,450,"GameFontHighlightSmall")
    button(page,"Desfazer",635,-560,104,function() refreshSet() end)
    button(page,"Salvar",747,-560,130,function()
        local list={}
        for _,row in ipairs(order) do
            if not valid(tonumber(row.target:GetText())) or not valid(tonumber(row.reserve:GetText())) then
                message:SetText(T("Preencha metas e reservas de 0 a 9999.")) return
            end
            list[#list+1]=row.item
        end
        request=request+1
        for _,row in ipairs(order) do
            local id=row.item[1]
            editing.targets[id]=tonumber(row.target:GetText())
            editing.reserves[id]=tonumber(row.reserve:GetText())
        end
        editing.items=list
        rebuild()
        f.changed=false
        sync(false)
        message:SetText(T("Set salvo: ") .. editing.name .. ".")
    end)
    local assignments=CreateFrame("Frame",nil,f)
    assignments:SetAllPoints(page)
    assignments:Hide()
    local settings=CreateFrame("Frame",nil,f)
    settings:SetAllPoints(page)
    settings:Hide()
    local setsTab,assignTab,settingsTab
    local function selectTab(selected)
        page:SetShown(selected==setsTab)
        assignments:SetShown(selected==assignTab)
        settings:SetShown(selected==settingsTab)
        for _,tab in ipairs({setsTab,assignTab,settingsTab}) do
            tab:Select(tab==selected)
        end
    end
    local function section(title,y)
        local titleText=label(settings,title,22,y,840,"GameFontNormalSmall")
        titleText:SetTextColor(.58,.58,.6)
    end
    local function settingRow(title,x,y,shade,width)
        local line=CreateFrame("Frame",nil,settings)
        line:SetPoint("TOPLEFT",x,y)
        line:SetSize(428,48)
        local bg=line:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(.02,.02,.025,shade)
        local edge=line:CreateTexture(nil,"BORDER")
        edge:SetPoint("RIGHT")
        edge:SetSize(1,48)
        edge:SetColorTexture(1,1,1,.12)
        local text=label(line,title,16,-17,width or 194,"GameFontNormal")
        text:SetTextColor(.96,.96,.96)
        text:ClearAllPoints()
        text:SetPoint("LEFT",16,0)
        return line
    end
    local function circle(parent,size,layer)
        local t=parent:CreateTexture(nil,layer)
        t:SetSize(size,size)
        t:SetColorTexture(1,1,1,1)
        local mask=parent:CreateMaskTexture()
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(t)
        t:AddMaskTexture(mask)
        return t
    end
    section("EXIBIÇÃO",-36)
    local colors=settingRow("Cor de destaque",22,-56,.25)
    local languageRow=settingRow("Idioma da interface",450,-56,.25)
    local scaling=settingRow("Escala da janela",22,-104,.43)
    local mapRow=settingRow("Mostrar botão do minimapa",450,-104,.43,335)
    local current=label(settings,"",24,-168,850,"GameFontHighlightSmall")
    current:SetTextColor(.72,.73,.75)
    label(settings,"A escolha vale para todos os personagens. Os nomes dos itens e dos sets não mudam.",24,-566,850,"GameFontHighlightSmall"):SetTextColor(.68,.68,.71)
    local swatches={}
    local function accent()
        if db.accent=="purple" then return .65,.38,.87 end
        if db.accent=="teal" or not S then return .04,.81,.64 end
        return S.GetAccentColor()
    end
    local slider=CreateFrame("Slider",nil,scaling)
    slider:SetOrientation("HORIZONTAL")
    slider:SetSize(146,22)
    slider:SetPoint("RIGHT",-77,0)
    slider:SetMinMaxValues(70,130)
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    local track=slider:CreateTexture(nil,"BACKGROUND")
    track:SetPoint("CENTER")
    track:SetSize(146,4)
    track:SetColorTexture(1,1,1,.21)
    local fill=slider:CreateTexture(nil,"ARTWORK")
    fill:SetPoint("LEFT",track,"LEFT")
    fill:SetHeight(4)
    local thumb=circle(slider,14,"OVERLAY")
    slider:SetThumbTexture(thumb)
    local value=button(scaling,"",361,-11,51,function()
        slider:SetValue(100)
        db.scale=1
        f:SetScale(1)
    end)
    value:SetHeight(26)
    value:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:AddLine(T("Restaurar escala"))
        GameTooltip:Show()
    end)
    value:SetScript("OnLeave",function() GameTooltip:Hide() end)
    local function previewScale(_,v)
        value:SetText(("%.2f"):format(v/100))
        fill:SetWidth(math.max(.01,7+132*(v-70)/60))
    end
    slider:SetScript("OnValueChanged",previewScale)
    slider:SetScript("OnMouseUp",function(self)
        db.scale=math.floor(self:GetValue()+.5)/100
        f:SetScale(db.scale)
    end)
    slider:SetValue((db.scale or 1)*100)
    previewScale(slider,(db.scale or 1)*100)
    local toggle=CreateFrame("Button",nil,mapRow)
    toggle:SetSize(40,21)
    toggle:SetPoint("RIGHT",-16,0)
    local rail=toggle:CreateTexture(nil,"BACKGROUND")
    rail:SetSize(19,21)
    rail:SetPoint("CENTER")
    local left,right=circle(toggle,21,"BACKGROUND"),circle(toggle,21,"BACKGROUND")
    left:SetPoint("LEFT")
    right:SetPoint("RIGHT")
    local knob=circle(toggle,15,"OVERLAY")
    local function updateToggle()
        local on=not (db.minimap and db.minimap.hide)
        local r,g,b=accent()
        if not on then r,g,b=.23,.23,.24 end
        for _,part in ipairs({rail,left,right}) do part:SetVertexColor(r,g,b) end
        knob:ClearAllPoints()
        knob:SetPoint(on and "RIGHT" or "LEFT",on and -3 or 3,0)
        local brightness=on and 1 or .6
        knob:SetVertexColor(brightness,brightness,brightness)
    end
    f.updateToggle=updateToggle
    toggle:SetScript("OnClick",function() SlashCmdList.MIDNIGHTSTOCK("minimap") end)
    local card
    local function paint()
        if card then
            local r,g,b=accent()
            card:SetColorTexture(r,g,b,.12)
        end
        local r,g,b=accent()
        thumb:SetVertexColor(r,g,b)
        if setsTab then
            for _,tab in ipairs({setsTab,assignTab,settingsTab}) do tab:Tint(r,g,b) end
        end
        fill:SetColorTexture(r,g,b,1)
        banner:SetTextColor(r,g,b)
        f.footer:SetTextColor(r,g,b)
        for key,swatch in pairs(swatches) do
            local selected=(db.accent or (S and "theme" or "teal"))==key
            swatch.edge:SetColorTexture(1,1,1,selected and 1 or .22)
            if key=="theme" then swatch.color:SetColorTexture(S.GetAccentColor()) end
        end
        updateToggle()
    end
    local function swatch(key,x,title,r,g,b)
        local box=CreateFrame("Button",nil,colors)
        box:SetSize(23,23)
        box:SetPoint("RIGHT",x,0)
        box.edge=box:CreateTexture(nil,"BACKGROUND")
        box.edge:SetAllPoints()
        box.color=box:CreateTexture(nil,"ARTWORK")
        box.color:SetPoint("CENTER")
        box.color:SetSize(21,21)
        box.color:SetColorTexture(r,g,b,1)
        box:SetScript("OnClick",function() db.accent=key paint() end)
        box:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:AddLine(T(title))
            GameTooltip:Show()
        end)
        box:SetScript("OnLeave",function() GameTooltip:Hide() end)
        swatches[key]=box
    end
    swatch("teal",-16,"Turquesa",.04,.81,.64)
    swatch("purple",-47,"Roxo",.65,.38,.87)
    if S then swatch("theme",-78,"EllesmereUI",S.GetAccentColor()) end
    paint()
    local names={auto="Automático (WoW)",en="English",pt="Português (Brasil)",es="Español"}
    local pickerLanguage
    local function updateLanguage()
        for widget,key in pairs(bound) do widget:SetText(T(key)) end
        heading:SetText(UnitName("player").."   /   "..T("Consumíveis"))
        pickerLanguage:SetText(T(names[db.language] or names.auto).."    v")
        current:SetText(T("Idioma em uso: ")..names[language()].."  •  WoW "..GetLocale())
        local popup=StaticPopupDialogs["MIDNIGHTSTOCK_DELETE_SET"]
        popup.text=T("Excluir o set %s da conta?\n\n%s\n\nEsta ação não pode ser desfeita.")
        popup.button1,popup.button2=T("Excluir"),T("Cancelar")
    end
    pickerLanguage=button(languageRow,"",218,-10,194,function(self)
        MenuUtil.CreateContextMenu(self,function(_,root)
            for _,key in ipairs({"auto","en","pt","es"}) do
                local code=key
                root:CreateRadio(T(names[code]),function() return (db.language or "auto")==code end,function()
                    db.language=code
                    updateLanguage()
                    refreshSet()
                    sync(false)
                end)
            end
        end)
    end)
    pickerLanguage:SetHeight(28)
    local function showSettings()
        if not canSwitch() then return end
        request=request+1
        selectTab(settingsTab)
        paint()
        updateLanguage()
    end
    card=assignments:CreateTexture(nil,"BACKGROUND")
    card:SetPoint("TOPLEFT",20,-36)
    card:SetSize(858,72)
    card:SetColorTexture(.07,.32,.37,.5)
    paint()
    if S then S.OnLooksChanged(paint) end
    label(assignments,"NOVOS PERSONAGENS",36,-47,320,"GameFontNormalSmall")
    label(assignments,"Default",36,-70,210,"GameFontNormalLarge")
    label(assignments,"Cada personagem pode usar qualquer combinação de sets.\nDesmarque todos para suspender as compras.",290,-54,575)
    label(assignments,"Personagem",30,-129,260,"GameFontNormal")
    label(assignments,"Sets ativos",308,-129,346,"GameFontNormal")
    label(assignments,"Atribuições",676,-129,160,"GameFontNormal")
    local view=CreateFrame("ScrollFrame",nil,assignments,"UIPanelScrollFrameTemplate")
    view:SetPoint("TOPLEFT",20,-153)
    view:SetSize(830,380)
    local list=CreateFrame("Frame",nil,view)
    list:SetSize(830,380)
    view:SetScrollChild(list)
    if S and view.ScrollBar then S.ScrollBar(view.ScrollBar) end
    local note=label(assignments,"",24,-554,850,"GameFontNormal")
    local rows={}
    local function updateRow(r)
        local ch=r.ch
        local names=activeNames(ch)
        r.summary:SetText(names)
        local n=0
        for id,on in pairs(membership(ch)) do if on and db.sets[id] then n=n+1 end end
        r.summary:SetTextColor(n>0 and .55 or 1,n>0 and 1 or .65,.58)
        r.pick:SetText(T("Sets (")..n..")  v")
    end
    local function buildRow(i)
        local frame=CreateFrame("Frame",nil,list)
        frame:SetPoint("TOPLEFT",0,-(i-1)*50)
        frame:SetSize(830,49)
        local bg=frame:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(.17,.35,.5,i%2==1 and .30 or .13)
        if S then bg:SetColorTexture(1,1,1,i%2==1 and .065 or .018) end
        local r={frame=frame}
        r.name=label(frame,"",10,-7,265)
        r.realm=label(frame,"",10,-26,265,"GameFontHighlightSmall")
        r.realm:SetTextColor(.68,.73,.8)
        r.summary=label(frame,"",288,-17,350)
        r.summary:SetWordWrap(false)
        frame:EnableMouse(true)
        frame:SetScript("OnEnter",function()
            GameTooltip:SetOwner(frame,"ANCHOR_RIGHT")
            GameTooltip:AddLine(activeNames(r.ch),1,1,1,true)
            GameTooltip:Show()
        end)
        frame:SetScript("OnLeave",function() GameTooltip:Hide() end)
        r.pick=button(frame,"",650,-11,168,function(self)
            local ch=r.ch
            local assigned=membership(ch)
            MenuUtil.CreateContextMenu(self,function(_,root)
                local function choice(id)
                    root:CreateCheckbox(db.sets[id].name,function() return assigned[id]==true end,function()
                        if assigned[id] then assigned[id]=nil else assigned[id]=true end
                        updateRow(r)
                        if ch==character then
                            rebuild()
                            refreshSet()
                            sync(false)
                        end
                        note:SetText(T("Salvo • ") .. (ch.name or r.guid) .. " • " .. activeNames(ch))
                    end)
                end
                choice(db.defaultSet)
                root:CreateDivider()
                for id=1,db.serial do
                    if id~=db.defaultSet and db.sets[id] then choice(id) end
                end
            end)
        end)
        return r
    end
    local function showAssignments()
        if not canSwitch() then return end
        request=request+1
        selectTab(assignTab)
        local keys={}
        for guid,ch in pairs(db.characters) do
            identify(guid,ch)
            keys[#keys+1]=guid
        end
        table.sort(keys,function(a,b)
            local x,y=db.characters[a],db.characters[b]
            if x==character or y==character then return x==character and y~=character end
            return (x.name or a)..a < (y.name or b)..b
        end)
        for i,guid in ipairs(keys) do
            local ch=db.characters[guid]
            local r=rows[i] or buildRow(i)
            rows[i],r.guid,r.ch=r,guid,ch
            local color=ch.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[ch.class]
            r.name:SetText((ch.name or guid)..(ch==character and T("  |cffffd463(você)|r") or ""))
            r.name:SetTextColor(color and color.r or 1,color and color.g or 1,color and color.b or 1)
            r.realm:SetText(ch.realm or T("Reino desconhecido"))
            updateRow(r)
            r.frame:Show()
        end
        for i=#keys+1,#rows do rows[i].frame:Hide() end
        list:SetHeight(math.max(380,#keys*50))
        note:SetText(T("Alterações salvas automaticamente. O Auctionator acompanha o personagem conectado."))
    end
    local function showSets()
        selectTab(setsTab)
        redraw()
    end
    setsTab=tabButton("Sets",20,125,showSets)
    assignTab=tabButton("Atribuições",149,145,showAssignments)
    settingsTab=tabButton("Configurações",298,155,showSettings)
    paint()
    f.showSettings=showSettings
    label(f,"MidnightStock   /   "..UnitName("player"),465,-37,406,"GameFontNormal","RIGHT")
    f.showSets=showSets
    f.showAssignments=showAssignments
    return f
end

SLASH_MIDNIGHTSTOCK1 = "/mstock"
SLASH_MIDNIGHTSTOCK2 = "/midnightstock"
SlashCmdList.MIDNIGHTSTOCK = function(msg)
    if not character and not initialize() then return end
    local command, args = msg:lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command == "" or command=="assignments" or command=="settings" then
        if InCombatLockdown() then say(T("Abra o painel fora de combate.")) return end
        if panel and panel:IsShown() then
            if command=="settings" then panel.showSettings() elseif command=="assignments" then panel.showAssignments() else panel:Hide() end
            return
        end
        panel = panel or makePanel()
        panel:load()
        panel:Show()
        if command=="settings" then panel.showSettings() elseif command=="assignments" then panel.showAssignments() end
        sync(false)
    elseif command == "minimap" then
        if not launcher then setupMinimap() end
        local hide=not db.minimap.hide
        db.minimap.hide=hide
        if iconLib then
            if hide then iconLib:Hide(ADDON) else iconLib:Show(ADDON) end
        else
            launcher:SetShown(not hide)
        end
        if panel then panel.updateToggle() end
        say(hide and T("Ícone oculto. Use /mstock minimap para mostrar.") or T("Ícone visível."))
    elseif command == "set" then
        local id, target, reserve = args:match("^(%d+)%s+(%d+)%s+(%d+)$")
        id, target, reserve = tonumber(id), tonumber(target), tonumber(reserve)
        local tracked = false
        for _, item in ipairs(items) do if item[1] == id then tracked = true break end end
        if not tracked or not targets[id] or not valid(target) or not valid(reserve) then
            say(T("Use /mstock set ItemID meta reserva (0–9999). IDs em /mstock status."))
            return
        end
        local set
        for i=1,db.serial do
            local candidate=db.sets[i]
            if character.assigned[i] and candidate then
                for _,v in ipairs(candidate.items) do
                    if v[1]==id then
                        if set then say(T("Item em vários sets. Edite o set desejado em /mstock.")) return end
                        set=candidate
                    end
                end
            end
        end
        set.targets[id],set.reserves[id]=target,reserve
        rebuild()
        if panel and panel.editing==set and panel.rows[id] then
            panel.rows[id].target:SetText(tostring(target))
            panel.rows[id].reserve:SetText(tostring(reserve))
        end
        sync(false)
        say(status)
    elseif command == "status" or command == "sync" then
        sync(command == "sync")
        say(status)
        if command == "status" then
            say(T("Ativos: ") .. activeNames())
            for _, item in ipairs(items) do
                local id = item[1]
                local c = counts[id]
                if c then
                    say((T("%d %s • %d + %d + %d / %d + %d • comprar %d")):format(
                        id, item[2], c.bags, c.bank, c.war, targets[id], reserves[id], c.buy))
                end
            end
        end
    else
        say(T("/mstock • /mstock status • /mstock sync • /mstock set ItemID meta reserva"))
    end
end
