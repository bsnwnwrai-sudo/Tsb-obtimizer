-- [[ POTATO MOD V6.1: EVENT-BASED PURGE ]]
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Main = Instance.new("Frame", ScreenGui)
local OpenClose = Instance.new("TextButton", ScreenGui)

-- 1. THE TOGGLE (Same as before)
OpenClose.Size = UDim2.new(0, 60, 0, 30)
OpenClose.Position = UDim2.new(0, 10, 0.5, 0)
OpenClose.Text = "MENU"
OpenClose.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
OpenClose.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", OpenClose)

Main.Size = UDim2.new(0, 180, 0, 180)
Main.Position = UDim2.new(0.4, 0, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
Main.Visible = true
Main.Draggable = true
Instance.new("UICorner", Main)

OpenClose.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

local function createBtn(text, pos)
    local btn = Instance.new("TextButton", Main)
    btn.Size = UDim2.new(0.9, 0, 0.25, 0)
    btn.Position = pos
    btn.Text = text
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn)
    return btn
end

local gridBtn = createBtn("GRID WORLD", UDim2.new(0.05, 0, 0.05, 0))
local killThrown = createBtn("KILL THROWN: OFF", UDim2.new(0.05, 0, 0.35, 0))
local noShake = createBtn("NO SHAKE: OFF", UDim2.new(0.05, 0, 0.65, 0))

-- 2. GRID WORLD (The "Potato" Look)
gridBtn.MouseButton1Click:Connect(function()
    game:GetService("Lighting").GlobalShadows = false
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Color = Color3.fromRGB(163, 162, 165)
        elseif v:IsA("Texture") or v:IsA("Decal") then v:Destroy() end
    end
    gridBtn.Text = "GRID ACTIVE"
    gridBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
end)

-- 3. THE IMPROVED PURGE (Using your Thrown Folder Discovery)
local activePurge = false
local connection -- We save the connection to turn it off later

killThrown.MouseButton1Click:Connect(function()
    activePurge = not activePurge
    local thrownFolder = workspace:FindFirstChild("Thrown")
    
    if activePurge then
        killThrown.Text = "PURGE: MAX"
        killThrown.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        
        if thrownFolder then
            thrownFolder:ClearAllChildren() -- Wipe current mess
            -- This is the "Trapdoor": kills new rocks instantly as they arrive
            connection = thrownFolder.ChildAdded:Connect(function(child)
                task.wait() -- Micro-delay prevents Roblox from crashing
                child:Destroy()
            end)
        end
    else
        killThrown.Text = "PURGE: OFF"
        killThrown.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        if connection then connection:Disconnect() end -- Stop watching
    end
end)

-- 4. NO SHAKE (Combat Lock)
local shaking = false
noShake.MouseButton1Click:Connect(function()
    shaking = not shaking
    if shaking then
        noShake.Text = "NO SHAKE: ON"
        noShake.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        game:GetService("RunService"):BindToRenderStep("Lock", 200, function()
            if game.Players.LocalPlayer.Character then
                game.Players.LocalPlayer.Character.Humanoid.CameraOffset = Vector3.new(0,0,0)
            end
        end)
    else
        noShake.Text = "NO SHAKE: OFF"
        noShake.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        game:GetService("RunService"):UnbindFromRenderStep("Lock")
    end
end)
