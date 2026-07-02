function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local sx, sy = guiGetScreenSize()
local ownObjectDatas = {}
local self = {}
local default_position = {0, 0, 0, 0, 0, 0}
local x, y, z = 0.001, 0.001, 0.001
local rx, ry, rz = 1, 1, 1

function destroyPreviewObject()
	removeEventHandler('onClientRender', root, editorRender)
	removeEventHandler('onClientClick', root, wearable_on_click_handler)
	removeEventHandler('onClientCursorMove', root, mouse_move_handler)
	self = {}
	default_position = {0, 0, 0, 0, 0, 0}
	setTimer(function()
		destroyElement(ownObjectDatas.object)
		destroyElement(x_line_object)
		destroyElement(y_line_object)
		destroyElement(z_line_object)
		previewObject = nil
		ownObjectDatas = {}
	end,100,1)
end

function closeObject()
	if isElement(ownObjectDatas.object) and isElement(x_line_object) and isElement(y_line_object) and isElement(z_line_object) then
		destroyPreviewObject()
		outputChatBox('>>#f9f9f9 Kapı gösterimi başarıyla kapatıldı.',255,194,14,true)
	else
		outputChatBox('>>#f9f9f9 Aktif bir gösterilen kapı bulunamıyor.',255,0,0,true)
	end
end
addCommandHandler('closeobject', closeObject)

function createModel(command, model)
	if not state and exports.global:isPlayerHeadAdmin(localPlayer) then
		if not tonumber(model) then
			outputChatBox('SYNTAX: /' .. command .. ' [obje numarası]', 255, 194, 14)
		else
			outputChatBox('>>#F9F9F9 Ön gösterimi durdurmak için /closeobject yazıp durdurabilirsiniz.', 255, 194, 14, true)
			ownObjectDatas.model = model

			local pX, pY, pZ = getElementPosition(localPlayer)
			local prX, prY, prZ = getElementRotation(localPlayer)
			local pInt = getElementInterior(localPlayer)
			local pDim = getElementDimension(localPlayer)
			default_position = {pX, pY, pZ, prX, prY, prZ}

			if previewObject then
				destroyElement(ownObjectDatas.object)
			else
				addEventHandler('onClientClick', root, wearable_on_click_handler)
				addEventHandler('onClientCursorMove', root, mouse_move_handler)
				addEventHandler('onClientRender', root, editorRender)
			end 

			previewObject = createObject(model, pX, pY, pZ, 0, 0, prZ)
			setElementInterior(previewObject, pInt)
			setElementDimension(previewObject, pDim)
			setElementCollisionsEnabled(previewObject, false)
			setElementAlpha(previewObject, 170)

			x_line_object = createObject(1239, 0, 0, 0)
			setElementAlpha(x_line_object, 0)
			setElementInterior(x_line_object, pInt)
			setElementDimension(x_line_object, pDim)
			attachElements(x_line_object, previewObject, 0.6, 0, 0, 0, 0, 0)
			setElementCollisionsEnabled(x_line_object, false)

			y_line_object = createObject(1239, 0, 0, 0)
			setElementInterior(y_line_object, pInt)
			setElementDimension(y_line_object, pDim)
			setElementAlpha(y_line_object, 0)
			attachElements(y_line_object, previewObject, 0, 0.6, 0, 0, 0, 0)
			setElementCollisionsEnabled(y_line_object, false)


			z_line_object = createObject(1239, 0, 0, 0)
			setElementInterior(z_line_object, pInt)
			setElementDimension(z_line_object, pDim)
			setElementAlpha(z_line_object, 0)
			attachElements(z_line_object, previewObject, 0, 0, 0.6, 0, 0, 0)
			setElementCollisionsEnabled(z_line_object, false)
		
			ownObjectDatas.object = previewObject
		end
	end
end
addCommandHandler('createobject', createModel)

