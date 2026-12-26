local QBCore = exports['qb-core']:GetCoreObject()
local cam = nil
local currentAnimal = nil

local shopCoords = vector3(561.4207, 2752.8491, 42.8771)
local interactionDistance = 2.0
local spawnRadius = 100.0

local animals = {
    { model = "a_c_shepherd", coords = vector3(566.5, 2743.8, 44.1), heading = 90.0 },
    { model = "a_c_cat_01", coords = vector3(566.3, 2746.4, 43.9), heading = 90.0 },
    { model = "a_c_retriever", coords = vector3(566.3, 2745.0, 43.0), heading = 90.0 },
    { model = "a_c_rabbit_01", coords = vector3(566.5, 2746.4, 42.0), heading = 90.0 },
    { model = "a_c_rottweiler", coords = vector3(566.6, 2743.8, 43.0), heading = 90.0 },
    { model = "a_c_westy", coords = vector3(566.6, 2743.8, 42.0), heading = 90.0 },
    { model = "a_c_pug", coords = vector3(566.6, 2745.1, 44.1), heading = 90.0 },
    { model = "a_c_poodle", coords = vector3(566.6, 2746.4, 43.0), heading = 90.0 },
    { model = "a_c_chop", coords = vector3(566.6, 2745.1, 42.0), heading = 90.0 }
}

local sitScenarios = {
    a_c_shepherd = "WORLD_DOG_SITTING_SHEPHERD",
    a_c_retriever = "WORLD_DOG_SITTING_RETRIEVER",
    a_c_rottweiler = "WORLD_DOG_SITTING_ROTTWEILER",
    a_c_chop = "WORLD_DOG_SITTING_ROTTWEILER",
    a_c_pug = "WORLD_DOG_SITTING_SMALL",
    a_c_westy = "WORLD_DOG_SITTING_SMALL",
    a_c_poodle = "WORLD_DOG_SITTING_SMALL",
    a_c_cat_01 = "WORLD_CAT_SLEEPING_LEDGE",
    a_c_rabbit_01 = "WORLD_RABBIT_EATING"
}

local spawnedAnimals = {}
local spawned = false

Citizen.CreateThread(function()
    local blip = AddBlipForCoord(shopCoords)
    SetBlipSprite(blip, 206)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.9)
    SetBlipColour(blip, 5)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Pet Shop")
    EndTextCommandSetBlipName(blip)
end)

local petshopPed = nil
local pedCoords = shopCoords
local pedHeading = 180.0

Citizen.CreateThread(function()
    local model = GetHashKey("a_f_y_smartcaspat_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(100) end

    petshopPed = CreatePed(4, model, pedCoords.x, pedCoords.y, pedCoords.z - 1.0, pedHeading, false, true)
    SetEntityAsMissionEntity(petshopPed, true, true)
    SetBlockingOfNonTemporaryEvents(petshopPed, true)
    SetEntityInvincible(petshopPed, true)
    FreezeEntityPosition(petshopPed, true)
end)

function spawnAnimals()
    for _, animal in pairs(animals) do
        local modelHash = GetHashKey(animal.model)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do Wait(100) end

        local ped = CreatePed(28, modelHash, animal.coords.x, animal.coords.y, animal.coords.z, animal.heading, false, true)
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetPedCanRagdoll(ped, false)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)

        local scenario = sitScenarios[animal.model]
        if scenario then
            TaskStartScenarioInPlace(ped, scenario, 0, true)
        else
            TaskStandStill(ped, -1)
        end

        table.insert(spawnedAnimals, ped)
    end
end

function deleteAnimals()
    for _, ped in pairs(spawnedAnimals) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    spawnedAnimals = {}
end

Citizen.CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local distance = #(playerCoords - shopCoords)

        if distance < spawnRadius and not spawned then
            spawnAnimals()
            spawned = true
        elseif distance >= spawnRadius and spawned then
            deleteAnimals()
            spawned = false
        end

        Wait(1000)
    end
end)

function Draw3DText(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local pX, pY, pZ = table.unpack(GetGameplayCamCoords())
    local dist = #(vector3(pX, pY, pZ) - vector3(x, y, z))

    local scale = (1 / dist) * 1.2
    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov

    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextCentre(true)

        BeginTextCommandDisplayText("STRING")
        AddTextComponentSubstringPlayerName(text)
        EndTextCommandDisplayText(_x, _y)
    end
end

Citizen.CreateThread(function()
    while true do
        Wait(0)
        local playerCoords = GetEntityCoords(PlayerPedId())
        local dist = #(playerCoords - pedCoords)

        if dist < 3.0 then
            Draw3DText(pedCoords.x, pedCoords.y, pedCoords.z + 1.0, "~w~Press [~g~E~w~] to open petshop menu")
        end

        if dist < interactionDistance and IsControlJustReleased(0, 38) then 
            OpenPetshopMenu()
        end
    end
end)

function OpenPetshopMenu()
    SetNuiFocus(false, false)

    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, true)
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = "showMenu",
        animals = {
            { label = "Shepherd", model = "a_c_shepherd", price = 100000 },
            { label = "Cat", model = "a_c_cat_01", price = 70000 },
            { label = "Retriever", model = "a_c_retriever", price = 100000 },
            { label = "Rabbit", model = "a_c_rabbit_01", price = 50000 },
            { label = "Rottweiler", model = "a_c_rottweiler", price = 150000 },
            { label = "Westy", model = "a_c_westy", price = 100000 },
            { label = "Pug", model = "a_c_pug", price = 100000 },
            { label = "Poodle", model = "a_c_poodle", price = 100000 },
            { label = "Chop", model = "a_c_chop", price = 150000 }
        }
    })

    TriggerEvent("petshop:spawnPreviewAnimal", "a_c_shepherd")
