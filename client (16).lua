txd = engineLoadTXD("files/cuff.txd")
dff = engineLoadDFF("files/cuff.dff")
engineImportTXD(txd, 331)
engineReplaceModel(dff, 331)

local cuffControls = {
    'fire', 'aim_weapon', 'next_weapon', 'previous_weapon',
    'jump', 'sprint', 'crouch', 'action', 'walk', 'conversation_yes', 'conversation_no',
    'group_control_forwards', 'group_control_back', 'enter_exit', 'vehicle_fire', 'vehicle_secondary_fire', 'vehicle_left', 'vehicle_right',
    'steer_forward', 'steer_back', 'accelerate', 'brake_reverse', 'radio_next', 'radio_previous', 'radio_user_track_skip', 'horn', 'sub_mission',
    'handbrake', 'vehicle_look_left', 'vehicle_look_right', 'vehicle_look_behind', 'vehicle_mouse_look', 'special_control_left', 'special_control_right',
    'special_control_down', 'special_control_up'
}

local blockedCuffKeys = {
    c = true,
    x = true
}

addEventHandler('onClientKey', root,
    function(button, press)
        if not press or getElementData(localPlayer, 'restrain') ~= 1 then return end

        if blockedCuffKeys[button] then
            cancelEvent()
            setPedControlState('crouch', false)
        end
    end
)

addEventHandler('onClientElementDataChange', localPlayer,
    function(dataName, oldValue, newValue)
        if dataName ~= 'custom_using' then return end
        if getElementData(localPlayer, 'restrain') ~= 1 then return end
        if not newValue then return end

        setElementData(localPlayer, 'custom_using', nil)
        triggerServerEvent('al_handcuff:restoreCuffAnimation', localPlayer)
    end
)

setTimer(function()
    if getElementData(localPlayer, 'restrain') ~= 1 then return end

    for i, control in ipairs(cuffControls) do
        toggleControl(control, false)
    end

    setPedControlState('crouch', false)

end, 500, 0)
