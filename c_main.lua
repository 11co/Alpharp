screen = Vector2(guiGetScreenSize())
local inventory = { items = {},}
local vehicle = { items = {},}
local case = { items = {},}
local crafters = { }
local menu = { type = 'inventory', selected_category = 1, click = 0, selected_envoriment_category = 1 }
local details = {}

local moveItem = false
local hoverItem = false
local hoverVehicleItem = false
local hoverCaseItem = false
local hoverPlayer = false
local w, h = 150, -50
local x, y = 50, 50

local slot = {
    w = 90,
    h = 90,
    space = 7,
    right_max = 5,
    max = 50,

    current_row = 0,
    max_showing = 25,
    
    current_vehicle_row = 0,
    max_vehicle_showing = 25,
}

local categorys = {
    [1] = {'Eşyalar', 'wallet'},
    [2] = {'Çanta', 'item'},
    [3] = {'Anahtarlar' ,'key'},
    [4] = {'Silahlar', 'weapon'},
    [5] = {'Tezgah', 'craft'},
}

local information_categorys = {
    [1] = {'Envanter'},
    [2] = {'Birleştirme'},
    [3] = {'Çevre'},
}

local information_details = {
    [1] = {
        {'- Eşyanın üstüne basılı tutarak (`MOUSE1`) sürükleyebilirsiniz.'},
        {'-> Eşyaya sağ tıklayarak (`MOUSE2`) onu kullanabilir/yiyebilir/etkileşime geçebilirsiniz.'},
        {'- Ekranın sağ tarafındaki bölümden etkileşime girmek istediğiniz arayüzleri açabilirsiniz.'},
        {'-> Çöpe eşya atmak için (`DELETE`) tuşuna basmak zorundasınız. Bu işlemi yapmamızın sebebi yapacağınız hataları yarıya indirmek.'},
        {'-> Silahlara (`SHIFT`) sağ tık yaparak seriallerini kopyalayabilirsiniz.'},
        {'- Çanta boyutunuzu arttırmak için IC marketten çanta alarak (+10KG) ekleyebilirsiniz, ek olarak OOC marketten alıp (+30KG) ekleyebilirsiniz.'},
        {'-> (`CTRL`) Tuşuna basarak çoklu seçimi aktif edebilirsiniz.'},
    },
    [2] = {
        {'-> Her ürün yaptığınızda bir başarım puanı(exp) kazanırsınız.'},
        {'- Her seviye atladığınızda yeni ürünler açılır.'},
        {'- Her ürünün kendine göre özel istekleri vardır.'},
        {'- Bazı ürünler sizden çalışma masası isteyebilir.'},
        {'- Birleştirme bölümünde aşağıda çıkan 5 adet bardaki eşyaları sizden ister.'},
        {'-> Ek olarak üstünde x1 veya x2 ile belirtilen kısım sizden kaç adet istediğidir.'},
        {'-> Sağ tıklayarak birleştirmeye başlayabilirsiniz.'},
        {'- Başladıktan sonra eğer ki gerekli eşyalar tamam ise aşağıdaki bar ile birleşmenin olmasını bekleyebilirsiniz.'},
        {'- Eğer ki bir birleştirme masasına yakınsanız ve o sizin ise yaptığınız her birleştirmeden daha fazla exp alabilirsiniz.'},
        {'-> Yapacağınız eşyada sağ alt tarafında bir + var ise bu size birleştirme masasının olması gerektiğini söyler.'},
    },
    [3] = {
        {'-> Araç bölümü için 20 saatten fazla oyunda vakit geçirmeniz gerekmektedir.'},
        {'- Araç bagajını sadece anahtarı olan kişi kullanabilir.'},
        {'- Her araç anahtarı sadece 1 tanedir, arkadaşınıza verebilirsiniz. Eğer ki anahtarınız kaybolursa anahtarcıdan çıkartabilirsiniz.'},
        {'- Ev bölümü sadece farklı bir dimensionda iseniz gözükür.'},
        {'-> Ev kasasını sadece sahibi açabilir.'},
    }
}

local envoriment_category = {
    [1] = {'Birleştirme', 'envoriment'},
    [2] = {'Araç', 'vehicle'},
    [3] = {'Oyuncu', 'player'},
    [4] = {'Çöp', 'trash'},
    [5] = {'Ev Kasası', 'case'},
}

addEventHandler('onClientResourceStart', resourceRoot,
    function()
        triggerServerEvent('getPlayerItems', localPlayer, localPlayer)
    end
)

function setPlayerItems(itemsTable) 
    if _G.type(itemsTable) ~= 'table' then
        itemsTable = {}
    end

    inventory.mainItems = itemsTable
    if inventory.clickItem then
        reloadItemsTable(inventory.clickItem)
    else
        reloadItemsTable()
    end
end
addEvent('setPlayerItems', true)
addEventHandler('setPlayerItems', getRootElement(), setPlayerItems)

function openVehicleMenu(itemsTable) 
    openInventory()
    menu.selected_envoriment_category = 2
end
addEvent('openVehicleMenu', true)
addEventHandler('openVehicleMenu', getRootElement(), openVehicleMenu)

function setElementItems(itemsTable, type)
    if _G.type(itemsTable) ~= 'table' then
        itemsTable = {}
    end

    if menu.show then
        if type == 'vehicle' then 
            vehicle.mainItems = itemsTable
            vehicle.items = {}

            for index, row in ipairs(vehicle.mainItems) do

                tableIndex = false
                for index, table in ipairs(vehicle.items) do
                    if (table.itemid == row.itemid) and (table.itemvalue == row.value) then
                        tableIndex = index
                    end
                end

                if not tableIndex then
                    if row.itemid > 0 then
                        table.insert(vehicle.items, {id=tonumber(row.id), itemid=tonumber(row.itemid), itemvalue=row.value, owner=tonumber(row.owner), count=1})
                    end
                else
                    vehicle.items[tableIndex].count = vehicle.items[tableIndex].count + 1
                end

            end

        elseif type == 'case' then

            case.mainItems = itemsTable
            case.items = {}

            for index, row in ipairs(case.mainItems) do

                tableIndex = false
                for index, table in ipairs(case.items) do
                    if (table.itemid == row.itemid) and (table.itemvalue == row.value) then
                        tableIndex = index
                    end
                end

                if not tableIndex then
                    if row.itemid > 0 then
                        table.insert(case.items, {id=tonumber(row.id), itemid=tonumber(row.itemid), itemvalue=row.value, owner=tonumber(row.owner), count=1})
                    end
                else
                    case.items[tableIndex].count = case.items[tableIndex].count + 1
                end

            end
        end
    end
