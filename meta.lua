settings_category = {
    [1] = 'Oyun',
    -- [2] = 'grafik',
    [2] = 'İsim',
    [3] = 'Arayüz',
    [4] = 'Harita',
    [5] = 'Silah',
    [6] = 'Oyuncular',
    [7] = 'İmleç',
    [8] = 'Yürüyüş',
}

huds = {
    {'Modern Hud', 1},
    {'Orjinal GTA', 2},
    {'Alpha V1', 3},
    {'Alpha V2', 4},
    {'ModernV Hud', 5},
    {'GTA Definitive Edition', 6},
    {'Yuvarlak Hud', 7},
    {'Edit Hud', 8},
    {'Arayüzü Gizle', 9},
}

radars = {
    {'Modern Radar', 1},
    {'GTA Minimap', 2},
    {'Radarı Gizle', 3},    
}

guns = {
    {'Normal Silahlar', 1},
    {'GTA IV Silahları', 2},
    {'Arayüzü Gizle', 3},
}

scoreboards = {
    {'Alpha V3', 1},
    {'Yeni Scoreboard', 2},
}

crosshairs = {
    {'Yuvarlak İmleç', 1},
    {'Hilal İmleci', 2},
    {'CSGO İmleci', 3},
    {'Nokta İmleç', 4},
    {'Kare İmleç', 5},
    {'Çarpı İmleç', 6},
}

nametag_fonts = {
    {'Roboto', 1},
    {'RobotoB', 2},
    {'Bebas', 3},
    {'BoldFont', 4},
    {'OpenSans', 5},
    {'RobotoL', 6},
    {'TahomaBold', 7},
    {'default-bold', 8},
    {'default', 9},
}

fonts_sizes = {
    ['Roboto'] = 10,
    ['RobotoB'] = 9,
    ['Bebas'] = 11,
    ['BoldFont'] = 10,
    ['OpenSans'] = 10,
    ['RobotoL'] = 10,
    ['TahomaBold'] = 9,
    ['default-bold'] = 1,
    ['default'] = 1,
}

healthColors = {
    ['red'] = {200, 25, 25, '#DC1919'},
    ['blue'] = {25, 200, 200, '#19C8C8'},
    ['yellow'] = {200, 200, 0, '#C8C800'},
    ['green'] = {0, 153, 0, '#009900'},
    ['orange'] = {255, 128, 0, '#FF8000'},
    ['purple'] = {102, 0, 204, '#6600CC'}
}

nametag_colors = {
    {'Kırmızı', 'red', {200, 25, 25, '#DC1919' }},
    {'Mavi', 'blue', {25, 200, 200, '#19C8C8' }},
    {'Sarı', 'yellow', {200, 200, 0, '#C8C800' }},
    {'Yeşil', 'green', {0, 153, 0, '#009900' }},
    {'Turuncu', 'orange', {255, 128, 0, '#FF8000' }},
    {'Mor', 'purple', {102, 0, 204, '#6600CC' }},
}

local avaibleColors = {
    ['red'] = {200, 25, 25, '#DC1919'},
    ['blue'] = {25, 200, 200, '#19C8C8'},
    ['yellow'] = {200, 200, 0, '#C8C800'},
    ['green'] = {0, 153, 0, '#009900'},
    ['orange'] = {255, 128, 0, '#FF8000'},
    ['purple'] = {102, 0, 204, '#6600CC'}
}

local initial_Interface = {
    nametagBar = 'text',
    nametagFont = 8,
    nametagColor = 'green',
    radar = 1,
    hud = 1,
    weapon = 1,
    scoreboard = 1,
    crosshair = 1
}

metaSettings = {
	head = 'active',
    togTweets = 'active',
    togJail = 'deactive',
    togNews = 'deactive',
    togChatDetails = 'deactive',
    togIcons = 'deactive',
    togBottomHud = 'active',
    togInfoboxSound = 'active',
    togNoticeSound = 'active',
    togArmorText = 'active',
    togPlateStyle = 'deactive',
    togPlateIconStyle = 'active',
    togFPSMenu = 'active',
    togChatBubbles = 'active',
    togHoursIcons = 'active',
    togRadarMenu = 'active',
    togPrivacyCarshopInfobox = 'active',
    togInventorySounds = 'active',
    togCraftTableInformation = 'active',
    togNametagVoiceIcon = 'active',
    togVehicleShader = 'active',
    togVehicleInformationScreen = 'active',

    interface_hud = 5,
    interface_radar = 1,
    interface_weapon = 1,
    interface_scoreboard = 2,
    interface_crosshair = 1,
    nametag_font = 8,
	nametag_bar = 'text',
	nametag_color = 'green',
}

