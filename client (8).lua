local renderingObjects = {}

addEventHandler("onClientResourceStart", resourceRoot, function()
    triggerServerEvent("accessory.request", resourceRoot, localPlayer)
end)

addEvent('accessory.delete', true)
addEventHandler('accessory.delete', resourceRoot, function(entity, key, index)
    if not renderingObjects[entity] then
        return false
    end
    if not renderingObjects[entity][key] then
        return false
    end
    local renderingData = renderingObjects[entity][key][index]
    if renderingData then
        exports.al_attach:detach(renderingData.object)
        renderingData.object:destroy()
    end
end)

addEvent('accessory.create', true)
addEventHandler('accessory.create', resourceRoot, function(entity, key, index)
    if not renderingObjects[entity] then
        renderingObjects[entity] = {}
    end

    if not renderingObjects[entity][key] then
        renderingObjects[entity][key] = {}
    end

    local accessoryData = accessories[key][index]

    local object = Object(accessoryData.modelID, entity.position)
    object:setCollisionsEnabled(false)
    object:setParent(entity)

    exports.al_attach:attach(object, entity, accessoryData.position.bone, accessoryData.position.x, accessoryData.position.y, accessoryData.position.z, accessoryData.position.rx, accessoryData.position.ry, accessoryData.position.rz)

    renderingObjects[entity][key][index] = {
        position = accessoryData.position,
        modelID = accessoryData.modelID,
        object = object
    }
end)

setTimer(function()
    for entity, categories in pairs(renderingObjects) do
        for categoryKey, categoryItems in pairs(categories) do
            for itemIndex, value in pairs(categoryItems) do
                local object = value.object
                if not object or not isElement(object) then

                    return
                end

                if entity.dimension ~= object.dimension then
                    object:setDimension(entity.dimension)
                end
                if entity.interior ~= object.interior then
                    object:setInterior(entity.interior)
                end
            end
        end
    end
end, 0, 0)