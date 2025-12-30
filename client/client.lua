local platformObjects, leaderPeds = {}, {
  ["kills"] = {},
  ["deaths"] = {}
}
local pedInfos = {
  ["kills"] = {},
  ["deaths"] = {}
}
local isMenuOpened = false
local platformModel = "gfx_leader_"
local currentType = "kills"

Citizen.CreateThread(function()
  while true do
    local sleep = 1000
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    for k, v in pairs(Config.Peds) do
      if v.enable then
        local distance = #(coords - v.platformCoords.coords)
        if distance <= 30.0 then
          sleep = 0
          for i = 1, #v.pedCoords do
            local pedCoords = v.pedCoords[i]
            local distance = #(coords - vec3(pedCoords.x, pedCoords.y, pedCoords.z))
            if distance <= 30.0 then
              local ped = leaderPeds[k][i]
              if DoesEntityExist(ped) then
                local pedCoords = GetEntityCoords(ped)
                local distance = #(coords - pedCoords)
                if distance <= 15.0 then
                  local pedInfo = pedInfos[k][i]
                  if pedInfo then
                    local text = ("%s \n Kills: %s \n Deaths: %s \nKD: %s"):format(pedInfo.name, pedInfo.kills, pedInfo.deaths, pedInfo.kd)
                    Draw3DText(pedCoords, text)
                  end
                end
              end
            end
          end
        end
      end
    end
    Citizen.Wait(sleep)
  end
end)



Citizen.CreateThread(function()
  for k, v in pairs(Config.Peds) do
    if v.enable then
      local model = GetHashKey(platformModel .. v.platformColor)
      -- local model = GetHashKey(platformModel)
      Request(model)
      local object = CreateObject(model, v.platformCoords.coords.x, v.platformCoords.coords.y, v.platformCoords.coords.z, false, false, false)
      SetEntityHeading(object, 360-v.platformCoords.heading)
      FreezeEntityPosition(object, true)
      table.insert(platformObjects, object)
      local skins = TriggerCallback("leaderboard:getPlayerSkin", k)
      for i = 1, #skins do
        LoadPed(i, k, skins[i], v.pedCoords)
      end
    else
    end
  end
end)

RegisterNetEvent("leaderboard:changePed", function(index, data, type)
  RemovePed(index, type)
  LoadPed(index, type, data, Config.Peds[type].pedCoords)
end)

function RemovePed(index, type)
  DeletePed(leaderPeds[type][index])
  -- pedInfos[type][index] = nil
  leaderPeds[type][index] = nil
end

function LoadPed(index, type, data, coords)
  local skin = data.skin
  if not skin then return end
  Request(data.model or skin.model)
  local ped = CreatePed(4, data.model or skin.model, coords[index].x, coords[index].y, coords[index].z, coords[index].w, false, false)
  FreezeEntityPosition(ped, true)
  SetEntityInvincible(ped, true)
  SetBlockingOfNonTemporaryEvents(ped, true)
  SetPedCanLosePropsOnDamage(ped, false, 0)
  SetPedCanRagdoll(ped, false)
  ApplySkinToPed(skin.skin or skin, ped)
  if data.kills and data.deaths then
    pedInfos[type][index] = {
      name = data.name,
      kills = data.kills,
      deaths = data.deaths,
      kd = string.format("%.2f", data.kills / data.deaths)
    }
  end
  leaderPeds[type][index] = ped -- it should work with appearance, are you sure? let me try
end


RegisterNetEvent("leaderboard:updateTextInfo", function(type, index, name, kills, deaths)
  pedInfos[type][index] = {
    name = name,
    kills = kills,
    deaths = deaths,
    kd = string.format("%.2f", kills /  deaths)
  }
end)

RegisterCommand("givewep", function()
  local ped = PlayerPedId()
  GiveWeaponToPed(ped, GetHashKey("weapon_pistol"), 999, false, true)
end)

function Request(model)
  RequestModel(model)
  while not HasModelLoaded(model) do
    Citizen.Wait(0)
  end
