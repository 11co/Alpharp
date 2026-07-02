local scrollY = 0
local activeSheet = nil 
local minScroll = 0
local currentPreviewSound = nil 

local function parseSavedBool(value, defaultValue)
    if value == nil then return defaultValue end
    if type(value) == "string" then
        local normalized = value:lower()
        return normalized == "true" or normalized == "1"
    end
    if type(value) == "number" then return value == 1 end
    return value ~= false
end

if SmartPhone then
    function SmartPhone:saveSettings()
        if not self.phoneNumber then return end
        local data = {
            wallpaperPath = self.wallpaperPath,
            clockY = self.clockY,
            clockScale = self.clockScale,
            clockAlpha = self.clockAlpha,
            clockStyle = self.clockStyle,
            clockFontIndex = self.clockFontIndex,
            clockColor = self.clockColor,
            wpHistory = self.wpHistory,
            widgets = self.activeWidgets,
            iconStyle = self.iconStyle,
            faceIdEnabled = self.faceIdEnabled,
            dockApps = self.dockApps,
            smsSoundIndex = self.smsSoundIndex,
            callSoundIndex = self.callSoundIndex,
            notificationSoundsEnabled = self.notificationSoundsEnabled == true,
            marketplaceSocialNotificationsEnabled = self.marketplaceSocialNotificationsEnabled == true
        }
        triggerServerEvent("phone:saveData", localPlayer, self.phoneNumber, data)
    end
end

local settingsGroups = {
    {
        { id = "airplane", name = "Uçak Modu", icon = "", color = tocolor(230, 126, 34, 255), type = "toggle", state = false }
    },
    {
        { id = "sounds", name = "Bildirim Sesi", icon = "", color = tocolor(231, 76, 60, 255), type = "link" },
        { id = "ringtone", name = "Zil Sesi", icon = "", color = tocolor(46, 204, 113, 255), type = "link" },
        { id = "notification_sounds", name = "Bildirim sesleri", icon = "", color = tocolor(255, 149, 0, 255), type = "toggle", state = false },
        { id = "marketplace_social_notifications", name = "Sahibinden/X bildirim", icon = "", color = tocolor(175, 82, 222, 255), type = "toggle", state = false }
    },
    {
        { id = "display", name = "Ekran Ayarları", icon = "", color = tocolor(52, 152, 219, 255), type = "link" },
        { id = "wallpaper", name = "Duvar Kağıdı", icon = "", color = tocolor(155, 89, 182, 255), type = "link" }
    },
    {
        { id = "faceid", name = "Face ID", icon = "", color = tocolor(52, 199, 89, 255), type = "toggle", state = true }
    },
    {
        { id = "reset", name = "Ayarları Sıfırla", icon = "", color = tocolor(231, 76, 60, 255), type = "action" }
    }
}

