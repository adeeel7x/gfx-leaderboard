local Leaderboard = {}
local orderedBoard = {
    ["kills"] = {},
    ["deaths"] = {}
}
local indexesByIds = {
    ["kills"] = {},
    ["deaths"] = {}
}

Citizen.CreateThread(function()
    ExecuteSql("SELECT * FROM gfx_leaderboard", {}, function(data)
        if data then
            for i = 1, #data do
                data[i].gunsdeath = json.decode(data[i].gunsdeath)
                data[i].gunskill = json.decode(data[i].gunskill)
                Leaderboard[data[i].id] = data[i]
                Leaderboard[data[i].id].image = data[i].image or Config.NoImage
            end
            for k, v in spairs(Leaderboard, function(t, a, b) return t[b].kills < t[a].kills end) do
                if #orderedBoard["kills"] < 4 then
                    local data = GetPlayerSkinData(v.id)
                    if data then
                        v.skin = {
                            model = data[1],
                            skin = data[2]
                        }
                    end
                end
                table.insert(orderedBoard["kills"], v)
                indexesByIds["kills"][v.id] = #orderedBoard["kills"]
            end
            local orderedList = {}
            for k, v in spairs(Leaderboard, function(t, a, b) return t[b].deaths < t[a].deaths end) do
                if #orderedBoard["deaths"] < 4 then
                    local data = GetPlayerSkinData(v.id)
                    if data then

                        v.skin = {
                            model = data[1],
                            skin = data[2]
                        }
                    end
                end
                table.insert(orderedBoard["deaths"], v)
                indexesByIds["deaths"][v.id] = #orderedBoard["deaths"]
            end
        end
    end)
end)

