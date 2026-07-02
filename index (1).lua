BusinessClient = {}
BusinessClient.__index = BusinessClient

function BusinessClient:new()
    local obj = setmetatable({}, self)
    
    obj.screenW, obj.screenH = guiGetScreenSize()
    obj.fonts = {
        small = exports.gold_library:getFont("sf-medium", 8) or "default",
        normal = exports.gold_library:getFont("sf-medium", 10) or "default-bold",
        medium = exports.gold_library:getFont("sf-medium", 11) or "default-bold",
        bold = exports.gold_library:getFont("sf-bold", 10) or "default-bold",
        header = exports.gold_library:getFont("sf-bold", 13) or "default-bold"
    }
    
    obj.serverLogoPath = Config.UI.serverLogo 
    obj.defaultLogoPath = Config.UI.defaultLogo 
    obj.placeholders = Config.UI.placeholders

    obj.state = {
        activePanel = nil,
        adminData = {}, activeBizData = {}, myBizList = {}, currentBizIndex = 1,
        createdBlips = {}, downloadedImages = {}, fetchedOwnerName = nil, fetchedOwnerId = nil,
        fetchedInteriors = {}, selectedInteriorId = 0, scrollOffset = 0, interiorScrollOffset = 0,
        isInteriorEnabled = false, emptyFieldsError = {}, logoErrorText = nil, currentBizStatus = 1, fetchTimer = nil,
        animStartTime = 0, ANIM_DURATION = Config.UI.animDuration,
        hiddenEdits = {}, clickAreas = {},
        cx = 0, cy = 0
    }

    obj:initEvents()
    return obj
end

function BusinessClient:getAnimColor(r, g, b, a)
    local progress = math.min((getTickCount() - self.state.animStartTime) / self.state.ANIM_DURATION, 1)
    return tocolor(r, g, b, (a or 255) * progress)
end

function BusinessClient:isCursorInArea(bounds)
    if not bounds then return false end
    return (self.state.cx >= bounds[1] and self.state.cx <= bounds[1] + bounds[3] and self.state.cy >= bounds[2] and self.state.cy <= bounds[2] + bounds[4])
end

function BusinessClient:getHoverColor(bounds, defaultColor, hoverColor)
    if self:isCursorInArea(bounds) then return hoverColor end
    return defaultColor
end

function BusinessClient:createHiddenEdit(id, x, y, w, h)
    self.state.hiddenEdits[id] = guiCreateEdit(x, y, w, h, "", false)
    guiSetAlpha(self.state.hiddenEdits[id], 0)
end

function BusinessClient:destroyHiddenEdits()
    for k, v in pairs(self.state.hiddenEdits) do
        if isElement(v) then 
            destroyElement(v) 
        end
    end
    self.state.hiddenEdits = {}
end

function BusinessClient:initEvents()
    addEventHandler("onClientRender", root, function() self:onRender() end)
    addEventHandler("onClientClick", root, function(b, s, ax, ay) self:onClick(b, s, ax, ay) end)
    addEventHandler("onClientGUIChanged", root, function() self:onGUIChange(source) end)

    addEventHandler("onClientKey", root, function(button, press)
        if press and self.state.activePanel then
            if button == "mouse_wheel_up" then
                self:onScroll(1)
            elseif button == "mouse_wheel_down" then
                self:onScroll(-1)
            end
        end
    end)

    addEvent("business:receiveOwnerData", true)
    addEventHandler("business:receiveOwnerData", root, function(...) self:receiveOwnerData(...) end)
    
    addEvent("business:showAdminPanel", true)
    addEventHandler("business:showAdminPanel", root, function(...) self:showAdminPanel(...) end)
    
    addEvent("business:showActiveBusinesses", true)
    addEventHandler("business:showActiveBusinesses", root, function(...) self:showActiveBusinesses(...) end)
    
    addEvent("business:showSettingsPanel", true)
    addEventHandler("business:showSettingsPanel", root, function(...) self:showSettingsPanel(...) end)
    
    addEvent("business:receiveImagePixels", true)
    addEventHandler("business:receiveImagePixels", root, function(...) self:receiveImagePixels(...) end)
    
    addEvent("business:receiveImageError", true)
    addEventHandler("business:receiveImageError", root, function(...) self:receiveImageError(...) end)
    
    addEvent("business:syncLiveSettings", true)
    addEventHandler("business:syncLiveSettings", root, function(...) self:syncLiveSettings(...) end)

    addEventHandler("onClientElementDataChange", root, function(dataName, oldValue, newValue)
        if dataName == "gpsDestination" and newValue == nil then
            if source == localPlayer or (getPedOccupiedVehicle(localPlayer) and source == getPedOccupiedVehicle(localPlayer)) then
                self:clearAllBlips()
            end
        end
    end)
end

function BusinessClient:onGUIChange(sourceElement)
    if sourceElement == self.state.hiddenEdits["owner"] then
        local txt = guiGetText(sourceElement)
        if self.state.fetchTimer and isTimer(self.state.fetchTimer) then killTimer(self.state.fetchTimer) end
        
        self.state.fetchedOwnerName = "Sorgulanıyor..."
        self.state.fetchedInteriors = {}
        self.state.selectedInteriorId = 0
        self.state.interiorScrollOffset = 0 
        self.state.fetchedOwnerId = nil 
        if isElement(self.state.hiddenEdits["phone"]) then guiSetText(self.state.hiddenEdits["phone"], "") end
        
        local id = tonumber(txt)
        if id then
            self.state.fetchTimer = setTimer(function()
                triggerServerEvent("business:getOwnerData", localPlayer, id)
            end, 500, 1)
        else
            self.state.fetchedOwnerName = nil
        end
    end
    
    if sourceElement == self.state.hiddenEdits["set_fee"] then
        local text = guiGetText(sourceElement)
        local cleanText = string.gsub(text, "[^%d]", "")
        if text ~= cleanText then
            guiSetText(sourceElement, cleanText)
        end
        
    elseif sourceElement == self.state.hiddenEdits["set_open"] or sourceElement == self.state.hiddenEdits["set_close"] then
        local text = guiGetText(sourceElement)
        local cleanText = string.gsub(text, "[^%d:]", "")
        
        if string.len(cleanText) > 5 then
            cleanText = string.sub(cleanText, 1, 5)
        end

        if text ~= cleanText then
            guiSetText(sourceElement, cleanText)
        end
    end
end