function renderSettings(phone, rtX, rtY)
    dxDrawRectangle(0, 0, phone.screenW, phone.screenH, tocolor(0, 0, 0, 255))

    for _, group in ipairs(settingsGroups) do
        for _, item in ipairs(group) do
            if item.id == "faceid" then
                item.state = (phone.faceIdEnabled == true)
            elseif item.id == "notification_sounds" then
                item.state = (phone.notificationSoundsEnabled == true)
            elseif item.id == "marketplace_social_notifications" then
                item.state = (phone.marketplaceSocialNotificationsEnabled == true)
            end
        end
    end

    local headerY = 45 + scrollY
    if headerY > 15 then
        dxDrawText("Ayarlar", 15, headerY, phone.screenW, headerY + 40, tocolor(255, 255, 255, 255), 1, phone.menuFonts.sfBold22, "left", "center")
    end

    local currentY = 85 + scrollY

    dxDrawSmoothRect(15, currentY, phone.screenW - 30, 35, tocolor(28, 28, 30, 255), 8)
    dxDrawText("", 25, currentY, 45, currentY + 35, tocolor(150, 150, 150, 255), 1, phone.menuFonts.icon, "left", "center")
    dxDrawText("Ara", 50, currentY, phone.screenW - 30, currentY + 35, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "left", "center")
    
    currentY = currentY + 40

    local isProfileHover = (rtX >= 15 and rtX <= phone.screenW - 15 and rtY >= currentY and rtY <= currentY + 70) and not activeSheet
    dxDrawSmoothRect(15, currentY, phone.screenW - 30, 70, isProfileHover and tocolor(38, 38, 40, 255) or tocolor(28, 28, 30, 255), 12)
    
    dxDrawSmoothRect(25, currentY + 10, 50, 50, tocolor(150, 150, 150, 255), 25)
    dxDrawText("", 25, currentY + 10, 75, currentY + 60, tocolor(255, 255, 255, 255), 1.5, phone.menuFonts.icon, "center", "center")
    
    dxDrawText(getPlayerName(localPlayer):gsub("_", " "), 82, currentY + 15, phone.screenW - 30, currentY + 35, tocolor(255, 255, 255, 255), 1, phone.menuFonts.sfBold, "left", "center")
    dxDrawText("Apple Kimliği, iCloud, Medya", 82, currentY + 35, phone.screenW - 40, currentY + 55, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "left", "center")

    currentY = currentY + 95

    local itemHeight = 45
    for groupIdx, group in ipairs(settingsGroups) do
        local groupHeight = #group * itemHeight
        dxDrawSmoothRect(15, currentY, phone.screenW - 30, groupHeight, tocolor(28, 28, 30, 255), 12)

        for i, item in ipairs(group) do
            local itemY = currentY + ((i - 1) * itemHeight)
            local isHover = (rtX >= 15 and rtX <= phone.screenW - 15 and rtY >= itemY and rtY <= itemY + itemHeight) and not activeSheet
            
            if isHover then dxDrawRectangle(15, itemY, phone.screenW - 30, itemHeight, tocolor(255, 255, 255, 10)) end

            dxDrawSmoothRect(25, itemY + 7, 30, 30, item.color, 8)
            dxDrawText(item.icon, 25, itemY + 7, 55, itemY + 37, tocolor(255, 255, 255, 255), 1, phone.menuFonts.icon, "center", "center")
            dxDrawText(item.name, 70, itemY, phone.screenW - 30, itemY + itemHeight, tocolor(255, 255, 255, 255), 1, phone.menuFonts.sfMedium, "left", "center")

            if item.type == "toggle" then
                local switchW, switchH = 45, 25
                local switchX, switchY = phone.screenW - 25 - switchW, itemY + 10
                dxDrawSmoothRect(switchX, switchY, switchW, switchH, item.state and tocolor(46, 204, 113, 255) or tocolor(60, 60, 65, 255), switchH/2)
                local circleS = 21
                local circleX = item.state and (switchX + switchW - circleS - 2) or (switchX + 2)
                dxDrawSmoothRect(circleX, switchY + 2, circleS, circleS, tocolor(255, 255, 255, 255), circleS/2)
                
            elseif item.type == "link" or item.type == "action" then
                local displayValue = item.value
                if item.id == "sounds" then displayValue = "Ses " .. tostring(phone.smsSoundIndex or 1)
                elseif item.id == "ringtone" then displayValue = "Ses " .. tostring(phone.callSoundIndex or 1) end

                if displayValue then
                    dxDrawText(displayValue, phone.screenW - 120, itemY, phone.screenW - 40, itemY + itemHeight, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "right", "center")
                end
                
                if item.type == "link" then
                    dxDrawText("", phone.screenW - 35, itemY, phone.screenW - 20, itemY + itemHeight, tocolor(100, 100, 100, 255), 1.2, phone.menuFonts.icon, "right", "center")
                end
            end

            if i < #group then dxDrawRectangle(70, itemY + itemHeight - 1, phone.screenW - 85, 1, tocolor(60, 60, 65, 255)) end
end
        currentY = currentY + groupHeight + 25
    end

    local totalContentHeight = currentY - scrollY
    if totalContentHeight > phone.screenH then
        minScroll = -(totalContentHeight - phone.screenH)
    else
        minScroll = 0
    end
    if scrollY < minScroll then scrollY = minScroll end

    if activeSheet then
        dxDrawRectangle(0, 0, phone.screenW, phone.screenH, tocolor(0, 0, 0, 180))

        local sheetH = 360
        local sheetY = phone.screenH - sheetH
        
        dxDrawSmoothRect(0, sheetY, phone.screenW, sheetH + 20, tocolor(25, 25, 25, 250), 25)
        dxDrawSmoothRect(phone.screenW/2 - 25, sheetY + 10, 50, 5, tocolor(60, 60, 60, 255), 2)
        
        local closeHover = (rtX >= phone.screenW - 45 and rtX <= phone.screenW - 15 and rtY >= sheetY + 15 and rtY <= sheetY + 45)
        dxDrawSmoothRect(phone.screenW - 45, sheetY + 15, 30, 30, closeHover and tocolor(50, 50, 50, 255) or tocolor(30, 30, 30, 255), 15)
        dxDrawText("✖", phone.screenW - 45, sheetY + 15, phone.screenW - 15, sheetY + 45, tocolor(150, 150, 150, 255), 0.8, phone.menuFonts.sfMedium2, "center", "center")

        local panelTitle = (activeSheet == "sms") and "Bildirim Sesleri" or "Zil Sesleri"
        dxDrawText(panelTitle, 0, sheetY + 15, phone.screenW, sheetY + 45, tocolor(255,255,255,255), 1, phone.menuFonts.sfBold, "center", "center")

        local startY = sheetY + 60
        local activeSnd = (activeSheet == "sms") and (phone.smsSoundIndex or 1) or (phone.callSoundIndex or 1)
        local prefixStr = (activeSheet == "sms") and "SMS Sesi " or "Zil Sesi "

        for i = 1, 7 do
            local itemY = startY + ((i - 1) * 40)
            local sHover = (rtX >= 20 and rtX <= phone.screenW - 20 and rtY >= itemY and rtY <= itemY + 35)
            
            dxDrawSmoothRect(20, itemY, phone.screenW - 40, 35, sHover and tocolor(50, 50, 50, 255) or tocolor(35, 35, 35, 255), 8)
            
            local textColor = (activeSnd == i) and tocolor(46, 204, 113, 255) or tocolor(230, 230, 230, 255)
            dxDrawText(prefixStr .. i, 35, itemY, phone.screenW - 40, itemY + 35, textColor, 1, phone.menuFonts.sfMedium2, "left", "center")
            
            if activeSnd == i then
                dxDrawText("", phone.screenW - 45, itemY, phone.screenW - 30, itemY + 35, tocolor(46, 204, 113, 255), 1, phone.menuFonts.iconSmall, "right", "center")
            end
        end
    end
