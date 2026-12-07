-- ==========================================
-- PAGANI HUB • CORE SCRIPT (kaitun.lua)
-- ==========================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = Player:WaitForChild("PlayerGui", 15)
local Config = getgenv().PaganiConfigs or {}

-- Cờ điều phối: khi đang đi nhặt trái sẽ tạm dừng các vòng lặp farm khác
getgenv().PaganiIsPickingFruit = false
local CurrentAction = "Đang khởi động hệ thống..."

-- Giới hạn FPS nếu được bật trong Config
pcall(function()
	if Config["FPS Limit"] and type(setfpscap) == "function" then
		setfpscap(tonumber(Config["FPS Limit"]) or 60)
	end
end)

-- ==========================================
-- 1. GIAO DIỆN MÀN HÌNH PAGANI + LOADING.....
-- ==========================================
local function getUiParent()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	if PlayerGui then
		return PlayerGui
	end
	return game:GetService("CoreGui")
end

local targetParent = getUiParent()
if targetParent:FindFirstChild("PaganiUI") then
	targetParent.PaganiUI:Destroy()
end
if PlayerGui and PlayerGui:FindFirstChild("PaganiUI") then
	PlayerGui.PaganiUI:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "PaganiUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = targetParent

local bg = Instance.new("ImageLabel")
bg.Name = "PaganiWallpaper"
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
bg.BorderSizePixel = 0
bg.ScaleType = Enum.ScaleType.Crop
bg.Parent = gui

pcall(function()
	if type(isfile) == "function" and type(getcustomasset) == "function" then
		if isfile("pagani.jpg") then
			bg.Image = getcustomasset("pagani.jpg")
		elseif isfile("pagani.png") then
			bg.Image = getcustomasset("pagani.png")
		end
	end
end)

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.42
overlay.BorderSizePixel = 0
overlay.Parent = bg

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 52)
title.Position = UDim2.new(0, 0, 0.25, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.Text = "PAGANI HUB • KAITUN"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 34
title.Parent = overlay

local loadingLabel = Instance.new("TextLabel")
loadingLabel.Size = UDim2.new(1, 0, 0, 32)
loadingLabel.Position = UDim2.new(0, 0, 0.34, 0)
loadingLabel.BackgroundTransparency = 1
loadingLabel.Font = Enum.Font.GothamBold
loadingLabel.Text = "loading."
loadingLabel.TextColor3 = Color3.fromRGB(190, 220, 255)
loadingLabel.TextSize = 20
loadingLabel.Parent = overlay

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 32)
statusLabel.Position = UDim2.new(0.05, 0, 0.41, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.GothamBold
statusLabel.Text = "Trạng thái: Đang chạy..."
statusLabel.TextColor3 = Color3.fromRGB(160, 255, 190)
statusLabel.TextSize = 18
statusLabel.Parent = overlay

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(0.9, 0, 0, 30)
statsLabel.Position = UDim2.new(0.05, 0, 0.48, 0)
statsLabel.BackgroundTransparency = 1
statsLabel.Font = Enum.Font.Gotham
statsLabel.Text = "Level: ... | Beli: ... | Fragments: ..."
statsLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
statsLabel.TextSize = 16
statsLabel.Parent = overlay

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 140, 0, 38)
toggle.Position = UDim2.new(0.5, -70, 0.85, 0)
toggle.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
toggle.BorderColor3 = Color3.fromRGB(255, 255, 255)
toggle.Font = Enum.Font.GothamBold
toggle.Text = "Ẩn / Hiện UI"
toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle.TextSize = 14
toggle.ZIndex = 10
toggle.Parent = gui

toggle.MouseButton1Click:Connect(function()
	bg.Visible = not bg.Visible
end)

