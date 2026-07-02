local sx, sy = guiGetScreenSize()

function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local localPlayer = getLocalPlayer()
local root = getRootElement()
local gatesList1 = {}
local gateID = nil
local version = "v2.1"

local ownObjectDatas = {}
local self = { clicked = false, draggedIcon = nil, hover = nil, cursortable = {} }
local default_position = {0, 0, 0, 0, 0, 0}
local currentGateState = nil 
local lastClick = 0

local newGateData = { closed = nil, opened = nil }

local positions = {
	cuboids = {},
	images = {
		['saveicon.png'] = {true, 90, 80, 1, {0, 0, 0, 0}, false, color = tocolor(175, 175, 175), src = 'save.png'},
		['rotation.png'] = {true, 0, 80, 1, {0, 0, 0, 0}, false, color = tocolor(225, 225, 225), src = 'rotate.png'},
		['arrowicon.png'] = {true, -90, 80, 1, {0, 0, 0, 0}, false, color = tocolor(225, 225, 225), src = 'move.png'},
		
		['arrowiconx.png'] = {true, 40, 50, 6, {0, 0, 0, 0}, false, color = tocolor(255,39,39), src = 'move.png'},
		['arrowicony.png'] = {true, 40, 50, 3, {0, 0, 0, 0}, false, color = tocolor(124,197,118), src = 'move.png'},
		['arrowiconz.png'] = {true, 40, 50, 2, {0, 0, 0, 0}, false, color = tocolor(75,123,236), src = 'move.png'},

		['rotationx.png'] = {false, 40, 50, 6, {0, 0, 0, 0}, false, color = tocolor(255,39,39), src = 'rotate.png'},
		['rotationy.png'] = {false, 40, 50, 3, {0, 0, 0, 0}, false, color = tocolor(124,197,118), src = 'rotate.png'},
		['rotationz.png'] = {false, 40, 50, 2, {0, 0, 0, 0}, false, color = tocolor(75,123,236), src = 'rotate.png'},
	}
}

local function hideCursorOnDown() showCursor(false) end
local function showCursorOnUp() showCursor(true) end

local function toggleCursorOnM()
    if currentGateState then
        showCursor(not isCursorShowing())
    end
end

function destroyPreviewObject()
	removeEventHandler('onClientRender', root, editorRender)
	removeEventHandler('onClientClick', root, wearable_on_click_handler)
	removeEventHandler('onClientCursorMove', root, mouse_move_handler)
	
	unbindKey("mouse2", "down", hideCursorOnDown)
	unbindKey("mouse2", "up", showCursorOnUp)
	
	self = { clicked = false, draggedIcon = nil, hover = nil, cursortable = {} }
	default_position = {0, 0, 0, 0, 0, 0}
	setTimer(function()
		if isElement(ownObjectDatas.object) then destroyElement(ownObjectDatas.object) end
		if isElement(x_line_object) then destroyElement(x_line_object) end
		if isElement(y_line_object) then destroyElement(y_line_object) end
		if isElement(z_line_object) then destroyElement(z_line_object) end
		previewObject = nil
		ownObjectDatas = {}
	end,100,1)
end

function finishGateEditor(state, mdl, ex, ey, ez, erx, ery, erz, int, dim)
    ex, ey, ez = string.format("%.3f", ex), string.format("%.3f", ey), string.format("%.3f", ez)
    erx, ery, erz = string.format("%.3f", erx), string.format("%.3f", ery), string.format("%.3f", erz)
    
    local shortString = string.format("X: %s | Y: %s | Z: %s", ex, ey, ez)
    
    if isElement(gWin) then guiSetVisible(gWin, true) end
    guiSetInputEnabled(true) 
    
    if state == "create_closed" then
        newGateData.closed = {tostring(mdl), tostring(int), tostring(dim), ex, ey, ez, erx, ery, erz}
        if isElement(eClosedState) then guiSetText(eClosedState, shortString) end
        
        newGateData.opened = {tostring(mdl), tostring(int), tostring(dim), ex, ey, ez, erx, ery, erz}
        if isElement(eOpenedState) then guiSetText(eOpenedState, shortString) end
        
        if isElement(wCreateNewGate) then guiSetVisible(wCreateNewGate, true) end
    elseif state == "create_opened" then
        newGateData.opened = {tostring(mdl), tostring(int), tostring(dim), ex, ey, ez, erx, ery, erz}
        if isElement(eOpenedState) then guiSetText(eOpenedState, shortString) end
        if isElement(wCreateNewGate) then guiSetVisible(wCreateNewGate, true) end
    elseif state == "edit_closed" then
        if isElement(eStartX) then 
            guiSetText(eStartX, ex) guiSetText(eStartY, ey) guiSetText(eStartZ, ez)
            guiSetText(eStartRX, erx) guiSetText(eStartRY, ery) guiSetText(eStartRZ, erz)
            guiSetText(eInt, int) guiSetText(eDim, dim)
            
            guiSetText(eEndX, ex) guiSetText(eEndY, ey) guiSetText(eEndZ, ez)
            guiSetText(eEndRX, erx) guiSetText(eEndRY, ery) guiSetText(eEndRZ, erz)
        end
        if isElement(wGateEntryView) then guiSetVisible(wGateEntryView, true) end
    elseif state == "edit_opened" then
        if isElement(eEndX) then
            guiSetText(eEndX, ex) guiSetText(eEndY, ey) guiSetText(eEndZ, ez)
            guiSetText(eEndRX, erx) guiSetText(eEndRY, ery) guiSetText(eEndRZ, erz)
        end
        if isElement(wGateEntryView) then guiSetVisible(wGateEntryView, true) end
    end
    currentGateState = nil
    showCursor(true)
end

