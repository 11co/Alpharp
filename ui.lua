local screenW, screenH = guiGetScreenSize()
local isMicMuted = false
local isVolMuted = false
local showHUDMembers = true
local isHUDVisible = true 

local activeRadioMembers = {}

local function updateRadioMembers()
    activeRadioMembers = {}
    local myFreq = getElementData(localPlayer, "radiofrequency")
    if myFreq then
        for _, p in ipairs(getElementsByType("player")) do
            if getElementData(p, "radiofrequency") == myFreq then table.insert(activeRadioMembers, p) end
        end
    else
        if UI then
            UI.currentPass = nil
            UI.currentOwner = nil
            UI.view = "main" 
        end
    end
end

addEventHandler("onClientElementDataChange", root, function(d) if d == "radiofrequency" then updateRadioMembers() end end)
addEventHandler("onClientPlayerQuit", root, function() setTimer(updateRadioMembers, 500, 1) end)
addEventHandler("onClientResourceStart", resourceRoot, updateRadioMembers)

local activeRadioSound = nil
local lastRadioSoundTick = 0

local function playRadioEffect()
    if getTickCount() - lastRadioSoundTick < 500 or isElement(activeRadioSound) then 
        return 
    end

    lastRadioSoundTick = getTickCount()
    activeRadioSound = playSound("assets/mic_off.mp3")
    
    if isElement(activeRadioSound) then 
        setSoundVolume(activeRadioSound, 0.15) 
        setTimer(function(sound)
            if isElement(sound) then stopSound(sound) end
            activeRadioSound = nil
        end, 500, 1, activeRadioSound)
    end
end

local voiceTimers = {}
local isPlayerTalking = {}

addEventHandler("onClientPlayerVoiceStart", root, function()
    if getElementData(source, "currentVoice") == 3 then
        if source == localPlayer then
            if isMicMuted then 
                triggerEvent("r_infobox:show", localPlayer, "Telsiz mikrofonunuz kapalı.", "error") 
                cancelEvent() 
                return 
            end
        else
            local myFreq = getElementData(localPlayer, "radiofrequency")
            local targetFreq = getElementData(source, "radiofrequency")
            local currentVol = getElementData(localPlayer, "r_radio:volume") or 50
            
            if myFreq and targetFreq and myFreq == targetFreq then 
                if isVolMuted or currentVol == 0 then
                    cancelEvent()
                    return
                end
            else
                cancelEvent()
                return
            end
        end

        if isTimer(voiceTimers[source]) then
            killTimer(voiceTimers[source])
            voiceTimers[source] = nil
        end

        if not isPlayerTalking[source] then
            isPlayerTalking[source] = true
            playRadioEffect()
        end
    end
end)

addEventHandler("onClientPlayerVoiceStop", root, function()
    if getElementData(source, "currentVoice") == 3 then
        if source ~= localPlayer then
            local myFreq = getElementData(localPlayer, "radiofrequency")
            local targetFreq = getElementData(source, "radiofrequency")
            local currentVol = getElementData(localPlayer, "r_radio:volume") or 50
            if myFreq and targetFreq and myFreq == targetFreq and not isVolMuted and currentVol == 0 then 
                cancelEvent() 
            end
        end

        if isPlayerTalking[source] then
            if isTimer(voiceTimers[source]) then killTimer(voiceTimers[source]) end
            
            voiceTimers[source] = setTimer(function(p)
                if isElement(p) then
                    isPlayerTalking[p] = false
                end
                voiceTimers[p] = nil
            end, 150, 1, source)
        end
    end
end)

RadioUI = {}
RadioUI.__index = RadioUI

function RadioUI:new()
    local instance = setmetatable({}, self)
    instance.active = false
    instance.tick = 0
    instance.alpha = 0
    instance.w = Config.UI.Width
    instance.h = Config.UI.Height
    instance.x = screenW - instance.w - 35
    instance.targetY = math.max(0, screenH - instance.h - 20) 
    instance.y = instance.targetY
    instance.freqInput = ""
    instance.passInput = ""
    instance.changePassInput = "" 
    instance.activeInput = nil 
    instance.lastClick = 0 
    instance.scrollOffset = 0 
    instance.view = "main" 
    instance.isDragging = false
    instance.dragOffX = 0
    instance.dragOffY = 0
    instance.bgIndex = 1
    instance.brightness = 255
    instance.currentPass = nil
    instance.currentOwner = nil
    instance.renderFunc = function() instance:render() end
    instance.clickFunc = function(...) instance:click(...) end
    instance:init()
    return instance
