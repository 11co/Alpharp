addEventHandler('onClientGUIChanged', root, 
    function(element) 
        editing_text = guiGetText(element)
        injecting = false
        for _, v in ipairs(BLOCKED_FUNCTIONS) do
            if (string.find(string.lower(editing_text), string.lower(v))) then 
                injecting = true
            end
        end
        if injecting then
            triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
                style = 'ban',
                reason = '#5001 (1)',
            })
        end
    end
)

setTimer(  
    function()
        for _, editboxs in ipairs(getElementsByType('gui-edit')) do
            if editboxs then
                text = guiGetText(editboxs)
                for _, functionName in ipairs(BLOCKED_FUNCTIONS) do
                    if (string.find(string.lower(text), string.lower(functionName))) then 
                        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
                            style = 'ban',
                            reason = '#5001 (2)',
                        })
                    end
                end
            end
        end
		
		for _, memos in ipairs(getElementsByType('gui-memo')) do
            if memos then
                text = guiGetText(memos)
                for _, functionName in ipairs(BLOCKED_FUNCTIONS) do
                    if (string.find(string.lower(text), string.lower(functionName))) then 
                        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
                            style = 'ban',
                            reason = '#5001 (3)',
                        })
                    end
                end
            end
        end
    end
, 300, 0)

addEventHandler('onClientPaste', root, 
    function(text)
        for _, functionName in ipairs(BLOCKED_FUNCTIONS) do
            if string.find(string.lower(text), string.lower(functionName)) then 
                triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
                    style = 'ban',
                    reason = '#5002',
                })
            end
        end
    end
)
  
-- guiCreateEdit(0,0,500,100, 's')