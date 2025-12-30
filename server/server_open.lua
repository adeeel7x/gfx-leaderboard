if Config.Framework == "newqb" then
    QBCore = exports['qb-core']:GetCoreObject()
elseif Config.Framework == "esx" then
    ESX = nil
    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
elseif Config.Framework == "newesx" then
    ESX = exports['BM-core']:getSharedObject()
elseif Config.Framework == "qb" then
    QBCore = nil
    TriggerEvent('QBCore:GetObject', function(obj) QBCore = obj end)
end

function GetPlayerSkinData(id)
    local p = promise:new()
    if Config.SkinScript == "qb-clothes" then
        ExecuteSql('SELECT * FROM playerskins WHERE citizenid = @citizenid AND active = @active', {
            ['@citizenid'] = id,
            ['@active'] = 1
        }, function(result)
            if result[1] ~= nil then
                p:resolve({tonumber(result[1].model), json.decode(result[1].skin)})
            else
                return p:resolve(nil)
            end
        end)
    elseif Config.SkinScript == "skinchanger" then
        ExecuteSql('SELECT sex, skin FROM users WHERE identifier = @identifier', {
            ['@identifier'] = id
        }, function(result)
            if result[1] then
                local skin = json.decode(result[1].skin)
                if result[1] ~= nil then
                    p:resolve({result[1].sex == "m" and `mp_m_freemode_01` or `mp_f_freemode_01`, skin})
                else
                    return p:resolve(nil)
                end
            end
        end)
    elseif Config.SkinScript == "fivem-appearance" then
        ExecuteSql('SELECT * FROM players_appearance WHERE identifier = @identifier', {
            ["@identifier"] = id
        }, function(result) 
            if result[1] then
                local skin = json.decode(result[1].appearance)
                local model = result[1].model
                if result[1] ~= nil then
                    p:resolve({
                        p:resolve({model, skin})
                    })
                else
                    return p:resolve(nil)
                end
            end
        end)
    end
    return Citizen.Await(p)
end

function GetIdentifier(src)
    if Config.Framework == "esx" or Config.Framework == "newesx" then
       local xPlayer = ESX.GetPlayerFromId(src)
       return xPlayer.identifier
    elseif Config.Framework == "qb" or Config.Framework == "newqb" then
       local xPlayer = QBCore.Functions.GetPlayer(src)
       return xPlayer.PlayerData.citizenid
    elseif Config.Framework == "standalone" then
        local identifiers = GetPlayerIdentifiers(src)
        for i = 1, #identifiers do
            if string.find(identifiers[i], "fivem") then
                return identifiers[i]
            end
        end
    end
end

function GetName(source)
    return (source and GetPlayerName(source) or "Unknown")
end

function GetPicture(id)
    return GetSteamProfilePicture(id)
end

function GetSteamProfilePicture(id)
    local steamid = GetSteamID(id)
    local steam64 = tonumber(string.gsub(steamid,"steam:", ""),16)
    local p = promise:new()
    local url = "https://api.steampowered.com/ISteamUser/GetPlayerSummaries/v2/?key=" .. Config.SteamAPIKey .. "&steamids=" .. steam64
    PerformHttpRequest(url, function(err, text, headers)
        if err == 200 then
            local data = json.decode(text)
            if data.response.players[1] ~= nil then
                p:resolve(data.response.players[1].avatarfull)
            else
                p:resolve(Config.NoImage)
            end
        else
            p:resolve(Config.NoImage)
        end
    end)
    return Citizen.Await(p)
end

function GetSteamID(source)
    local identifiers = GetPlayerIdentifiers(source)
    for i = 1, #identifiers do
        if string.find(identifiers[i], "steam") then
            return identifiers[i]
        end
    end
end


function ExecuteSql(query, parameters, cb)
    local promise = promise:new()
    if Config.SQLScript == "oxmysql" then
        exports.oxmysql:execute(query, parameters, function(data)
            promise:resolve(data)
            if cb then
                cb(data)
            end
        end)
    elseif Config.SQLScript == "ghmattimysql" then
        exports.ghmattimysql:execute(query, parameters, function(data)
            promise:resolve(data)
            if cb then
                cb(data)
            end
        end)
    elseif Config.SQLScript == "mysql-async" then
        MySQL.Async.fetchAll(query, parameters, function(data)
            promise:resolve(data)
            if cb then
                cb(data)
            end
        end)
    end
    return Citizen.Await(promise)
end