end

function RadioUI:init()
    addCommandHandler(Config.Command, function() self:toggle() end)
    addEvent("r_radio:toggleUI", true)
    addEventHandler("r_radio:toggleUI", root, function() self:toggle() end)
    
    addEvent("r_radio:onConnected", true)
    addEventHandler("r_radio:onConnected", root, function(freq, pass, owner)
        self.currentPass = tostring(pass or "")
        self.currentOwner = owner
        self.view = "main"
        triggerEvent("r_infobox:show", localPlayer, tostring(freq) .. " frekansına bağlandınız.", "success")
    end)
    
    addEvent("r_radio:syncData", true)
    addEventHandler("r_radio:syncData", root, function(pass, owner)
        self.currentPass = tostring(pass or "")
        self.currentOwner = owner
    end)
    
    triggerServerEvent("r_radio:requestSync", localPlayer)
    
    addEventHandler("onClientResourceStop", resourceRoot, function()
        guiSetInputEnabled(false)
    end)
end

function RadioUI:toggle()
    self.active = not self.active
    self.tick = getTickCount()
    if self.active then
        removeEventHandler("onClientRender", root, self.renderFunc) 
        addEventHandler("onClientRender", root, self.renderFunc)
        addEventHandler("onClientClick", root, self.clickFunc)
    else
        removeEventHandler("onClientClick", root, self.clickFunc)
        guiSetInputEnabled(false)
        self.activeInput = nil
        self.isDragging = false
    end
end



addEventHandler("onClientKey", root, function(btn, press)
    if not press or not UI.active then return end
    local sX = UI.x + Config.UI.ScreenOffsetX
    local sY = UI.y + Config.UI.ScreenOffsetY
    local sW = Config.UI.ScreenWidth
    
    if UI:isHover(sX, sY + 65, sW, 120) then
        local maxVisible = (UI.view == "settings") and 3 or 5
        local total = #activeRadioMembers
        if btn == "mouse_wheel_up" then
            UI.scrollOffset = math.max(0, UI.scrollOffset - 1)
        elseif btn == "mouse_wheel_down" then
            if total > maxVisible then
                UI.scrollOffset = math.min(total - maxVisible, UI.scrollOffset + 1)
            end
        end
    end
end)

function RadioUI:isHover(x, y, w, h)
    if not isCursorShowing() then return false end
    local cx, cy = getCursorPosition()
    cx, cy = cx * screenW, cy * screenH
    return (cx >= x and cx <= x + w and cy >= y and cy <= y + h)
end

local function getColor(colorTable, alpha) return tocolor(colorTable[1], colorTable[2], colorTable[3], alpha) end

