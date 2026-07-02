local width, height = 500, 600
local screen = Vector2(guiGetScreenSize())
local WINDOW = false
local SHOW = false
local DETAILS = ''

function toFloor(num)
	return tonumber(string.sub(tostring(num), 0, -2)) or 0
end

function getPlayerCpuUsage()
    if exports.global:privacyPlayer(localPlayer) then
        if not SHOW then
            SHOW = true
            triggerServerEvent('j_cpu -> getServerCpuUsage', localPlayer, localPlayer)
            if isElement(WINDOW) then destroyElement(WINDOW) end

            x, y = (screen.x-width-25), (screen.y-height)/2
            WINDOW = guiCreateWindow(x, y, width, height, 'SERVER OR CLIENT CPU USAGES - #just - ©denetim', false)
            WINDOW_TAB_PANEL = guiCreateTabPanel(0, 0.05, 1, 0.88, true, WINDOW)
            WINDOW_CLIENT_TAB = guiCreateTab('CLIENT', WINDOW_TAB_PANEL)
            WINDOW_SERVER_TAB = guiCreateTab('SERVER', WINDOW_TAB_PANEL)
            WINDOW_PLAYER_TAB = guiCreateTab('S_PLAYERS', WINDOW_TAB_PANEL)
            WINDOW_PING_TAB = guiCreateTab('PING', WINDOW_TAB_PANEL)
            WINDOW_MEMORY_TAB = guiCreateTab('MEMORY', WINDOW_TAB_PANEL)

            C_GRIDLIST = guiCreateGridList(5, 5, width-30, height-110, false, WINDOW_CLIENT_TAB)
            S_GRIDLIST = guiCreateGridList(5, 5, width-30, height-130, false, WINDOW_SERVER_TAB)
            S_DETAILS_CHECKBOX = guiCreateCheckBox(10, height-122, 400, 20, "Her iki taraf için detaylı bilgi ver ve tekrarlamayı durdur.", false, false, WINDOW_SERVER_TAB)

            PLAYERS_GRIDLIST = guiCreateGridList(5, 5, width-30, height-110, false, WINDOW_PLAYER_TAB)
            PING_GRIDLIST = guiCreateGridList(5, 5, width-30, height-110, false, WINDOW_PING_TAB)
            MEMORY_GRIDLIST = guiCreateGridList(5, 5, width-30, height-110, false, WINDOW_MEMORY_TAB)

            C_USAGE_NAME = guiGridListAddColumn(C_GRIDLIST, 'Sistem', 0.50)
            C_USAGE_VALUE = guiGridListAddColumn(C_GRIDLIST, 'Kullanım %', 0.40)

            S_USAGE_NAME = guiGridListAddColumn(S_GRIDLIST, 'Sistem', 0.50)
            S_USAGE_VALUE = guiGridListAddColumn(S_GRIDLIST, 'Kullanım %', 0.40)

            PLAYER_USAGE_NAME = guiGridListAddColumn(PLAYERS_GRIDLIST, 'Oyuncu', 0.40)
            PLAYER_USAGE_TYPE = guiGridListAddColumn(PLAYERS_GRIDLIST, 'Tür', 0.30)
            PLAYER_USAGE_VALUE = guiGridListAddColumn(PLAYERS_GRIDLIST, 'Kullanım', 0.2)

            PING_USAGE_NAME = guiGridListAddColumn(PING_GRIDLIST, 'Detay', 0.50)
            PING_USAGE_VALUE = guiGridListAddColumn(PING_GRIDLIST, 'Kullanım %', 0.40)

            MEMORY_USAGE_NAME = guiGridListAddColumn(MEMORY_GRIDLIST, 'Sistem', 0.50)
            MEMORY_USAGE_VALUE = guiGridListAddColumn(MEMORY_GRIDLIST, 'KB', 0.40)

            guiGridListSetSortingEnabled(C_GRIDLIST, false)
            guiGridListSetSortingEnabled(S_GRIDLIST, false)

            CLOSE = guiCreateButton(5, height - 35, (width - 5), 25, 'KAPAT', false, WINDOW)

            guiWindowSetSizable(WINDOW, false)
        else
            SHOW = false
            if isElement(WINDOW) then destroyElement(WINDOW) end
            triggerServerEvent('j_cpu -> destroyServerCpuUsage', localPlayer, localPlayer)
        end
    end
end
addCommandHandler('cpu', getPlayerCpuUsage)
addCommandHandler('stat', getPlayerCpuUsage)

