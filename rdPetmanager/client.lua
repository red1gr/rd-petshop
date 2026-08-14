local QBCore = exports['qb-core']:GetCoreObject()

local menuOpen = false

RegisterNetEvent("pet:openMenu", function(dogname, dogtype)
    if menuOpen then return end

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        name = dogname,
        image = dogtype .. ".png"
    })
    menuOpen = true
end)

RegisterNUICallback("close", function(_, cb)
    SetNuiFocus(false, false)
    menuOpen = false
    cb({})
end)

RegisterNUICallback("renamePet", function(data, cb)
    local newName = data.newName
    TriggerServerEvent("pet:updateDogName", newName)
    cb({})
end)

RegisterNUICallback("openRenameDialog", function(data, cb)
    local result = exports["dialog"]:Create("Rename Pet", "Enter a new name for your pet", "", "", "Rename", "Cancel")

    if result and result.action ~= "cancel" and result.value and result.value ~= "" then
        local newName = result.value

        if #newName > 8 then
            QBCore.Functions.Notify("❌ The name is rejected because it is longer than 8 characters!", "error")
        else
            TriggerServerEvent("pet:updateDogName", newName)
            QBCore.Functions.Notify("✅ Pet renamed to: " .. newName)

            SetNuiFocus(false, false)
            SendNUIMessage({ action = "hide" })
            menuOpen = false
        end
    else
        QBCore.Functions.Notify("❌ Rename cancelled.", "error")
    end

    cb({})
end)

local currentPet = nil

RegisterNUICallback("wakeUpPet", function(_, cb)
    local playerPed = PlayerPedId()

    QBCore.Functions.TriggerCallback("pet:getDogModel", function(dogModel)
        if not dogModel or dogModel == "" then
            QBCore.Functions.Notify("❌ No dog found in your data.", "error")
            cb({})
            return
        end

        if currentPet then
            QBCore.Functions.Notify("🐶 You already have a pet nearby!", "error")
            cb({})
            return
        end

        local fullModel = "a_c_" .. dogModel:lower()

        if not IsModelInCdimage(fullModel) or not IsModelValid(fullModel) then
            QBCore.Functions.Notify("❌ Invalid pet model.", "error")
            cb({})
            return
        end

        RequestModel(fullModel)
        while not HasModelLoaded(fullModel) do
            Wait(10)
        end

        local coords = GetOffsetFromEntityInWorldCoords(playerPed, 1.5, 1.5, 0)
        local pet = CreatePed(28, fullModel, coords.x, coords.y, coords.z, 0.0, true, false)

        SetBlockingOfNonTemporaryEvents(pet, true)
        SetEntityAsMissionEntity(pet, true, true)
        TaskFollowToOffsetOfEntity(pet, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)

        currentPet = pet
        QBCore.Functions.Notify("🐾 Your pet is now with you!")
    end)

    cb({})
end)

RegisterNUICallback("sendHomePet", function(_, cb)
    if currentPet and DoesEntityExist(currentPet) then
        DeleteEntity(currentPet)
        QBCore.Functions.Notify("🏠 Pet sent home.")
        currentPet = nil
    else
        QBCore.Functions.Notify("❌ No pet to send home.", "error")
    end
    cb({})
end)

local isSitting = false

local dogScenarios = {
    ["a_c_shepherd"] = "WORLD_DOG_SITTING_SHEPHERD",
    ["a_c_retriever"] = "WORLD_DOG_SITTING_RETRIEVER",
    ["a_c_rottweiler"] = "WORLD_DOG_SITTING_ROTTWEILER",
    ["a_c_chop"] = "WORLD_DOG_SITTING_ROTTWEILER",
    ["a_c_pug"] = "WORLD_DOG_SITTING_SMALL",
    ["a_c_westy"] = "WORLD_DOG_SITTING_SMALL",
    ["a_c_poodle"] = "WORLD_DOG_SITTING_SMALL",
    ["a_c_cat_01"] = "WORLD_CAT_SLEEPING_LEDGE",
    ["a_c_rabbit_01"] = "WORLD_RABBIT_EATING"
}