function RadioUI:render()
    local progress = math.min((getTickCount() - self.tick) / 400, 1)
    
    if self.isDragging and isCursorShowing() then
        local cx, cy = getCursorPosition()
        self.x = (cx * screenW) - self.dragOffX
        self.targetY = (cy * screenH) - self.dragOffY
    end

    if self.active then
        if progress < 1 and not self.isDragging then
            self.y = interpolateBetween(screenH, 0, 0, self.targetY, 0, 0, progress, "OutBack")
        else
            self.y = self.targetY
        end
        self.alpha = interpolateBetween(0, 0, 0, 255, 0, 0, progress, "Linear")
    else
        self.y = interpolateBetween(self.targetY, 0, 0, screenH + 50, 0, 0, progress, "InBack")
        self.alpha = interpolateBetween(255, 0, 0, 0, 0, 0, progress, "Linear")
        if progress >= 1 then removeEventHandler("onClientRender", root, self.renderFunc) return end
    end

    local fontR = exports.r_library:getFont("sf-medium", 9)
    local fontB = exports.r_library:getFont("sf-bold", 10)
    local fontFA = exports.r_library:getFont("FontAwesome", 10)
    local fontFA_Small = exports.r_library:getFont("FontAwesome", 8)
    
    local blink = (getTickCount() % 1000 < 500) and "|" or ""

    dxDrawImage(self.x, self.y, self.w, self.h, "assets/telsiz.png", 0, 0, 0, tocolor(255, 255, 255, self.alpha))

    local sX = self.x + Config.UI.ScreenOffsetX
    local sY = self.y + Config.UI.ScreenOffsetY
    local sW = Config.UI.ScreenWidth
    local sH = Config.UI.ScreenHeight
    
    local currentTheme = Config.Colors.Themes[self.bgIndex]
    local bgAlpha = math.min(self.alpha, self.brightness)
    dxDrawRectangle(sX, sY, sW, sH, getColor(currentTheme, bgAlpha))

    local vol = getElementData(localPlayer, "r_radio:volume") or 50
    dxDrawText(Config.Glyphs.Vol .. " " .. vol .. "%", sX + 5, sY, sW, sY + 25, tocolor(255, 255, 255, self.alpha), 1, fontFA_Small, "left", "center")

    local timeStr = string.format("%02d:%02d", getRealTime().hour, getRealTime().minute)
    local rightText = Config.Glyphs.Signal .. "  " .. Config.Glyphs.Battery .. "  " .. timeStr
    dxDrawText(rightText, sX, sY, sX + sW - 5, sY + 25, tocolor(255, 255, 255, self.alpha), 1, fontFA_Small, "right", "center")

    dxDrawLine(sX, sY + 25, sX + sW, sY + 25, getColor(Config.Colors.Line, self.alpha), 1)

    local connectedFreq = getElementData(localPlayer, "radiofrequency")
    local btnActionY = sY + sH - 70
    local btnActionH = 30
    local myDBID = getElementData(localPlayer, "dbid") or 0

    if connectedFreq then
        if self.view == "main" then
            dxDrawText("[Kanaldakiler - " .. #activeRadioMembers .. " Kişi]", sX, sY + 35, sX + sW, sY + 55, tocolor(150, 180, 255, self.alpha), 1, fontB, "center", "center")
            
            local listY = sY + 65
            local visibleCount = 0
            for i = 1 + self.scrollOffset, #activeRadioMembers do
                if visibleCount < 5 then
                    local p = activeRadioMembers[i]
                    local pName = isElement(p) and getPlayerName(p):gsub("_", " ") or tostring(p.name)
                    dxDrawText(pName, sX, listY + (visibleCount * 18), sX + sW, listY + (visibleCount * 18) + 18, tocolor(240, 240, 240, self.alpha), 1, fontR, "center", "center")
                    visibleCount = visibleCount + 1
                end
            end

            if #activeRadioMembers > 5 then
                local trackH = 90
                local thumbH = math.max(15, (5 / #activeRadioMembers) * trackH)
                local maxScroll = #activeRadioMembers - 5
                local thumbY = listY + (self.scrollOffset / maxScroll) * (trackH - thumbH)
                dxDrawRectangle(sX + sW - 5, listY, 3, trackH, tocolor(255, 255, 255, 25))
                dxDrawRectangle(sX + sW - 5, thumbY, 3, thumbH, tocolor(255, 255, 255, 75))
            end

            local hDisc = self:isHover(sX + 10, btnActionY, sW - 20, btnActionH)
            dxDrawRectangle(sX + 10, btnActionY, sW - 20, btnActionH, getColor(hDisc and Config.Colors.HoverBG or Config.Colors.Red, self.alpha))
            dxDrawText(Config.Glyphs.SignOut .. "  Bağlantıyı Kes", sX + 10, btnActionY, sX + sW - 10, btnActionY + btnActionH, tocolor(255, 255, 255, self.alpha), 1, fontB, "center", "center")
        
        elseif self.view == "settings" then
            dxDrawText("Kanal Ayarları", sX, sY + 30, sX + sW, sY + 50, tocolor(150, 180, 255, self.alpha), 1, fontB, "center", "center")
            
            if self.currentOwner and self.currentOwner == myDBID then
                
                local passTxt = "Yok"
                if self.currentPass and tostring(self.currentPass):gsub("%s+", "") ~= "" then
                    passTxt = tostring(self.currentPass)
                end
                
                dxDrawText("Güncel Şifre: " .. passTxt, sX + 10, sY + 50, sX + sW - 10, sY + 65, tocolor(200, 200, 200, self.alpha), 1, fontR, "left", "center", true)
                
                local passBoxY = sY + 70
                dxDrawRectangle(sX + 10, passBoxY, sW - 45, 22, getColor(Config.Colors.ButtonDark, self.alpha))
                
                local curPText = (self.activeInput == "changepass") and (self.changePassInput .. blink) or (self.changePassInput == "" and "Yeni Şifre" or self.changePassInput)
                dxDrawText(curPText, sX + 15, passBoxY, sX + sW - 40, passBoxY + 22, tocolor(200, 200, 200, self.alpha), 1, fontR, "left", "center")
                
                local hTick = self:isHover(sX + sW - 30, passBoxY, 20, 22)
                dxDrawRectangle(sX + sW - 30, passBoxY, 20, 22, getColor(hTick and Config.Colors.HoverBG or Config.Colors.Green, self.alpha))
                dxDrawText(Config.Glyphs.Check, sX + sW - 30, passBoxY, sX + sW - 10, passBoxY + 22, tocolor(255, 255, 255, self.alpha), 1, fontFA_Small, "center", "center")

                dxDrawLine(sX + 10, sY + 100, sX + sW - 10, sY + 100, getColor(Config.Colors.Line, self.alpha), 1)
                dxDrawText("Üye Yönetimi", sX, sY + 105, sX + sW, sY + 120, tocolor(150, 180, 255, self.alpha), 1, fontB, "center", "center")

                local listY = sY + 125
                local visibleCount = 0
                for i = 1 + self.scrollOffset, #activeRadioMembers do
                    if visibleCount < 3 then
                        local p = activeRadioMembers[i]
                        local pName = isElement(p) and getPlayerName(p):gsub("_", " ") or tostring(p.name)
                        
                        dxDrawText(pName, sX + 10, listY + (visibleCount * 22), sX + sW - 35, listY + (visibleCount * 22) + 20, tocolor(240, 240, 240, self.alpha), 1, fontR, "left", "center", true)
                        
                        if p ~= localPlayer then
                            local hKick = self:isHover(sX + sW - 30, listY + (visibleCount * 22) + 2, 16, 16)
                            dxDrawRectangle(sX + sW - 30, listY + (visibleCount * 22) + 2, 16, 16, getColor(hKick and Config.Colors.Red or Config.Colors.ButtonDark, self.alpha))
                            dxDrawText(Config.Glyphs.Kick, sX + sW - 30, listY + (visibleCount * 22) + 2, sX + sW - 14, listY + (visibleCount * 22) + 18, tocolor(255, 255, 255, self.alpha), 1, fontFA_Small, "center", "center")
                        end
                        visibleCount = visibleCount + 1
                    end
                end

                if #activeRadioMembers > 3 then
                    local trackH = 65
                    local thumbH = math.max(10, (3 / #activeRadioMembers) * trackH)
                    local maxScroll = #activeRadioMembers - 3
                    local thumbY = listY + (self.scrollOffset / maxScroll) * (trackH - thumbH)
                    dxDrawRectangle(sX + sW - 5, listY, 3, trackH, tocolor(255, 255, 255, 25))
                    dxDrawRectangle(sX + sW - 5, thumbY, 3, thumbH, tocolor(255, 255, 255, 75))
                end

            else
                dxDrawText("Bu sekmeyi sadece\nkanal kurucusu yönetebilir.", sX, sY + 60, sX + sW, sY + 150, tocolor(200, 70, 70, self.alpha), 1, fontR, "center", "center")
            end
        end
    else
        local inputW = sW - 30
        local inputX = sX + 15
        
        local freqY = sY + 50
        dxDrawRectangle(inputX, freqY, inputW, 25, getColor(Config.Colors.ButtonDark, self.alpha))
        local fText = (self.activeInput == "freq") and (self.freqInput .. blink) or (self.freqInput == "" and "Frekans (0-100)" or self.freqInput)
        dxDrawText(fText, inputX, freqY, inputX + inputW, freqY + 25, tocolor(255, 255, 255, self.alpha), 1, fontR, "center", "center")

        local passY = sY + 85
        dxDrawRectangle(inputX, passY, inputW, 25, getColor(Config.Colors.ButtonDark, self.alpha))
        local maskedPass = string.rep("*", #self.passInput)
        local pText = (self.activeInput == "pass") and (maskedPass .. blink) or (self.passInput == "" and "Şifre (İsteğe Bağlı)" or maskedPass)
        dxDrawText(pText, inputX, passY, inputX + inputW, passY + 25, tocolor(255, 255, 255, self.alpha), 1, fontR, "center", "center")

        local hConn = self:isHover(sX + 10, btnActionY, sW - 20, btnActionH)
        dxDrawRectangle(sX + 10, btnActionY, sW - 20, btnActionH, getColor(hConn and Config.Colors.HoverBG or Config.Colors.Green, self.alpha))
        dxDrawText(Config.Glyphs.Link .. "  Bağlan", sX + 10, btnActionY, sX + sW - 10, btnActionY + btnActionH, tocolor(255, 255, 255, self.alpha), 1, fontB, "center", "center")
    end

    local toolY = sY + sH - 30
    dxDrawLine(sX, toolY, sX + sW, toolY, getColor(Config.Colors.Line, self.alpha), 1)
    
    local toolW = sW / 3
    
    local hPalette = self:isHover(sX, toolY, toolW, 30)
    dxDrawRectangle(sX, toolY, toolW, 30, getColor(currentTheme, hPalette and self.alpha or self.alpha * 0.4))
    dxDrawText(Config.Glyphs.Palette, sX, toolY, sX + toolW, toolY + 30, tocolor(200, 200, 200, self.alpha), 1, fontFA, "center", "center")

    dxDrawLine(sX + toolW, toolY + 5, sX + toolW, toolY + 25, getColor(Config.Colors.Line, self.alpha), 1)

    local hSun = self:isHover(sX + toolW, toolY, toolW, 30)
    dxDrawRectangle(sX + toolW, toolY, toolW, 30, getColor(currentTheme, hSun and self.alpha or self.alpha * 0.4))
    dxDrawText(Config.Glyphs.Sun, sX + toolW, toolY, sX + (toolW*2), toolY + 30, tocolor(200, 200, 200, self.alpha), 1, fontFA, "center", "center")

    dxDrawLine(sX + (toolW*2), toolY + 5, sX + (toolW*2), toolY + 25, getColor(Config.Colors.Line, self.alpha), 1)

    local hCog = self:isHover(sX + (toolW*2), toolY, toolW, 30)
    local cogBgAlpha = (self.view == "settings") and self.alpha or (hCog and self.alpha or self.alpha * 0.4)
    local cogColor = (self.view == "settings") and Config.Colors.HoverBG or currentTheme
    dxDrawRectangle(sX + (toolW*2), toolY, toolW, 30, getColor(cogColor, cogBgAlpha))
    dxDrawText(Config.Glyphs.Cog, sX + (toolW*2), toolY, sX + sW, toolY + 30, tocolor(200, 200, 200, self.alpha), 1, fontFA, "center", "center")

end

function RadioUI:click(btn, state)
    if btn ~= "left" then return end
    if state == "up" then self.isDragging = false return end
    if getTickCount() - self.lastClick < 300 then return end

    local sX = self.x + Config.UI.ScreenOffsetX
    local sY = self.y + Config.UI.ScreenOffsetY
    local sW = Config.UI.ScreenWidth
    local sH = Config.UI.ScreenHeight
    local vY, vS = self.y + Config.UI.VolBtnY, Config.UI.VolBtnSize
    local pY, pX, pS = self.y + Config.UI.PowerBtnY, self.x + Config.UI.PowerBtnX, Config.UI.PowerBtnSize

    if self:isHover(pX, pY, pS, pS) then self:toggle() return end

    if self:isHover(self.x + Config.UI.VolLeftX, vY, vS, vS) then
        local currentVol = getElementData(localPlayer, "r_radio:volume") or 50
        local newVol = math.min(100, currentVol + 10)
        setElementData(localPlayer, "r_radio:volume", newVol)
        self.lastClick = getTickCount()
        return
    end

    if self:isHover(self.x + Config.UI.VolRightX, vY, vS, vS) then
        local currentVol = getElementData(localPlayer, "r_radio:volume") or 50
        local newVol = math.max(0, currentVol - 10)
        setElementData(localPlayer, "r_radio:volume", newVol)
        self.lastClick = getTickCount()
        return
    end

    local toolY = sY + sH - 30
    local toolW = sW / 3
    
    if self:isHover(sX, toolY, toolW, 30) then
        self.bgIndex = self.bgIndex + 1
        if self.bgIndex > #Config.Colors.Themes then self.bgIndex = 1 end
        self.lastClick = getTickCount()
        return
    end

    if self:isHover(sX + toolW, toolY, toolW, 30) then
        self.brightness = self.brightness - 50
        if self.brightness < 100 then self.brightness = 255 end
        self.lastClick = getTickCount()
        return
    end

    local connectedFreq = getElementData(localPlayer, "radiofrequency")
    
    if self:isHover(sX + (toolW*2), toolY, toolW, 30) then
        if connectedFreq then
            self.view = (self.view == "main") and "settings" or "main"
            self.scrollOffset = 0
            self.lastClick = getTickCount()
            return
        end
    end

    local btnActionY = sY + sH - 70
    local btnActionH = 30
    local isAnyButtonClicked = false

    if connectedFreq then
        local myDBID = getElementData(localPlayer, "dbid") or 0
        
        if self.view == "settings" and self.currentOwner and self.currentOwner == myDBID then
            local passBoxY = sY + 70
            if self:isHover(sX + 10, passBoxY, sW - 45, 22) then
                isAnyButtonClicked = true
                self.activeInput = "changepass"
                guiSetInputEnabled(true)
            elseif self:isHover(sX + sW - 30, passBoxY, 20, 22) then
                isAnyButtonClicked = true
                self.activeInput = nil
                guiSetInputEnabled(false)
                if #self.changePassInput > 0 then
                    triggerServerEvent("r_radio:changePassword", localPlayer, connectedFreq, self.changePassInput)
                    self.changePassInput = ""
                else
                    triggerEvent("r_infobox:show", localPlayer, "Geçersiz şifre girdiniz!", "error")
                end
            end
            
            local listY = sY + 125
            local visibleCount = 0
            for i = 1 + self.scrollOffset, #activeRadioMembers do
                if visibleCount < 3 then
                    local p = activeRadioMembers[i]
                    if p ~= localPlayer then
                        if self:isHover(sX + sW - 30, listY + (visibleCount * 22) + 2, 16, 16) then
                            isAnyButtonClicked = true
                            self.lastClick = getTickCount()
                            if isElement(p) then
                                triggerServerEvent("r_radio:kickMember", localPlayer, p, connectedFreq)
                            end
                        end
                    end
                    visibleCount = visibleCount + 1
                end
            end
        end

        if self.view == "main" and self:isHover(sX + 10, btnActionY, sW - 20, btnActionH) then
            isAnyButtonClicked = true
            self.lastClick = getTickCount()
            triggerServerEvent("r_radio:disconnect", localPlayer)
        end
    else
        local inputW = sW - 30
        local inputX = sX + 15
        local freqY = sY + 50
        local passY = sY + 85

        if self:isHover(inputX, freqY, inputW, 25) then
            isAnyButtonClicked = true
            self.activeInput = "freq"
            guiSetInputEnabled(true)
        elseif self:isHover(inputX, passY, inputW, 25) then
            isAnyButtonClicked = true
            self.activeInput = "pass"
            guiSetInputEnabled(true)
        else
            self.activeInput = nil
            guiSetInputEnabled(false)
        end

        if self:isHover(sX + 10, btnActionY, sW - 20, btnActionH) then
            isAnyButtonClicked = true
            local fNum = tonumber(self.freqInput)
            if self.freqInput ~= "" and fNum and fNum >= 0 and fNum <= 100 then
                self.lastClick = getTickCount()
                triggerServerEvent("r_radio:join", localPlayer, self.freqInput, self.passInput)
                self.activeInput = nil
                guiSetInputEnabled(false)
            else
                triggerEvent("r_infobox:show", localPlayer, "Geçersiz frekans! (0-100 arası girin)", "error")
            end
        end
    end

    if not isAnyButtonClicked and self:isHover(self.x, self.y, self.w, self.h) then
        local cx, cy = getCursorPosition()
        self.isDragging = true
        self.dragOffX = (cx * screenW) - self.x
        self.dragOffY = (cy * screenH) - self.targetY
    end
end

addEventHandler("onClientCharacter", root, function(char)
    if not UI.active then return end
    
    if UI.activeInput == "freq" then
        if tonumber(char) then
            local newStr = UI.freqInput .. char
            if #newStr <= 3 then
                local newNum = tonumber(newStr)
                if newNum and newNum >= 0 and newNum <= 100 then UI.freqInput = newStr end
            end
        end
    elseif UI.activeInput == "pass" then
        if #UI.passInput < 15 then UI.passInput = UI.passInput .. char end
    elseif UI.activeInput == "changepass" then
        if #UI.changePassInput < 4 then
            UI.changePassInput = UI.changePassInput .. char
        end
    end
end)

addEventHandler("onClientKey", root, function(btn, press)
    if press and btn == "backspace" and UI.active then
        if UI.activeInput == "freq" and #UI.freqInput > 0 then
            UI.freqInput = string.sub(UI.freqInput, 1, -2) 
        elseif UI.activeInput == "pass" and #UI.passInput > 0 then
            UI.passInput = string.sub(UI.passInput, 1, -2) 
        elseif UI.activeInput == "changepass" and #UI.changePassInput > 0 then
            UI.changePassInput = string.sub(UI.changePassInput, 1, -2)
        end
    end
end)

addEventHandler("onClientClick", root, function(btn, state)
    if btn ~= "left" or state ~= "down" then return end
    if not isCursorShowing() or not isHUDVisible then return end
    local freq = getElementData(localPlayer, "radiofrequency")
    if not freq then return end

    local hX, hY = 30, screenH / 2 - 100 
    local cx, cy = getCursorPosition()
    cx, cy = cx * screenW, cy * screenH

    for i = 1, 4 do
        local by = hY + 40 + (i-1)*35
        if cx >= hX and cx <= hX + 30 and cy >= by and cy <= by + 30 then
            if i == 1 then isMicMuted = not isMicMuted
            elseif i == 2 then showHUDMembers = not showHUDMembers
            elseif i == 3 then isVolMuted = not isVolMuted
            elseif i == 4 then triggerServerEvent("r_radio:disconnect", localPlayer) end
        end
    end
end)

addEventHandler("onClientRender", root, function()
    if not isHUDVisible then return end 
    local freq = getElementData(localPlayer, "radiofrequency")
    if not freq then return end

    local fHUD_B = exports.r_library:getFont("sf-medium", 14)
    local fHUD_S = exports.r_library:getFont("sf-medium", 9)
    local fHUD_FA = exports.r_library:getFont("FontAwesome", 10)
    
    local hX, hY = 30, screenH / 2 - 100 
    
    dxDrawText(tostring(math.floor(freq)) .. " MHz", hX, hY, hX + 60, hY + 30, tocolor(255, 255, 255, 255), 1, fHUD_B, "left", "center", false, false, true)
    
    local btnIcons = {
        {i = isMicMuted and Config.Glyphs.MicMute or Config.Glyphs.Mic, c = isMicMuted and Config.Colors.Red or Config.Colors.ScreenBG},
        {i = Config.Glyphs.Users, c = Config.Colors.ScreenBG},
        {i = isVolMuted and Config.Glyphs.Vol or Config.Glyphs.Vol, c = isVolMuted and Config.Colors.Red or Config.Colors.ScreenBG},
        {i = Config.Glyphs.Link, c = Config.Colors.ScreenBG}
    }

    for i, b in ipairs(btnIcons) do
        local by = hY + 40 + (i-1)*35
        local cX, cY = getCursorPosition()
        local isHovered = false
        if cX then
            cX, cY = cX * screenW, cY * screenH
            if cX >= hX and cX <= hX + 35 and cY >= by and cY <= by + 35 then 
                isHovered = true
                rectangle(hX, by, 35, 35, getColor(b.c, 255), {1,1,1,1})
            else 
                rectangle(hX, by, 35, 35, getColor(b.c, 200), {1,1,1,1}) 
            end
        else 
            rectangle(hX, by, 35, 35, getColor(b.c, 200), {1,1,1,1}) 
        end
        dxDrawText(b.i, hX, by, hX + 35, by + 35, tocolor(255,255,255,255), 1, fHUD_FA, "center", "center", false, false, true)
    end

    if showHUDMembers then
        local mX = hX + 40
        local mY = hY + 40
        
        for _, p in ipairs(activeRadioMembers) do
            local pName = ""
            local talking = false
            
            if isElement(p) then
                pName = getPlayerName(p):gsub("_", " ")
                talking = getElementData(p, "onvoice") and getElementData(p, "currentVoice") == 3
                if p == localPlayer and isMicMuted then talking = false end 
            end
            
            local nameColor = talking and Config.Colors.Green or {255, 255, 255}
            local micColor = talking and Config.Colors.Green or Config.Colors.Red
            
            dxDrawText(Config.Glyphs.Mic, mX + 10, mY, mX + 15, mY + 20, getColor(micColor, 255), 1, fHUD_FA, "left", "center", false, false, true)
            dxDrawText(pName, mX + 30, mY, mX + 150, mY + 20, getColor(nameColor, 200), 1, fHUD_S, "left", "center", false, false, true)
            
            mY = mY + 20
        end
    end
end)

UI = RadioUI:new()