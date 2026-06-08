-- Prevent UI duplicates if the script is executed multiple times
local player = game:GetService("Players").LocalPlayer
if player.PlayerGui:FindFirstChild("SmoothAimbot") then
    player.PlayerGui.SmoothAimbot:Destroy()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

-- Minimalist UI
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "SmoothAimbot"
local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 180, 0, 140)
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Instance.new("UICorner", frame)

local aimBtn = Instance.new("TextButton", frame)
aimBtn.Size = UDim2.new(0.8, 0, 0.3, 0)
aimBtn.Position = UDim2.new(0.1, 0, 0.1, 0)
aimBtn.Text = "Aimbot: OFF"
Instance.new("UICorner", aimBtn)

local aimbotEnabled = false
local smoothness = 0.15 -- Value between 0.05 and 0.2 for natural movement

aimBtn.MouseButton1Click:Connect(function()
	aimbotEnabled = not aimbotEnabled
	aimBtn.Text = aimbotEnabled and "Aimbot: ON" or "Aimbot: OFF"
end)

-- Smooth tracking logic (Interpolation)
RunService.RenderStepped:Connect(function()
	if aimbotEnabled then
		local closestTarget = nil
		local shortestDistance = math.huge
		
		-- Search for targets
		local targets = {}
		for _, v in pairs(Players:GetPlayers()) do if v.Character then table.insert(targets, v.Character) end end
		if workspace:FindFirstChild("Enemies") then
			for _, v in pairs(workspace.Enemies:GetChildren()) do table.insert(targets, v) end
		end
		
		for _, char in pairs(targets) do
			if char ~= player.Character and char:FindFirstChild("HumanoidRootPart") then
				local pos, onScreen = Camera:WorldToViewportPoint(char.HumanoidRootPart.Position)
				if onScreen then
					local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
					if dist < shortestDistance then
						closestTarget = char.HumanoidRootPart
						shortestDistance = dist
					end
				end
			end
		end
		
		-- Smooth movement instead of instant snapping
		if closestTarget then
			local targetCFrame = CFrame.new(Camera.CFrame.Position, closestTarget.Position)
			Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smoothness)
		end
	end
end)