addEvent('j_cpu -> setServerCpuUsage', true)
addEventHandler('j_cpu -> setServerCpuUsage', root, 
    function(lua, player)

        DETAILS = ''        
        if guiCheckBoxGetSelected(S_DETAILS_CHECKBOX) then
            DETAILS = 'd'
        end

        _, C_ROWS = getPerformanceStats('Lua timing', DETAILS)
        _, S_ROWS = lua[1], lua[2]
        _, PLAYER_ROWS = player[1], player[2]
        _, PING_ROWS = getPerformanceStats('Packet usage', DETAILS)
        _, MEMORY_ROWS = getPerformanceStats('Lua memory', DETAILS)

        if DETAILS == '' then 
            table.sort(C_ROWS, function(a, b)
                return toFloor(a[2]) > toFloor(b[2])
            end)

            table.sort(S_ROWS, function(a, b)
                return toFloor(a[2]) > toFloor(b[2])
            end)
        end
   
        guiGridListClear(C_GRIDLIST)
        guiGridListClear(S_GRIDLIST)
        guiGridListClear(PLAYERS_GRIDLIST)
        guiGridListClear(PING_GRIDLIST)
        guiGridListClear(MEMORY_GRIDLIST)

        for i, row in ipairs(C_ROWS) do
            usedCPU = toFloor(row[2])
            ROW = guiGridListAddRow(C_GRIDLIST)
            guiGridListSetItemText(C_GRIDLIST, ROW, C_USAGE_NAME, row[1], false, true)
            guiGridListSetItemText(C_GRIDLIST, ROW, C_USAGE_VALUE, usedCPU, false, true)

            if usedCPU < 1 then
                r,g,b = 100,100,100
            elseif usedCPU > 5 then
                r,g,b = 200,10,10
            elseif usedCPU > 3 then
                r,g,b = 100,10,10
            elseif usedCPU > 1 then
                r,g,b = 200,200,10
            end

            guiGridListSetItemColor(C_GRIDLIST, ROW, 1, r,g,b)
            guiGridListSetItemColor(C_GRIDLIST, ROW, 2, r,g,b)
        end

        for i, row in ipairs(S_ROWS) do
            usedCPU = toFloor(row[2])
            ROW = guiGridListAddRow(S_GRIDLIST)
            guiGridListSetItemText(S_GRIDLIST, ROW, S_USAGE_NAME, row[1], false, true)
            guiGridListSetItemText(S_GRIDLIST, ROW, S_USAGE_VALUE, usedCPU, false, true)

            if usedCPU < 1 then
                r,g,b = 100,100,100
            elseif usedCPU > 5 then
                r,g,b = 200,10,10
            elseif usedCPU > 3 then
                r,g,b = 100,10,10
            elseif usedCPU > 1 then
                r,g,b = 200,200,10
            end

            guiGridListSetItemColor(S_GRIDLIST, ROW, 1, r,g,b)
            guiGridListSetItemColor(S_GRIDLIST, ROW, 2, r,g,b)
        end

        for i, row in ipairs(PLAYER_ROWS) do
            ROW = guiGridListAddRow(PLAYERS_GRIDLIST)
            guiGridListSetItemText(PLAYERS_GRIDLIST, ROW, PLAYER_USAGE_NAME, row[3], false, true)
            guiGridListSetItemText(PLAYERS_GRIDLIST, ROW, PLAYER_USAGE_TYPE, row[1], false, true)
            guiGridListSetItemText(PLAYERS_GRIDLIST, ROW, PLAYER_USAGE_VALUE, row[2], false, true)
        end

        for i, row in ipairs(PING_ROWS) do
            ROW = guiGridListAddRow(PING_GRIDLIST)
            guiGridListSetItemText(PING_GRIDLIST, ROW, PING_USAGE_NAME, row[1], false, true)
            guiGridListSetItemText(PING_GRIDLIST, ROW, PING_USAGE_VALUE, row[4], false, true)
        end

        for i, row in ipairs(MEMORY_ROWS) do
            ROW = guiGridListAddRow(MEMORY_GRIDLIST)
            guiGridListSetItemText(MEMORY_GRIDLIST, ROW, MEMORY_USAGE_NAME, row[1], false, true)
            guiGridListSetItemText(MEMORY_GRIDLIST, ROW, MEMORY_USAGE_VALUE, row[4], false, true)
        end

    end
)

addEventHandler('onClientGUIClick', resourceRoot,
    function(button)
        if source == CLOSE then
            getPlayerCpuUsage()
        elseif source == S_DETAILS_CHECKBOX then
            if guiCheckBoxGetSelected(S_DETAILS_CHECKBOX) then
                triggerServerEvent('j_cpu -> getServerCpuUsage', localPlayer, localPlayer, 'd')
            else
                triggerServerEvent('j_cpu -> getServerCpuUsage', localPlayer, localPlayer, '')
            end
        end
    end
)

-- getPlayerCpuUsage()
