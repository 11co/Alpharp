--  sC,sD = guiGetScreenSize()
--  C,D = 450,320	
--  A = (sC/2) - (C/2)
--  B = (sD/2) - (D/2)

--  local typesAdminPlate = {
--  	{" [TR Plaka] Mavi", "trmavi", " ", 8},	
--  	{" [TR Plaka] Kırmızı", "trkirmizi", " ", 8},	
--  	{" [Özel Plaka] Beyaz", "plakabeyaz", " ", 10},
--  	{" [Özel Plaka] Sarı", "plakasari", " ", 8},
--  	{" [Özel Plaka] Siyah", "plakasiyah", " ", 8},
--  	{" [Özel Plaka] Kırmızı", "plakakirmizi", " ", 8},
--  	{" YouTuber Plaka", "youtuber", " ", 8},

--  }

--  adminPlateWindow = guiCreateWindow(A, B, C, D, "devXevan - Plaka Sistemi", false)
--  guiWindowSetSizable(adminPlateWindow, false)
--  guiSetVisible(adminPlateWindow, false)

--  adminTypePlateGrid = guiCreateGridList(30, 45, 390, 150, false, adminPlateWindow)
--  typeAPlate = guiGridListAddColumn(adminTypePlateGrid, "Plaka Tipi:", 0.5)
--  exaplePlate = guiGridListAddColumn(adminTypePlateGrid, " ", 0.4)

--  acceptAdminBtn = guiCreateButton(30, 265, 195, 25, "Onayla", false, adminPlateWindow)
--  closeWindow = guiCreateButton(235, 265, 190, 25, "Kapat", false, adminPlateWindow)



--  plateEdit = guiCreateEdit(420/2-250/2, 210, 250, 40, "", false, adminPlateWindow)
--  local xevanfont = guiCreateFont("assets/plakafont2.ttf", 25)
--  guiEditSetMaxLength ( plateEdit, 8 )

--  guiSetFont(plateEdit, xevanfont)
--  guiSetInputMode('no_binds_when_editing')

--  for i,v in pairs(typesAdminPlate) do
--  	local row = guiGridListAddRow ( adminTypePlateGrid ) 
--  	guiGridListSetItemText (adminTypePlateGrid, row,1, v[1], false, false ) 
--  	guiGridListSetItemData (adminTypePlateGrid, row,1, v ) 
--  	guiGridListSetItemText (adminTypePlateGrid, row,2, v[3], false, false ) 
--  end

--  addEventHandler("onClientGUIClick",root, function()
--  	if source == closeWindow then
--  		guiSetVisible(adminPlateWindow, not guiGetVisible(adminPlateWindow)) 
--  		showCursor(guiGetVisible(adminPlateWindow)) 
--  		guiSetInputEnabled(guiGetVisible(adminPlateWindow))
--  	elseif source == adminTypePlateGrid then
--  		local data = guiGridListGetItemData(adminTypePlateGrid, guiGridListGetSelectedItem(adminTypePlateGrid), 1)
--  		guiSetText(plateEdit, "devXevan")
--  	elseif source == acceptAdminBtn then
--  		local typeAdminPlate = ""
--  		local typeAPlate = guiGridListGetItemText(adminTypePlateGrid, guiGridListGetSelectedItem(adminTypePlateGrid), 1)
--  		for i,v in pairs(typesAdminPlate) do
--  			if typeAPlate == v[1] then
--  				typeAdminPlate = v[2]
--  			end
--  		end
--  		local plate = guiGetText(plateEdit)
--  		if typeAPlate ~= "" and plate ~= "" then
--  			setElementData(getPedOccupiedVehicle(localPlayer), "vehicle:plate:type", typeAdminPlate)
--  			setElementData(getPedOccupiedVehicle(localPlayer), "vehicle:plate", plate)
--  		end
--  	end
--  end)

--  local t = getTickCount()
--  function plakasistemi()
--  if isPedInVehicle(localPlayer) then
--  	 guiSetVisible(adminPlateWindow, not guiGetVisible(adminPlateWindow))
--  	 showCursor(not isCursorShowing())
--  	 guiSetInputEnabled(guiGetVisible(adminPlateWindow))

--  else
--  triggerServerEvent("xevan_hata", localPlayer, localPlayer)
--  end		
--  end

--  bindKey ("O","down", plakasistemi)