end

AddEventHandler("onResourceStop", function(name)
  if name == GetCurrentResourceName() then
    for k, v in pairs(platformObjects) do
      DeleteObject(v)
    end
    for k, v in pairs(leaderPeds) do
      for i = 1, #v do
        DeletePed(v[i])
      end
    end
    leaderPeds = {
      ["kills"] = {},
      ["deaths"] = {}
    }
    platformObjects = {}
  end
end)


RegisterNetEvent("gameEventTriggered", function(eventName, args)
  if eventName == "CEventNetworkEntityDamage" then
    local victimEntity, attackEntity, isFatal, damage, weaponUsed, isMelee = args[1], args[2], args[6] == 1, args[3], args[7], args[10]
    local ped = PlayerPedId()
    if victimEntity == ped and isFatal then 
      TriggerServerEvent("leaderboard:death", weaponUsed)
    else
    end
    if attackEntity == ped and isFatal then
      TriggerServerEvent("leaderboard:kill", weaponUsed)
    end
  end
end)

function TriggerCallback(name, ...)
  local id = GetRandomIntInRange(0, 999999)
  local eventName = "gfx-mdt:triggerCallback:" .. id
  local eventHandler
  local promise = promise:new()
  RegisterNetEvent(eventName)
  local eventHandler = AddEventHandler(eventName, function(...)
      promise:resolve(...)
  end)   
  SetTimeout(15000, function()
      promise:resolve("timeout")
      RemoveEventHandler(eventHandler)
  end)
  local args = {...}
  TriggerServerEvent(name, id, args)   
  local result = Citizen.Await(promise)
  RemoveEventHandler(eventHandler)
  return result
end

if Config.OpenKey then
  RegisterKeyMapping(Config.OpenCommand, "Leaderboard", Config.InputType, Config.OpenKey)
end
RegisterCommand(Config.OpenCommand, function()
  isMenuOpened = not isMenuOpened
  local data
  if isMenuOpened then
    data = TriggerCallback("leaderboard:getList", 1, currentType)
    data.profile.mostDeathWeaponLabel = Config.WeaponLabels[data.profile.mostDeathWeapon] or "None"
    data.profile.mostKilledWeaponLabel = Config.WeaponLabels[data.profile.mostKilledWeapon] or "None"
  end
  -- print(json.encode(data.leaderboard, {indent = true}))
  SendNUIMessage({
    type = "display",
    bool = isMenuOpened,
    leaderboard = data and data.leaderboard,
    profile = data and data.profile,
    maxPage = data and data.maxPage,
    page = 1
  })
  SetNuiFocus(isMenuOpened, isMenuOpened)
end)

RegisterNUICallback("close", function()
  isMenuOpened = false
  SendNUIMessage({
    type = "display",
    bool = isMenuOpened,
  })
  SetNuiFocus(isMenuOpened, isMenuOpened)
end)  

RegisterNUICallback("changePage", function(data, cb)
  local id = data.type == "previous" and (data.id - 10 > 0 and data.id - 10 or 1) or data.id + 1
  local data = TriggerCallback("leaderboard:getList", id, currentType)
  SendNUIMessage({
    type = "display",
    bool = isMenuOpened,
    leaderboard = data and data.leaderboard,
    page = data.currentPage,
    maxPage = data.maxPage
  })
end)

RegisterNUICallback("changeType", function(data, cb)
  currentType = data.type
  data = TriggerCallback("leaderboard:getList", 1, currentType)
  data.profile.mostDeathWeaponLabel = Config.WeaponLabels[data.profile.mostDeathWeapon] or "None"
  data.profile.mostKilledWeaponLabel = Config.WeaponLabels[data.profile.mostKilledWeapon] or "None"
  SendNUIMessage({
    type = "display",
    bool = isMenuOpened,
    leaderboard = data and data.leaderboard,
    profile = data and data.profile,
    maxPage = data and data.maxPage,
    page = 1
  })
end)