local QBCore = exports['qb-core']:GetCoreObject()

QBCore.Functions.CreateCallback('petshop:buyAnimal', function(source, cb, model, price)
    local Player = QBCore.Functions.GetPlayer(source)
    local identifier = Player.PlayerData.citizenid

    MySQL.Async.fetchScalar('SELECT dog FROM players WHERE citizenid = @citizenid', {
        ['@citizenid'] = identifier
    }, function(existingDog)
        if existingDog ~= nil and existingDog ~= '' then
            cb(false, "already_has_pet")
        else
            if Player.Functions.GetMoney('bank') >= price then
                Player.Functions.RemoveMoney('bank', price)
                cb(true)
            else
                cb(false, "not_enough_money")
            end
        end
    end)
end)

RegisterNetEvent('petshop:setPetName', function(model, petName)
    local Player = QBCore.Functions.GetPlayer(source)
    local identifier = Player.PlayerData.citizenid

    local label = ""
    if model == "a_c_shepherd" then label = "shepherd"
    elseif model == "a_c_cat_01" then label = "cat_01"
    elseif model == "a_c_retriever" then label = "retriever"
    elseif model == "a_c_rabbit_01" then label = "rabbit_01"
    elseif model == "a_c_rottweiler" then label = "rottweiler"
    elseif model == "a_c_westy" then label = "westy"
    elseif model == "a_c_pug" then label = "pug"
    elseif model == "a_c_poodle" then label = "poodle"
    elseif model == "a_c_chop" then label = "chop"
    end

    MySQL.Async.execute('UPDATE players SET dog = @dog, dogname = @dogname WHERE citizenid = @citizenid', {
        ['@dog'] = label,
        ['@dogname'] = petName,
        ['@citizenid'] = identifier
    })
end)

RegisterNetEvent('petshop:sellPet', function()
    local Player = QBCore.Functions.GetPlayer(source)
    local identifier = Player.PlayerData.citizenid

    MySQL.Async.fetchAll('SELECT dog, dogname FROM players WHERE citizenid = @citizenid', {
        ['@citizenid'] = identifier
    }, function(result)
        if result[1] and result[1].dog and result[1].dog ~= '' then
            local dog = result[1].dog
            local dogname = result[1].dogname

            local prices = {
                shepherd = 100000,
                cat_01 = 70000,
                retriever = 100000,
                rabbit_01 = 50000,
                rottweiler = 150000,
                westy = 100000,
                pug = 100000,
                poodle = 100000,
                chop = 150000
            }

            local price = prices[dog] or 0
            local halfPrice = math.floor(price / 2)

            Player.Functions.AddMoney('bank', halfPrice)

            MySQL.Async.execute('UPDATE players SET dog = NULL, dogname = NULL WHERE citizenid = @citizenid', {
                ['@citizenid'] = identifier
            })

            TriggerClientEvent('QBCore:Notify', source, "You sold your pet '" .. dogname .. "' for $" .. halfPrice)
        else
            TriggerClientEvent('QBCore:Notify', source, "You don't have a pet to sell.")
        end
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
