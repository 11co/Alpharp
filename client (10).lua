local scrWidth, scrHeight = guiGetScreenSize()
local width, height = 1000, 800
local x = scrWidth / 2 - (width / 2)
local y = scrHeight / 2 - (height / 2)

addEvent('acl_ban -> getAllBans', true)
addEventHandler('acl_ban -> getAllBans', root, 
    function(bans)

        bansWindow = guiCreateWindow(x, y, width, height, "Sunucudan toplam " .. #bans .. " kişi ACL banı ile yasaklandı.", false)
        guiWindowSetSizable(bansWindow, false)
        gridList = guiCreateGridList(9, 68, 982, 760, false, bansWindow)

        unBan = guiCreateButton(270, 25, 210, 36, "Banını Kaldır (geri alınmaz)", false, bansWindow)
        close = guiCreateButton(490, 25, 210, 36, "Arayüzü Sonlandır", false, bansWindow)
        banSearchLabel = guiCreateLabel(9, 22, 140, 19, "Banlanan Arama:", false, bansWindow)
        banEditSearch = guiCreateEdit(9, 41, 250, 21, "ID / İsim / Sebep /  Serial / IP", false, bansWindow)

        showCursor(true)
        guiSetInputEnabled(true)

        guiSetFont(banSearchLabel, "default-bold-small")
        guiSetFont(close, "default-bold-small")
        guiSetFont(unBan, "default-bold-small")

        guiGridListAddColumn(gridList, "ID", 0.05)
        guiGridListAddColumn(gridList, "İsim", 0.15)
        guiGridListAddColumn(gridList, "Sebep", 0.2)
        guiGridListAddColumn(gridList, "Tarih", 0.25)
        guiGridListAddColumn(gridList, "Serial", 0.25)
        guiGridListAddColumn(gridList, "IP", 0.15)

        for k, v in ipairs(bans) do
            local row = guiGridListAddRow(gridList)
            guiGridListSetItemText(gridList, row, 1, v.id, false, false)
            guiGridListSetItemText(gridList, row, 2, v.name, false, false)
            guiGridListSetItemText(gridList, row, 3, v.reason, false, false)
            guiGridListSetItemText(gridList, row, 4, secondsToTimeDesc(tonumber(getRealTime().timestamp - v.time)), false, false)
            guiGridListSetItemText(gridList, row, 5, v.serial, false, false)
            guiGridListSetItemText(gridList, row, 6, v.ip, false, false)
        end

        addEventHandler("onClientGUIFocus", banEditSearch, function()
            if gridList then
                guiSetText(banEditSearch, "")
            end
        end, false)

        addEventHandler("onClientGUIChanged", banEditSearch, function()
            guiGridListClear(gridList)
            for key, v in pairs(bans) do
                if tostring(v.name):lower():find(guiGetText(banEditSearch):lower()) or tostring(v.ip):lower():find(guiGetText(banEditSearch):lower()) or tostring(v.reason):lower():find(guiGetText(banEditSearch):lower()) or tostring(v.serial):lower():find(guiGetText(banEditSearch):lower()) then
                    local row = guiGridListAddRow(gridList)
                    guiGridListSetItemText(gridList, row, 1, v.id, false, false)
                    guiGridListSetItemText(gridList, row, 2, v.name, false, false)
                    guiGridListSetItemText(gridList, row, 3, v.reason, false, false)
                    guiGridListSetItemText(gridList, row, 4, secondsToTimeDesc(tonumber(getRealTime().timestamp - v.time)), false, false)
                    guiGridListSetItemText(gridList, row, 5, v.serial, false, false)
                    guiGridListSetItemText(gridList, row, 6, v.ip, false, false)
                end
            end
        end, false)

    end
)

function secondsToTimeDesc( seconds )
	if seconds then
		local results = {}
		local sec = ( seconds %60 )
		local min = math.floor ( ( seconds % 3600 ) /60 )
		local hou = math.floor ( ( seconds % 86400 ) /3600 )
		local day = math.floor ( seconds /86400 )
		
		if day > 0 then table.insert( results, day .. ( day == 1 and " gün" or " gün" ) ) end
		if hou > 0 then table.insert( results, hou .. ( hou == 1 and " saat" or " saat" ) ) end
		if min > 0 then table.insert( results, min .. ( min == 1 and " dakika" or " dakika" ) ) end
		if sec > 0 then table.insert( results, sec .. ( sec == 1 and " saniye" or " saniye" ) ) end
		
		return string.reverse ( table.concat ( results, ", " ):reverse():gsub(" ,", " dna ", 1 ) )
	end
	return ""
end

addEventHandler('onClientGUIClick', getRootElement(),
        function(btn)
            if source == close then
                destroyElement(bansWindow)
                showCursor(false)
                guiSetInputEnabled(false)
            elseif source == unBan then
                local query = guiGridListGetSelectedItem(gridList)
                if query == -1 then
                    return
                end
                local id = guiGridListGetItemText(gridList, query, 1)
                triggerServerEvent('acl_ban -> deleteBans', localPlayer, id, guiGridListGetItemText(gridList, query, 2))
                outputChatBox('[!]#FFFFFF ' .. guiGridListGetItemText(gridList, query, 2) .. ' adlı kişinin banı kaldırıldın.', 0, 255, 0, true)
                destroyElement(bansWindow)
                showCursor(false)
                guiSetInputEnabled(false)
            end
        end
)