game_settings = {}

function setProtectedElementData(key, value)
    triggerServerEvent('interface.setProtectedData', localPlayer, key, value)
end

function loadLoginFromXML()
	local save_file = xmlLoadFile('xml/settings.xml')
    if not save_file then
        save_file = xmlCreateFile('xml/settings.xml', 'menu')
    end
	for index, value in pairs(metaSettings) do
		local saveIndex = xmlFindChild(save_file, index, 0)
		if saveIndex then
			local getValue = xmlNodeGetValue(saveIndex)
			if metaSettings[index] then
				metaSettings[index] = getValue
				if string.find(index, 'interface') then
					setElementData(localPlayer, 'interface.'..index:gsub('interface_',''), tonumber(getValue))
                    if string.find(index, 'crosshair') then
                        executeCommandHandler('cc', tonumber(getValue))
                    end
				elseif string.find(index, 'nametag') then
                    savedIndex = index:gsub('nametag_','')
                    if savedIndex == 'font' then
                        setElementData(localPlayer, 'interface.nametagFont', tonumber(getValue))
                    elseif savedIndex == 'bar' then
                        setElementData(localPlayer, 'interface.nametagBar', getValue)
                    elseif savedIndex == 'color' then
                        setElementData(localPlayer, 'interface.nametagColor', getValue)
                    end
				end
			end
		else
			newIndex = xmlCreateChild(save_file, index)
			xmlNodeSetValue(newIndex, value)
		end
	end
    xmlSaveFile(save_file)
    xmlUnloadFile(save_file)
end

function saveLoadXml(saveIndex, value)
	local save_file = xmlLoadFile('xml/settings.xml')
    if not save_file then
        save_file = xmlCreateFile('xml/settings.xml', 'menu')
    end
	
	index = xmlFindChild(save_file, saveIndex, 0)
	if index then
		xmlNodeSetValue(index, value)
	end

    xmlSaveFile(save_file)
    xmlUnloadFile(save_file)
end

function loadXMLFunctions(state)
	loadLoginFromXML()

	game_settings = {
		{'Kafa çevirme', metaSettings.head, 'changeHeadMove()', 'head'},
        {'Ekrandaki tweetlerin görünürlüğü', metaSettings.togTweets, 'changeTweets()', 'togTweets'},
        {'Jail & Ban mesajlarını gizle', metaSettings.togJail, 'changeJail()', 'togJail'},
        {'Haber mesajlarını gizle', metaSettings.togNews, 'changeNews()', 'togNews'},
        {'Sohbetteki bilgilendirme mesajlarını gizle', metaSettings.togChatDetails, 'changeChatDetails()', 'togChatDetails'},
        {'Oyuncu etiketlerini gizle', metaSettings.togIcons, 'changeNametagIcons()', 'togIcons'},
        {'Bilgilendirme sesleri', metaSettings.togInfoboxSound, 'changeInfoboxSound()', 'togInfoboxSound'},
        {'Duyuru sesleri', metaSettings.togNoticeSound, 'changeNoticeSound()', 'togNoticeSound'},
        {'Sağ alt tarih görünürlüğü (deaktif)', metaSettings.togBottomHud, 'changeBottomHud()', 'togBottomHud'},
        {'Araç zırh bilgilendirmesi', metaSettings.togArmorText, 'changeArmorText()', 'togArmorText'},
        {'Araç bilgilendirme arayüzündeki plaka tarzını değiştir', metaSettings.togPlateStyle, 'changePlateText()', 'togPlateStyle'},
        {'Alt ekrandaki fps ve ping arayüzünü göster', metaSettings.togFPSMenu, 'changeFPSMenu()', 'togFPSMenu'},
        {'Karakterin üstünde çıkan /me ve /do emotelerini göster', metaSettings.togChatBubbles, 'changeChatBubbles()', 'togChatBubbles'},
        {'Saat ikonları etiket üzerinde göster', metaSettings.togHoursIcons, 'changeHoursIcons()', 'togHoursIcons'},
        {'Yeni radar arayüzünü göster (F11 Değişir)', metaSettings.togRadarMenu, 'changeRadarMenu()', 'togRadarMenu'},
        {'Araç bilgilendirme üzerindeki araç ikonlarını göster', metaSettings.togPlateIconStyle, 'changePlateIconStyle()', 'togPlateIconStyle'},
        {'Alt tarafta çıkan satılık galeri bildirimlerini göster', metaSettings.togPrivacyCarshopInfobox, 'changeCarshopInfobox()', 'togPrivacyCarshopInfobox'},
        {'Envanterde sesleri (açılırken, işlem yaparken)', metaSettings.togInventorySounds, 'changeInventorySounds()', 'togInventorySounds'},
        {'Birleştirme masalarının kaç hakkı kaldığını göster', metaSettings.togNametagVoiceIcon, 'changeCraftTableInformation()', 'togCraftTableInformation'},
        {'İsim etiketinin üzerinde çıkan sesli konuşma ikonunu göster', metaSettings.togCraftTableInformation, 'changeNametagVoiceIcon()', 'togNametagVoiceIcon'},
        {'Araçların üzerindeki parlaklık efektini göster', metaSettings.togVehicleShader, 'changeVehicleShader()', 'togVehicleShader'},
        {'Araca bindiğinde sağ tarafta çıkan bilgilendirme.', metaSettings.togVehicleInformationScreen, 'changeVehicleInformationScreen()', 'togVehicleInformationScreen'},
	}
	
	if state == 'startResource' then
		for index, value in ipairs(game_settings) do
			loadstring(value[3])()
		end
	end
