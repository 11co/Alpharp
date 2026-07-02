function takeItem(item, value)
	if (item > -1) then
		triggerServerEvent('takeItem', localPlayer, localPlayer, item, value)
	end
end

function giveItem(item, value)
	if (item > -1) then
		triggerServerEvent('giveItem', localPlayer, localPlayer, item, value)
	end
end

function hasItem(item, value)
    inventoryItems = getPlayerItems()
    for index, row in ipairs(inventoryItems) do 
        if (tonumber(row.itemid) == tonumber(item)) then
            if value then 
                if tostring(row.value) == tostring(value) then 
                    return row, index
                end
            else
                return row, index
            end
        end 
    end
    return false
end

function getItemValue(item)
    inventoryItems = getPlayerItems()
    for _, row in ipairs(inventoryItems) do 
        if tonumber(row.itemid) == tonumber(item) then
            return row.value
        end 
    end
end

function getAllItemWeight()
    bagWeight = 0
    inventoryItems = getPlayerItems()
    for index, value in ipairs(inventoryItems) do
        bagWeight = bagWeight + (getItemWeight(value.itemid, value.value))
    end
    return bagWeight
end

function hasSpaceForItem(element, item, value)
    return (getAllItemWeight() + getItemWeight(item, value)) <= getMaxWeight(element)
end

function getMaxWeight(element)
    local type, _, capacity = getElementByTableName(element)
    if type == 1 then 
        for index, value in pairs(backpacks) do
            if hasItem(index, 1) then 
                capacity = value
            end 
        end
    end
    return capacity
end

function countItems(item, value)
    count = 0
    inventoryItems = getPlayerItems()
    for index, row in ipairs(inventoryItems) do 
        if not value then value = row.value end
        if tonumber(row.itemid) == tonumber(item) and tostring(row.value) == tostring(value) then 
            if value then 
                if tostring(row.value) == tostring(value) then 
                    count = count + 1
                end
            else
                count = count + 1
            end
        end
    end
    return count
end