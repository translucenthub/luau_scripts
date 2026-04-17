--───── config ─────--
local velocity_fly = {
    ["speed"]            = 70,
    ["smoothness"]       = 0.15,
    ["roll_amount"]      = 25,
    ["pitch_amount"]     = 20,
    ["current_velocity"] = Vector3.zero,
    ["connection"]       = nil
}

--───── services ─────--
local players     = cloneref(game:GetService("Players"))
local run_service = cloneref(game:GetService("RunService"))

--───── variables ─────--
local render_stepped = run_service.RenderStepped
local local_player   = players.LocalPlayer

--───── states ─────--
local current_roll  = 0
local current_pitch = 0

--───── functions ─────--
velocity_fly.start_fly = function()
    velocity_fly.connection = render_stepped:Connect(function()
        local local_character = local_player.Character
        if not local_character then return end

        local local_root_part = local_character:FindFirstChild("HumanoidRootPart") or local_character.PrimaryPart
        if not local_root_part then return end

        local local_humanoid = local_character:FindFirstChild("Humanoid")
        if not local_humanoid then return end

        local move_direction = local_humanoid.MoveDirection
        local camera         = workspace.CurrentCamera

        local camera_cframe       = camera.CFrame
        local camera_look_vector  = camera_cframe.LookVector
        local camera_right_vector = camera_cframe.RightVector

        if move_direction.Magnitude == 0 then
            velocity_fly.current_velocity = velocity_fly.current_velocity:Lerp(Vector3.zero, velocity_fly.smoothness)

            current_roll  = current_roll * (1 - velocity_fly.smoothness)
            current_pitch = current_pitch * (1 - velocity_fly.smoothness)

            local_root_part.AssemblyLinearVelocity = velocity_fly.current_velocity

            local base_cf = CFrame.new(local_root_part.Position, local_root_part.Position + camera_look_vector)
            local_root_part.CFrame = base_cf
        end

        local input_x = move_direction:Dot(camera_right_vector)
        local input_z = move_direction:Dot(camera_look_vector)

        local desired_move = (camera_right_vector * input_x + camera_look_vector * input_z)

        if desired_move.Magnitude > 0 then
            desired_move = desired_move.Unit * velocity_fly.speed
        end

        velocity_fly.current_velocity = velocity_fly.current_velocity:Lerp(desired_move, velocity_fly.smoothness)
        local_root_part.AssemblyLinearVelocity = velocity_fly.current_velocity

        local target_roll  = -input_x * velocity_fly.roll_amount
        local target_pitch = -input_z * velocity_fly.pitch_amount

        current_roll  = current_roll + (target_roll - current_roll) * velocity_fly.smoothness
        current_pitch = current_pitch + (target_pitch - current_pitch) * velocity_fly.smoothness

        local base_cf = CFrame.new(local_root_part.Position, local_root_part.Position + camera_look_vector)
        local tilt_cf = CFrame.Angles(math.rad(current_pitch), 0, math.rad(current_roll))

        local_root_part.CFrame = base_cf * tilt_cf
    end)
end

velocity_fly.stop_fly = function()
    if velocity_fly.connection then
        velocity_fly.connection:Disconnect()
        velocity_fly.connection = nil
    end
end

return velocity_fly