end
addEvent('setElementItems', true)
addEventHandler('setElementItems', getRootElement(), setElementItems)


addEvent('setHighestCraftLevel', true)
addEventHandler('setHighestCraftLevel', getRootElement(), 
    function(CRAFTERS)
        crafters = CRAFTERS
        setTimer(function()
            menu.loading = false
        end, 1000, 1)
    end
)

function getPlayerItems()
    return inventory.mainItems or {}
end

function reloadItemsTable(state)
    if _G.type(inventory.mainItems) ~= 'table' then
        inventory.mainItems = {}
    end

    if not state then
        inventory.items = {}
        for index, value in ipairs(inventory.mainItems) do
            addInventoryTable(value)
        end
    else
        inventory.items = {}
        for index, row in ipairs(inventory.mainItems) do
            if state.itemid == row.itemid and (state.itemvalue == row.value) then
                table.insert(inventory.items, {id=tonumber(row.id), itemid=tonumber(row.itemid), itemvalue=row.value, owner=tonumber(row.owner), count=1})
            end
        end
        if #inventory.items == 0 then
            inventory.clickItem = false
            reloadItemsTable()
        end 
    end
end

function addInventoryTable(row)
    tableIndex = hasInventoryTable(row)
    if not tableIndex then
        local itemData = g_items[row.itemid]
        if itemData and row.itemid > 0 and itemData.type == categorys[menu.selected_category][2] then
            table.insert(inventory.items, {id=tonumber(row.id), itemid=tonumber(row.itemid), itemvalue=row.value, owner=tonumber(row.owner), count=1})
        end
    else
        inventory.items[tableIndex].count = inventory.items[tableIndex].count + 1
    end
end

function hasInventoryTable(row)
    for index, table in ipairs(inventory.items) do
        if (table.itemid == row.itemid) and (table.itemvalue == row.value) then
            return index
        end
    end
end

bindKey('i', 'down',
	function()
		openInventory()
	end
)

local vipColors = {
    [0] = {175,136,217}, 
    [1] = {100,100,50}, 
    [2] = {100,100,100}, 
    [3] = {100,100,10}, 
    [4] = {10,100,100}, 
}

function openInventory()
    local logged = getElementData(localPlayer, 'loggedin')
    local restrain = getElementData(localPlayer, 'restrain') or 0
    
    if not (logged == 1) then return end 
    if (restrain == 1) then return end 

    if not menu.show then
        menu.show = true
        menu.type = 'inventory'
        menu.anims = {}
        menu.anims.tick = getTickCount()
        menu.anims.type = 'open'
        menu.anims.duration = 250
        showCursor(true)
        showChat(false)
        addEventHandler('onClientRender', root, renderInventory)
        triggerServerEvent('getPlayerItems', localPlayer, localPlayer)
        setElementData(localPlayer, 'toggleHuds', true)
        details.name = getPlayerName(localPlayer):gsub('_',' ')..' #'..getElementData(localPlayer, 'playerid')
        pos = Vector3(getElementPosition(localPlayer))
        details.zone = getZoneName(pos.x, pos.y, 0, false)
        details.money = formatMoney(getElementData(localPlayer, 'money'))
        details.vip = getElementData(localPlayer, 'vip') or 0
        details.dimension = getElementDimension(localPlayer) or 0
        details.interior = getElementInterior(localPlayer) or 0
        details.dbid = getElementData(localPlayer, 'dbid') or 0
        details.hoursplayed = getElementData(localPlayer, 'hoursplayed') or 0

        details.craft = {}
        details.craft.level = getElementData(localPlayer, 'craft_level') or 1
        details.craft.exp = getElementData(localPlayer, 'craft_level_exp') or 10
        details.craft.max_exp = 430

        if getElementData(localPlayer, 'adminlevel') >= 8 then
            details.craft.level = 100
        end

        if menu.selected_envoriment_category == 5 then
            if details.dimension == 0 then
                menu.selected_envoriment_category = 1
            end
        end

        local caseCounter = 0
        details.case = {}
        details.case.element = false
        if details.dimension ~= 0 then
            details.case.element = false
            for index, value in ipairs(getElementsWithinRange(pos.x, pos.y, pos.z, 5, 'object')) do
                if details.dimension == getElementDimension(value) and details.interior == getElementInterior(value) then
                    if getElementModel(value) == 2332 then
                        -- if hasItem(4, details.dimension) then
                        if (getElementData(value, 'owner') == details.dbid) or getElementData(localPlayer, 'adminlevel') >= 6 then
                            caseCounter = caseCounter + 1
                            details.case.element = value
                        end
                    end
                end
            end
        end
        if isElement(details.case.element) then 
            details.case.name = 'Kasa numarası: '..details.dimension
            triggerServerEvent('getElementItemsTrigger', localPlayer, localPlayer, details.case.element, 'case')
        end

        local carCounter = 0
        details.car = {}
        details.car.element = false
        if details.hoursplayed > 20 then
            for index, value in ipairs(getElementsWithinRange(pos.x, pos.y, pos.z, 5, 'vehicle')) do
                if details.dimension == getElementDimension(value) and details.interior == getElementInterior(value) then
                    if hasItem(3, getElementData(value, 'dbid'))  or getElementData(localPlayer, 'adminlevel') >= 6  then
                        -- if (getElementData(value, 'owner') == details.dbid) or getElementData(localPlayer, 'adminlevel') >= 6  then
                            carCounter = carCounter + 1
                            details.car.element = value
                        -- end
                    end
                end
            end
        end
        
        details.workbench = false
        for index, value in ipairs(getElementsWithinRange(pos.x, pos.y, pos.z, 5, 'object')) do
            if details.dimension == getElementDimension(value) and details.interior == getElementInterior(value) then
                if getElementModel(value) == 1957 then
                    if getElementData(value, 'owner') == details.dbid then
                        details.workbench = true
                    end
                end
            end
        end

        if isElement(details.car.element) then
            details.car.model = getElementModel(details.car.element)
            details.car.name = exports['al_description']:vehicleName(details.car.model) or getVehicleNameFromModel(details.car.model)
            details.car.name = details.car.name.. ' (id:'..getElementData(details.car.element, 'dbid')..')'
            triggerServerEvent('getElementItemsTrigger', localPlayer, localPlayer, details.car.element, 'vehicle')
        end
        inventory.clickItem = false
        playSoundEdit('sounds/inventoryuse.wav')
    else
        menu.anims.tick = getTickCount()
        menu.anims.type = 'close'
        menu.anims.duration = 100
        guiSetInputEnabled(false)
        showCursor(false)
        showChat(true)
    end
