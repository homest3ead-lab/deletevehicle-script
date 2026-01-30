-- Register the command 'dv' (Delete Vehicle)
RegisterCommand('dv', function()
    local ped = PlayerPedId()
    
    -- Check if the player is in a vehicle
    local vehicle = GetVehiclePedIsIn(ped, false)

    -- If player is NOT in a vehicle, try to find the closest one
    if not vehicle or vehicle == 0 then
        local playerPos = GetEntityCoords(ped)
        -- Scans for a vehicle within 5.0 units of the player
        vehicle = GetClosestVehicle(playerPos.x, playerPos.y, playerPos.z, 5.0, 0, 71)
    end

    -- If a vehicle was found, proceed to delete
    if vehicle and vehicle ~= 0 then
        DeleteVehicleStandalone(vehicle)
    else
        -- Optional: specific notification code could go here
        print("No vehicle found nearby.")
    end
end, false)

-- Helper function to ensure deletion works smoothly
function DeleteVehicleStandalone(vehicle)
    if DoesEntityExist(vehicle) then
        -- Attempt to get network control (essential for deleting vehicles spawned by others)
        NetworkRequestControlOfEntity(vehicle)
        local timeout = 2000
        while timeout > 0 and not NetworkHasControlOfEntity(vehicle) do
            Wait(100)
            timeout = timeout - 100
        end

        -- Prepare entity for deletion
        SetEntityAsMissionEntity(vehicle, true, true)
        
        -- Delete the vehicle
        DeleteVehicle(vehicle)
        
        -- Double check: if standard delete fails, force delete entity
        if DoesEntityExist(vehicle) then
            DeleteEntity(vehicle)
        end
    end
end