end

function clickSettings(phone, button, state, rtX, rtY)
    if button ~= "left" or state ~= "down" then return end

    if activeSheet then
        local sheetH = 360
        local sheetY = phone.screenH - sheetH
        
        if rtY < sheetY or (rtX >= phone.screenW - 45 and rtX <= phone.screenW - 15 and rtY >= sheetY + 15 and rtY <= sheetY + 45) then
            activeSheet = nil
            if isElement(currentPreviewSound) then destroyElement(currentPreviewSound) end
            return
        end

        local startY = sheetY + 60
        for i = 1, 7 do
            local itemY = startY + ((i - 1) * 40)
            if rtX >= 20 and rtX <= phone.screenW - 20 and rtY >= itemY and rtY <= itemY + 35 then
                
                local previewPath = ""
                
                if activeSheet == "sms" then
                    phone.smsSoundIndex = i
                    previewPath = "sounds/sms" .. i .. ".mp3"
                elseif activeSheet == "call" then
                    phone.callSoundIndex = i
                    previewPath = "sounds/call" .. i .. ".mp3"
                end
                
                if phone.saveSettings then phone:saveSettings() end
                
                if isElement(currentPreviewSound) then destroyElement(currentPreviewSound) end
                if fileExists(previewPath) then currentPreviewSound = playSound(previewPath, false) end
                
                return
            end
        end
        return
    end

    local currentY = 85 + scrollY + 40 
    
    if rtX >= 15 and rtX <= phone.screenW - 15 and rtY >= currentY and rtY <= currentY + 70 then
        phone:showIslandNotification("info", "Apple Kimliği", "Hesap detayları şu an devre dışı.", 3000)
        return
    end

    currentY = currentY + 95

    local itemHeight = 45
    for groupIdx, group in ipairs(settingsGroups) do
        for i, item in ipairs(group) do
            local itemY = currentY + ((i - 1) * itemHeight)
            
            if rtX >= 15 and rtX <= phone.screenW - 15 and rtY >= itemY and rtY <= itemY + itemHeight then
                
                if item.type == "toggle" then
                    item.state = not item.state
                    
                    if item.id == "airplane" then
                        setElementData(localPlayer, "phone:airplaneMode", item.state)

                        if item.state then
                            phone:showIslandNotification("success", item.name, "Uçak Modu açıldı.", 3000)
                        else
                            phone:showIslandNotification("warning", item.name, "Uçak Modu kapatıldı.", 3000)
                        end
                        
                    elseif item.id == "faceid" then
                        phone.faceIdEnabled = item.state

                        if phone.saveSettings then phone:saveSettings() end

                        if item.state then
                            phone:showIslandNotification("success", item.name, "Face ID aktif edildi.", 3000)
                        else
                            phone:showIslandNotification("warning", item.name, "Face ID devre disi.", 3000)
                        end
                    elseif item.id == "notification_sounds" then
                        phone.notificationSoundsEnabled = item.state
                        setElementData(localPlayer, "phone:notificationSoundsEnabled", item.state)
                        triggerServerEvent("phone:saveNotificationSounds", localPlayer, phone.phoneNumber, item.state)

                        if item.state then
                            phone:showIslandNotification("success", item.name, "Bildirim sesleri acildi.", 3000)
                        else
                            phone:showIslandNotification("warning", item.name, "Bildirim sesleri kapatildi.", 3000)
                        end
                    elseif item.id == "marketplace_social_notifications" then
                        phone.marketplaceSocialNotificationsEnabled = item.state
                        setElementData(localPlayer, "phone:marketplaceSocialNotificationsEnabled", item.state)
                        triggerServerEvent("phone:saveMarketplaceSocialNotifications", localPlayer, phone.phoneNumber, item.state)

                        if item.state then
                            phone:showIslandNotification("success", item.name, "Sahibinden/X bildirimleri acildi.", 3000)
                        else
                            phone:showIslandNotification("warning", item.name, "Sahibinden/X bildirimleri kapatildi.", 3000)
                        end
                    end
                
                elseif item.type == "action" then
                    if item.id == "reset" then
                        phone.wallpaperPath = "images/wp1.png"
                        phone.clockY = 49.0
                        phone.clockScale = 0.6
                        phone.clockAlpha = 255
                        phone.clockStyle = 1
                        phone.clockFontIndex = 4
                        phone.clockColor = {255, 255, 255}
                        phone.iconStyle = "solid"
                        phone.smsSoundIndex = 1
                        phone.callSoundIndex = 1
                        phone.faceIdEnabled = true
                        phone.notificationSoundsEnabled = false
                        phone.marketplaceSocialNotificationsEnabled = false
                        setElementData(localPlayer, "phone:airplaneMode", false)
                        setElementData(localPlayer, "phone:notificationSoundsEnabled", false)
                        setElementData(localPlayer, "phone:marketplaceSocialNotificationsEnabled", false)
                        
                        phone.needsBlurUpdate = true
                        
                        if phone.saveSettings then 
                            phone:saveSettings() 
                        end
                        triggerServerEvent("phone:saveNotificationSounds", localPlayer, phone.phoneNumber, false)
                        triggerServerEvent("phone:saveMarketplaceSocialNotifications", localPlayer, phone.phoneNumber, false)
                        
                        phone:showIslandNotification("success", "Ayarlar", "Telefon ayarları sıfırlandı.", 3000)
                        if fileExists("sounds/click.mp3") then
                            playSound("sounds/click.mp3")
                        end
                    end
                
                elseif item.type == "link" then
                    if item.id == "wallpaper" then
                        phone.currentScreen = "home" 
                        phone.lastScreen = "settings"
                        phone.screenAnimState = "idle" 
                        
                        phone.isLocked = true
                        phone.dragOffset = 0
                        phone.isEditingLock = true
                        phone.isGalleryOpen = true   
                        phone.needsBlurUpdate = true
                        phone.openedFromSettings = true 
                    
                    elseif item.id == "display" then
                        phone.currentScreen = "home"
                        phone.lastScreen = "settings"
                        phone.screenAnimState = "idle" 
                        
                        phone.isLocked = true
                        phone.dragOffset = 0
                        phone.isEditingLock = true
                        phone.editPanelVisible = true
                        phone.editPanelAnimState = "showing"
                        phone.editPanelAnimTick = getTickCount()
                        phone.needsBlurUpdate = true
                        phone.openedFromSettings = true 
                        
                    elseif item.id == "sounds" then
                        activeSheet = "sms"
                    elseif item.id == "ringtone" then
                        activeSheet = "call"
                    else
                        phone:showIslandNotification("info", item.name, "Bu menü şu an yapım aşamasında.", 3000)
                    end
                end
                return
            end
        end
        currentY = currentY + (#group * itemHeight) + 25
    end
end

addEventHandler("onClientKey", root, function(button, press)
    if not myPhone or not myPhone.isOpen or myPhone.currentScreen ~= "settings" then return end
    if activeSheet then return end 

    if press then
        if button == "mouse_wheel_down" then scrollY = math.max(minScroll, scrollY - 40)
        elseif button == "mouse_wheel_up" then scrollY = math.min(0, scrollY + 40) end
    end
end)

addEventHandler("phone:receiveData", root, function(phoneNumber, dbData)
    if not myPhone then return end
    local enabled = parseSavedBool(dbData and dbData.notificationSoundsEnabled, false)
    local marketplaceSocialEnabled = parseSavedBool(dbData and dbData.marketplaceSocialNotificationsEnabled, false)

    myPhone.notificationSoundsEnabled = enabled
    setElementData(localPlayer, "phone:notificationSoundsEnabled", enabled)
    myPhone.marketplaceSocialNotificationsEnabled = marketplaceSocialEnabled
    setElementData(localPlayer, "phone:marketplaceSocialNotificationsEnabled", marketplaceSocialEnabled)
end)