function BusinessClient:receiveOwnerData(id, name, ints, phoneNum)
    self.state.fetchedOwnerId = id; self.state.fetchedOwnerName = name; self.state.fetchedInteriors = ints or {}
    self.state.selectedInteriorId = 0; self.state.interiorScrollOffset = 0
    if phoneNum and phoneNum ~= "" and isElement(self.state.hiddenEdits["phone"]) then guiSetText(self.state.hiddenEdits["phone"], phoneNum) end
end

function BusinessClient:onRender()
    if not self.state.activePanel then return end
    
    if isCursorShowing() then
        local rx, ry = getCursorPosition()
        self.state.cx, self.state.cy = rx * self.screenW, ry * self.screenH
    else
        self.state.cx, self.state.cy = -1, -1
    end
    
    self.state.clickAreas = {}

    if self.state.activePanel == "admin" then self:renderAdmin()
    elseif self.state.activePanel == "activeBiz" then self:renderActiveBiz()
    elseif self.state.activePanel == "settings" then self:renderSettings() end
end

function BusinessClient:renderAdmin()
    local panelW, panelH = self.screenW * 0.42, self.screenH * 0.75
    local panelX, panelY = (self.screenW - panelW) / 2, (self.screenH - panelH) / 2
    
    dxDrawRectangle(panelX - 2, panelY - 2, panelW + 4, panelH + 4, self:getAnimColor(0, 0, 0, 120), false)
    dxDrawRectangle(panelX, panelY, panelW, panelH, self:getAnimColor(25, 25, 25, 250), false)
    dxDrawRectangle(panelX, panelY, panelW, self.screenH * 0.05, self:getAnimColor(20, 20, 20, 255), false)
    dxDrawRectangle(panelX, panelY + self.screenH * 0.05, panelW, 2, self:getAnimColor(70, 70, 70, 200), false)
    
    if fileExists(self.serverLogoPath) then
        dxDrawImage(panelX + self.screenW * 0.005, panelY + self.screenH * 0.01, self.screenW * 0.015, self.screenH * 0.03, self.serverLogoPath, 0, 0, 0, self:getAnimColor(255, 255, 255, 255))
    end
    dxDrawText("İşyeri Oluşturma", panelX + self.screenW * 0.025, panelY, panelX + panelW, panelY + self.screenH * 0.05, self:getAnimColor(220, 220, 220, 255), 1, self.fonts.header, "left", "center")

    dxDrawText("Koordinat (XYZ): " .. self.state.adminData.x .. ", " .. self.state.adminData.y .. ", " .. self.state.adminData.z, panelX + self.screenW * 0.015, panelY + self.screenH * 0.065, self.screenW * 0.64, self.screenH * 0.35, self:getAnimColor(150, 150, 150, 255), 1, self.fonts.small, "left", "top")
    
    self.state.clickAreas["copyCoords"] = {panelX + self.screenW * 0.17, panelY + self.screenH * 0.06, self.screenW * 0.05, self.screenH * 0.03}
    dxDrawRectangle(self.state.clickAreas["copyCoords"][1], self.state.clickAreas["copyCoords"][2], self.state.clickAreas["copyCoords"][3], self.state.clickAreas["copyCoords"][4], self:getHoverColor(self.state.clickAreas["copyCoords"], self:getAnimColor(60, 60, 60, 255), self:getAnimColor(90, 90, 90, 255)), false)
    dxDrawText("Kopyala", self.state.clickAreas["copyCoords"][1], self.state.clickAreas["copyCoords"][2], self.state.clickAreas["copyCoords"][1] + self.state.clickAreas["copyCoords"][3], self.state.clickAreas["copyCoords"][2] + self.state.clickAreas["copyCoords"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.small, "center", "center")

    local startY = panelY + self.screenH * 0.11
    local gap = self.screenH * 0.065
    local fields = {
        {"İşyeri Tipi:", "type"}, {"İşyeri İsmi:", "name"}, {"Oyuncu ID:", "owner"},
        {"Logo Linki:", "logo"}, {"Telefon No:", "phone"}, {"Col Çapı:", "colSize"}
    }

    for i, field in ipairs(fields) do
        local label = field[1]; local key = field[2]
        dxDrawText(label, panelX + self.screenW * 0.015, startY, panelX + self.screenW * 0.10, startY + gap, self:getAnimColor(200, 200, 200, 255), 1, self.fonts.normal, "left", "top")
        
 if self.state.emptyFieldsError[key] and key ~= "logo" then
            dxDrawText("Zorunlu Alan!", panelX + self.screenW * 0.10, startY - self.screenH * 0.018, panelX + self.screenW * 0.23, startY, self:getAnimColor(250, 80, 80, 255), 1, self.fonts.small, "left", "center")
        end
        local editW = self.screenW * 0.14
        dxDrawRectangle(panelX + self.screenW * 0.10, startY - self.screenH * 0.005, editW, self.screenH * 0.03, self:getAnimColor(35, 35, 35, 255), false)
        dxDrawRectangle(panelX + self.screenW * 0.10, startY + self.screenH * 0.025, editW, 1, self:getAnimColor(100, 100, 100, 150), false)
        
        if isElement(self.state.hiddenEdits[key]) then
            local text = guiGetText(self.state.hiddenEdits[key])
            if text == "" then
                local tColor = self:getAnimColor(120, 120, 120, 150)
                dxDrawText(self.placeholders[key] or "", panelX + self.screenW * 0.105, startY - self.screenH * 0.005, panelX + self.screenW * 0.23, startY + self.screenH * 0.025, tColor, 1, self.fonts.small, "left", "center", true)
            else
                dxDrawText(text, panelX + self.screenW * 0.105, startY - self.screenH * 0.005, panelX + self.screenW * 0.23, startY + self.screenH * 0.025, self:getAnimColor(255, 255, 255, 255), 1, self.fonts.normal, "left", "center", true)
            end
        end
        
        if key == "owner" and self.state.fetchedOwnerName then
            local pColor = (self.state.fetchedOwnerName == "Bulunamadı" or self.state.fetchedOwnerName == "Oyuncu Bulunamadı") and self:getAnimColor(200, 80, 80, 255) or self:getAnimColor(100, 200, 100, 255)
            dxDrawText(self.state.fetchedOwnerName, panelX + self.screenW * 0.10, startY + self.screenH * 0.03, panelX + self.screenW * 0.24, startY + self.screenH * 0.05, pColor, 1, self.fonts.small, "left", "center")
        end

        if key == "logo" then
            self.state.clickAreas["preview_logo"] = {panelX + self.screenW * 0.245, startY - self.screenH * 0.005, self.screenW * 0.04, self.screenH * 0.03}
            dxDrawRectangle(self.state.clickAreas["preview_logo"][1], self.state.clickAreas["preview_logo"][2], self.state.clickAreas["preview_logo"][3], self.state.clickAreas["preview_logo"][4], self:getHoverColor(self.state.clickAreas["preview_logo"], self:getAnimColor(50, 50, 50, 255), self:getAnimColor(80, 80, 80, 255)))
            dxDrawText("Önizle", self.state.clickAreas["preview_logo"][1], self.state.clickAreas["preview_logo"][2], self.state.clickAreas["preview_logo"][1] + self.state.clickAreas["preview_logo"][3], self.state.clickAreas["preview_logo"][2] + self.state.clickAreas["preview_logo"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.small, "center", "center")
        end
        startY = startY + gap
    end

    local intListY = panelY + self.screenH * 0.52
    dxDrawRectangle(panelX + self.screenW * 0.015, intListY, self.screenW * 0.25, self.screenH * 0.14, self:getAnimColor(30, 30, 30, 255))
    
    self.state.clickAreas["toggleIntBox"] = {panelX + self.screenW * 0.015, intListY - self.screenH * 0.025, self.screenW * 0.012, self.screenH * 0.02}
    dxDrawRectangle(self.state.clickAreas["toggleIntBox"][1], self.state.clickAreas["toggleIntBox"][2], self.state.clickAreas["toggleIntBox"][3], self.state.clickAreas["toggleIntBox"][4], self:getAnimColor(40, 40, 40, 255))
    
    if self.state.isInteriorEnabled then dxDrawText("✔", self.state.clickAreas["toggleIntBox"][1], self.state.clickAreas["toggleIntBox"][2], self.state.clickAreas["toggleIntBox"][1] + self.state.clickAreas["toggleIntBox"][3], self.state.clickAreas["toggleIntBox"][2] + self.state.clickAreas["toggleIntBox"][4], self:getAnimColor(80, 220, 80, 255), 1, self.fonts.small, "center", "center") end
    dxDrawText("İnterior Bağla (Aç/Kapat)", panelX + self.screenW * 0.030, intListY - self.screenH * 0.025, panelX + self.screenW * 0.25, intListY - self.screenH * 0.005, self:getAnimColor(180, 180, 180, 255), 1, self.fonts.small, "left", "center")

    if self.state.isInteriorEnabled then
        if #self.state.fetchedInteriors > 0 then
            local intY = intListY + self.screenH * 0.005
            local maxVis = 4
            local startIdx = self.state.interiorScrollOffset + 1
            local endIdx = math.min(#self.state.fetchedInteriors, startIdx + maxVis - 1)
            
            if #self.state.fetchedInteriors > maxVis then
                local sH = self.screenH * 0.13
                dxDrawRectangle(panelX + self.screenW * 0.258, intListY + self.screenH * 0.005, 4, sH, self:getAnimColor(15, 15, 15, 255))
                local thumbH = math.max(self.screenH * 0.02, (maxVis / #self.state.fetchedInteriors) * sH)
                local thumbY = (intListY + self.screenH * 0.005) + (self.state.interiorScrollOffset / (#self.state.fetchedInteriors - maxVis)) * (sH - thumbH)
                dxDrawRectangle(panelX + self.screenW * 0.258, thumbY, 4, thumbH, self:getAnimColor(80, 180, 80, 255))
            end

            for i = startIdx, endIdx do
                local int = self.state.fetchedInteriors[i]
                if int then
                    self.state.clickAreas["int_"..int.id] = {panelX + self.screenW * 0.02, intY, self.screenW * 0.235, self.screenH * 0.028}
                    local bg = (self.state.selectedInteriorId == int.id) and self:getAnimColor(60, 120, 60, 255) or (self:isCursorInArea(self.state.clickAreas["int_"..int.id]) and self:getAnimColor(50, 50, 50, 255) or self:getAnimColor(35, 35, 35, 255))
                    dxDrawRectangle(self.state.clickAreas["int_"..int.id][1], self.state.clickAreas["int_"..int.id][2], self.state.clickAreas["int_"..int.id][3], self.state.clickAreas["int_"..int.id][4], bg)
                    dxDrawText("ID: " .. int.id .. " - " .. int.name, self.state.clickAreas["int_"..int.id][1] + self.screenW * 0.005, self.state.clickAreas["int_"..int.id][2], self.state.clickAreas["int_"..int.id][1] + self.state.clickAreas["int_"..int.id][3], self.state.clickAreas["int_"..int.id][2] + self.state.clickAreas["int_"..int.id][4], self:getAnimColor(230, 230, 230, 255), 1, self.fonts.small, "left", "center", true)
                    intY = intY + self.screenH * 0.032
                end
            end
        else
            dxDrawText("Kayıtlı interior bulunamadı.", panelX + self.screenW * 0.015, intListY, panelX + self.screenW * 0.265, intListY + self.screenH * 0.14, self:getAnimColor(150, 80, 80, 255), 1, self.fonts.small, "center", "center")
        end
    else
        dxDrawText("İnterior bağlantısı kapalı.\nSeçim yapmak için işaretleyin.", panelX + self.screenW * 0.015, intListY, panelX + self.screenW * 0.265, intListY + self.screenH * 0.14, self:getAnimColor(100, 100, 100, 255), 1, self.fonts.small, "center", "center")
    end

    local previewX = panelX + self.screenW * 0.285
    dxDrawText("Logo Önizlemesi", previewX, panelY + self.screenH * 0.065, previewX + self.screenW * 0.12, panelY + self.screenH * 0.14, self:getAnimColor(150, 150, 150, 255), 1, self.fonts.normal, "center", "top")
    dxDrawRectangle(previewX, panelY + self.screenH * 0.09, self.screenW * 0.12, self.screenH * 0.15, self:getAnimColor(15, 15, 15, 255))
    
    if self.state.downloadedImages["logo"] and self.state.downloadedImages["logo"] ~= "loading" then 
        dxDrawImage(previewX, panelY + self.screenH * 0.09, self.screenW * 0.12, self.screenH * 0.15, self.state.downloadedImages["logo"], 0, 0, 0, self:getAnimColor(255, 255, 255, 255)) 
    elseif self.state.downloadedImages["logo"] == nil and fileExists(self.defaultLogoPath) then
        dxDrawImage(previewX, panelY + self.screenH * 0.09, self.screenW * 0.12, self.screenH * 0.15, self.defaultLogoPath, 0, 0, 0, self:getAnimColor(255, 255, 255, 255))
    end


    if self.state.logoErrorText then
        local textY = panelY + self.screenH * 0.245 
        dxDrawText(self.state.logoErrorText, previewX, textY, previewX + self.screenW * 0.12, textY + self.screenH * 0.05, self:getAnimColor(250, 80, 80, 255), 1, self.fonts.small, "center", "top", true, true)
    end


    self.state.clickAreas["createBiz"] = {panelX + self.screenW * 0.07, panelY + panelH - self.screenH * 0.06, self.screenW * 0.12, self.screenH * 0.04}
    dxDrawRectangle(self.state.clickAreas["createBiz"][1], self.state.clickAreas["createBiz"][2], self.state.clickAreas["createBiz"][3], self.state.clickAreas["createBiz"][4], self:getHoverColor(self.state.clickAreas["createBiz"], self:getAnimColor(60, 110, 60, 255), self:getAnimColor(80, 140, 80, 255)), false)
    dxDrawText("İşyerini Oluştur", self.state.clickAreas["createBiz"][1], self.state.clickAreas["createBiz"][2], self.state.clickAreas["createBiz"][1] + self.state.clickAreas["createBiz"][3], self.state.clickAreas["createBiz"][2] + self.state.clickAreas["createBiz"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.medium, "center", "center")

    self.state.clickAreas["closeAdmin"] = {panelX + self.screenW * 0.23, panelY + panelH - self.screenH * 0.06, self.screenW * 0.12, self.screenH * 0.04}
    dxDrawRectangle(self.state.clickAreas["closeAdmin"][1], self.state.clickAreas["closeAdmin"][2], self.state.clickAreas["closeAdmin"][3], self.state.clickAreas["closeAdmin"][4], self:getHoverColor(self.state.clickAreas["closeAdmin"], self:getAnimColor(110, 50, 50, 255), self:getAnimColor(140, 70, 70, 255)), false)
    dxDrawText("İptal Et", self.state.clickAreas["closeAdmin"][1], self.state.clickAreas["closeAdmin"][2], self.state.clickAreas["closeAdmin"][1] + self.state.clickAreas["closeAdmin"][3], self.state.clickAreas["closeAdmin"][2] + self.state.clickAreas["closeAdmin"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.medium, "center", "center")
end

function BusinessClient:renderActiveBiz()
    local panelW, panelH = self.screenW * 0.60, self.screenH * 0.75
    local panelX, panelY = (self.screenW - panelW) / 2, (self.screenH - panelH) / 2
    
    dxDrawRectangle(panelX - 2, panelY - 2, panelW + 4, panelH + 4, self:getAnimColor(0, 0, 0, 120), false)
    dxDrawRectangle(panelX, panelY, panelW, panelH, self:getAnimColor(25, 25, 25, 250), false)
    dxDrawRectangle(panelX, panelY, panelW, self.screenH * 0.05, self:getAnimColor(20, 20, 20, 255), false)
    dxDrawRectangle(panelX, panelY + self.screenH * 0.05, panelW, 2, self:getAnimColor(70, 70, 70, 200), false)

    if fileExists(self.serverLogoPath) then dxDrawImage(panelX + self.screenW * 0.005, panelY + self.screenH * 0.01, self.screenW * 0.016, self.screenH * 0.03, self.serverLogoPath, 0, 0, 0, self:getAnimColor(255, 255, 255, 255)) end
    dxDrawText("Aktif İşyerleri", panelX + self.screenW * 0.025, panelY, panelX + panelW, panelY + self.screenH * 0.05, self:getAnimColor(220, 220, 220, 255), 1, self.fonts.header, "left", "center")

    self.state.clickAreas["closeActiveBiz"] = {panelX + panelW - self.screenW * 0.03, panelY + self.screenH * 0.01, self.screenW * 0.02, self.screenH * 0.03}
    dxDrawRectangle(self.state.clickAreas["closeActiveBiz"][1], self.state.clickAreas["closeActiveBiz"][2], self.state.clickAreas["closeActiveBiz"][3], self.state.clickAreas["closeActiveBiz"][4], self:getHoverColor(self.state.clickAreas["closeActiveBiz"], self:getAnimColor(150, 50, 50, 255), self:getAnimColor(200, 70, 70, 255)))
    dxDrawText("X", self.state.clickAreas["closeActiveBiz"][1], self.state.clickAreas["closeActiveBiz"][2], self.state.clickAreas["closeActiveBiz"][1] + self.state.clickAreas["closeActiveBiz"][3], self.state.clickAreas["closeActiveBiz"][2] + self.state.clickAreas["closeActiveBiz"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.normal, "center", "center")

    local maxRows = math.ceil(#self.state.activeBizData / 2)
    if maxRows > 4 then
        local sH = self.screenH * 0.65
        dxDrawRectangle(panelX + panelW - self.screenW * 0.005, panelY + self.screenH * 0.07, 4, sH, self:getAnimColor(15, 15, 15, 255))
        local thumbH = math.max(self.screenH * 0.02, (4 / maxRows) * sH)
        local thumbY = (panelY + self.screenH * 0.07) + (self.state.scrollOffset / (maxRows - 4)) * (sH - thumbH)
        dxDrawRectangle(panelX + panelW - self.screenW * 0.005, thumbY, 4, thumbH, self:getAnimColor(80, 180, 80, 255))
    end

    local startIdx = (self.state.scrollOffset * 2) + 1
    for i = startIdx, startIdx + 7 do
        local biz = self.state.activeBizData[i]
        if not biz then break end 
        
        local col = (i - 1) % 2
        local row = math.floor((i - startIdx) / 2)
        local cardX = (panelX + (panelW - (panelW * 0.48 * 2 + panelW * 0.02)) / 2) + col * (panelW * 0.48 + panelW * 0.02)
        local cardY = panelY + self.screenH * 0.07 + row * (self.screenH * 0.15 + self.screenH * 0.015)

        local lId = "logo_"..biz.id
        if biz.logo_url and string.len(biz.logo_url) > 5 and not self.state.downloadedImages[lId] then
            self.state.downloadedImages[lId] = "loading"
            triggerServerEvent("business:fetchImage", localPlayer, biz.logo_url, lId)
        end

        dxDrawRectangle(cardX, cardY, panelW * 0.48, self.screenH * 0.15, self:getAnimColor(35, 35, 35, 255)) 
        dxDrawRectangle(cardX, cardY + self.screenH * 0.15 - 2, panelW * 0.48, 2, self:getAnimColor(60, 60, 60, 255)) 
        
        local lSize = self.screenH * 0.15 * 0.8
        dxDrawRectangle(cardX + self.screenW * 0.005, cardY + (self.screenH * 0.15 - lSize) / 2, lSize, lSize, self:getAnimColor(20, 20, 20, 255))
        
        if isElement(self.state.downloadedImages[lId]) then dxDrawImage(cardX + self.screenW * 0.005, cardY + (self.screenH * 0.15 - lSize) / 2, lSize, lSize, self.state.downloadedImages[lId], 0, 0, 0, self:getAnimColor(255, 255, 255, 255)) 
        elseif fileExists(self.defaultLogoPath) then dxDrawImage(cardX + self.screenW * 0.005, cardY + (self.screenH * 0.15 - lSize) / 2, lSize, lSize, self.defaultLogoPath, 0, 0, 0, self:getAnimColor(255, 255, 255, 255)) end

        local tX = cardX + self.screenW * 0.005 + lSize + self.screenW * 0.01
        dxDrawText(biz.name, tX, cardY + self.screenH * 0.02, cardX + panelW * 0.48, cardY + self.screenH * 0.15, self:getAnimColor(255, 255, 255, 255), 1, self.fonts.bold, "left", "top")
        dxDrawText("İşyeri ID: " .. biz.id, tX, cardY + self.screenH * 0.048, cardX + panelW * 0.48, cardY + self.screenH * 0.15, self:getAnimColor(170, 170, 170, 255), 1, self.fonts.small, "left", "top")
        dxDrawText("İnterior: " .. (biz.int_name or "Yok") .. " (#" .. (biz.interior_id or 0) .. ")", tX, cardY + self.screenH * 0.065, cardX + panelW * 0.48, cardY + self.screenH * 0.15, self:getAnimColor(170, 170, 170, 255), 1, self.fonts.small, "left", "top")
        dxDrawText("Sahip: " .. (biz.owner_name or "Bilinmiyor"), tX, cardY + self.screenH * 0.082, cardX + panelW * 0.48, cardY + self.screenH * 0.15, self:getAnimColor(170, 170, 170, 255), 1, self.fonts.small, "left", "top")

        local bW, bH = self.screenW * 0.035, self.screenH * 0.025
        local bx = cardX + panelW * 0.48 - bW - self.screenW * 0.005
        dxDrawRectangle(bx, cardY + self.screenH * 0.01, bW, bH, biz.status == 1 and self:getAnimColor(40, 180, 80, 255) or self:getAnimColor(180, 40, 40, 255))
        dxDrawText(biz.status == 1 and "Açık" or "Kapalı", bx, cardY + self.screenH * 0.01, bx + bW, cardY + self.screenH * 0.01 + bH, self:getAnimColor(255, 255, 255, 255), 1, self.fonts.small, "center", "center")

        local btnLocX = cardX + panelW * 0.48 - self.screenW * 0.01 - self.screenW * 0.04
        self.state.clickAreas["blip_"..biz.id] = {btnLocX, cardY + self.screenH * 0.15 - self.screenH * 0.035, self.screenW * 0.04, self.screenH * 0.025}
        dxDrawRectangle(btnLocX, cardY + self.screenH * 0.15 - self.screenH * 0.035, self.screenW * 0.04, self.screenH * 0.025, self:getHoverColor(self.state.clickAreas["blip_"..biz.id], self:getAnimColor(120, 50, 50, 255), self:getAnimColor(160, 60, 60, 255)))
        dxDrawText("Konum", btnLocX, cardY + self.screenH * 0.15 - self.screenH * 0.035, btnLocX + self.screenW * 0.04, cardY + self.screenH * 0.15 - self.screenH * 0.01, self:getAnimColor(255, 255, 255, 255), 1, self.fonts.small, "center", "center")

        dxDrawRectangle(btnLocX - self.screenW * 0.035, cardY + self.screenH * 0.15 - self.screenH * 0.035, self.screenW * 0.03, self.screenH * 0.025, self:getAnimColor(45, 90, 45, 255))
        dxDrawText((biz.entrance_fee or "0") .. "₺", btnLocX - self.screenW * 0.035, cardY + self.screenH * 0.15 - self.screenH * 0.035, btnLocX - self.screenW * 0.005, cardY + self.screenH * 0.15 - self.screenH * 0.01, self:getAnimColor(220, 255, 220, 255), 1, self.fonts.small, "center", "center")

        local oT = (biz.open_time and biz.open_time ~= "") and biz.open_time or "00:00"
        local cT = (biz.close_time and biz.close_time ~= "") and biz.close_time or "00:00"
        dxDrawRectangle(btnLocX - self.screenW * 0.11, cardY + self.screenH * 0.15 - self.screenH * 0.035, self.screenW * 0.07, self.screenH * 0.025, self:getAnimColor(45, 90, 100, 255))
        dxDrawText(oT .. " - " .. cT, btnLocX - self.screenW * 0.11, cardY + self.screenH * 0.15 - self.screenH * 0.035, btnLocX - self.screenW * 0.04, cardY + self.screenH * 0.15 - self.screenH * 0.01, self:getAnimColor(220, 240, 255, 255), 1, self.fonts.small, "center", "center", true)
    end
end

function BusinessClient:renderSettings()
    local panelW, panelH = self.screenW * 0.25, self.screenH * 0.40
    local panelX, panelY = (self.screenW - panelW) / 2, (self.screenH - panelH) / 2
    local data = self.state.myBizList[self.state.currentBizIndex] 
    
    dxDrawRectangle(panelX - 2, panelY - 2, panelW + 4, panelH + 4, self:getAnimColor(0, 0, 0, 120), false)
    dxDrawRectangle(panelX, panelY, panelW, panelH, self:getAnimColor(25, 25, 25, 250), false)
    dxDrawRectangle(panelX, panelY, panelW, self.screenH * 0.04, self:getAnimColor(20, 20, 20, 255), false)
    dxDrawRectangle(panelX, panelY + self.screenH * 0.04, panelW, 2, self:getAnimColor(70, 70, 70, 200), false)
    
    if fileExists(self.serverLogoPath) then
        dxDrawImage(panelX + self.screenW * 0.005, panelY + self.screenH * 0.005, self.screenW * 0.015, self.screenH * 0.03, self.serverLogoPath, 0, 0, 0, self:getAnimColor(255, 255, 255, 255))
    end
    
    dxDrawText("Ayarlar ("..data.name..")", panelX, panelY, panelX + panelW, panelY + self.screenH * 0.04, self:getAnimColor(220, 220, 220, 255), 1, self.fonts.bold, "center", "center")

    if #self.state.myBizList > 1 then
        self.state.clickAreas["prevBiz"] = {panelX + self.screenW * 0.01, panelY + self.screenH * 0.005, self.screenW * 0.02, self.screenH * 0.03}
        local pC = self:getHoverColor(self.state.clickAreas["prevBiz"], self:getAnimColor(150, 150, 150, 255), self:getAnimColor(255, 255, 255, 255))
        dxDrawText("<", self.state.clickAreas["prevBiz"][1], self.state.clickAreas["prevBiz"][2], self.state.clickAreas["prevBiz"][1] + self.state.clickAreas["prevBiz"][3], self.state.clickAreas["prevBiz"][2] + self.state.clickAreas["prevBiz"][4], pC, 1.2, self.fonts.bold, "center", "center")

        self.state.clickAreas["nextBiz"] = {panelX + panelW - self.screenW * 0.03, panelY + self.screenH * 0.005, self.screenW * 0.02, self.screenH * 0.03}
        local nC = self:getHoverColor(self.state.clickAreas["nextBiz"], self:getAnimColor(150, 150, 150, 255), self:getAnimColor(255, 255, 255, 255))
        dxDrawText(">", self.state.clickAreas["nextBiz"][1], self.state.clickAreas["nextBiz"][2], self.state.clickAreas["nextBiz"][1] + self.state.clickAreas["nextBiz"][3], self.state.clickAreas["nextBiz"][2] + self.state.clickAreas["nextBiz"][4], nC, 1.2, self.fonts.bold, "center", "center")
        
        dxDrawText(self.state.currentBizIndex .. "/" .. #self.state.myBizList, panelX, panelY + panelH + self.screenH * 0.005, panelX + panelW, panelY + panelH + self.screenH * 0.05, self:getAnimColor(150, 150, 150, 200), 1, self.fonts.small, "center", "top")
    end

    local fields = {{"Giriş Ücreti (₺):", "set_fee", panelY + self.screenH * 0.08}, {"Açılış Saati (Örn: 20:00):", "set_open", panelY + self.screenH * 0.15}, {"Kapanış Saati (Örn: 04:00):", "set_close", panelY + self.screenH * 0.22}}
    for _, field in ipairs(fields) do
        dxDrawText(field[1], panelX + self.screenW * 0.02, field[3], panelX + panelW, field[3] + self.screenH * 0.03, self:getAnimColor(200, 200, 200, 255), 1, self.fonts.normal, "left", "top")
        dxDrawRectangle(panelX + self.screenW * 0.02, field[3] + self.screenH * 0.025, self.screenW * 0.21, self.screenH * 0.03, self:getAnimColor(35, 35, 35, 255))
        dxDrawRectangle(panelX + self.screenW * 0.02, field[3] + self.screenH * 0.055, self.screenW * 0.21, 1, self:getAnimColor(100, 100, 100, 150))
        
        if isElement(self.state.hiddenEdits[field[2]]) then
            local text = guiGetText(self.state.hiddenEdits[field[2]])
            local tX = panelX + self.screenW * 0.025
            local tY1 = field[3] + self.screenH * 0.025
            local tY2 = field[3] + self.screenH * 0.055
            local maxX = panelX + self.screenW * 0.23

            dxDrawText(text, tX, tY1, maxX, tY2, self:getAnimColor(255, 255, 255, 255), 1, self.fonts.normal, "left", "center", true)
        end
    end

    self.state.clickAreas["toggleStatus"] = {panelX + self.screenW * 0.02, panelY + self.screenH * 0.29, self.screenW * 0.21, self.screenH * 0.03}
    local baseStatusColor = self.state.currentBizStatus == 1 and self:getAnimColor(50, 120, 50, 255) or self:getAnimColor(120, 50, 50, 255)
    local hoverStatusColor = self.state.currentBizStatus == 1 and self:getAnimColor(70, 150, 70, 255) or self:getAnimColor(150, 70, 70, 255)
    local statusText = self.state.currentBizStatus == 1 and "Durum: Açık (Görünür)" or "Durum: Kapalı (Gizli)"
    
    local statColor = self:getHoverColor(self.state.clickAreas["toggleStatus"], baseStatusColor, hoverStatusColor)
    dxDrawRectangle(self.state.clickAreas["toggleStatus"][1], self.state.clickAreas["toggleStatus"][2], self.state.clickAreas["toggleStatus"][3], self.state.clickAreas["toggleStatus"][4], statColor)
    dxDrawText(statusText, self.state.clickAreas["toggleStatus"][1], self.state.clickAreas["toggleStatus"][2], self.state.clickAreas["toggleStatus"][1] + self.state.clickAreas["toggleStatus"][3], self.state.clickAreas["toggleStatus"][2] + self.state.clickAreas["toggleStatus"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.small, "center", "center")

    self.state.clickAreas["saveSettings"] = {panelX + self.screenW * 0.02, panelY + self.screenH * 0.34, self.screenW * 0.10, self.screenH * 0.04}
    local saveColor = self:getHoverColor(self.state.clickAreas["saveSettings"], self:getAnimColor(60, 110, 60, 255), self:getAnimColor(80, 140, 80, 255))
    dxDrawRectangle(self.state.clickAreas["saveSettings"][1], self.state.clickAreas["saveSettings"][2], self.state.clickAreas["saveSettings"][3], self.state.clickAreas["saveSettings"][4], saveColor)
    dxDrawText("Kaydet", self.state.clickAreas["saveSettings"][1], self.state.clickAreas["saveSettings"][2], self.state.clickAreas["saveSettings"][1] + self.state.clickAreas["saveSettings"][3], self.state.clickAreas["saveSettings"][2] + self.state.clickAreas["saveSettings"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.medium, "center", "center")

    self.state.clickAreas["closeSettings"] = {panelX + self.screenW * 0.13, panelY + self.screenH * 0.34, self.screenW * 0.10, self.screenH * 0.04}
    local clsColor = self:getHoverColor(self.state.clickAreas["closeSettings"], self:getAnimColor(110, 50, 50, 255), self:getAnimColor(140, 70, 70, 255))
    dxDrawRectangle(self.state.clickAreas["closeSettings"][1], self.state.clickAreas["closeSettings"][2], self.state.clickAreas["closeSettings"][3], self.state.clickAreas["closeSettings"][4], clsColor)
    dxDrawText("İptal", self.state.clickAreas["closeSettings"][1], self.state.clickAreas["closeSettings"][2], self.state.clickAreas["closeSettings"][1] + self.state.clickAreas["closeSettings"][3], self.state.clickAreas["closeSettings"][2] + self.state.clickAreas["closeSettings"][4], self:getAnimColor(255, 255, 255, 255), 1, self.fonts.medium, "center", "center")
end

function BusinessClient:onScroll(upDown)
    if not self.state.activePanel then return end
    if not isCursorShowing() then return end
    
    local rX, rY = getCursorPosition()
    local mX, mY = rX * self.screenW, rY * self.screenH
    
    if self.state.activePanel == "activeBiz" then
        local pW, pH = self.screenW * 0.60, self.screenH * 0.75
        local pX, pY = (self.screenW - pW) / 2, (self.screenH - pH) / 2
        
        if mX >= pX and mX <= pX + pW and mY >= pY + self.screenH * 0.05 and mY <= pY + pH then
            local columns = 2
            local visibleRows = 4
            local maxRows = math.ceil(#self.state.activeBizData / columns)
            
            if maxRows > visibleRows then
                if upDown == 1 then 
                    self.state.scrollOffset = math.max(0, self.state.scrollOffset - 1)
                elseif upDown == -1 then 
                    self.state.scrollOffset = math.min(maxRows - visibleRows, self.state.scrollOffset + 1) 
                end
            end
        end
        
    elseif self.state.activePanel == "admin" and self.state.isInteriorEnabled then
        local pW, pH = self.screenW * 0.42, self.screenH * 0.75
        local pX, pY = (self.screenW - pW) / 2, (self.screenH - pH) / 2
        local intListY = pY + self.screenH * 0.52
        
        if mX >= pX + self.screenW * 0.015 and mX <= pX + self.screenW * 0.015 + self.screenW * 0.25 and mY >= intListY and mY <= intListY + self.screenH * 0.14 then
            local maxVisibleInts = 4
            local maxRows = #self.state.fetchedInteriors
            
            if maxRows > maxVisibleInts then
                if upDown == 1 then 
                    self.state.interiorScrollOffset = math.max(0, self.state.interiorScrollOffset - 1)
                elseif upDown == -1 then 
                    self.state.interiorScrollOffset = math.min(maxRows - maxVisibleInts, self.state.interiorScrollOffset + 1) 
                end
            end
        end
    end
end

function BusinessClient:onClick(button, state, ax, ay)
    if not (button == "left" and state == "down") then return end
    
    if self.state.activePanel == "admin" then
        if self:isCursorInArea(self.state.clickAreas["toggleIntBox"]) then
            self.state.isInteriorEnabled = not self.state.isInteriorEnabled
            if not self.state.isInteriorEnabled then self.state.selectedInteriorId = 0 end 
        end

        if self.state.isInteriorEnabled then
            for _, int in ipairs(self.state.fetchedInteriors) do
                if self:isCursorInArea(self.state.clickAreas["int_"..int.id]) then self.state.selectedInteriorId = int.id end
            end
        end

        if self:isCursorInArea(self.state.clickAreas["copyCoords"]) then
            setClipboard(self.state.adminData.x .. ", " .. self.state.adminData.y .. ", " .. self.state.adminData.z)
            outputChatBox("[-] #ffffffKoordinatlar kopyalandı.", 0, 255, 0, true)
        elseif self:isCursorInArea(self.state.clickAreas["preview_logo"]) then
            local url = guiGetText(self.state.hiddenEdits["logo"])
            self.state.logoErrorText = nil
            if string.len(url) > 5 then 
                self.state.downloadedImages["logo"] = "loading"
                triggerServerEvent("business:fetchImage", localPlayer, url, "logo") 
            end
        elseif self:isCursorInArea(self.state.clickAreas["createBiz"]) then
            self.state.emptyFieldsError = {}
            local hasErr = false
            for _, key in ipairs({"type", "name", "owner", "phone", "colSize"}) do
                if guiGetText(self.state.hiddenEdits[key]) == "" then self.state.emptyFieldsError[key] = true hasErr = true end
            end
            if not self.state.fetchedOwnerId then self.state.emptyFieldsError["owner"] = true hasErr = true end
            
            local logoUrl = guiGetText(self.state.hiddenEdits["logo"])
            if string.len(logoUrl) > 5 then
                if self.state.logoErrorText then
                    hasErr = true 
                elseif not isElement(self.state.downloadedImages["logo"]) then
                    self.state.logoErrorText = "Lütfen önce logoyu önizleyip doğrulayın!"
                    hasErr = true 
                end
            end

            if hasErr then return end 
            
            triggerServerEvent("business:saveToDatabase", localPlayer, {
                x = self.state.adminData.x, y = self.state.adminData.y, z = self.state.adminData.z,
                type = guiGetText(self.state.hiddenEdits["type"]), name = guiGetText(self.state.hiddenEdits["name"]),
                owner = self.state.fetchedOwnerId, logo = guiGetText(self.state.hiddenEdits["logo"]), 
                banner = "", phone = guiGetText(self.state.hiddenEdits["phone"]), colSize = guiGetText(self.state.hiddenEdits["colSize"]), 
                interiorId = self.state.isInteriorEnabled and self.state.selectedInteriorId or 0 
            })
            self:closePanel()
        elseif self:isCursorInArea(self.state.clickAreas["closeAdmin"]) then
            self:closePanel()
        end

    elseif self.state.activePanel == "activeBiz" then
        if self:isCursorInArea(self.state.clickAreas["closeActiveBiz"]) then self:closePanel()
        else
            for _, biz in ipairs(self.state.activeBizData) do
                if self:isCursorInArea(self.state.clickAreas["blip_"..biz.id]) then
                    if isElement(self.state.createdBlips[biz.id]) then
                        destroyElement(self.state.createdBlips[biz.id])
                        self.state.createdBlips[biz.id] = nil
                        
                        triggerEvent("gps:rotaOlustur", localPlayer, nil, nil)
                        setElementData(localPlayer, 'gpsDestination', nil)
                        local veh = getPedOccupiedVehicle(localPlayer)
                        if veh then setElementData(veh, 'gpsDestination', nil) end
                        
                        outputChatBox("[-] #ffffffHarita işareti ve rota kaldırıldı.", 255, 100, 100, true)
                    else
                        self:clearAllBlips()
                        
                        self.state.createdBlips[biz.id] = createBlip(biz.x, biz.y, biz.z, 31, 2, 255, 0, 0, 255, 0, 99999)
                        triggerEvent("gps:rotaOlustur", localPlayer, biz.x, biz.y)
                        
                        setElementData(localPlayer, 'gpsDestination', {biz.x, biz.y})
                        local veh = getPedOccupiedVehicle(localPlayer)
                        if veh then setElementData(veh, 'gpsDestination', {biz.x, biz.y}) end
                        
                        outputChatBox("[-] #ffffff" .. biz.name .. " işaretlendi ve rota oluşturuldu!", 100, 255, 100, true)
                    end
                end
            end
        end

    elseif self.state.activePanel == "settings" then
        if self:isCursorInArea(self.state.clickAreas["closeSettings"]) then self:closePanel()
        elseif self:isCursorInArea(self.state.clickAreas["prevBiz"]) then
            self.state.currentBizIndex = math.max(1, self.state.currentBizIndex - 1)
            self:loadSettingsIndex(self.state.currentBizIndex)
        elseif self:isCursorInArea(self.state.clickAreas["nextBiz"]) then
            self.state.currentBizIndex = math.min(#self.state.myBizList, self.state.currentBizIndex + 1)
            self:loadSettingsIndex(self.state.currentBizIndex)
        elseif self:isCursorInArea(self.state.clickAreas["toggleStatus"]) then
            self.state.currentBizStatus = self.state.currentBizStatus == 1 and 0 or 1 
        elseif self:isCursorInArea(self.state.clickAreas["saveSettings"]) then
            local data = self.state.myBizList[self.state.currentBizIndex]
            triggerServerEvent("business:saveSettings", localPlayer, data.id, tonumber(guiGetText(self.state.hiddenEdits["set_fee"])) or 0, guiGetText(self.state.hiddenEdits["set_open"]), guiGetText(self.state.hiddenEdits["set_close"]), self.state.currentBizStatus)
            self:closePanel()
        end
    end
end

function BusinessClient:loadSettingsIndex(index)
    local data = self.state.myBizList[index]
    if not data then return end
    self.state.currentBizStatus = data.status or 1 
    guiSetText(self.state.hiddenEdits["set_fee"], tostring(data.entrance_fee or 0))
    guiSetText(self.state.hiddenEdits["set_open"], tostring(data.open_time or "00:00"))
    guiSetText(self.state.hiddenEdits["set_close"], tostring(data.close_time or "00:00"))
end

function BusinessClient:closePanel()
    self.state.activePanel = nil
    showCursor(false); guiSetInputEnabled(false)
    self:destroyHiddenEdits()
end

function BusinessClient:showAdminPanel(x, y, z)
    if self.state.activePanel then return end
    self.state.activePanel = "admin"; self.state.adminData = {x = math.floor(x), y = math.floor(y), z = math.floor(z)}
    self.state.fetchedOwnerName = nil; self.state.fetchedOwnerId = nil; self.state.fetchedInteriors = {}; self.state.selectedInteriorId = 0
    self.state.emptyFieldsError = {}; self.state.interiorScrollOffset = 0; self.state.isInteriorEnabled = false
    self.state.logoErrorText = nil; self.state.downloadedImages["logo"] = nil
    self.state.animStartTime = getTickCount() 
    showCursor(true); guiSetInputEnabled(true); guiSetInputMode("no_binds")
    
    local startY = (self.screenH - self.screenH * 0.75) / 2 + self.screenH * 0.11
    for i, key in ipairs({"type", "name", "owner", "logo", "phone", "colSize"}) do
        self:createHiddenEdit(key, (self.screenW - self.screenW * 0.42) / 2 + self.screenW * 0.10, startY - self.screenH * 0.005, self.screenW * 0.14, self.screenH * 0.03)
        startY = startY + self.screenH * 0.065
    end
end

function BusinessClient:showActiveBusinesses(data)
    if self.state.activePanel then return end
    self.state.activePanel = "activeBiz"; self.state.activeBizData = data; self.state.scrollOffset = 0 
    self.state.animStartTime = getTickCount(); showCursor(true)
end

function BusinessClient:showSettingsPanel(dataList)
    if self.state.activePanel then return end
    self.state.activePanel = "settings"; self.state.myBizList = dataList; self.state.currentBizIndex = 1
    self.state.animStartTime = getTickCount(); showCursor(true); guiSetInputEnabled(true); guiSetInputMode("no_binds")
    
    local pX, pY = (self.screenW - self.screenW * 0.25) / 2, (self.screenH - self.screenH * 0.40) / 2
    self:createHiddenEdit("set_fee", pX + self.screenW * 0.02, pY + self.screenH * 0.105, self.screenW * 0.21, self.screenH * 0.03)
    self:createHiddenEdit("set_open", pX + self.screenW * 0.02, pY + self.screenH * 0.175, self.screenW * 0.21, self.screenH * 0.03)
    self:createHiddenEdit("set_close", pX + self.screenW * 0.02, pY + self.screenH * 0.245, self.screenW * 0.21, self.screenH * 0.03)
    self:loadSettingsIndex(1)
end

function BusinessClient:receiveImagePixels(pixels, identifier)
    if isElement(self.state.downloadedImages[identifier]) then destroyElement(self.state.downloadedImages[identifier]) end
    self.state.downloadedImages[identifier] = pixels and dxCreateTexture(pixels) or nil
    if identifier == "logo" then self.state.logoErrorText = nil end
end

function BusinessClient:receiveImageError(identifier, msg)
    if self.state.downloadedImages[identifier] == "loading" then self.state.downloadedImages[identifier] = nil end
    if identifier == "logo" then self.state.logoErrorText = msg end
end

function BusinessClient:syncLiveSettings(bizId, fee, openT, closeT, status)
    for _, biz in ipairs(self.state.activeBizData) do
        if biz.id == bizId then biz.entrance_fee = fee; biz.open_time = openT; biz.close_time = closeT; biz.status = status break end
    end
end

function BusinessClient:clearAllBlips()
    for k, v in pairs(self.state.createdBlips) do
        if isElement(v) then destroyElement(v) end
    end
    self.state.createdBlips = {}
end

local instance = BusinessClient:new()