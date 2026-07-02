local chatHistory = {
    { role = "ai", text = "Merhaba! Ben senin kişisel asistanınım. Sana nasıl yardımcı olabilirim?" }
}
local scrollY = 0
local aiInput = { text = "", active = false }

local hiddenEditBox = guiCreateEdit(-1000, -1000, 100, 20, "", false)
guiSetAlpha(hiddenEditBox, 0.00)

local isAITyping = false
local targetAIText = ""
local aiTypeIndex = 0
local lastTypeTick = 0
local typeSpeed = 25
local forceScrollBottom = false

local isWaitingForResponse = false
local lastMessageTime = 0
local MESSAGE_COOLDOWN = 5 * 60 * 1000

addEventHandler("onClientRender", root, function()
    if myPhone then
        if not myPhone.isOpen or myPhone.currentScreen ~= "ai" then
            if aiInput.active then
                aiInput.active = false
                guiSetInputEnabled(false)
                guiSetInputMode("allow_binds")
                guiSetPosition(hiddenEditBox, -1000, -1000, false)
            end
        end
    end
    if aiInput.active then aiInput.text = guiGetText(hiddenEditBox) end
end)

addEvent("telefon:yapayZekaCevap", true)
addEventHandler("telefon:yapayZekaCevap", localPlayer, function(cevap)
    isWaitingForResponse = false
    
    local lastMsg = chatHistory[#chatHistory]
    if lastMsg and lastMsg.role == "ai" and lastMsg.text == "Cevap bekleniyor..." then
        lastMsg.text = ""
    else
        table.insert(chatHistory, { role = "ai", text = "" })
    end
    
    isAITyping = true
    targetAIText = cevap
    aiTypeIndex = 0
    lastTypeTick = getTickCount()
    
    forceScrollBottom = true 
    myPhone:showIslandNotification("success", "Asistan", "Asistan yazıyor...", 2000)
end)

function renderAI(phone, rtX, rtY)
    local headerH = 85
    local inputAreaHeight = 95
    local inputY = phone.screenH - inputAreaHeight
    local maxTextW = phone.screenW - 120 

    if isAITyping then
        if getTickCount() - lastTypeTick > typeSpeed then
            aiTypeIndex = aiTypeIndex + 1
            lastTypeTick = getTickCount()
            
            local currentText = utf8.sub(targetAIText, 1, aiTypeIndex)
            chatHistory[#chatHistory].text = currentText
            
            if aiTypeIndex >= utf8.len(targetAIText) then
                isAITyping = false
            end
            
            forceScrollBottom = true
        end
    end

    local chatLayout = {}
    local totalChatHeight = 0

    for i, msg in ipairs(chatHistory) do
        local textLen = dxGetTextWidth(msg.text, 1, phone.menuFonts.sfMedium)
        local lines = math.max(1, math.ceil(textLen / maxTextW))
        
        local bubbleW = math.min(textLen, maxTextW) + 30
        local bubbleH = (lines * 20) + 16 
        
        local nameLabelH = 20 
        local totalItemH = bubbleH + nameLabelH
        
        table.insert(chatLayout, {
            w = bubbleW, 
            h = bubbleH, 
            totalH = totalItemH, 
            lines = lines, 
            textLen = textLen
        })
        
        totalChatHeight = totalChatHeight + totalItemH + 10 
    end

    local visibleArea = phone.screenH - headerH - inputAreaHeight - 30
    local maxScroll = math.min(0, visibleArea - totalChatHeight)

    if forceScrollBottom then
        scrollY = maxScroll
        forceScrollBottom = false
    end

    if scrollY < maxScroll then scrollY = maxScroll end
    if scrollY > 0 then scrollY = 0 end

    dxDrawRectangle(0, 0, phone.screenW, phone.screenH, tocolor(18, 18, 20, 255))

    local currentY = headerH + 15 + scrollY

    for i, msg in ipairs(chatHistory) do
        local layout = chatLayout[i]

        if (currentY + layout.totalH) > 0 and currentY < inputY then
            if msg.role == "ai" then

                dxDrawText("ChatGPT", 25, currentY, 25 + layout.w, currentY + 20, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "left", "center")
                
                local bubbleY = currentY + 20
                dxDrawSmoothRect(15, bubbleY, layout.w, layout.h, tocolor(44, 44, 46, 255), 14)
                dxDrawText(msg.text, 30, bubbleY + 8, 30 + maxTextW, bubbleY + layout.h - 8, tocolor(240, 240, 240, 255), 1, phone.menuFonts.sfMedium, "left", "center", true, true)
                
                if isAITyping and i == #chatHistory and (getTickCount() % 600 < 300) then
                    local cursorX = 30 + math.min(layout.textLen % maxTextW, maxTextW) + 2
                    local cursorY = bubbleY + 8 + ((layout.lines - 1) * 20)
                    dxDrawText("|", cursorX, cursorY, cursorX + 10, cursorY + 20, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "left", "top")
                end
            else
                local boxX = phone.screenW - 15 - layout.w
                
                dxDrawText("Sen", boxX, currentY, phone.screenW - 25, currentY + 20, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "right", "center")
                
                local bubbleY = currentY + 20
                dxDrawSmoothRect(boxX, bubbleY, layout.w, layout.h, tocolor(10, 132, 255, 255), 14)
                dxDrawText(msg.text, boxX + 15, bubbleY + 8, boxX + layout.w - 15, bubbleY + layout.h - 8, tocolor(255, 255, 255, 255), 1, phone.menuFonts.sfMedium, "left", "center", true, true)
            end
        end
        currentY = currentY + layout.totalH + 10 
    end

    dxDrawRectangle(0, 0, phone.screenW, headerH - 15, tocolor(25, 25, 25, 255))
    dxDrawSmoothRect(0, 0, phone.screenW, headerH, tocolor(25, 25, 25, 255), 20)
    
    dxDrawImage(5, 38, 45, 45, "images/gpt.png")
    dxDrawText("ChatGPT", 55, 27, phone.screenW, headerH, tocolor(255, 255, 255, 255), 1, phone.menuFonts.sfBold, "left", "center")
    dxDrawText("Bugün Nereden başlayalım?", 55, 57, phone.screenW, headerH, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "left", "center")

    dxDrawRectangle(0, inputY + 15, phone.screenW, inputAreaHeight - 15, tocolor(25, 25, 25, 255))
    dxDrawSmoothRect(0, inputY, phone.screenW, inputAreaHeight, tocolor(25, 25, 25, 255), 20)
    
    local boxColor = aiInput.active and tocolor(44, 44, 46, 255) or tocolor(35, 35, 35, 255)
    dxDrawSmoothRect(15, inputY + 20, phone.screenW - 75, 45, boxColor, 22) 
    
    local dText = aiInput.text
    if aiInput.active and (getTickCount() % 1000 < 500) then dText = dText .. "|" end
    if dText == "" and not aiInput.active then
        dxDrawText("Bir şeyler sor...", 30, inputY + 20, phone.screenW - 75, inputY + 65, tocolor(150, 150, 150, 255), 1, phone.menuFonts.sfMedium, "left", "center")
    else
        dxDrawText(dText, 30, inputY + 20, phone.screenW - 85, inputY + 65, tocolor(255, 255, 255, 255), 1, phone.menuFonts.sfMedium, "left", "center", true)
    end

    local canSend = not isWaitingForResponse and not isAITyping and aiInput.text ~= ""
    local cooldownPassed = (lastMessageTime == 0) or (getTickCount() - lastMessageTime >= MESSAGE_COOLDOWN)
    canSend = canSend and cooldownPassed
    
    local sendHover = (rtX >= phone.screenW - 50 and rtX <= phone.screenW - 15 and rtY >= inputY + 25 and rtY <= inputY + 60)
    local sendColor = canSend and (sendHover and tocolor(80, 180, 255, 255) or tocolor(10, 132, 255, 255)) or tocolor(50, 50, 50, 255)
    
    dxDrawSmoothRect(phone.screenW - 50, inputY + 25, 35, 35, sendColor, 17)
    dxDrawText("", phone.screenW - 50, inputY + 25, phone.screenW - 15, inputY + 60, tocolor(255, 255, 255, 255), 1.2, phone.menuFonts.icon, "center", "center")
end

function clickAI(phone, button, state, rtX, rtY)
    if button ~= "left" or state ~= "down" then return end

    local headerH = 85
    local inputAreaHeight = 95
    local inputY = phone.screenH - inputAreaHeight

    if rtX >= 5 and rtX <= 50 and rtY >= 38 and rtY <= 83 then
        phone.currentScreen = "home"
        aiInput.active = false
        guiSetInputEnabled(false)
        guiSetInputMode("allow_binds")
        guiSetPosition(hiddenEditBox, -1000, -1000, false)
        return
    end

    if rtX >= 15 and rtX <= phone.screenW - 75 and rtY >= inputY + 20 and rtY <= inputY + 65 then
        aiInput.active = true
        guiSetInputEnabled(true)
        guiSetInputMode("no_binds")
        guiSetText(hiddenEditBox, aiInput.text)
        guiBringToFront(hiddenEditBox)
        return
    else
        if aiInput.active then
            aiInput.active = false
            guiSetInputEnabled(false)
            guiSetInputMode("allow_binds")
            guiSetPosition(hiddenEditBox, -1000, -1000, false)
        end
    end

    if rtX >= phone.screenW - 50 and rtX <= phone.screenW - 15 and rtY >= inputY + 25 and rtY <= inputY + 60 then
        if isWaitingForResponse or isAITyping then return end
        if lastMessageTime > 0 and (getTickCount() - lastMessageTime) < MESSAGE_COOLDOWN then
            if myPhone then myPhone:showIslandNotification("warning", "Asistan", "5 dakika beklemeniz gerekiyor.", 3000) end
            return
        end

        if aiInput.text ~= "" then
            table.insert(chatHistory, { role = "user", text = aiInput.text })
            table.insert(chatHistory, { role = "ai", text = "Cevap bekleniyor..." })
            forceScrollBottom = true
            
            isWaitingForResponse = true
            lastMessageTime = getTickCount()
            triggerServerEvent("telefon:yapayZekaSor", localPlayer, aiInput.text)
            
            aiInput.text = ""
            guiSetText(hiddenEditBox, "")
            
            aiInput.active = false
            guiSetInputEnabled(false)
            guiSetInputMode("allow_binds")
        end
    end
end

addEventHandler("onClientKey", root, function(button, press)
    if not myPhone or not myPhone.isOpen or myPhone.currentScreen ~= "ai" then return end
    if aiInput.active then cancelEvent() end 
    
    if press then
        if button == "mouse_wheel_down" then 
            scrollY = scrollY - 40
        elseif button == "mouse_wheel_up" then 
            scrollY = scrollY + 40
        elseif (button == "enter" or button == "num_enter") and aiInput.active then
            clickAI(myPhone, "left", "down", myPhone.screenW - 30, myPhone.screenH - 50)
        end
    end
end)