function startGateEditor(model, state, ex, ey, ez, erx, ery, erz)
    currentGateState = state
    ownObjectDatas.model = tonumber(model)
    
    local pX, pY, pZ = ex, ey, ez
    if not pX or pX == 0 then pX, pY, pZ = getElementPosition(localPlayer) end
    local prX, prY, prZ = erx, ery, erz
    if not prX then prX, prY, prZ = getElementRotation(localPlayer) end
    
    local pInt = getElementInterior(localPlayer)
    local pDim = getElementDimension(localPlayer)
    default_position = {pX, pY, pZ, prX, prY, prZ}

    if previewObject then destroyElement(ownObjectDatas.object) end
    
    addEventHandler('onClientClick', root, wearable_on_click_handler)
    addEventHandler('onClientCursorMove', root, mouse_move_handler)
    addEventHandler('onClientRender', root, editorRender)
    
    bindKey("mouse2", "down", hideCursorOnDown)
    bindKey("mouse2", "up", showCursorOnUp)
    
    outputChatBox(">>#f9f9f9 Obje yerleştirme moduna geçtiniz.", 0, 255, 0, true)
    outputChatBox(">>#f9f9f9 Etrafa bakmak için 'Sağ Tık' basılı tutun. Yürümek (imleci açıp/kapatmak) için 'M' tuşunu kullanın.", 0, 255, 0, true)
    
    previewObject = createObject(model, pX, pY, pZ, prX, prY, prZ)
    setElementInterior(previewObject, pInt)
    setElementDimension(previewObject, pDim)
    setElementCollisionsEnabled(previewObject, false)
    setElementAlpha(previewObject, 170)

    x_line_object = createObject(1239, 0, 0, 0)
    setElementAlpha(x_line_object, 0)
    setElementInterior(x_line_object, pInt)
    setElementDimension(x_line_object, pDim)
    attachElements(x_line_object, previewObject, 1.2, 0, 0, 0, 0, 0)
    setElementCollisionsEnabled(x_line_object, false)

    y_line_object = createObject(1239, 0, 0, 0)
    setElementInterior(y_line_object, pInt)
    setElementDimension(y_line_object, pDim)
    setElementAlpha(y_line_object, 0)
    attachElements(y_line_object, previewObject, 0, 1.2, 0, 0, 0, 0)
    setElementCollisionsEnabled(y_line_object, false)

    z_line_object = createObject(1239, 0, 0, 0)
    setElementInterior(z_line_object, pInt)
    setElementDimension(z_line_object, pDim)
    setElementAlpha(z_line_object, 0)
    attachElements(z_line_object, previewObject, 0, 0, 1.2, 0, 0, 0)
    setElementCollisionsEnabled(z_line_object, false)

    ownObjectDatas.object = previewObject
end

function wearable_on_click_handler(button, state)
    if button == 'left' then
        if state == 'down' then
            if self.hover then
                self.clicked = true
                self.draggedIcon = self.hover
                self.cursortable = {}
            end
        else
            self.clicked = false
            self.draggedIcon = nil
            self.cursortable = {}
        end
    end
end

function mouse_move_handler(_, _, C_X, C_Y)
    if self.clicked and self.draggedIcon and isCursorShowing() then
        if not next(self.cursortable) then
            self.cursortable = {C_X, C_Y}
            return
        end

        local c_x, c_y = unpack(self.cursortable)
        local object = ownObjectDatas.object

        local deltaX = C_X - c_x
        local deltaY = C_Y - c_y

        if deltaX == 0 and deltaY == 0 then return end

        local moveSpeed = 0.012 
        local rotSpeed = 0.5
        local amount = 0

        if string.find(self.draggedIcon, 'rotation') then
            amount = (deltaX - deltaY) * rotSpeed
        else
            amount = (deltaX - deltaY) * moveSpeed
        end

        local matrix = getElementMatrix(object)

        if self.draggedIcon == 'arrowiconx.png' then
            default_position[1] = default_position[1] + (matrix[1][1] * amount)
            default_position[2] = default_position[2] + (matrix[1][2] * amount)
            default_position[3] = default_position[3] + (matrix[1][3] * amount)
        elseif self.draggedIcon == 'arrowicony.png' then
            default_position[1] = default_position[1] + (matrix[2][1] * amount)
            default_position[2] = default_position[2] + (matrix[2][2] * amount)
            default_position[3] = default_position[3] + (matrix[2][3] * amount)
        elseif self.draggedIcon == 'arrowiconz.png' then
            default_position[1] = default_position[1] + (matrix[3][1] * amount)
            default_position[2] = default_position[2] + (matrix[3][2] * amount)
            default_position[3] = default_position[3] + (matrix[3][3] * amount)
        elseif self.draggedIcon == 'rotationx.png' then
            default_position[4] = default_position[4] + amount
        elseif self.draggedIcon == 'rotationy.png' then
            default_position[5] = default_position[5] + amount
        elseif self.draggedIcon == 'rotationz.png' then
            default_position[6] = default_position[6] + amount
        end

        setElementPosition(object, default_position[1], default_position[2], default_position[3])
        setElementRotation(object, default_position[4], default_position[5], default_position[6])
        
        setCursorPosition(c_x, c_y)
    end
end

function editorRender()
	local object = ownObjectDatas.object
    self.hover = nil 
    
	if isElement(object) and isElement(x_line_object) and isElement(y_line_object) and isElement(z_line_object) then
		local px, py, pz = getElementPosition(object)
		local x2, y2, z2 = getElementPosition(x_line_object)
		dxDrawLine3D(px, py, pz, x2, y2, z2, tocolor(255,39,39), 0.6)
	
		x2, y2, z2 = getElementPosition(y_line_object)
		dxDrawLine3D(px, py, pz, x2, y2, z2, tocolor(124,197,118), 0.6)
	
		x2, y2, z2 = getElementPosition(z_line_object)
		dxDrawLine3D(px, py, pz, x2, y2, z2, tocolor(75,123,236), 0.6)

		for index, data in pairs(positions.images) do
			local shownImage, ix, iy, cubRoot = unpack(data)
			local cubx, cuby, cubz
			if index == 'arrowiconx.png' or index == 'rotationx.png' then
				cubx, cuby, cubz = getElementPosition(x_line_object)
			elseif index == 'arrowicony.png' or index == 'rotationy.png' then
				cubx, cuby, cubz = getElementPosition(y_line_object)
			elseif index == 'arrowiconz.png' or index == 'rotationz.png' then
				cubx, cuby, cubz = getElementPosition(z_line_object)
			else
				cubx, cuby, cubz = getElementPosition(object)
			end

			if shownImage then
				local SCREEN_X, SCREEN_Y = getScreenFromWorldPosition(cubx, cuby, cubz, 0, false)
				if SCREEN_X or SCREEN_Y then
                    SCREEN_Y = SCREEN_Y + 20
                    local cx, cy, cz, _, _, _, _, cfov = getCameraMatrix()
                    
                    local cam_dist = getDistanceBetweenPoints3D(cubx, cuby, cubz + 0.06, cx, cy, cz)
                    if cam_dist < 1.5 then cam_dist = 1.5 end 
                    
                    local U_sx = sx + 0.715
                    local U_sy = sy + 0.997
                    
                    local posX = SCREEN_X - (ix / cam_dist * sx / 800 / 70 * cfov)
                    local posY = SCREEN_Y - (iy / cam_dist * sy / 600 / 70 * cfov)

                    local posW = 32 / cam_dist * U_sx / 800 / 70 * cfov
                    local posH = 32 / cam_dist * U_sy / 600 / 70 * cfov
                    
                    if posW > 60 then posW = 60 end
                    if posH > 60 then posH = 60 end

                    positions.images[index][5] = {posX,posY,posW,posH}

					dxDrawRectangle(posX, posY, posW, posH, data['color'])
					
					if isInBox(posX, posY, posW, posH) then
                        if not self.clicked then
                            self.hover = index
                        end
                        
						if getKeyState('mouse1') and lastClick <= getTickCount() then
							lastClick = getTickCount() + 200
							if index == 'arrowicon.png' then
								positions.images['arrowiconx.png'][1] = true
								positions.images['arrowicony.png'][1] = true
								positions.images['arrowiconz.png'][1] = true
								positions.images['rotationx.png'][1] = false
								positions.images['rotationy.png'][1] = false
								positions.images['rotationz.png'][1] = false
							elseif index == 'rotation.png' then
								positions.images['arrowiconx.png'][1] = false
								positions.images['arrowicony.png'][1] = false
								positions.images['arrowiconz.png'][1] = false
								positions.images['rotationx.png'][1] = true
								positions.images['rotationy.png'][1] = true
								positions.images['rotationz.png'][1] = true
							elseif index == 'saveicon.png' then 
								local gX, gY, gZ = getElementPosition(object)
								local grX, grY, grZ = getElementRotation(object)
								local int = getElementInterior(object)
                                local dim = getElementDimension(object)
                                local mdl = getElementModel(object)
                                
                                destroyPreviewObject()

                                if currentGateState then
                                    finishGateEditor(currentGateState, mdl, gX, gY, gZ, grX, grY, grZ, int, dim)
                                end
							end
						end
						dxDrawRectangle(posX, posY, posW, posH, tocolor(0, 0, 0, 100))
					end
					dxDrawImage(posX, posY, posW, posH, 'files/'..data['src'])
				end
			end
		end
	end
