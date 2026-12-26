local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand("pet", function(source, args, rawCommand)
    local xPlayer = QBCore.Functions.GetPlayer(source)
    if not xPlayer then return end

    local identifier = xPlayer.PlayerData.citizenid

    MySQL.Async.fetchAll("SELECT dog, dogname FROM players WHERE citizenid = @citizenid", {
        ['@citizenid'] = identifier
    }, function(result)
        if result[1] then
            local dog = result[1].dog
            local dogname = result[1].dogname

            if (dog and dog ~= "") or (dogname and dogname ~= "") then
                TriggerClientEvent("pet:openMenu", source, dogname or "Pet", dog or "")
            else
                TriggerClientEvent("QBCore:Notify", source, "❌ You don't have an animal.", "error")
            end
        end
    end)
end)

RegisterNetEvent("pet:updateDogName", function(newName)
    local src = source
    local xPlayer = QBCore.Functions.GetPlayer(src)
    if not xPlayer then return end
    if type(newName) ~= "string" or #newName < 1 or #newName > 8 then return end

    local identifier = xPlayer.PlayerData.citizenid

    MySQL.Async.execute("UPDATE players SET dogname = @dogname WHERE citizenid = @citizenid", {
        ['@dogname'] = newName,
        ['@citizenid'] = identifier
    })
end)

QBCore.Functions.CreateCallback("pet:getDogModel", function(source, cb)
    local xPlayer = QBCore.Functions.GetPlayer(source)
    if not xPlayer then return cb(nil) end

    local identifier = xPlayer.PlayerData.citizenid

    MySQL.Async.fetchScalar("SELECT dog FROM players WHERE citizenid = @citizenid", {
        ['@citizenid'] = identifier
    }, function(dog)
        cb(dog)
    end)
end)