end

function renderInventory()

    local x, y = 50, 50
    local duration = ( getTickCount( ) - menu.anims.tick ) / menu.anims.duration

    if menu.anims.type == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
    elseif menu.anims.type == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
        if duration > 1.2 then
            removeEventHandler('onClientRender', root, renderInventory)
            menu.show = false
            setElementData(localPlayer, 'toggleHuds', false)
        end
    end

    local verylowAlpha = math.min(alpha, 75)
    local lowAlpha = math.min(alpha, 150)

    dxDrawRectangle(0,0,screen.x,screen.y, tocolor(0,0,0,math.min(alpha, 220)))
    -- dxDrawImage(0,0,screen.x,screen.y, 'assets/background.png', 0,0,0, tocolor(37,5,71,lowAlpha))

    if menu.type == 'information' then

        dxDrawText('Envanter > İpuçları', x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
        dxDrawText('Bu bölümden hangi kısımdan bilgi almak istiyorsanız seçip öğrenebilirsiniz.', x, y+38, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular)

        for i=1, #information_categorys do
            if isInBox(x-110+(i*110), y+70, 100, 35) then
                if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                    menu.click = getTickCount()
                    menu.selected_category = i
                end
            end
            if menu.selected_category == i then
                roundedRectangle('select_category_index', x-110+(i*110), y+70, 100, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
                roundedRectangle('select_category_index_s', x-110+(i*110), y+70, 100, 35, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],lowAlpha), 5, 'dash', 5)
            else
                roundedRectangle('category_index', x-110+(i*110), y+70, 100, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
                roundedRectangle('category_index_s', x-110+(i*110), y+70, 100, 35, tocolor(100,100,100,lowAlpha), 5, 'line')
            end
            dxDrawText(information_categorys[i][1], x-60+(i*110), y+75, x-60+(i*110), 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        end
        
        for index, value in ipairs(information_details[menu.selected_category]) do
            dxDrawText(value[1], x, y+100+(index*30), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
        end

        local x, y = screen.x-50, 50
        if isInBox(x-50, y, 50, 35) then
            dxDrawText('X', x, y, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.sansItalic, 'right')
            if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                menu.click = getTickCount()
                menu.type = 'inventory'
                menu.selected_category = 1
            end
        else
            dxDrawText('X', x, y, x, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
        end

    elseif menu.type == 'highestLevelList' then

        if menu.loading then
            dxDrawText('Veriler Yükleniyor.', x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            dxDrawText('Lütfen sabırla bekleyiniz.', x, y+38, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular)
    
            local x, y = (screen.x-150)/2, (screen.y-150)/2
            if menu.loading_circle > 360 then
                menu.loading_circle = 0
            end
            menu.loading_circle = menu.loading_circle + 1
            dxDrawImage(x,y-15,150,150, ':account/files/alphalogo.png', menu.loading_circle,0,0, tocolor(255,255,255,verylowAlpha))
            dxDrawText('Yükleniyor...', 0, 0, screen.x, screen.y+160, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'center', 'center')
        else
            dxDrawText('Beceri seviyesi sıralaması;', x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            dxDrawText('Aktif beceri seviyeniz ('..details.craft.level..') - ('..details.craft.exp..'/'..details.craft.max_exp..') exp', x, y+38, _, _, tocolor(150,150,150,alpha), 1, fonts.regular)
    

            local y = 40
            local indexCounter = 0
            for index, value in ipairs(crafters) do
                indexCounter = indexCounter + 1
                r,g,b = 100,100,100

                if index == 1 then
                    r,g,b = 255,194,14
                elseif index == 2 then
                    r,g,b = 200,144,14
                elseif index == 3 then
                    r,g,b = 150,100,14
                elseif index < 10 then
                    r,g,b = 150,150,150
                end

                dxDrawText(index..'. - '..value[1]..' ('..value[2]..' seviye) - ('..value[3]..' exp)', x, y+60+(indexCounter*30), _, _, tocolor(r,g,b,alpha), 1, fonts.regular)
            end
        end

        local x, y = screen.x-50, 50
        if isInBox(x-50, y, 50, 35) then
            dxDrawText('X', x, y, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.sansItalic, 'right')
            if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                menu.click = getTickCount()
                menu.type = 'inventory'
                menu.selected_category = 1
            end
        else
            dxDrawText('X', x, y, x, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
        end


    else

        if not inventory.clickItem then
            if getKeyState('lctrl') then
                dxDrawText('Envanter > Çoklu Seçim Aktif!', x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            elseif getKeyState('delete') then
                dxDrawText('Envanter > Hızlı Silme Aktif!', x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            else
                dxDrawText('Envanter', x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            end
        else
            dxDrawText('Envanter > '..getItemName(inventory.clickItem.itemid, inventory.clickItem.itemvalue), x, y, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
        end
        dxDrawText('İşlemlerinizi gerçekleştirebilir ek olarak da eşyalarınızı birleştirebilirsiniz.', x, y+38, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular)

        for i=1, #categorys do
            if isInBox(x-110+(i*110), y+70, 100, 35) then
                if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                    menu.click = getTickCount()
                    if not inventory.move then
                        menu.selected_category = i
                        inventory.move = false
                        slot.current_row = 0
                        inventory.clickItem = nil
                        reloadItemsTable()
                    end
                end
            end
            if menu.selected_category == i then
                roundedRectangle('select_category_index', x-110+(i*110), y+70, 100, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
                roundedRectangle('select_category_index_s', x-110+(i*110), y+70, 100, 35, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],lowAlpha), 5, 'dash', 5)
            else
                roundedRectangle('category_index', x-110+(i*110), y+70, 100, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
                roundedRectangle('category_index_s', x-110+(i*110), y+70, 100, 35, tocolor(100,100,100,lowAlpha), 5, 'line')
            end
            dxDrawText(categorys[i][1], x-60+(i*110), y+75, x-60+(i*110), 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        end
        
        roundedRectangle('weight_index', x-110+(6*110), y+70, 120, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
        roundedRectangle('weight_index_s', x-110+(6*110), y+70, 120, 35, tocolor(100,100,100,lowAlpha), 5, 'line')

        weight, maxWeight = getAllItemWeight(), getMaxWeight(localPlayer)
        dxDrawText(weight..'/'..maxWeight..'kg',  x-50+(6*110), y+75, x-50+(6*110), 35, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],lowAlpha), 1, fonts.regular, 'center')
            

        if menu.selected_category > 0 and menu.selected_category < 6 then
            local y = y + 50
            local recyle_y = y + (slot.h+slot.space)*4

            roundedRectangle('recyle_index', x, recyle_y+180, 480, 60, tocolor(35,35,35,verylowAlpha), 5, 'none')
            if isInBox(x, recyle_y+180, 480, 60) then
                roundedRectangle('recyle_index_s_index', x, recyle_y+180, 480, 60, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 5, 'dash', 10)
                dxDrawText('Kullan', x+15, recyle_y+191, _, _, tocolor(150,150,150,alpha), 1, fonts.medium)
                dxDrawText('', x+440, recyle_y+196, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
                dxDrawText('Eşyaları kullanmak için buraya sürükleyebilirsin.', x+15, recyle_y+210, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular_low)
            else
                roundedRectangle('recyle_index_s', x, recyle_y+180, 480, 60, tocolor(100,100,100,verylowAlpha), 5, 'dash', 10)
                dxDrawText('Kullan', x+15, recyle_y+191, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                dxDrawText('', x+440, recyle_y+196, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.FAL_big)
                dxDrawText('Eşyaları kullanmak için buraya sürükleyebilirsin.', x+15, recyle_y+210, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.regular_low)
            end

            
            if isInBox(x+490, recyle_y+180, 60, 60) then
                roundedRectangle('select_information_index', x+490, recyle_y+180, 60, 60, tocolor(35,35,35,alpha), 5, 'none')
                roundedRectangle('select_information_index_s', x+490, recyle_y+180, 60, 60, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 5, 'line')
                if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                    menu.click = getTickCount()
                    menu.type = 'information'
                    menu.selected_category = 1
                end
            else
                roundedRectangle('information_index', x+490, recyle_y+180, 60, 60, tocolor(35,35,35,verylowAlpha), 5, 'none')
                roundedRectangle('information_index_s', x+490, recyle_y+180, 60, 60, tocolor(100,100,100,verylowAlpha), 5, 'line')
            end

            dxDrawText('', x+506, recyle_y+196, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.FAL_big)


            counter = 0
            count = 0
            menu.allCounter = 0
            for i=1, slot.max do
                menu.allCounter = menu.allCounter + 1
                if menu.allCounter > slot.current_row and count < slot.max_showing then
                    if counter >= slot.right_max then
                        counter = 0
                        y = y + slot.h+slot.space
                    end
                    if isInBox(x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h) then
                        hoverItem = i
                        roundedRectangle('select_inventory_index_s', x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(150,150,150,verylowAlpha), 5, 'dash')
                        if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                            menu.click = getTickCount()
                            if not inventory.move then 
                                if inventory.items[i] then
                                    if inventory.items[i].count > 1 then
                                        if getKeyState('lctrl') then
                                            inventory.move = true
                                            inventory.items[hoverItem].select = true
                                            moveItem = inventory.items[hoverItem]
                                            playSoundEdit('sounds/pickup.mp3')
                                        else
                                            reloadItemsTable(inventory.items[i])
                                            inventory.clickItem = inventory.items[i]
                                            inventory.move = false
                                            playSoundEdit('sounds/bincoselect.mp3')
                                        end
                                    end
                                end
                            end
                        end
                    else
                        roundedRectangle('inventory_index', x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(35,35,35,verylowAlpha), 5, 'none')
                    end

                    if inventory.items[i] then
                        if inventory.items[i].select then
                            dxDrawImage(x+(counter*(slot.w+slot.space))+25/2, y+75+25/2, slot.w-25, slot.h-25, getImage(inventory.items[i].itemid, inventory.items[i].itemvalue), 0,0,0, tocolor(50,50,50,alpha))
                            roundedRectangle('inventory_hover', x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 5, 'dash', 5)
                        else
                            dxDrawImage(x+(counter*(slot.w+slot.space))+25/2, y+75+25/2, slot.w-25, slot.h-25, getImage(inventory.items[i].itemid, inventory.items[i].itemvalue), 0,0,0, tocolor(200,200,200,alpha))
                            if inventory.items[i].count > 1 then
                                dxDrawText('x'..inventory.items[i].count, x+(counter*(slot.w+slot.space))+5, y+77, _,_, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                            end
                        end
                    end
                
                    counter = counter + 1
                    count = count + 1            
                end
            end

            createScrollBar(x+500, y-300, 2, 440, menu.allCounter, slot.max_showing, slot.current_row, tocolor(76,76,76,alpha), tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3], alpha))
            
            
            if inventory.move then
                cursorX, cursorY = getCursorPos()
                dxDrawImage(cursorX, cursorY, slot.w-25, slot.h-25, getImage(moveItem.itemid, moveItem.itemvalue), 0,0,0, tocolor(200,200,200,alpha))
                if moveItem.count > 1 then
                    dxDrawText('x'..moveItem.count, cursorX+20, cursorY+18, _, 25, tocolor(200,200,200,alpha), 1, fonts.medium)
                end
            end
            
            if inventory.items[hoverItem] then
                cursorX, cursorY = getCursorPos()
                text = getItemName(inventory.items[hoverItem].itemid, inventory.items[hoverItem].itemvalue)
                width = dxGetTextWidth(text, 1, fonts.medium)
                roundedRectangle('inventory_tooltips'..width, cursorX+15, cursorY+15, width+10, 25, tocolor(50,50,50,alpha), 5)
                dxDrawText(text, cursorX+20, cursorY+18, _, 25, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.medium)
            end
            
            if not moveItem then
                if not isInBox(0, y-310, 530, 550) then
                    -- if moveItem then
                    --     moveItem.select = false
                    --     moveItem = nil
                    -- end
                    hoverItem = false
                    hoverPlayer = false
                    inventory.move = false
                end
            end

        end


        local x, y = screen.x-50, 50

        dxDrawText(envoriment_category[menu.selected_envoriment_category][1], x, y, x, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
        if menu.selected_envoriment_category == 1 then

            if details.workbench then
                dxDrawText('(Masa Aktif)', x, y, x-140, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.sansItalic, 'right')
            end


            dxDrawText('Nasıl çalıştığı hakkında bilgi için, ipuçları bölümüne gidin.', x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')

            -- details.craft.level = 2
            -- details.craft.exp = 45
            -- details.craft.max_exp = 430

            local x, y = screen.x-500, 60

            dxDrawRectangle(x, y+150, 430, 2, tocolor(50,50,50,alpha))
            dxDrawRectangle(x, y+150, details.craft.exp, 2, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha))

            dxDrawText('Beceri seviyesi ('..details.craft.level..') - ('..details.craft.exp..'/'..details.craft.max_exp..') exp', x, y+120, _, _, tocolor(150,150,150,alpha), 1, fonts.medium)
            dxDrawText('Bu seviyeniz işlem yaptıkça gelişecektir, her işlemin\nfarklı puanlaması vardır. Sargı bezi ile başlayabilirsin.', x, y+160, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
            
            if isInBox(x+410, y+120, 25, 25) then
                dxDrawText('', x+410, y+120, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.FAL)
                if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                    menu.click = getTickCount()
                    triggerServerEvent('getHighestCraftLevel', localPlayer, localPlayer)
                    menu.type = 'highestLevelList'
                    menu.selected_category = 1
                    menu.loading = true
                    menu.loading_circle = 0
                end
            else
                dxDrawText('', x+410, y+120, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.FAL)  
            end

            local x, y = screen.x-620, 200

            local counter = 0
            local craftCounter = 0
            for index, item in ipairs(CRAFTABLE_ITEMS) do
                counter = counter + 1

                if counter >= 6 then
                    counter = 1
                    y = y + slot.h+slot.space
                end

                roundedRectangle('craft_index', x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(35,35,35,verylowAlpha), 5, 'none')

                if details.craft.level >= item.level then 
                    if isInBox(x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h)  then
                        dxDrawText('+'..item.exp..' exp', x+(counter*(slot.w+slot.space))+5, y+77, _,_, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.medium)
                        roundedRectangle('select_craft_index_s', x+(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 5, 'dash')

                        if item.workbench then
                            dxDrawText('+', x+(counter*(slot.w+slot.space))+slot.w-13, y+145, _,_, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.medium)
                        end

                        if getKeyState('mouse2') and menu.click+1000 <= getTickCount() then
                            menu.click = getTickCount()
                            triggerServerEvent('craftItem', localPlayer, index)
                            openInventory()
                        end

                        local y = 200
                        if item.workbench then
                            dxDrawText('Birleştirme masasının yanında sağ tıklayarak bu işlemi başlatabilirsiniz.', x+85, y+370, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                        else
                            dxDrawText('Sağ tıklayarak bu işlemi başlatabilirsiniz.', x+200, y+370, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                        end
                        dxDrawRectangle(x+120, y+400, 430, 2, tocolor(50,50,50,alpha))

                        for i=1, 5 do
                            craftCounter = craftCounter + 1
                            roundedRectangle('inventory_index', x+(craftCounter*(slot.w+slot.space)), y+430, slot.w, slot.h, tocolor(35,35,35,verylowAlpha), 5, 'none')
                            if item.requireds[i] then
                                local countItem = countItems(item.requireds[i].id, item.requireds[i].value)
                                if countItem >= item.requireds[i].count then
                                    roundedRectangle('inventory_index_okey', x+(craftCounter*(slot.w+slot.space)), y+430, slot.w, slot.h, tocolor(35,100,35,alpha), 5, 'line', 5)
                                else
                                    roundedRectangle('inventory_index_none', x+(craftCounter*(slot.w+slot.space)), y+430, slot.w, slot.h, tocolor(100,35,35,alpha), 5, 'line', 5)
                                end
                                dxDrawText('x'..item.requireds[i].count..'('..countItem..')', x+(craftCounter*(slot.w+slot.space))+3, y+430, _,_, tocolor(100,100,100,alpha), 1, fonts.medium)
                                dxDrawImage(x+(craftCounter*(slot.w+slot.space))+(slot.w/8), y+430+(15), slot.w-25, slot.h-25, getImage(item.requireds[i].id, item.requireds[i].value), 0,0,0, tocolor(200,200,200,alpha))
                            end
                        end
                    else
                        dxDrawText(item.level..' seviye', x+(counter*(slot.w+slot.space))+5, y+77, _,_, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.medium)
                    end
                    dxDrawImage(x+(counter*(slot.w+slot.space))+(slot.w/8), y+75+25/2+10, slot.w-25, slot.h-25, getImage(item.id, item.value), 0,0,0, tocolor(200,200,200,alpha))
                else
                    dxDrawText(item.level..'', x+(counter*(slot.w+slot.space))+5, y+77, _,_, tocolor(50,50,50,verylowAlpha), 1, fonts.medium)
                    dxDrawImage(x+(counter*(slot.w+slot.space))+(slot.w/8), y+75+25/2+10, slot.w-25, slot.h-25, getImage(item.id, item.value), 0,0,0, tocolor(50,50,50,verylowAlpha))
                end
            end
            

            local y = 550


        elseif menu.selected_envoriment_category == 2 then
            if isElement(details.car.element)  then
                dxDrawText(details.car.name, x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')
                
                local x, y = screen.x-140, 100
                counter = 0
                count = 0
                menu.vehicleAllCounter = 0
                hoverVehicleItem = false
                
                for i=1, slot.max do
                    menu.vehicleAllCounter = menu.vehicleAllCounter + 1
                    if menu.vehicleAllCounter > slot.current_vehicle_row and count < slot.max_vehicle_showing then
                        if counter >= slot.right_max then
                            counter = 0
                            y = y + slot.h+slot.space
                        end
                        if isInBox(x-(counter*(slot.w+slot.space)), y+75, slot.w, slot.h) then
                            roundedRectangle('select_inventory_index_s', x-(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(150,150,150,verylowAlpha), 5, 'dash')
                            if vehicle.items[i] then
                                hoverVehicleItem = i
                                if getKeyState('mouse2') and menu.click+1000 <= getTickCount() then
                                    menu.click = getTickCount()

                                    local loss = getNetworkStats()["packetlossLastSecond"]
                                    if loss > 1 or getPlayerPing(localPlayer) > 200 then
                                        --exports['infobox']:addBox('warning', 'Sunucuyla iletişim kurarken paket kaybı algılandı, işlem yapamazsın!')
                                        return
                                    end

                                    vehItemCount = vehicle.items[i].count
                                    if vehItemCount > 10 then vehItemCount = 10 end

                                    if not getKeyState('lctrl') then
                                        vehItemCount = 0
                                    end

                                    triggerServerEvent('setItemTransfer', localPlayer, details.car.element, localPlayer, vehicle.items[i].itemid, vehicle.items[i].itemvalue, vehItemCount)
                                end
                            end
                        else
                            roundedRectangle('inventory_index', x-(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(35,35,35,verylowAlpha), 5, 'none')
                        end

                        counter = counter + 1
                        count = count + 1            
                    end

                    if vehicle.items[i] then
                        dxDrawImage(x-(counter*(slot.w+slot.space))+110, y+75+25/2, slot.w-25, slot.h-25, getImage(vehicle.items[i].itemid, vehicle.items[i].itemvalue), 0,0,0, tocolor(200,200,200,alpha))
                        if vehicle.items[i].count > 1 then
                            dxDrawText('x'..vehicle.items[i].count, x-(counter*(slot.w+slot.space))+100, y+77, _,_, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                        end
                    end

                end

                if not moveItem then
                    if vehicle.items[hoverVehicleItem] then
                        cursorX, cursorY = getCursorPos()
                        text = getItemName(vehicle.items[hoverVehicleItem].itemid, vehicle.items[hoverVehicleItem].itemvalue)
                        width = dxGetTextWidth(text, 1, fonts.medium)
                        roundedRectangle('inventory_tooltips'..width, cursorX+15, cursorY+15, width+10, 25, tocolor(50,50,50,alpha), 5)
                        dxDrawText(text, cursorX+20, cursorY+18, _, 25, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.medium)
                    end
                end

                local y = y + 175

                roundedRectangle('recyle_index', x-390, y, 480, 60, tocolor(35,35,35,verylowAlpha), 5, 'none')
                dxDrawText('Sağ tıklayarak eşyaları alabilirsin.', x-340, y+20, _, _, tocolor(220,220,220,verylowAlpha), 1, fonts.medium)
                dxDrawText('', x-370, y+16, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
            else
                dxDrawText('', x-265, y+250, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.FAL_very_ultra_big)
                dxDrawText('Etrafta hiç araç göremedik?', x-320, y+350, x, _, tocolor(200,200,200,verylowAlpha), 1, fonts.regular)
                dxDrawText('Araçların yanına gitmeniz gerekmektedir.', x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')
            end
        elseif menu.selected_envoriment_category == 3 then
            dxDrawText('Buradan sadece transfer yapabilirsiniz.', x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')

            local x, y = screen.x-530, 0
            local counter = 0
            local pos = Vector3(getElementPosition(localPlayer))
            for index, value in ipairs(getElementsWithinRange(pos.x, pos.y, pos.z, 5, 'player')) do
                if value ~= localPlayer then
                    counter = counter + 1
                    roundedRectangle('recyle_index', x, 110+(counter*70), 480, 60, tocolor(35,35,35,verylowAlpha), 5, 'none')
                    name = getPlayerName(value):gsub('_',' ')
                    if isInBox(x, 110+(counter*70), 480, 60) then
                        hoverPlayer = value
                        roundedRectangle('recyle_index_s_index', x, 110+(counter*70), 480, 60, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 5, 'dash', 10)
                        dxDrawText(name, x+15, 121+(counter*70), _, _, tocolor(150,150,150,alpha), 1, fonts.medium)
                        dxDrawText('', x+440, 126+(counter*70), _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
                        dxDrawText('Envanterinizden karşı tarafa göndermek istediğinizi sürükleyin.', x+15, 140+(counter*70), _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular_low)
                    else
                        roundedRectangle('recyle_index_s', x, 110+(counter*70), 480, 60, tocolor(100,100,100,verylowAlpha), 5, 'dash', 10)
                        dxDrawText(name, x+15, 121+(counter*70), _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                        dxDrawText('', x+440, 126+(counter*70), _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.FAL_big)
                        dxDrawText('Envanterinizden karşı tarafa göndermek istediğinizi sürükleyin.', x+15, 140+(counter*70), _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.regular_low)
                    end
                end
            end

            if counter == 0 then
                local x, y = screen.x-45, y + 50
                dxDrawText('', x-265, y+250, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.FAL_very_ultra_big)
                dxDrawText('Etrafta hiç insan göremedik?', x-320, y+350, x, _, tocolor(200,200,200,verylowAlpha), 1, fonts.regular)
            end

        elseif menu.selected_envoriment_category == 4 then
            dxDrawText('Eşyalarınızı sürükleyip buradan silebilirsiniz.', x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')

            local x, y = screen.x-530, 0
            roundedRectangle('recyle_index', x, 180, 480, 60, tocolor(35,35,35,verylowAlpha), 5, 'none')
            if isInBox(x, y+180, 480, 60) then
                roundedRectangle('recyle_index_s_index', x, y+180, 480, 60, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 5, 'dash', 10)
                dxDrawText('Çöp Kutusu', x+15, y+191, _, _, tocolor(150,150,150,alpha), 1, fonts.medium)
                dxDrawText('', x+440, y+196, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
                dxDrawText('Envanterinizden silmek istediğinizi buraya sürükleyebilirsiniz..', x+15, y+210, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular_low)
            else
                roundedRectangle('recyle_index_s', x, y+180, 480, 60, tocolor(100,100,100,verylowAlpha), 5, 'dash', 10)
                dxDrawText('Çöp Kutusu', x+15, y+191, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                dxDrawText('', x+440, y+196, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.FAL_big)
                dxDrawText('Envanterinizden silmek istediğinizi buraya sürükleyebilirsiniz..', x+15, y+210, _, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.regular_low)
            end
        elseif menu.selected_envoriment_category == 5 then

            if isElement(details.case.element)  then
                dxDrawText(details.case.name, x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')
                
                local x, y = screen.x-140, 100
                counter = 0
                count = 0
                menu.caseAllCounter = 0
                hoverCaseItem = false
                
                for i=1, slot.max do
                    menu.caseAllCounter = menu.caseAllCounter + 1
                    if menu.caseAllCounter > slot.current_vehicle_row and count < slot.max_vehicle_showing then
                        if counter >= slot.right_max then
                            counter = 0
                            y = y + slot.h+slot.space
                        end
                        if isInBox(x-(counter*(slot.w+slot.space)), y+75, slot.w, slot.h) then
                            roundedRectangle('select_inventory_index_s', x-(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(150,150,150,verylowAlpha), 5, 'dash')
                            if case.items[i] then
                                hoverCaseItem = i
                                if getKeyState('mouse2') and menu.click+1000 <= getTickCount() then
                                    menu.click = getTickCount()

                                    local loss = getNetworkStats()["packetlossLastSecond"]
                                    if loss > 1 or getPlayerPing(localPlayer) > 200 then
                                        --exports['infobox']:addBox('warning', 'Sunucuyla iletişim kurarken paket kaybı algılandı, işlem yapamazsın!')
                                        return
                                    end

                                    caseItemCount = case.items[i].count 
                                    if caseItemCount > 10 then caseItemCount = 10 end
                                    if not getKeyState('lctrl') then
                                        caseItemCount = 0
                                    end

                                    triggerServerEvent('setItemTransfer', localPlayer, details.case.element, localPlayer, case.items[i].itemid, case.items[i].itemvalue, caseItemCount)
                                end
                            end
                        else
                            roundedRectangle('inventory_index', x-(counter*(slot.w+slot.space)), y+75, slot.w, slot.h, tocolor(35,35,35,verylowAlpha), 5, 'none')
                        end

                        counter = counter + 1
                        count = count + 1            
                    end

                    if case.items[i] then
                        dxDrawImage(x-(counter*(slot.w+slot.space))+110, y+75+25/2, slot.w-25, slot.h-25, getImage(case.items[i].itemid, case.items[i].itemvalue), 0,0,0, tocolor(200,200,200,alpha))
                        if case.items[i].count > 1 then
                            dxDrawText('x'..case.items[i].count, x-(counter*(slot.w+slot.space))+100, y+77, _,_, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                        end
                    end
                    
                end
                
                if not moveItem then
                    if case.items[hoverCaseItem] then
                        cursorX, cursorY = getCursorPos()
                        text = getItemName(case.items[hoverCaseItem].itemid, case.items[hoverCaseItem].itemvalue)
                        width = dxGetTextWidth(text, 1, fonts.medium)
                        roundedRectangle('inventory_tooltips'..width, cursorX+15, cursorY+15, width+10, 25, tocolor(50,50,50,alpha), 5)
                        dxDrawText(text, cursorX+20, cursorY+18, _, 25, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.medium)
                    end
                end

                local y = y + 175

                roundedRectangle('recyle_index', x-390, y, 480, 60, tocolor(35,35,35,verylowAlpha), 5, 'none')
                dxDrawText('Sağ tıklayarak eşyaları alabilirsin.', x-340, y+20, _, _, tocolor(150,150,150,verylowAlpha), 1, fonts.medium)
                dxDrawText('', x-370, y+16, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
            else
                dxDrawText('', x-265, y+250, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],verylowAlpha), 1, fonts.FAL_very_ultra_big)
                dxDrawText('Etrafta hiç kasa göremedik?', x-320, y+350, x, _, tocolor(200,200,200,verylowAlpha), 1, fonts.regular)
                dxDrawText('Kasaların yanına gitmeniz gerekmektedir.', x, y+35, x, _, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],alpha), 1, fonts.regular, 'right')
            end

        end

        local x, y = screen.x+70, 50
        for i=1, #envoriment_category do
            if i < 5 or details.dimension ~= 0 then
                if isInBox(x-110-(i*110), y+70, 100, 35) then
                    if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                        menu.click = getTickCount()
                        menu.selected_envoriment_category = i
                    end
                end
                if menu.selected_envoriment_category == i then
                    roundedRectangle('select_category_index', x-110-(i*110), y+70, 100, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
                    roundedRectangle('select_category_index_s', x-110-(i*110), y+70, 100, 35, tocolor(vipColors[details.vip][1], vipColors[details.vip][2], vipColors[details.vip][3],lowAlpha), 5, 'dash', 5)
                else
                    roundedRectangle('category_index', x-110-(i*110), y+70, 100, 35, tocolor(35,35,35,lowAlpha), 5, 'none')
                    roundedRectangle('category_index_s', x-110-(i*110), y+70, 100, 35, tocolor(100,100,100,lowAlpha), 5, 'line')
                end
                dxDrawText(envoriment_category[i][1], x-60-(i*110), y+75, x-60-(i*110), 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
            end
        end
    end
end

addEventHandler('onClientClick', getRootElement(),
    function(button, state, cursorX, cursorY, worldX, worldY, worldZ)

        local stats = getNetworkStats(localPlayer)

        if stats then
            local loss = stats.packetlossLastSecond or 0

            if loss > 1 or getPlayerPing(localPlayer) > 200 then
               -- exports.infobox:addBox("info", "Sunucuyla iletişim kurarken paket kaybı algılandı, işlem yapamazsın!")
                return
            end
        end

        if button == 'left'  then
            if state == 'down' then
                if isInBox(0, y-310, 530, screen.y) then
                    if inventory.items[hoverItem] then
                        if inventory.items[hoverItem].count == 1 then
                            inventory.move = true
                            inventory.items[hoverItem].select = true
                            moveItem = inventory.items[hoverItem]
                            playSoundEdit('sounds/pickup.mp3')
                        end
                    end
                end
            elseif state == 'up' then
                if moveItem then
                    playSoundEdit('sounds/release.mp3')
                    local recyle_y = y + 50 + (slot.h+slot.space)*4
                    if isInBox(x, recyle_y+180, 480, 60) then
                        useItem(moveItem)
                    elseif isInBox(screen.x-530, 180, 480, 500) then
                        if menu.selected_envoriment_category == 4 then
                            if isInBox(screen.x-530, 180, 480, 60) then
                                if getKeyState('delete') then
                                    takeItem(moveItem.itemid, moveItem.itemvalue)
                                    exports['chat']:sendLocalMeAction(localPlayer, 'elini çantasına/cebine atar ve üstündeki '..getItemName(moveItem.itemid)..' eşyayı çöpe atar')
                                    triggerServerEvent('syncPlayerWeapons', localPlayer, localPlayer)
                                    triggerServerEvent('discord.sendMessage', localPlayer, 'deleteditem', ':wastebasket: `' .. getPlayerName(localPlayer):gsub('_', ' ')..'('..getElementData(localPlayer, 'account:username')..')` adlı kişi envanterinden `' .. getItemName(moveItem.itemid, moveItem.itemvalue) .. '` isimli eşyayı kaldırdı.')
                                else
                                    exports.infobox:addBox('info', 'Silmek için `delete` tuşuna basmanız gerekmekte.')
                                end
                            end
                        elseif menu.selected_envoriment_category == 2 then
                            if isElement(details.car.element) then
                                if logItem[moveItem.itemid] then
                                    triggerServerEvent('syncPlayerWeapons', localPlayer, localPlayer)
                                end

                                if moveItem.count > 10 then moveItem.count = 10 end
                                if not getKeyState('lctrl') then
                                    moveItem.count = 0 
                                end

                                triggerServerEvent('setItemTransfer', localPlayer, localPlayer, details.car.element, moveItem.itemid, moveItem.itemvalue, moveItem.count)
                            end
                        elseif menu.selected_envoriment_category == 5 then
                            if isElement(details.case.element) then
                                if logItem[moveItem.itemid] then
                                    triggerServerEvent('syncPlayerWeapons', localPlayer, localPlayer)
                                end

                                if moveItem.count > 10 then moveItem.count = 10 end
                                if not getKeyState('lctrl') then
                                    moveItem.count = 0 
                                end
                                
                                triggerServerEvent('setItemTransfer', localPlayer, localPlayer, details.case.element, moveItem.itemid, moveItem.itemvalue, moveItem.count)
                            end
                        elseif menu.selected_envoriment_category == 3 then
                            if logItem[moveItem.itemid] then
                                triggerServerEvent('syncPlayerWeapons', localPlayer, localPlayer)
                            end
                            
                            if moveItem.count > 10 then moveItem.count = 10 end
                            if not getKeyState('lctrl') then
                                moveItem.count = 0 
                            end

                            if isElement(hoverPlayer) then
                                triggerServerEvent('setItemTransfer', localPlayer, localPlayer, hoverPlayer, moveItem.itemid, moveItem.itemvalue, moveItem.count)
                            end
                        end
                    end
    
                    moveItem.select = false
                    moveItem = nil
                end
                hoverItem = false
                inventory.move = false
            end
        elseif button == 'right'  then
            if state == 'down' then
                if inventory.items[hoverItem] then
                    if inventory.items[hoverItem].count == 1 then
                        if menu.click+500 <= getTickCount() then
                            menu.click = getTickCount()
                            playSoundEdit('sounds/select.mp3')
                            if getKeyState('delete') then
                                if inventory.items[hoverItem].itemid == 2 then
                                    local phoneNumber = tonumber(inventory.items[hoverItem].itemvalue)
                                    if phoneNumber then
                                        triggerServerEvent("phone:deletePhoneData", root, phoneNumber)
                                    end
                                end
                                takeItem(inventory.items[hoverItem].itemid, inventory.items[hoverItem].itemvalue)
                                exports['chat']:sendLocalMeAction(localPlayer, 'elini çantasına/cebine atar ve üstündeki '..getItemName(inventory.items[hoverItem].itemid)..' eşyayı çöpe atar')
                                triggerServerEvent('discord.sendMessage', localPlayer, 'deleteditem', ':wastebasket: **' .. getPlayerName(localPlayer):gsub('_', ' ') .. '** adlı kişi envanterinden **' .. getItemName(inventory.items[hoverItem].itemid) .. '** isimli itemi kaldırdı. VALUE: **' .. inventory.items[hoverItem].itemvalue .. '**')
                                triggerServerEvent('syncPlayerWeapons', localPlayer, localPlayer)
                            elseif getKeyState('lshift') and inventory.items[hoverItem].itemid == 115 then
                                exports.infobox:addBox('info', 'Başarıyla silahın seriali kopyalandı.')
                                setClipboard(inventory.items[hoverItem].itemvalue)
                            else
                                useItem(inventory.items[hoverItem])
                            end
                        end
                    end
                end
            end
        end
    end
)

addEventHandler('onClientKey', getRootElement(),
    function (key, pressDown)
        if key == 'mouse_wheel_down' or key == 'arrow_d' or key == 'mouse_wheel_up' or key == 'arrow_u' then
            if isInBox(0, y-310, 530, screen.y) then
                local allCounter = menu.allCounter
                if key == 'mouse_wheel_down' or key == 'arrow_d' then
                    if slot.current_row < slot.max_showing then
                        slot.current_row = slot.current_row + 5
                    end	
                elseif key == 'mouse_wheel_up' or key == 'arrow_u' then
                    if slot.current_row >= 5 then
                        slot.current_row = slot.current_row - 5
                    end
                end
            end
        elseif key == 'mouse4' then
            inventory.move = false
            slot.current_row = 0
            inventory.clickItem = nil
            reloadItemsTable()
        elseif key == 'mouse5' then
            inventory.move = false
            slot.current_row = 0
            reloadItemsTable(inventory.clickItem)
        end
    end
)

function getImage(itemID, itemValue)
    if itemID == 16 then
        -- return ':account/img/' .. ('%03d'):format(itemValue) .. '.png'
        return 'images/16.png'
    elseif itemID == 115 then
        local itemValueExploded = explode(':', itemValue)
        return 'images/-' .. itemValueExploded[1] .. '.png'
    elseif itemID == 147 then
        if (itemValue and itemValue ~= 1) then
            return 'images/147b.png'
        else
            return 'images/147.png'
        end
    else
        return 'images/' .. itemID .. '.png'
    end
end
-- openInventory()

function playSoundEdit(sound)
    if getElementData(localPlayer, 'togInventorySounds') then
        playSound(sound)
    end
end