end

RegisterNUICallback("spawnAnimal", function(data, cb)
    if currentAnimal and DoesEntityExist(currentAnimal) then
        DeleteEntity(currentAnimal)
        currentAnimal = nil
    end

    local model = GetHashKey(data.model)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    local animalCoords = vector3(560.0, 2773.0, 5000.0)
    local heading = 180.0 

    currentAnimal = CreatePed(28, model, animalCoords.x, animalCoords.y, animalCoords.z - 1.0, heading, false, true)
    FreezeEntityPosition(currentAnimal, true)
    SetEntityInvincible(currentAnimal, true)

    local animalForward = GetEntityForwardVector(currentAnimal)
    local camPosition = animalCoords + animalForward * 3 

    if cam then
        SetCamCoord(cam, camPosition.x, camPosition.y, camPosition.z)
        PointCamAtCoord(cam, animalCoords.x, animalCoords.y, animalCoords.z + 0.5)
    end

    cb({})
end)

RegisterNUICallback("closeMenu", function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "hideMenu" })

    if currentAnimal and DoesEntityExist(currentAnimal) then
        DeleteEntity(currentAnimal)
        currentAnimal = nil
    end

    RenderScriptCams(false, false, 0, true, true)
    if cam then
        DestroyCam(cam, false)
        cam = nil
    end

    cb({})
end)

RegisterNetEvent("petshop:spawnPreviewAnimal")
AddEventHandler("petshop:spawnPreviewAnimal", function(modelName)
    local data = { model = modelName }

    if currentAnimal and DoesEntityExist(currentAnimal) then
        DeleteEntity(currentAnimal)
        currentAnimal = nil
    end

    local model = GetHashKey(data.model)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    local animalCoords = vector3(560.0, 2773.0, 5000.0)
    local heading = 180.0 

    currentAnimal = CreatePed(28, model, animalCoords.x, animalCoords.y, animalCoords.z - 1.0, heading, false, true)
    FreezeEntityPosition(currentAnimal, true)
    SetEntityInvincible(currentAnimal, true)

    local animalForward = GetEntityForwardVector(currentAnimal)
    local camPosition = animalCoords + animalForward * 3 

    if cam then
        SetCamCoord(cam, camPosition.x, camPosition.y, camPosition.z)
        PointCamAtCoord(cam, animalCoords.x, animalCoords.y, animalCoords.z + 0.5)
    end
end)

RegisterNUICallback("rotatePreviewAnimal", function(data, cb)
    if currentAnimal and DoesEntityExist(currentAnimal) then
        local heading = GetEntityHeading(currentAnimal)
        if data.direction == "left" then
            heading = heading - 15.0
        elseif data.direction == "right" then
            heading = heading + 15.0
        end
        SetEntityHeading(currentAnimal, heading % 360)
    end
    cb({})
end)

RegisterNUICallback("buyAnimal", function(data, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "hideMenu" })

    if currentAnimal and DoesEntityExist(currentAnimal) then
        DeleteEntity(currentAnimal)
        currentAnimal = nil
    end

    local label = data.label or "Animal"
    local model = data.model
    local price = tonumber(data.price) or 0 -- for display only, the server sets the real price

    CreateThread(function()
        local result = exports["qb-input"]:ShowInput({
            header = "Confirm Purchase",
            submitText = "Yes",
            cancelText = "No",
            input = "Do you want to buy a " .. label .. "? Price: $" .. price,
        })

        if result then
            local nameResult = exports["qb-input"]:ShowInput({
                header = "Name your pet",
                submitText = "Submit",
                cancelText = "Cancel",
                inputs = {
                    { type = "text", name = "petName", text = "Name for your " .. label, isRequired = true },
                },
            })

            if nameResult and nameResult.petName then
                local petName = nameResult.petName

                if #petName > 8 then
                    QBCore.Functions.Notify("The name is too long! It should be less than 8 characters.", "error")
                    return
                end

                TriggerServerEvent('petshop:buyAnimal', model, petName)
            else
                QBCore.Functions.Notify("You must enter a name to buy the pet.", "error")
            end
        else
            QBCore.Functions.Notify("Purchase canceled.", "error")
        end
    end)

    cb({})
end)

RegisterNUICallback("sellAnimal", function(_, cb)
    QBCore.Functions.TriggerCallback('qb-core:getPlayerData', function(data)
        local dog = data.dog
        local dogname = data.dogname

        if dog and dog ~= "" then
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

            local result = exports["qb-input"]:ShowInput({
                header = "Sell Pet",
                submitText = "Yes",
                cancelText = "No",
                input = "Do you want to sell your " .. dog .. " named '" .. dogname .. "'? You will receive $" .. halfPrice,
            })

            if result then
                TriggerServerEvent("petshop:sellPet")
            end
        else
            QBCore.Functions.Notify("You don't have a pet to sell.", "error")
        end
    end)
    cb({})
end)