local positions = {
	cuboids = {},
	images = {
		['saveicon.png'] = {true, -30, 70, 1, {0, 0, 0, 0}, false, color = tocolor(175, 175, 175), src = 'save.png'},
		['arrowicon.png'] = {true, 20, 70, 1, {0, 0, 0, 0}, false, color = tocolor(225, 225, 225), src = 'move.png'},
		['rotation.png'] = {true, -5, 70, 1, {0, 0, 0, 0}, false, color = tocolor(225, 225, 225), src = 'rotate.png'},
		
		['arrowiconx.png'] = {true, 20, 40, 6, {0, 0, 0, 0}, false, color = tocolor(255,39,39), src = 'move.png'},
		['arrowicony.png'] = {true, 20, 40, 3, {0, 0, 0, 0}, false, color = tocolor(124,197,118), src = 'move.png'},
		['arrowiconz.png'] = {true, 20, 40, 2, {0, 0, 0, 0}, false, color = tocolor(75,123,236), src = 'move.png'},

		['rotationx.png'] = {false, 20, 40, 6, {0, 0, 0, 0}, false, color = tocolor(255,39,39), src = 'rotate.png'},
		['rotationy.png'] = {false, 20, 40, 3, {0, 0, 0, 0}, false, color = tocolor(124,197,118), src = 'rotate.png'},
		['rotationz.png'] = {false, 20, 40, 2, {0, 0, 0, 0}, false, color = tocolor(75,123,236), src = 'rotate.png'},
	}
}

function wearable_on_click_handler(button, state)
	if self.hover then
		if button == 'left' and state == 'down' then
			self.clicked = true
		return
		else
			self.clicked = false
		end
	end
	self.cursortable = {}
end

function wearable_update_position(bool)
    if (bool == true) then
      x, y, z = 0.01, 0.01, -0.01
      rx, ry, rz = 0.1, 0.1, 0.1
    elseif (bool == false) then
      x, y, z = -0.01, -0.01, 0.01
      rx, ry, rz = -0.1, -0.1, -0.1
    end
end

function mouse_move_handler(_, _, C_X, C_Y, w_x, w_y, w_z)
    if self.hover and self.clicked and isCursorShowing() then
		if not next(self.cursortable) then
			self.cursortable = {
				C_X,
				C_Y,
				w_x,
				w_y,
				w_z
			}
		end

    	cur_x, cur_y, cursor_wx, cursor_wy, cursor_wz = unpack(self.cursortable)
		local object = ownObjectDatas.object

		self.localisation = {
			X = {cursor_wx, w_x},
			Y = {cursor_wy, w_y},
			Z = {cursor_wz, w_z}
		  }

		if string.find(self.hover, 'x') then
			CACHE_CHECK, CURR_CHECK = unpack(self.localisation.X)
		elseif string.find(self.hover, 'y') then
			CACHE_CHECK, CURR_CHECK = unpack(self.localisation.Y)
		elseif string.find(self.hover, 'rotationz') then
			CACHE_CHECK, CURR_CHECK = unpack(self.localisation.Y)
		elseif string.find(self.hover, 'z') then
			CACHE_CHECK, CURR_CHECK = unpack(self.localisation.Z)
		else
			return
		end

		if CURR_CHECK < CACHE_CHECK then
			wearable_update_position(true)
		elseif CURR_CHECK > CACHE_CHECK then
			wearable_update_position(false)
		end

		if self.hover == 'arrowiconx.png' then
			local CURR_x = default_position[1]
			default_position[1] = CURR_x + x
		elseif self.hover == 'arrowicony.png' then
			local CURR_y = default_position[2]
			default_position[2] = CURR_y + y
		elseif self.hover == 'arrowiconz.png' then
			local CURR_z = default_position[3]
			default_position[3] = CURR_z + z
		elseif self.hover == 'rotationx.png' then
			local CURR_rx = default_position[4]
			default_position[4] = CURR_rx + rx
		elseif self.hover == 'rotationy.png' then
			local CURR_ry = default_position[5]
			default_position[5] = CURR_ry + ry
		elseif self.hover == 'rotationz.png' then
			local CURR_rz = default_position[6]
			default_position[6] = CURR_rz + rz
		end

		local obX, obY, obZ = getElementPosition(object)
		setElementPosition(object, default_position[1], default_position[2], default_position[3])
		setElementRotation(object, default_position[4], default_position[5], default_position[6])

    	setCursorPosition(cur_x, cur_y)
    end