RegisterNUICallback("toggleSitPet", function(_, cb)
    if not currentPet or not DoesEntityExist(currentPet) then
        QBCore.Functions.Notify("❌ No pet is active.", "error")
        cb({})
        return
    end

    if isSitting then
        ClearPedTasks(currentPet)
        local playerPed = PlayerPedId()
        TaskFollowToOffsetOfEntity(currentPet, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
        QBCore.Functions.Notify("🐕 Pet is following you.")
        isSitting = false
    else
        local model = GetEntityModel(currentPet)
        local modelName = GetEntityModelName(model)
        local scenario = dogScenarios[modelName]

        if scenario then
            ClearPedTasks(currentPet)
            TaskStartScenarioInPlace(currentPet, scenario, 0, true)
            QBCore.Functions.Notify("🪑 Pet is sitting.")
            isSitting = true
        else
            QBCore.Functions.Notify("❌ This pet can't sit.", "error")
        end
    end

    cb({})
end)

function GetEntityModelName(hash)
    for name, _ in pairs(dogScenarios) do
        if GetHashKey(name) == hash then
            return name
        end
    end
    return nil
end

function GetMouseCursorWorldPosition()
    local camRot = GetGameplayCamRot(2)
    local camCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(camRot)
    local dest = camCoord + direction * 1000

    local ray = StartShapeTestRay(camCoord.x, camCoord.y, camCoord.z, dest.x, dest.y, dest.z, -1, -1, 1)
    local _, hit, endCoords, _, _ = GetShapeTestResult(ray)
    return hit, endCoords
end

function RotationToDirection(rot)
    local z = math.rad(rot.z)
    local x = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

RegisterNUICallback("startPetPlacement", function(_, cb)
    if not currentPet or not DoesEntityExist(currentPet) then
        QBCore.Functions.Notify("❌ You don't have an active pet.", "error")
        SetNuiFocus(false, false)
        SendNUIMessage({ action = "hide" })
        menuOpen = false

        cb({})
        return
    end

    SetNuiFocus(false, false)
    SendNUIMessage({ action = "hide" })
    menuOpen = false

    local playerPed = PlayerPedId()
    local placing = true
    local markerPos = nil

    QBCore.Functions.Notify("~INPUT_CONTEXT~ to confirm location", "primary")

    Citizen.CreateThread(function()
        while placing do
            Wait(0)
            local hit, coords, _, _ = GetMouseCursorWorldPosition()
            if hit then
                markerPos = coords
                local playerCoords = GetEntityCoords(playerPed)
                local dist = #(playerCoords - markerPos)

                local color = {r = 0, g = 255, b = 0}
                if dist > 20.0 then
                    color = {r = 255, g = 0, b = 0}
                end

                DrawMarker(1, coords.x, coords.y, coords.z + 0.3, 0, 0, 0, 0, 0, 0, 0.35, 0.35, 0.35, color.r, color.g, color.b, 200, false, true, 2, nil, nil, false)
            end

            if IsControlJustPressed(0, 38) and markerPos then 
                local playerCoords = GetEntityCoords(playerPed)
                local dist = #(playerCoords - markerPos)

                if dist > 20.0 then
                    QBCore.Functions.Notify("❌ Too far! Try a closer location.", "error")
                else
                    placing = false

                    TaskGoToCoordAnyMeans(currentPet, markerPos.x, markerPos.y, markerPos.z, 2.0, 0, 0, 786603, 0)
                    QBCore.Functions.Notify("🐾 Pet is heading to the point!")

                    Citizen.CreateThread(function()
                        local arrived = false
                        while not arrived do
                            Wait(500)
                            if not DoesEntityExist(currentPet) then
                                return
                            end

                            local petCoords = GetEntityCoords(currentPet)
                            local dist = #(petCoords - markerPos)

                            if dist < 1.0 then
                                arrived = true
                            end
                        end

                        Wait(2000)

                        TaskFollowToOffsetOfEntity(currentPet, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
                        QBCore.Functions.Notify("🔁 Pet is following you again.")
                    end)
                end
            end
        end
    end)
    cb({})
end)

RegisterNUICallback("carPetAction", function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "hide" })
    menuOpen = false

    local playerPed = PlayerPedId()

    if not currentPet or not DoesEntityExist(currentPet) then
        QBCore.Functions.Notify("❌ No pet is active.", "error")
        cb({})
        return
    end

    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if IsPedInAnyVehicle(currentPet, false) then
        local coords = GetOffsetFromEntityInWorldCoords(vehicle, 2.0, 2.0, 0.0)
        TaskLeaveVehicle(currentPet, vehicle, 64) 
        Wait(500)
        ClearPedTasksImmediately(currentPet)
        SetEntityCoords(currentPet, coords.x, coords.y, coords.z)
        TaskFollowToOffsetOfEntity(currentPet, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
        QBCore.Functions.Notify("🐾 Pet exited the vehicle and is following you.")
        cb({})
        return
    end

    if not IsPedInAnyVehicle(playerPed, false) then
        QBCore.Functions.Notify("❌ You need to be inside a vehicle.", "error")
        cb({})
        return
    end

    local petCoords = GetEntityCoords(currentPet)
    local vehCoords = GetEntityCoords(vehicle)
    local distance = #(petCoords - vehCoords)

    if distance > 5.0 then
        QBCore.Functions.Notify("❌ Pet is too far to enter the vehicle.", "error")
        cb({})
        return
    end

    local seats = GetVehicleMaxNumberOfPassengers(vehicle)
    local seatFound = false

    for seat = 0, seats - 1 do
        if IsVehicleSeatFree(vehicle, seat) then
            ClearPedTasksImmediately(currentPet)
            SetPedIntoVehicle(currentPet, vehicle, seat)
            QBCore.Functions.Notify("✅ Pet is now in the vehicle.")
            seatFound = true
            break
        end
    end

    if not seatFound then
        QBCore.Functions.Notify("❌ No empty seat available for the pet.", "error")
    end

    cb({})
end)

local isCarryingPet = false

RegisterNUICallback("carryPet", function(_, cb)
    local playerPed = PlayerPedId()

    SetNuiFocus(false, false)
    SendNUIMessage({ action = "hide" })
    menuOpen = false

    if not currentPet or not DoesEntityExist(currentPet) then
        QBCore.Functions.Notify("❌ No pet is active.", "error")
        cb({})
        return
    end

    local petCoords = GetEntityCoords(currentPet)
    local playerCoords = GetEntityCoords(playerPed)
    local distance = #(petCoords - playerCoords)

    if distance > 2.0 then
        QBCore.Functions.Notify("❌ Pet is too far to carry.", "error")
        cb({})
        return
    end

    if isCarryingPet then
        ClearPedTasks(playerPed)
        DetachEntity(currentPet, true, true)
        local offset = GetOffsetFromEntityInWorldCoords(playerPed, 0.5, 1.0, 0.0)
        SetEntityCoords(currentPet, offset.x, offset.y, offset.z)
        TaskFollowToOffsetOfEntity(currentPet, playerPed, 0.0, 0.0, 0.0, 2.0, -1, 5.0, true)
        QBCore.Functions.Notify("🛑 Pet is no longer being carried.")
        isCarryingPet = false
    else
        ClearPedTasksImmediately(currentPet)

        RequestAnimDict("anim@heists@box_carry@")
        while not HasAnimDictLoaded("anim@heists@box_carry@") do
            Wait(10)
        end
        TaskPlayAnim(playerPed, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 50, 0, false, false, false)

        AttachEntityToEntity(
            currentPet,
            playerPed,
            GetPedBoneIndex(playerPed, 28422),
            0.0, 0.005, 1,
            0.0, 0.0, 180.0,
            false, false, false, false, 2, true
        )


        QBCore.Functions.Notify("🤗 You are now carrying your pet.")
        isCarryingPet = true
    end

    cb({})
end)