end

function isInBox(xS,yS,wS,hS)
	if (isCursorShowing()) then
		local cursorX, cursorY = getCursorPosition()
		cursorX, cursorY = cursorX*sx, cursorY*sy
		if(cursorX >= xS and cursorX <= xS+wS and cursorY >= yS and cursorY <= yS+hS) then return true else return false end
	end	
end

addCommandHandler('closeeditor', function()
	if isElement(ownObjectDatas.object) and isElement(x_line_object) then
		destroyPreviewObject()
        
        if isElement(gWin) then guiSetVisible(gWin, true) end
        
        if currentGateState then guiSetInputEnabled(true) end 

        if currentGateState == "create_closed" or currentGateState == "create_opened" then
            if isElement(wCreateNewGate) then guiSetVisible(wCreateNewGate, true) end
        elseif currentGateState == "edit_closed" or currentGateState == "edit_opened" then
            if isElement(wGateEntryView) then guiSetVisible(wGateEntryView, true) end
        end
        
        currentGateState = nil
        showCursor(true)
		outputChatBox('>>#f9f9f9 Gösterim başarıyla kapatıldı.',255,194,14,true)
	else
		outputChatBox('>>#f9f9f9 Aktif bir gösterim bulunamıyor.',255,0,0,true)
	end
end)

function updateSecurityLabel()
    if not isElement(boxGateType) then return end
    local selected = guiComboBoxGetSelected(boxGateType)
    local lbl = nil
    
    if isElement(wCreateNewGate) and GUIEditor_Label and isElement(GUIEditor_Label[5]) then
        lbl = GUIEditor_Label[5]
    elseif isElement(wGateEntryView) and isElement(lPassword) then
        lbl = lPassword
    end
    
    if not isElement(lbl) then return end
    
    if selected == 0 then guiSetText(lbl, "Gerekmez:") 
    elseif selected == 1 then guiSetText(lbl, "Şifre:") 
    elseif selected == 2 then guiSetText(lbl, "Eşya ID:") 
    elseif selected == 3 then guiSetText(lbl, "Eşya ID:Değer:") 
    elseif selected == 4 then guiSetText(lbl, "Keypad Şifre:") 
    elseif selected == 5 then guiSetText(lbl, "Gerekmez:") 
    elseif selected == 6 then guiSetText(lbl, "Faction ID:") 
    elseif selected == 7 then guiSetText(lbl, "Query String:") 
    elseif selected == 8 then guiSetText(lbl, "Araç ID:") 
    elseif selected == 9 then guiSetText(lbl, "Keycard:") 
    else guiSetText(lbl, "Parametre:") end
end