-- Hiệu ứng loading..... chạy liên tục
local dots = { "loading.", "loading..", "loading...", "loading....", "loading....." }
task.spawn(function()
	local i = 1
	while task.wait(0.35) do
		if not gui.Parent then break end
		loadingLabel.Text = dots[i]
		i = (i % #dots) + 1
	end
end)

-- Cập nhật thông số nhân vật & trạng thái lên màn hình
task.spawn(function()
	while task.wait(1) do
		if not gui.Parent then break end
		statusLabel.Text = "Trạng thái: " .. CurrentAction
		pcall(function()
			local d = Player:FindFirstChild("Data")
			if d then
				local lvl = d:FindFirstChild("Level") and d.Level.Value or 0
				local beli = d:FindFirstChild("Beli") and d.Beli.Value or 0
				local frag = d:FindFirstChild("Fragments") and d.Fragments.Value or 0
				statsLabel.Text = string.format("Level: %s | Beli: %s | Fragments: %s", tostring(lvl), tostring(beli), tostring(frag))
			else
				statsLabel.Text = "Player: " .. Player.Name .. " | Pagani Ready"
			end
		end)
	end
end)

-- ==========================================
-- 2. HÀM HỖ TRỢ DI CHUYỂN & CẤT TRÁI VÀO KHO
-- ==========================================
local noclipConn
local function setNoclip(state)
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
	if state then
		noclipConn = RunService.Stepped:Connect(function()
			local char = Player.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end
			end
		end)
	end
end

local function moveToCFrame(targetCF)
	local char = Player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end

	setNoclip(true)
	local distance = (hrp.Position - targetCF.Position).Magnitude
	local speed = 280
	local duration = math.clamp(distance / speed, 0.15, 8)

	local tween = TweenService:Create(
		hrp,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ CFrame = targetCF }
	)
	tween:Play()
	tween.Completed:Wait()
	setNoclip(false)
	return true
end

local function storeAllFruits()
	pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local commF = remotes and remotes:FindFirstChild("CommF_")
		if not commF then return end

		local containers = { Player:FindFirstChild("Backpack"), Player.Character }
		for _, container in ipairs(containers) do
			if container then
				for _, item in ipairs(container:GetChildren()) do
					if item:IsA("Tool") and string.find(string.lower(item.Name), "fruit") then
						CurrentAction = "Đang cất trái " .. item.Name .. " vào kho..."
						commF:InvokeServer("StoreFruit", item.Name, item)
						task.wait(0.25)
					end
				end
			end
		end
	end)
end

-- ==========================================
-- 3. MỖI 5 PHÚT RANDOM TRÁI & CẤT VÀO KHO
-- ==========================================
task.spawn(function()
	while task.wait(300) do
		if not gui.Parent then break end
		pcall(function()
			while getgenv().PaganiIsPickingFruit do
				task.wait(1)
			end

			CurrentAction = "Đang random trái ác quỷ (chu kỳ 5 phút)..."
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local commF = remotes and remotes:FindFirstChild("CommF_")
			if commF then
				commF:InvokeServer("Cousin", "Buy")
				task.wait(0.5)
				commF:InvokeServer("BuyRandomFruit")
			end

			task.wait(0.8)
			storeAllFruits()
			CurrentAction = "Đang theo dõi map & chờ chu kỳ tiếp theo..."
		end)
	end
end)

-- ==========================================
-- 4. PHÁT HIỆN TRÁI SPAWN -> DỪNG FARM -> NHẶT
-- ==========================================
local function findSpawnedFruit()
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
			return obj, obj.Handle
		end
		if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), "fruit") then
			local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return obj, part
			end
		end
	end
	return nil, nil
end

task.spawn(function()
	while task.wait(1) do
		if not gui.Parent then break end
		pcall(function()
			local fruitObj, targetPart = findSpawnedFruit()
			if fruitObj and targetPart and targetPart.Parent then
				getgenv().PaganiIsPickingFruit = true
				CurrentAction = "Phát hiện trái " .. fruitObj.Name .. " -> Tạm dừng farm để đi nhặt..."

				moveToCFrame(targetPart.CFrame + Vector3.new(0, 2, 0))
				task.wait(0.35)

				local prompt = fruitObj:FindFirstChildWhichIsA("ProximityPrompt", true)
				if prompt and type(fireproximityprompt) == "function" then
					fireproximityprompt(prompt)
				end

				task.wait(0.8)
				storeAllFruits()

				getgenv().PaganiIsPickingFruit = false
				CurrentAction = "Đã nhặt/cất trái xong, tiếp tục hoạt động..."
			else
				getgenv().PaganiIsPickingFruit = false
			end
		end)
	end
end)

-- ==========================================
-- 5. VÒNG LẶP FARM CHÍNH (TỰ DỪNG KHI NHẶT TRÁI)
-- ==========================================
task.spawn(function()
	while task.wait(0.5) do
		if not gui.Parent then break end
		if not getgenv().PaganiIsPickingFruit then
			-- Khi không có trái spawn trên map, logic farm của bạn sẽ chạy ở đây
			if CurrentAction == "Đang khởi động hệ thống..." then
				CurrentAction = "Đang hoạt động & quét trái ác quỷ trên map..."
			end
