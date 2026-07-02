local lastAmmoTick = 0

addEventHandler('onClientPlayerWeaponFire', localPlayer,
    function(weapon)
        local now = getTickCount()
        if now - lastAmmoTick < 70 then return end
        lastAmmoTick = now

        triggerServerEvent('items.useAmmo', localPlayer, weapon)
    end
)


local reloadableWeapons = {
    [22] = true,
    [23] = true,
    [24] = true,
    [25] = true,
    [26] = true,
    [27] = true,
    [28] = true,
    [29] = true,
    [32] = true,
    [30] = true,
    [31] = true,
    [33] = true,
}

bindKey('R', 'down',
    function()
        weapon = getPedWeapon(localPlayer)
        if reloadableWeapons[weapon] then
            triggerServerEvent('items.reloadAmmo', localPlayer, localPlayer, weapon, 1)
        end
    end
)