function createGateManagerWindow(gatesList)
    if gWin then closeGateManager() end
    showCursor(true)
    gatesList1 = gatesList
    gWin = guiCreateWindow(sx / 2 - 400, sy / 2 - 300, 800, 600, "Gates Arayüzü © 2020 Alpha Roleplay", false)
    guiWindowSetSizable(gWin, false)
    gatesGridList = guiCreateGridList(0.0113, 0.1417, 0.9775, 0.8633, true, gWin)
    guiGridListSetSelectionMode(gatesGridList, 2)
    bCreateNewGate = guiCreateButton(0.0113, 0.035, 0.0938, 0.09, "Create\nNew Gate", true, gWin)
    guiSetFont(bCreateNewGate, "default-bold-small")
    bReload = guiCreateButton(0.1175, 0.035, 0.1, 0.09, "Reload\nAll Gates", true, gWin)
    guiSetFont(bReload, "default-bold-small")
    bClose = guiCreateButton(0.23, 0.035, 0.1, 0.09, "Close", true, gWin)
    guiSetFont(bClose, "default-bold-small")

    GUIEditor_Label = guiCreateLabel(0.3425, 0.0217, 0.4913, 0.09, "GATES MANAGER", true, gWin)
    guiLabelSetVerticalAlign(GUIEditor_Label, "center")
    guiLabelSetHorizontalAlign(GUIEditor_Label, "center", false)
    guiSetFont(GUIEditor_Label, "default-bold-small")

    if (gatesList) then
        local colID = guiGridListAddColumn(gatesGridList, "ID", 0.07)
        local colObjectID = guiGridListAddColumn(gatesGridList, "Object ID", 0.07)
        local colType = guiGridListAddColumn(gatesGridList, "Type", 0.04)
        local colCode = guiGridListAddColumn(gatesGridList, "Code", 0.07)
        local colCreator = guiGridListAddColumn(gatesGridList, "Creator", 0.07)
        local colOwner = guiGridListAddColumn(gatesGridList, "Owner", 0.10)
        local colAdminNote = guiGridListAddColumn(gatesGridList, "Description", 0.15)
        local colautocloseTime = guiGridListAddColumn(gatesGridList, "Closing Time", 0.08)
        local colmovementTime = guiGridListAddColumn(gatesGridList, "Speed", 0.05)
        local objectInterior = guiGridListAddColumn(gatesGridList, "Int", 0.04)
        local objectDimension = guiGridListAddColumn(gatesGridList, "Dim", 0.04)
        local startX = guiGridListAddColumn(gatesGridList, "Closed X", 0.08)
        local startY = guiGridListAddColumn(gatesGridList, "Closed Y", 0.08)
        local startZ = guiGridListAddColumn(gatesGridList, "Closed Z", 0.08)
        local startRX = guiGridListAddColumn(gatesGridList, "Closed RX", 0.08)
        local startRY = guiGridListAddColumn(gatesGridList, "Closed RY", 0.08)
        local startRZ = guiGridListAddColumn(gatesGridList, "Closed RZ", 0.08)
        local endX = guiGridListAddColumn(gatesGridList, "Opened X", 0.08)
        local endY = guiGridListAddColumn(gatesGridList, "Opened Y", 0.08)
        local endZ = guiGridListAddColumn(gatesGridList, "Opened Z", 0.08)
        local endRX = guiGridListAddColumn(gatesGridList, "Opened RX", 0.08)
        local endRY = guiGridListAddColumn(gatesGridList, "Opened RY", 0.08)
        local endRZ = guiGridListAddColumn(gatesGridList, "Opened RZ", 0.08)
        local colCreatedDate = guiGridListAddColumn(gatesGridList, "Date", 0.15)
        
        for _, record in ipairs(gatesList) do
            local row = guiGridListAddRow(gatesGridList)
            guiGridListSetItemText(gatesGridList, row, colID, tostring(record[1]), false, true)
            guiGridListSetItemText(gatesGridList, row, colObjectID, tostring(record[2]), false, true)
            guiGridListSetItemText(gatesGridList, row, colType, tostring(record[3]), false, true)
            guiGridListSetItemText(gatesGridList, row, colCode, tostring(record[4]), false, false)
            guiGridListSetItemText(gatesGridList, row, colCreator, tostring(record[5]), false, false)
            guiGridListSetItemText(gatesGridList, row, colOwner, tostring(record[24] or "Yok"), false, false) 
            local date = tostring(record[6])
            if date == '0000-00-00 00:00:00' then date = "" end
            guiGridListSetItemText(gatesGridList, row, colCreatedDate, date, false, false)
            guiGridListSetItemText(gatesGridList, row, colAdminNote, tostring(record[7]), false, false)
            guiGridListSetItemText(gatesGridList, row, colautocloseTime, tostring(record[8]), false, true)
            guiGridListSetItemText(gatesGridList, row, colmovementTime, tostring(record[9]), false, true)
            guiGridListSetItemText(gatesGridList, row, objectInterior, tostring(record[10]), false, true)
            guiGridListSetItemText(gatesGridList, row, objectDimension, tostring(record[11]), false, true)
            guiGridListSetItemText(gatesGridList, row, startX, tostring(record[12]), false, true)
            guiGridListSetItemText(gatesGridList, row, startY, tostring(record[13]), false, true)
            guiGridListSetItemText(gatesGridList, row, startZ, tostring(record[14]), false, true)
            guiGridListSetItemText(gatesGridList, row, startRX, tostring(record[15]), false, true)
            guiGridListSetItemText(gatesGridList, row, startRY, tostring(record[16]), false, true)
            guiGridListSetItemText(gatesGridList, row, startRZ, tostring(record[17]), false, true)
            guiGridListSetItemText(gatesGridList, row, endX, tostring(record[18]), false, true)
            guiGridListSetItemText(gatesGridList, row, endY, tostring(record[19]), false, true)
            guiGridListSetItemText(gatesGridList, row, endZ, tostring(record[20]), false, true)
            guiGridListSetItemText(gatesGridList, row, endRX, tostring(record[21]), false, true)
            guiGridListSetItemText(gatesGridList, row, endRY, tostring(record[22]), false, true)
            guiGridListSetItemText(gatesGridList, row, endRZ, tostring(record[23]), false, true)

            local inactiveDays = tonumber(record[25]) or 0
            if inactiveDays >= 60 then
                guiGridListSetItemColor(gatesGridList, row, colID, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colObjectID, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colType, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colCode, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colCreator, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colOwner, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colCreatedDate, 255, 100, 100)
                guiGridListSetItemColor(gatesGridList, row, colAdminNote, 255, 100, 100)
            end
        end
        guiGridListSetSelectionMode(gatesGridList, 0)
        addEventHandler("onClientGUIDoubleClick", root, doubleClickedGate)
        addEventHandler("onClientGUIClick", root, singleClickedGate)
    end
end
addEvent("createGateManagerWindow", true)
addEventHandler("createGateManagerWindow", localPlayer, createGateManagerWindow)

function closeGateManager()
    if gWin then
        removeEventHandler("onClientGUIClick", root, singleClickedGate)
        removeEventHandler("onClientGUIDoubleClick", root, doubleClickedGate)
        destroyElement(gWin)
        gWin = nil
        showCursor(false)
    end
    closeEntryGateView()
    closeCreateGate()
end