function spairs(t, order)
    local keys = {}
    for k in pairs(t) do keys[#keys+1] = k end
    if order then
        table.sort(keys, function(a,b) return order(t, a, b) end)
    else
        table.sort(keys)
    end

    local i = 0
    return function()
        i = i + 1
        if keys[i] then
            return keys[i], t[keys[i]]
        end
    end
end

function GetIndexById(id, type)
    return tonumber(indexesByIds[type][id])
end

RegisterCommand("addstats", function(source, args)
    local id = GetIdentifier(source)
    UpdateStat(source, "kills", id, "zort")
end)

RegisterServerEvent("leaderboard:death", function(weapon)
    local src = source
    local id = GetIdentifier(src)
    UpdateStat(src, "deaths", id, weapon)
end)

RegisterServerEvent("leaderboard:kill", function(weapon)
    local src = source
    local id = GetIdentifier(src)
    UpdateStat(src, "kills", id, weapon)
end)



function UpdateStat(src, statType, id, weapon)
    if statType == "deaths" then
        if Leaderboard[id] then
            Leaderboard[id].deaths = Leaderboard[id].deaths + 1
            Leaderboard[id].gunsdeath[Config.WeaponHash[weapon]] = Leaderboard[id].gunsdeath[Config.WeaponHash[weapon]] and Leaderboard[id].gunsdeath[Config.WeaponHash[weapon]] + 1 or 1
            local index = GetIndexById(id, "deaths")
            if index and index ~= 1 then
                local previousIndex = index - 1
                if orderedBoard["deaths"][index].deaths > orderedBoard["deaths"][previousIndex].deaths then
                    local temp = orderedBoard["deaths"][index]
                    orderedBoard["deaths"][index] = orderedBoard["deaths"][previousIndex]
                    orderedBoard["deaths"][previousIndex] = temp
                    indexesByIds["deaths"][orderedBoard["deaths"][index].id] = index
                    indexesByIds["deaths"][orderedBoard["deaths"][previousIndex].id] = previousIndex
                    if index < 4 then
                        local data = GetPlayerSkinData(id)
                        orderedBoard["deaths"][previousIndex].skin = {
                            model = data[1],
                            skin = data[2],
                        }
                        if index > 3 then
                            orderedBoard["deaths"][index].skin = nil
                        end
                        TriggerClientEvent("leaderboard:changePed", -1, previousIndex, orderedBoard["deaths"][previousIndex], "deaths")
                        TriggerClientEvent("leaderboard:changePed", -1, index, orderedBoard["deaths"][index], "deaths")
                    end
                end 
            end
        else
            Leaderboard[id] = {
                name = GetName(src),
                id = id,
                kills = 0,
                deaths = 1,
                gunskill = {},
                gunsdeath = {
                    [Config.WeaponHash[weapon]] = 1
                },
                image = GetPicture(src)
            }
            table.insert(orderedBoard["deaths"], Leaderboard[id])
            table.insert(orderedBoard["kills"], Leaderboard[id])
            indexesByIds["kills"][id] = #orderedBoard["kills"]
            indexesByIds["deaths"][id] = #orderedBoard["deaths"]
            ExecuteSql("INSERT INTO gfx_leaderboard (id, name, kills, deaths, gunskill, gunsdeath, image) VALUES (@id, @name, @kills, @deaths, @gunskill, @gunsdeath, @image)", {
                ["@id"] = id,
                ["@kills"] = 0,
                ["@deaths"] = 1,
                ["@name"] = Leaderboard[id].name,
                ["@gunskill"] = json.encode({}),
                ["@gunsdeath"] = json.encode({
                    [Config.WeaponHash[weapon]] = 1
                }),
                ["@image"] = Leaderboard[id].image
            })
        end
    elseif statType == "kills" then
        if Leaderboard[id] then
            Leaderboard[id].kills = Leaderboard[id].kills + 1
            Leaderboard[id].gunskill[Config.WeaponHash[weapon]] = Leaderboard[id].gunskill[Config.WeaponHash[weapon]] and Leaderboard[id].gunskill[Config.WeaponHash[weapon]] + 1 or 1
            local index = GetIndexById(id, "kills")
            local previousIndex = index - 1
            if index and index ~= 1 then
                if orderedBoard["kills"][index].kills > orderedBoard["kills"][previousIndex].kills then
                    local temp = orderedBoard["kills"][index]
                    orderedBoard["kills"][index] = orderedBoard["kills"][previousIndex]
                    orderedBoard["kills"][previousIndex] = temp
                    indexesByIds["kills"][orderedBoard["kills"][index].id] = index
                    indexesByIds["kills"][orderedBoard["kills"][previousIndex].id] = previousIndex
                    if index < 4 then
                        if not orderedBoard["kills"][previousIndex].skin then
                            local data = GetPlayerSkinData(id)
                            orderedBoard["kills"][previousIndex].skin = {
                                model = data[1],
                                skin = data[2]
                            }
                        end
                        if index > 3 then
                            orderedBoard["kills"][index].skin = nil
                        end
                        TriggerClientEvent("leaderboard:changePed", -1, previousIndex, orderedBoard["kills"][previousIndex], "kills")
                        TriggerClientEvent("leaderboard:changePed", -1, index, orderedBoard["kills"][index], "kills")
                    end
                end 
                
            end
            if index < 4  then
                if previousIndex ~= 0 then
                    TriggerClientEvent("leaderboard:updateTextInfo", -1, "kills", previousIndex, orderedBoard["kills"][previousIndex].name, orderedBoard["kills"][previousIndex].kills, orderedBoard["kills"][previousIndex].deaths)
                end
                TriggerClientEvent("leaderboard:updateTextInfo", -1, "kills", index, orderedBoard["kills"][index].name, orderedBoard["kills"][index].kills, orderedBoard["kills"][index].deaths)
            end
        else
            local image = GetPicture(src)
            Leaderboard[id] = {
                id = id,
                name = GetName(src),
                kills = 1,
                deaths = 0,
                gunskill = {},
                gunsdeath = {
                    [Config.WeaponHash[weapon]] = 1
                },
                image = image
            }
            table.insert(orderedBoard["deaths"], Leaderboard[id])
            table.insert(orderedBoard["kills"], Leaderboard[id])
            indexesByIds["kills"][id] = #orderedBoard["kills"]
            indexesByIds["deaths"][id] = #orderedBoard["deaths"]
            ExecuteSql("INSERT INTO gfx_leaderboard (id, name, kills, deaths, gunskill, gunsdeath, image) VALUES (@id, @name, @kills, @deaths, @gunskill, @gunsdeath, @image)", {
                ["@id"] = id,
                ["@kills"] = 1,
                ["@deaths"] = 0,
                ["@name"] = Leaderboard[id].name,
                ["@gunskill"] = json.encode({
                    [Config.WeaponHash[weapon]] = 1
                }),
                ["@gunsdeath"] = json.encode({}),
                ["@image"] = Leaderboard[id].image
            })
        end
    end
    SaveLeaderboardDatas()
end


function RegisterCallback(name, cb)
    RegisterNetEvent(name, function(id, args)
        local src = source
        local eventName = "gfx-mdt:triggerCallback:" .. id
        CreateThread(function()
            local result = cb(src, table.unpack(args))
            TriggerClientEvent(eventName, src, result)
        end)
    end)
end

RegisterCallback("leaderboard:getList", function(source, id, type)
    local list = {}
    local index = orderedBoard[type][id] and id or 1
    local nextId = orderedBoard[type][(id + 9)] and (id + 9) or #orderedBoard[type]
    
    if id ~= 0 and nextId >= id then
        for i = id, nextId do
            if orderedBoard[type][i] then
                table.insert(list, orderedBoard[type][i])
                list[#list].id = i
            end
        end
    end
    local playerId = GetIdentifier(source)
    if not Leaderboard[playerId] then
        Leaderboard[playerId] = {
            id = id,
            name = GetName(source),
            kills = 0,
            deaths = 0,
            gunskill = {},
            gunsdeath = {},
            image = GetPicture(source)
        }
        table.insert(orderedBoard["deaths"], Leaderboard[playerId])
        table.insert(orderedBoard["kills"], Leaderboard[playerId])
        indexesByIds["kills"][playerId] = #orderedBoard["kills"]
        indexesByIds["deaths"][playerId] = #orderedBoard["deaths"]
        ExecuteSql("INSERT INTO gfx_leaderboard (id, name, kills, deaths, gunskill, gunsdeath, image) VALUES (@id, @name, @kills, @deaths, @gunskill, @gunsdeath, @image)", {
            ["@id"] = playerId,
            ["@kills"] = 0,
            ["@deaths"] = 0,
            ["@name"] = Leaderboard[playerId].name,
            ["@gunskill"] = json.encode({}),
            ["@gunsdeath"] = json.encode({}),
            ["@image"] = Leaderboard[playerId].image
        })
    end
    local killIndex, deathIndex = GetIndexById(playerId, "kills"), GetIndexById(playerId, "deaths")
    local kill = Leaderboard[playerId] and Leaderboard[playerId].kills or 0
    local death = Leaderboard[playerId] and Leaderboard[playerId].deaths or 0
    local mostKilledWeapon, mostDeathWeapon = Leaderboard[playerId] and ReturnMaxValuedKey(Leaderboard[playerId].gunskill) or {}, Leaderboard[playerId] and ReturnMaxValuedKey(Leaderboard[playerId].gunsdeath) or {}
    local profileData = {
        name = Leaderboard[playerId].name,
        kill = kill,
        death = death,
        killIndex = killIndex,
        deathIndex = deathIndex,
        mostKilledWeapon = mostKilledWeapon,
        mostDeathWeapon = mostDeathWeapon,
        image = Leaderboard[playerId].image
    }

    return {leaderboard = list, profile = profileData, maxPage = math.ceil(#orderedBoard[type] / 10), currentPage = math.ceil(index / 10)}
end)

function ReturnMaxValuedKey(table)
    local max = 0
    local maxKey = "none"
    for k, v in pairs(table) do
        if v > max then
            max = v
            maxKey = k
        end
    end
    return maxKey
end

RegisterCallback("leaderboard:getPlayerSkin", function(source, type)
    local skinDatas = {}
    for i = 1, 3 do
        if orderedBoard[type][i] then
            table.insert(skinDatas, orderedBoard[type][i])
        end
    end
    return skinDatas
end)

function SaveLeaderboardDatas()
    for k, v in pairs(Leaderboard) do
        ExecuteSql("UPDATE gfx_leaderboard SET kills = @kills, deaths = @deaths, gunskill = @gunskill, gunsdeath = @gunsdeath WHERE id = @id", {
            ["@id"] = v.id,
            ["@kills"] = v.kills,
            ["@deaths"] = v.deaths,
            ["@gunskill"] = json.encode(v.gunskill),
            ["@gunsdeath"] = json.encode(v.gunsdeath)
        })
    end
end

RegisterCommand("saveleaderboard", function(s)
    if s == 0 then
        SaveLeaderboardDatas()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        SaveLeaderboardDatas()
    end
end)

AddEventHandler("playerDropped", function()
    local src = source
    local id = GetIdentifier(src)
    if Leaderboard[id] then
        ExecuteSql("UPDATE gfx_leaderboard SET kills = @kills, deaths = @deaths, gunskill = @gunskill, gunsdeath = @gunsdeath WHERE id = @id", {
            ["@id"] = id,
            ["@kills"] = Leaderboard[id].kills,
            ["@deaths"] = Leaderboard[id].deaths,
            ["@gunskill"] = json.encode(Leaderboard[id].gunskill),
            ["@gunsdeath"] = json.encode(Leaderboard[id].gunsdeath)
        })
        Leaderboard[id] = nil
    end
end)