local QBCore = exports['qb-core']:GetCoreObject()

-- Prices live on the server only. Never trust a price or model sent by a client.
local PETS = {
    a_c_shepherd   = { label = "shepherd",   price = 100000 },
    a_c_cat_01     = { label = "cat_01",     price = 70000 },
    a_c_retriever  = { label = "retriever",  price = 100000 },
    a_c_rabbit_01  = { label = "rabbit_01",  price = 50000 },
    a_c_rottweiler = { label = "rottweiler", price = 150000 },
    a_c_westy      = { label = "westy",      price = 100000 },
    a_c_pug        = { label = "pug",        price = 100000 },
    a_c_poodle     = { label = "poodle",     price = 100000 },
    a_c_chop       = { label = "chop",       price = 150000 }
}

local function notify(src, message, kind)
    TriggerClientEvent('QBCore:Notify', src, message, kind)
end

-- Charging and assigning the pet happen in one handler, so neither can be skipped.
RegisterNetEvent('petshop:buyAnimal', function(model, petName)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local pet = PETS[model]
    if not pet or type(petName) ~= "string" or #petName < 1 or #petName > 8 then
        return notify(src, "Invalid pet or name.", "error")
    end

    if Player.Functions.GetMoney('bank') < pet.price
        or not Player.Functions.RemoveMoney('bank', pet.price) then
        return notify(src, "You don't have enough money.", "error")
    end

    -- Only succeeds if the player has no pet, even if the event is spammed.
    MySQL.Async.execute("UPDATE players SET dog = @dog, dogname = @dogname WHERE citizenid = @citizenid AND (dog IS NULL OR dog = '')", {
        ['@dog'] = pet.label,
        ['@dogname'] = petName,
        ['@citizenid'] = Player.PlayerData.citizenid
    }, function(changed)
        if changed == 1 then
            notify(src, "You bought " .. petName .. "!", "success")
        else
            Player.Functions.AddMoney('bank', pet.price)
            notify(src, "You already have a pet.", "error")
        end
    end)
end)

RegisterNetEvent('petshop:sellPet', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    local identifier = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT dog, dogname FROM players WHERE citizenid = @citizenid', {
        ['@citizenid'] = identifier
    }, function(result)
        local row = result[1]
        local pet = row and row.dog and PETS["a_c_" .. row.dog]
        if not pet then
            return notify(src, "You don't have a pet to sell.", "error")
        end

        -- Remove the pet first and pay only if this call removed it (no double selling).
        MySQL.Async.execute('UPDATE players SET dog = NULL, dogname = NULL WHERE citizenid = @citizenid AND dog = @dog', {
            ['@citizenid'] = identifier,
            ['@dog'] = row.dog
        }, function(changed)
            if changed ~= 1 then return end

            local halfPrice = math.floor(pet.price / 2)
            Player.Functions.AddMoney('bank', halfPrice)
            notify(src, "You sold your pet '" .. (row.dogname or "Pet") .. "' for $" .. halfPrice, "success")
        end)
    end)
end)

QBCore.Functions.CreateCallback('qb-core:getPlayerData', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    local identifier = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT dog, dogname FROM players WHERE citizenid = @citizenid', {
        ['@citizenid'] = identifier
    }, function(result)
        cb(result[1] or {})
    end)
end)