function createNewGate()
    if wCreateNewGate then
        closeCreateGate()
        guiSetInputEnabled(false)
    else
        GUIEditor_Window = {}
        GUIEditor_Button = {}
        GUIEditor_Label = {}
        GUIEditor_Edit = {}
        newGateData = { closed = nil, opened = nil }
        
        guiSetInputEnabled(true)
        guiSetEnabled(gWin, false)
        local wx, wy = guiGetPosition(gWin, false)
        wCreateNewGate = guiCreateWindow(wx + 71, wy + 198, 658, 291, "Gate Manager " .. version .. " - Create new gate", false)
        guiWindowSetSizable(wCreateNewGate, false)
        guiSetProperty(wCreateNewGate, "AlwaysOnTop", "true")
        
        GUIEditor_Label[4] = guiCreateLabel(19, 23, 124, 22, "Gate Type: ", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[4], "default-bold-small")
        boxGateType = guiCreateComboBox(143, 23, 246, 22, "(1) For everyone", false, wCreateNewGate)
        guiComboBoxAdjustHeight(boxGateType, 5)
        guiComboBoxAddItem(boxGateType, "(1) For everyone")
        guiComboBoxAddItem(boxGateType, "(2) For everyone with password")
        guiComboBoxAddItem(boxGateType, "(3) Work with item")
        guiComboBoxAddItem(boxGateType, "(4) Work with item and itemvalue")
        guiComboBoxAddItem(boxGateType, "(5) Open with /gate and keypad")
        guiComboBoxAddItem(boxGateType, "(6) Colsphere trigger")
        guiComboBoxAddItem(boxGateType, "(7) For faction ID")
        guiComboBoxAddItem(boxGateType, "(8) Exciter Query String")
        guiComboBoxAddItem(boxGateType, "(9) Work with key to vehicle ID")
        guiComboBoxAddItem(boxGateType, "(10) Keycard")
        guiComboBoxSetSelected(boxGateType, 0)
        
        addEventHandler("onClientGUIComboBoxAccepted", boxGateType, updateSecurityLabel, false)
        
        GUIEditor_Label[5] = guiCreateLabel(393, 24, 82, 21, "Password:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[5], "default-bold-small")
        ePassword = guiCreateEdit(475, 23, 164, 22, "", false, wCreateNewGate)
        
        updateSecurityLabel()
        
        GUIEditor_Label[3] = guiCreateLabel(27, 55, 100, 21, "Obje Modeli (ID):", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[3], "default-bold-small")
        eCreateModel = guiCreateEdit(143, 50, 100, 22, "", false, wCreateNewGate)

        GUIEditor_Label[1] = guiCreateLabel(19, 73, 124, 22, "Gate Closed State :", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[1], "default-bold-small")
        eClosedState = guiCreateEdit(143, 73, 390, 22, "", false, wCreateNewGate)
        bSetClosed = guiCreateButton(540, 73, 100, 22, "3D Ayarla", false, wCreateNewGate)
        guiSetFont(bSetClosed, "default-bold-small")

        GUIEditor_Label[2] = guiCreateLabel(19, 105, 124, 22, "Gate Opened State:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[2], "default-bold-small")
        eOpenedState = guiCreateEdit(143, 105, 390, 22, "", false, wCreateNewGate)
        bSetOpened = guiCreateButton(540, 105, 100, 22, "3D Ayarla", false, wCreateNewGate)
        guiSetFont(bSetOpened, "default-bold-small")

        GUIEditor_Label[7] = guiCreateLabel(19, 137, 154, 22, "Timeout, Speed:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[7], "default-bold-small")
        eTimeOut = guiCreateEdit(143, 137, 122, 22, "", false, wCreateNewGate)
        eSpeed = guiCreateEdit(265, 137, 126, 22, "", false, wCreateNewGate)

        GUIEditor_Label[6] = guiCreateLabel(19, 169, 124, 22, "Description:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[6], "default-bold-small")
        eAdminNote = guiCreateEdit(143, 169, 247, 22, "", false, wCreateNewGate)
        
        GUIEditor_Label[12] = guiCreateLabel(400, 169, 70, 22, "Sahip İsim:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[12], "default-bold-small")
        eOwner = guiCreateEdit(470, 169, 169, 22, "", false, wCreateNewGate)

        GUIEditor_Label[9] = guiCreateLabel(19, 244, 124, 22, "Trigger Distance:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[9], "default-bold-small")
        eTriggerDistFoot = guiCreateEdit(143, 243, 122, 22, "", false, wCreateNewGate)
        
        GUIEditor_Label[10] = guiCreateLabel(155, 228, 100, 15, "On Foot:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[10], "default-small")
        guiLabelSetHorizontalAlign(GUIEditor_Label[10], "center", false)
        eTriggerDistVeh = guiCreateEdit(265, 243, 126, 22, "", false, wCreateNewGate)
        
        GUIEditor_Label[11] = guiCreateLabel(277, 228, 100, 15, "In Vehicle:", false, wCreateNewGate)
        guiSetFont(GUIEditor_Label[11], "default-small")
        guiLabelSetHorizontalAlign(GUIEditor_Label[11], "center", false)

        bCreateGate = guiCreateButton(401, 228, 118, 53, "CREATE", false, wCreateNewGate)
        guiSetFont(bCreateGate, "default-bold-small")
        guiSetEnabled(bCreateGate, false)
        bCancelCreateGate = guiCreateButton(529, 228, 111, 53, "CANCEL", false, wCreateNewGate)
        guiSetFont(bCancelCreateGate, "default-bold-small")
        addEventHandler("onClientGUIChanged", root, validation2)
    end
end

function closeCreateGate()
    if wCreateNewGate then
        removeEventHandler("onClientGUIChanged", root, validation2)
        destroyElement(wCreateNewGate)
        guiSetInputEnabled(false)
        if isElement(gWin) then guiSetEnabled(gWin, true) end
        wCreateNewGate = nil
    end
end

function validation2 ()
    if guiGetText(eClosedState) ~= "" and guiGetText(eOpenedState) ~= "" and guiGetText(eTimeOut) ~= "" and guiGetText(eSpeed) ~= "" then
        guiSetEnabled(bCreateGate, true)
    else
        guiSetEnabled(bCreateGate, false)
    end
end

function singleClickedGate(button, state)
    if button == "left" then
        if source == bClose then
            showCursor(false)
            closeGateManager()
        elseif source == bCancel then
            closeEntryGateView()
        elseif source == bCreateNewGate then
            createNewGate()
        elseif source == bCancelCreateGate then
            closeCreateGate()
            
        elseif source == bSetClosed then
            local mdl = tonumber(guiGetText(eCreateModel))
            if not mdl then outputChatBox("Lütfen önce bir Obje Modeli (ID) girin!", 255,0,0) return end
            if isElement(gWin) then guiSetVisible(gWin, false) end
            if isElement(wCreateNewGate) then guiSetVisible(wCreateNewGate, false) end
            guiSetInputEnabled(false) 
            startGateEditor(mdl, "create_closed")
            showCursor(false)
            
        elseif source == bSetOpened then
            local mdl = tonumber(guiGetText(eCreateModel))
            if not mdl then outputChatBox("Lütfen önce bir Obje Modeli (ID) girin!", 255,0,0) return end
            if isElement(gWin) then guiSetVisible(gWin, false) end
            if isElement(wCreateNewGate) then guiSetVisible(wCreateNewGate, false) end
            guiSetInputEnabled(false)
            
            local ex, ey, ez, erx, ery, erz
            if newGateData.opened then
                ex, ey, ez = tonumber(newGateData.opened[4]), tonumber(newGateData.opened[5]), tonumber(newGateData.opened[6])
                erx, ery, erz = tonumber(newGateData.opened[7]), tonumber(newGateData.opened[8]), tonumber(newGateData.opened[9])
            end
            
            startGateEditor(mdl, "create_opened", ex, ey, ez, erx, ery, erz)
            showCursor(false)
            
        elseif source == bEditSetClosed then
            local mdl = tonumber(guiGetText(eObjectModel))
            local cx, cy, cz = tonumber(guiGetText(eStartX)), tonumber(guiGetText(eStartY)), tonumber(guiGetText(eStartZ))
            local crx, cry, crz = tonumber(guiGetText(eStartRX)), tonumber(guiGetText(eStartRY)), tonumber(guiGetText(eStartRZ))
            if isElement(gWin) then guiSetVisible(gWin, false) end
            if isElement(wGateEntryView) then guiSetVisible(wGateEntryView, false) end
            guiSetInputEnabled(false) 
            startGateEditor(mdl, "edit_closed", cx, cy, cz, crx, cry, crz)
            showCursor(false)
            
        elseif source == bEditSetOpened then
            local mdl = tonumber(guiGetText(eObjectModel))
            local cx, cy, cz = tonumber(guiGetText(eEndX)), tonumber(guiGetText(eEndY)), tonumber(guiGetText(eEndZ))
            local crx, cry, crz = tonumber(guiGetText(eEndRX)), tonumber(guiGetText(eEndRY)), tonumber(guiGetText(eEndRZ))
            if isElement(gWin) then guiSetVisible(gWin, false) end
            if isElement(wGateEntryView) then guiSetVisible(wGateEntryView, false) end
            guiSetInputEnabled(false)
            startGateEditor(mdl, "edit_opened", cx, cy, cz, crx, cry, crz)
            showCursor(false)
            
        elseif source == bCreateGate then
            local tableClosed
            local closedText = guiGetText(eClosedState)
            if string.find(closedText, "<object") then tableClosed = processInput(closedText) else tableClosed = newGateData.closed end
            
            local tableOpened
            local openedText = guiGetText(eOpenedState)
            if string.find(openedText, "<object") then tableOpened = processInput(openedText, 1) else tableOpened = newGateData.opened end
            
            if not tableClosed or not tableOpened then
                outputChatBox("Lütfen kapalı ve açık pozisyonları belirleyin.", 255, 0, 0)
                return
            end
            
            local typeIndex = guiComboBoxGetSelected(boxGateType)
            if typeIndex == -1 then typeIndex = 0 end
            
            triggerServerEvent("addGate", localPlayer, localPlayer, tableClosed[1], tableClosed[4], tableClosed[5], tableClosed[6], tableClosed[7], tableClosed[8], tableClosed[9], tableOpened[4], tableOpened[5], tableOpened[6], tableOpened[7], tableOpened[8], tableOpened[9], (typeIndex + 1), guiGetText(ePassword), guiGetText(eTimeOut), guiGetText(eSpeed), tableClosed[2], tableClosed[3], getElementData(getLocalPlayer(), "account:username"), guiGetText(eAdminNote), false, guiGetText(eTriggerDistFoot), guiGetText(eTriggerDistVeh), guiGetText(eOwner))
            closeCreateGate()
            
        elseif source == bSave then
            local typeIndex = guiComboBoxGetSelected(boxGateType)
            if typeIndex == -1 then typeIndex = 0 end
            
            triggerServerEvent("saveGate", localPlayer, localPlayer, guiGetText(eObjectModel), guiGetText(eStartX), guiGetText(eStartY), guiGetText(eStartZ), guiGetText(eStartRX), guiGetText(eStartRY), guiGetText(eStartRZ), guiGetText(eEndX), guiGetText(eEndY), guiGetText(eEndZ), guiGetText(eEndRX), guiGetText(eEndRY), guiGetText(eEndRZ), (typeIndex + 1), guiGetText(ePassword), guiGetText(eInterval), guiGetText(eSpeed), guiGetText(eInt), guiGetText(eDim), getElementData(getLocalPlayer(), "account:username"), guiGetText(eAdminNote), gateID, false, guiGetText(eTriggerDistFoot), guiGetText(eTriggerDistVeh), guiGetText(eOwner))
            closeEntryGateView()
            
        elseif source == bDelete then
            guiSetVisible(lMsg, true)
            guiSetVisible(bDelete, false)
            guiSetVisible(bGoToGate, false)
            bYes = guiCreateButton(143, 201, 118, 31, "YES", false, wGateEntryView)
            guiSetFont(bYes, "default-bold-small")
            bNo = guiCreateButton(273, 201, 118, 31, "NO", false, wGateEntryView)
            guiSetFont(bYes, "default-bold-small")
            guiSetEnabled(bSave, false)
            guiSetEnabled(bCancel, false)
        elseif source == bNo then
            guiSetVisible(lMsg, false)
            guiSetVisible(bDelete, true)
            guiSetVisible(bGoToGate, true)
            destroyElement(bYes)
            destroyElement(bNo)
            guiSetEnabled(bSave, true)
            guiSetEnabled(bCancel, true)
        elseif source == bYes then
            triggerServerEvent("delGate", localPlayer, localPlayer, "maxime", gateID)
        elseif source == bReload then
            triggerServerEvent("reloadGates", localPlayer, localPlayer)
        elseif source == bGoToGate then
            triggerServerEvent("gotoGate", localPlayer, localPlayer, "gotogate", gateID)
            closeGateManager()
        end
    end
end

function validation ()
    if tonumber(guiGetText(eObjectModel)) and tonumber(guiGetText(eStartX)) and tonumber(guiGetText(eStartY)) and tonumber(guiGetText(eStartZ)) and tonumber(guiGetText(eStartRX)) and tonumber(guiGetText(eStartRY)) and tonumber(guiGetText(eStartRZ)) and tonumber(guiGetText(eEndX)) and tonumber(guiGetText(eEndY)) and tonumber(guiGetText(eEndZ)) and tonumber(guiGetText(eEndRX)) and tonumber(guiGetText(eEndRY)) and tonumber(guiGetText(eEndRZ)) and tonumber(guiGetText(eInterval)) and tonumber(guiGetText(eSpeed)) and tonumber(guiGetText(eInt)) and tonumber(guiGetText(eDim)) then
        guiSetEnabled(bSave, true)
    else
        guiSetEnabled(bSave, false)
    end
end

function getRowFromGateID(gateID)
    for key, row in pairs(gatesList1) do
        if tonumber(row[1]) == tonumber(gateID) then return row end
    end
end

function doubleClickedGate(button, state)
    if button == "left" then
        if source == gatesGridList then
            if wGateEntryView then
                closeEntryGateView()
                guiSetInputEnabled(false)
            end
            guiSetInputEnabled(true)
            guiSetEnabled(gWin, false)
            local row, col = guiGridListGetSelectedItem(source)
            gateID = tonumber(guiGridListGetItemText(source, row, 1))
            local editGateElement = getGateElementFromID(gateID)
            local targetRow = getRowFromGateID(gateID)
            GUIEditor_Label = {}
            GUIEditor_Edit = {}
            local wx, wy = guiGetPosition(gWin, false)
            wGateEntryView = guiCreateWindow(wx + 70, wy + 190, 659, 316, "Gate Manager " .. version .. " - Edit existing gate", false)
            guiWindowSetSizable(wGateEntryView, false)
            guiSetProperty(wGateEntryView, "AlwaysOnTop", "true")
            
            bEditSetClosed = guiCreateButton(19, 73, 120, 22, "Kapalı (3D Ayarla)", false, wGateEntryView)
            guiSetFont(bEditSetClosed, "default-bold-small")
            
            bEditSetOpened = guiCreateButton(19, 105, 120, 22, "Açık (3D Ayarla)", false, wGateEntryView)
            guiSetFont(bEditSetOpened, "default-bold-small")

            eStartX = guiCreateEdit(143, 73, 82, 22, targetRow[12], false, wGateEntryView)
            eStartY = guiCreateEdit(225, 73, 82, 22, targetRow[13], false, wGateEntryView)
            eStartZ = guiCreateEdit(307, 73, 82, 22, targetRow[14], false, wGateEntryView)
            eStartRX = guiCreateEdit(393, 73, 82, 22, targetRow[15], false, wGateEntryView)
            eStartRY = guiCreateEdit(475, 73, 82, 22, targetRow[16], false, wGateEntryView)
            eStartRZ = guiCreateEdit(558, 73, 82, 22, targetRow[17], false, wGateEntryView)
            eEndX = guiCreateEdit(143, 105, 82, 22, targetRow[18], false, wGateEntryView)
            eEndY = guiCreateEdit(225, 105, 82, 22, targetRow[19], false, wGateEntryView)
            eEndZ = guiCreateEdit(307, 105, 82, 22, targetRow[20], false, wGateEntryView)
            eEndRX = guiCreateEdit(393, 105, 82, 22, targetRow[21], false, wGateEntryView)
            eEndRY = guiCreateEdit(475, 105, 82, 22, targetRow[22], false, wGateEntryView)
            eEndRZ = guiCreateEdit(557, 105, 82, 22, targetRow[23], false, wGateEntryView)
            
            GUIEditor_Label[3] = guiCreateLabel(162, 50, 204, 17, "Position ( X, Y, Z )", false, wGateEntryView)
            guiLabelSetHorizontalAlign(GUIEditor_Label[3], "center", false)
            GUIEditor_Label[4] = guiCreateLabel(414, 50, 202, 21, "Rotation ( X, Y, Z )", false, wGateEntryView)
            guiLabelSetHorizontalAlign(GUIEditor_Label[4], "center", false)
            GUIEditor_Label[5] = guiCreateLabel(19, 23, 124, 22, "Gate Type: ", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[5], "default-bold-small")
            
            boxGateType = guiCreateComboBox(143, 23, 246, 22, "(1) For everyone", false, wGateEntryView)
            guiComboBoxAdjustHeight(boxGateType, 5)
            guiComboBoxAddItem(boxGateType, "(1) For everyone")
            guiComboBoxAddItem(boxGateType, "(2) For everyone with password")
            guiComboBoxAddItem(boxGateType, "(3) Work with item")
            guiComboBoxAddItem(boxGateType, "(4) Work with item and itemvalue")
            guiComboBoxAddItem(boxGateType, "(5) Open with /gate and keypad")
            guiComboBoxAddItem(boxGateType, "(6) Colsphere trigger")
            guiComboBoxAddItem(boxGateType, "(7) For faction ID")
            guiComboBoxAddItem(boxGateType, "(8) Exciter Query String")
            guiComboBoxAddItem(boxGateType, "(9) Work with key to vehicle ID")
            guiComboBoxAddItem(boxGateType, "(10) Keycard")
            
            addEventHandler("onClientGUIComboBoxAccepted", boxGateType, updateSecurityLabel, false)
            
            ePassword = guiCreateEdit(475, 23, 164, 22, targetRow[4], false, wGateEntryView)
            lPassword = guiCreateLabel(393, 24, 82, 21, "Password:", false, wGateEntryView)
            guiSetFont(lPassword, "default-bold-small")
            
            local gType = tonumber(targetRow[3]) or 1
            if gType < 1 then gType = 1 end
            guiComboBoxSetSelected(boxGateType, gType - 1)
            
            updateSecurityLabel() 
            
            GUIEditor_Label[6] = guiCreateLabel(19, 169, 124, 22, "Description:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[6], "default-bold-small")
            lMsg = guiCreateLabel(19, 200, 120, 35, "Are you sure?\n This action can't be undone!", false, wGateEntryView)
            guiSetFont(lMsg, "default-small")
            guiLabelSetColor(lMsg, 255, 255, 0)
            guiSetVisible(lMsg, false)
            
            eAdminNote = guiCreateEdit(143, 169, 247, 22, targetRow[7], false, wGateEntryView)
            
            GUIEditor_Label[7] = guiCreateLabel(391, 169, 84, 22, "Object model", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[7], "default-bold-small")
            eObjectModel = guiCreateEdit(475, 169, 165, 22, targetRow[2], false, wGateEntryView)
            
            GUIEditor_Label[8] = guiCreateLabel(321, 137, 154, 22, "Closing interval, Speed:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[8], "default-bold-small")
            eInterval = guiCreateEdit(475, 137, 82, 22, targetRow[8], false, wGateEntryView)
            eSpeed = guiCreateEdit(558, 137, 82, 22, targetRow[9], false, wGateEntryView)
            
            GUIEditor_Label[9] = guiCreateLabel(19, 137, 124, 22, "Int, Dim:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[9], "default-bold-small")
            eInt = guiCreateEdit(144, 137, 81, 22, targetRow[10], false, wGateEntryView)
            eDim = guiCreateEdit(226, 137, 81, 22, targetRow[11], false, wGateEntryView)

            local dataTriggerDistance, dataTriggerDistanceVehicle
            if editGateElement then
                dataTriggerDistance = tonumber(getElementData(editGateElement, "gate:triggerDistance"))
                dataTriggerDistanceVehicle = tonumber(getElementData(editGateElement, "gate:triggerDistanceVehicle"))
            end
            if dataTriggerDistance then dataTriggerDistance = tostring(dataTriggerDistance) or "" else dataTriggerDistance = "" end
            if dataTriggerDistanceVehicle then dataTriggerDistanceVehicle = tostring(dataTriggerDistanceVehicle) or "" else dataTriggerDistanceVehicle = "" end
            
            GUIEditor_Label[13] = guiCreateLabel(19, 244, 124, 22, "Trigger Distance:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[13], "default-bold-small")
            eTriggerDistFoot = guiCreateEdit(143, 243, 122, 22, dataTriggerDistance, false, wGateEntryView)
            
            GUIEditor_Label[14] = guiCreateLabel(155, 228, 100, 15, "On Foot:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[14], "default-small")
            guiLabelSetHorizontalAlign(GUIEditor_Label[14], "center", false)
            eTriggerDistVeh = guiCreateEdit(265, 243, 126, 22, dataTriggerDistanceVehicle, false, wGateEntryView)
            
            GUIEditor_Label[15] = guiCreateLabel(277, 228, 100, 15, "In Vehicle:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[15], "default-small")
            guiLabelSetHorizontalAlign(GUIEditor_Label[15], "center", false)
                   
           GUIEditor_Label[16] = guiCreateLabel(410, 244, 70, 22, "Sahip İsim:", false, wGateEntryView)
            guiSetFont(GUIEditor_Label[16], "default-bold-small")
            eOwner = guiCreateEdit(480, 243, 160, 22, targetRow[24] or "", false, wGateEntryView)

            bDelete = guiCreateButton(143, 275, 118, 31, "DELETE", false, wGateEntryView)
            guiSetFont(bDelete, "default-bold-small")
            bGoToGate = guiCreateButton(273, 275, 118, 31, "GO TO GATE", false, wGateEntryView)
            guiSetFont(bGoToGate, "default-bold-small")
            bSave = guiCreateButton(401, 275, 118, 31, "SAVE", false, wGateEntryView)
            guiSetFont(bSave, "default-bold-small")
            bCancel = guiCreateButton(529, 275, 111, 31, "CANCEL", false, wGateEntryView)
            guiSetFont(bCancel, "default-bold-small")

            addEventHandler("onClientGUIChanged", root, validation)
        end
    end
end

function closeEntryGateView()
    if wGateEntryView then
        removeEventHandler("onClientGUIChanged", root, validation)
        destroyElement(wGateEntryView)
        wGateEntryView = nil
        guiSetInputEnabled(false)
        if isElement(gWin) then guiSetEnabled(gWin, true) end
    end
end

function guiComboBoxAdjustHeight (combobox, itemcount)
    if getElementType(combobox) ~= "gui-combobox" or type(itemcount) ~= "number" then
        error("Invalid arguments @ 'guiComboBoxAdjustHeight'", 2)
    end
    local width = guiGetSize(combobox, false)
    return guiSetSize(combobox, width, (itemcount * 20) + 20, false)
end

function processInput(raw, state)
    local t = {}
    local count = 0
    local z, x, y, cell = nil
    local count = 1
    if state then count = 10 end
    z, x = string.find(raw, 'model="')
    if not x then return t end
    y = string.find(raw, '"', x + 1)
    cell = string.sub(raw, x + 1, y - 1)
    if cell ~= "" then table.insert(t, cell) count = count + 1 else return end

    z, x = string.find(raw, 'interior="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'dimension="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'posX="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'posY="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'posZ="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'rotX="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'rotY="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) count = count + 1 else return end end

    z, x = string.find(raw, 'rotZ="')
    if x then y = string.find(raw, '"', x + 1) cell = string.sub(raw, x + 1, y - 1) if cell ~= "" then table.insert(t, cell) else return end end

    return t
end

function getGateElementFromID(id)
    id = tonumber(id)
    if not id then return false end
    for k, theGate in ipairs(getElementsByType("object", getResourceRootElement(getThisResource()))) do
        local dbid = tonumber(getElementData(theGate, "gate:id"))
        if (dbid == id) then return theGate end
    end
    return false
end

addEventHandler("onClientResourceStop", root, function()
    guiSetInputEnabled(false)
    showCursor(false)
end)


local fastEditWindow, editPass, editDesc, btnFastSave, btnFastCancel
local currentFastEditGateID = nil

addEvent("kapiayar:openPanel", true)
addEventHandler("kapiayar:openPanel", getLocalPlayer(), function(gateID, currentPass, currentDesc)
    if isElement(fastEditWindow) then destroyElement(fastEditWindow) end
    showCursor(true)
    currentFastEditGateID = gateID
    
    local w, h = 320, 210
    local x, y = (sx / 2) - (w / 2), (sy / 2) - (h / 2)
    
    fastEditWindow = guiCreateWindow(x, y, w, h, "Hızlı Kapı Ayarı - Gate ID: " .. gateID, false)
    guiWindowSetSizable(fastEditWindow, false)
    guiSetProperty(fastEditWindow, "AlwaysOnTop", "true")
    
    guiCreateLabel(15, 35, 290, 20, "Açıklama / İsim:", false, fastEditWindow)
    editDesc = guiCreateEdit(15, 55, 290, 25, tostring(currentDesc or ""), false, fastEditWindow)
    
    guiCreateLabel(15, 90, 290, 20, "Şifre / Güvenlik Parametresi:", false, fastEditWindow)
    editPass = guiCreateEdit(15, 110, 290, 25, tostring(currentPass or ""), false, fastEditWindow)
    
    btnFastSave = guiCreateButton(15, 155, 140, 35, "KAYDET", false, fastEditWindow)
    guiSetFont(btnFastSave, "default-bold-small")
    
    btnFastCancel = guiCreateButton(165, 155, 140, 35, "İPTAL", false, fastEditWindow)
    guiSetFont(btnFastCancel, "default-bold-small")
    
    addEventHandler("onClientGUIClick", btnFastSave, function(button, state)
        if button == "left" and state == "up" then
            local newDesc = guiGetText(editDesc)
            local newPass = guiGetText(editPass)
            triggerServerEvent("kapiayar:saveFast", getLocalPlayer(), currentFastEditGateID, newPass, newDesc)
            destroyElement(fastEditWindow)
            showCursor(false)
        end
    end, false)
    
    addEventHandler("onClientGUIClick", btnFastCancel, function(button, state)
        if button == "left" and state == "up" then
            destroyElement(fastEditWindow)
            showCursor(false)
        end
    end, false)
end)


local playerFastEditWindow, playerEditPass, playerEditDesc, playerBtnFastSave, playerBtnFastCancel
local playerCurrentFastEditGateID = nil

addEvent("gateayar:openPanel", true)
addEventHandler("gateayar:openPanel", getLocalPlayer(), function(gateID, currentPass, currentDesc)
    if isElement(playerFastEditWindow) then destroyElement(playerFastEditWindow) end
    showCursor(true)
    playerCurrentFastEditGateID = gateID
    
    local w, h = 320, 210
    local x, y = (sx / 2) - (w / 2), (sy / 2) - (h / 2)
    
    playerFastEditWindow = guiCreateWindow(x, y, w, h, "Kapı Ayarları (Sahip)", false)
    guiWindowSetSizable(playerFastEditWindow, false)
    guiSetProperty(playerFastEditWindow, "AlwaysOnTop", "true")
    
    guiCreateLabel(15, 35, 290, 20, "Kapı İsmi:", false, playerFastEditWindow)
    playerEditDesc = guiCreateEdit(15, 55, 290, 25, tostring(currentDesc or ""), false, playerFastEditWindow)
    
    guiCreateLabel(15, 90, 290, 20, "Yeni Kapı Şifresi:", false, playerFastEditWindow)
    playerEditPass = guiCreateEdit(15, 110, 290, 25, tostring(currentPass or ""), false, playerFastEditWindow)
    
    playerBtnFastSave = guiCreateButton(15, 155, 140, 35, "KAYDET", false, playerFastEditWindow)
    guiSetFont(playerBtnFastSave, "default-bold-small")
    
    playerBtnFastCancel = guiCreateButton(165, 155, 140, 35, "İPTAL", false, playerFastEditWindow)
    guiSetFont(playerBtnFastCancel, "default-bold-small")
    
    addEventHandler("onClientGUIClick", playerBtnFastSave, function(button, state)
        if button == "left" and state == "up" then
            local newDesc = guiGetText(playerEditDesc)
            local newPass = guiGetText(playerEditPass)
            triggerServerEvent("gateayar:saveFast", getLocalPlayer(), playerCurrentFastEditGateID, newPass, newDesc)
            destroyElement(playerFastEditWindow)
            showCursor(false)
        end
    end, false)
    
    addEventHandler("onClientGUIClick", playerBtnFastCancel, function(button, state)
        if button == "left" and state == "up" then
            destroyElement(playerFastEditWindow)
            showCursor(false)
        end
    end, false)
end)
