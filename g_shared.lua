PROTECTED_DATAS = {
    ['account:bakiye'] = true,
    ['account:character:id'] = true,
}

BLOCKED_FUNCTIONS = {
    'outputChatBox',
    'getAllElementData',
    'function',
    'triggerEvent',
    'triggerClientEvent',
    'triggerServerEvent',
    'setElementData',
    'addEvent',
    'addEventHandler',
    'addDebugHook',
    'createExplosion',
    'createProjectile',
    'setElementPosition',
    'createVehicle',
    'setElementHealth',
    'setPedArmor',
	'sendLocalMeAction',
	'sendLocalDoAction',
	'preFunction',
	'loadstring',
}

ALLOWED_TRIGGERS = {
    ['proximity-voice'] = true,
    ['mjolnir.beta -> spoofer'] = true,
    ['afk.sync'] = true,
    ['i:s:w'] = true,
    ['stopAnimation'] = true,
    ['realism:distance'] = true,
    ['time.request'] = true,
    ['requestServerTime'] = true,
    ['discord.sendMessage'] = true,
    ['proximity-voice::broadcastUpdate'] = true,
}
