-- ======================================================
-- Break and Steal an Egg - Speed Breaker (Custom Script)
-- ======================================================
-- This script speeds up your pickaxe swing when enabled.
-- Toggle with RIGHT SHIFT.
-- ======================================================

local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")

-- Configuration
local SWING_COOLDOWN = 0.1   -- Lower = faster swings (default is usually ~1.0)
local ANIMATION_SPEED = 3.0  -- Multiplier for the swing animation speed

local isActive = false
local originalCooldown = nil
local originalAnimSpeed = nil
local currentTool = nil

-- Function to apply speed modifications
local function applySpeed()
    if not currentTool then return end
    
    -- Set a very low cooldown for the tool
    if currentTool:FindFirstChild("Cooldown") then
        originalCooldown = currentTool.Cooldown.Value
        currentTool.Cooldown.Value = SWING_COOLDOWN
    elseif currentTool:FindFirstChild("SwingCooldown") then
        originalCooldown = currentTool.SwingCooldown.Value
        currentTool.SwingCooldown.Value = SWING_COOLDOWN
    end
    
    -- Speed up the swing animation
    local animateScript = player.Character and player.Character:FindFirstChild("Animate")
    if animateScript then
        local toolAnim = animateScript:FindFirstChild("toolnone") or animateScript:FindFirstChild("toolslash")
        if toolAnim and toolAnim:IsA("Animation") then
            originalAnimSpeed = toolAnim.Speed
            toolAnim.Speed = originalAnimSpeed * ANIMATION_SPEED
        end
    end
end

-- Function to restore original settings
local function revertSpeed()
    if not currentTool then return end
    
    if originalCooldown and currentTool:FindFirstChild("Cooldown") then
        currentTool.Cooldown.Value = originalCooldown
    elseif originalCooldown and currentTool:FindFirstChild("SwingCooldown") then
        currentTool.SwingCooldown.Value = originalCooldown
    end
    
    local animateScript = player.Character and player.Character:FindFirstChild("Animate")
    if animateScript and originalAnimSpeed then
        local toolAnim = animateScript:FindFirstChild("toolnone") or animateScript:FindFirstChild("toolslash")
        if toolAnim and toolAnim:IsA("Animation") then
            toolAnim.Speed = originalAnimSpeed
        end
    end
end

-- Toggle function
local function toggleSpeed()
    isActive = not isActive
    if isActive then
        applySpeed()
        print("[Speed Breaker] ENABLED - Pickaxe swing speed increased.")
    else
        revertSpeed()
        print("[Speed Breaker] DISABLED - Original swing speed restored.")
    end
end

-- Detect when a tool is equipped or unequipped
player.CharacterAdded:Connect(function(char)
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") and child.Name:lower():find("pickaxe") then
            currentTool = child
            if isActive then applySpeed() end
        end
    end)
    
    char.ChildRemoved:Connect(function(child)
        if child == currentTool then
            currentTool = nil
        end
    end)
end)

-- Also check for tools already in the backpack (if the script is run mid-game)
for _, tool in ipairs(player.Backpack:GetChildren()) do
    if tool:IsA("Tool") and tool.Name:lower():find("pickaxe") then
        currentTool = tool
        break
    end
end

-- Bind toggle to Right Shift
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleSpeed()
    end
end)

-- Initial message
print("[Speed Breaker] Loaded. Press RIGHT SHIFT to toggle speed breaking.")