end

local lastClick = 0
function editorRender()
	local object = ownObjectDatas.object
	if isElement(object) and isElement(x_line_object) and isElement(y_line_object) and isElement(z_line_object) then
		local x, y, z = getElementPosition(object);
		local x2, y2, z2 = getElementPosition(x_line_object);
		dxDrawLine3D(x, y, z, x2, y2, z2, tocolor(255,39,39), 0.6)
	
		local x2, y2, z2 = getElementPosition(y_line_object);
		dxDrawLine3D(x, y, z, x2, y2, z2, tocolor(124,197,118), 0.6)
	
		local x2, y2, z2 = getElementPosition(z_line_object);
		dxDrawLine3D(x, y, z, x2, y2, z2, tocolor(75,123,236), 0.6)

		for index, data in pairs(positions.images) do
			local shownImage, ix, iy, cubRoot = unpack(data)
			if index == 'arrowiconx.png' or index == 'rotationx.png' or index == 'resizeiconx.png' then
				cubx, cuby, cubz = getElementPosition(x_line_object)
			elseif index == 'arrowicony.png' or index == 'rotationy.png' or index == 'resizeicony.png' then
				cubx, cuby, cubz = getElementPosition(y_line_object)
			elseif index == 'arrowiconz.png' or index == 'rotationz.png' or index == 'resizeiconz.png' then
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
				local U_sx = sx + 0.715
				local U_sy = sy + 0.997
				local posX = SCREEN_X - ix / cam_dist * sx / 800 / 70 * cfov
				local posY = SCREEN_Y - iy / cam_dist * sy / 600 / 70 * cfov

				local posW = 24 / cam_dist * U_sx / 800 / 70 * cfov
				local posH = 24 / cam_dist * U_sy / 600 / 70 * cfov
				positions.images[index][5] = {posX,posY,posW,posH}

					dxDrawRectangle(posX, posY, posW, posH, data['color'])
					
					if isInBox(posX, posY, posW, posH) then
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
								ownObjectDatas.position = {gX, gY, gZ, grX, grY, grZ}
								ownObjectDatas.intAndDim = {getElementInterior(object), getElementDimension(object)}
								triggerServerEvent('object -> insert', localPlayer, localPlayer, ownObjectDatas)
								destroyPreviewObject()
							else
								self.hover = index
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
		if(cursorX >= xS and cursorX <= xS+wS and cursorY >= yS and cursorY <= yS+hS) then
			return true
		else
			return false
		end
	end	
end

function nearByObjects()
    if exports.global:isPlayerAdmin(localPlayer) then
        local mx,my,mz = getElementPosition(localPlayer)
        for k,v in ipairs(getElementsWithinRange(mx, my, mz, 15, "object")) do
            local model = getElementModel(v)
            if getElementDimension(localPlayer) == getElementDimension(v) and getElementInterior(localPlayer) == getElementInterior(v) then
                local x,y,z = getElementPosition(v)
                local dist = getDistanceBetweenPoints3D(x,y,z,mx,my,mz)
                if dist < 5 then
                    if getElementData(v, 'object') then 
                        outputChatBox(">>#f9f9f9 "..engineGetModelNameFromID(model).." ("..model..") isimli obje numarası: #"..(getElementData(v, 'dbid') or 0),0,0,255,true)
                    end
                end
            end
        end
    end
end
addCommandHandler('nearbyobject', nearByObjects)
addCommandHandler('nearbyobjects', nearByObjects)