end

function changeHeadMove()
	stat = game_settings[1][2] == 'active' and 0 or 1
	setElementData(localPlayer, 'kafa', stat)
end

function changeTweets()
	stat = game_settings[2][2] == 'active' and true or false
 	setElementData(localPlayer, 'togTweets', stat)
end

function changeJail()
	stat = game_settings[3][2] == 'active' and true or false
 	setElementData(localPlayer, 'togJailMessage', stat)
end

function changeNews()
	stat = game_settings[4][2] == "active" and true or false
 	setElementData(localPlayer, 'togNews', stat)
end

function changeChatDetails()
	stat = game_settings[5][2] == "active" and true or false
    setElementData(localPlayer, 'togChatDetails', stat)
end

function changeNametagIcons()
	stat = game_settings[6][2] == "active" and true or false
    setProtectedElementData('togIcons', stat)
end

function changeBottomHud()
	-- stat = game_settings[7][2] == "active" and true or false
    -- setElementData(localPlayer, 'showButtomHud', stat)
    -- exports.infobox:addBox('warning', 'Şuanlık bu işlem politikalardan dolayı kapatıldı.')
end

function changeInfoboxSound()
	stat = game_settings[7][2] == "active" and true or false
    setElementData(localPlayer, 'togInfoboxSound', stat)
end

function changeNoticeSound()
	stat = game_settings[8][2] == "active" and true or false
    setElementData(localPlayer, 'togNoticeSound', stat)
end

function changeArmorText()
	stat = game_settings[10][2] == "active" and true or false
    setElementData(localPlayer, 'togArmorText', stat)
end

function changePlateText()
	stat = game_settings[11][2] == "active" and true or false
    setElementData(localPlayer, 'togPlateStyle', stat)
end

function changeFPSMenu()
	stat = game_settings[12][2] == "active" and true or false
    setElementData(localPlayer, 'togFPSMenu', stat)
end

function changeChatBubbles()
	stat = game_settings[13][2] == "active" and true or false
    setElementData(localPlayer, 'togChatBubbles', stat)
end

function changeHoursIcons()
	stat = game_settings[14][2] == "active" and true or false
    setElementData(localPlayer, 'togHoursIcons', stat)
end

function changeRadarMenu()
	stat = game_settings[15][2] == "active" and true or false
    setElementData(localPlayer, 'togRadarMenu', stat)
end

function changePlateIconStyle()
	stat = game_settings[16][2] == "active" and true or false
    setElementData(localPlayer, 'togPlateIconStyle', stat)
end

function changeCarshopInfobox()
	stat = game_settings[17][2] == "active" and true or false
    setElementData(localPlayer, 'togPrivacyCarshopInfobox', stat)
end

function changeInventorySounds()
	stat = game_settings[18][2] == "active" and true or false
    setElementData(localPlayer, 'togInventorySounds', stat)
end

function changeCraftTableInformation()
	stat = game_settings[19][2] == "active" and true or false
    setElementData(localPlayer, 'togCraftTableInformation', stat)
end

function changeNametagVoiceIcon()
	stat = game_settings[20][2] == "active" and true or false
    setElementData(localPlayer, 'togNametagVoiceIcon', stat)
end

function changeVehicleShader()
	stat = game_settings[21][2] == "active" and true or false
    setElementData(localPlayer, 'togVehicleShader', stat)
    if updateVehicleShader then
        updateVehicleShader()
    end
end

function changeVehicleInformationScreen()
	stat = game_settings[22][2] == "active" and true or false
    setElementData(localPlayer, 'togVehicleInformationScreen', stat)
end



loadXMLFunctions('startResource')
