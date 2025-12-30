local function drawRect(x, y, width, height, color)
    DrawRect(x, y, width, height, color.r, color.g, color.b, color.a)
end

function Draw3DText(coords, text)
	local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
	local pX, pY, pZ = table.unpack(GetGameplayCamCoords())
	local scaleByDistance = (1 / #(vector3(pX, pY, pZ) - vector3(coords.x, coords.y, coords.z))) * 2
	SetTextScale(scaleByDistance, scaleByDistance)
	SetTextFont(4)
	SetTextProportional(1)
	SetTextEntry("STRING")
	SetTextCentre(1)
	SetTextColour(255, 255, 255, 215)
    -- drawRect(_x, _y + 0.075, 0.015 + (#text / 370), 0.2, {r = 0, g = 0, b = 0, a = 150})
	--rectangle scaled by distance
	drawRect(_x, (_y + 0.12 * scaleByDistance), 0.015 + (#text / 260) * scaleByDistance, 0.35 * scaleByDistance, {r = 0, g = 0, b = 0, a = 150})

	AddTextComponentString(text)
	DrawText(_x, _y)
end

function ApplySkinToPed(skin, ped)
	if Config.SkinScript == "qb-clothes" then
		TriggerEvent("qb-clothing:client:loadPlayerClothing", skin, ped)
	elseif Config.SkinScript == "skinchanger" then
	
		TriggerEvent("skinchanger:loadSkin2", ped, skin)
	end
end