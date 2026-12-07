getgenv().PaganiConfigs = {
	["Key"] = ""; -- Bản độc quyền Pagani (No Key)
	["Quest"] = {
		["Evo Race V1"] = true;
		["Evo Race V2"] = true;
		["RGB Haki"] = true;
		["Pull Lever"] = true;
	};
	["Sword"] = {
		"Dual-Headed Blade"; "Smoke Admiral"; "Wardens Sword"; "Cutlass"; "Katana";
		"Dual Katana"; "Triple Katana"; "Iron Mace"; "Saber"; "Pole (1st Form)";
		"Gravity Blade"; "Longsword"; "Rengoku"; "Midnight Blade"; "Soul Cane";
		"Bisento"; "Yama"; "Tushita"; "Cursed Dual Katana";
	};
	["Gun"] = {
		"Skull Guitar"; "Kabucha"; "Venom Bow"; "Musket"; "Flintlock";
		"Refined Slingshot"; "Magma Blaster"; "Dual Flintlock"; "Cannon";
		"Bizarre Revolver"; "Bazooka";
	};
	["Auto Active Race V4"] = true;
	["FPS Limit"] = 60;
	["Auto Load"] = true;
	["Boost FPS"] = true;
	["Hop Fruits"] = true; -- Bật để hop tìm trái 1M lên sea 3
	["Hop Near"] = {Enabled = false; Distance = 500;}; -- Hop khi có người chơi khác ở gần
	["Webhook"] = {
		["URL"] = ""; -- Dán link Discord webhook vào đây; để trống để tắt
		["Interval"] = 300; -- Gửi báo cáo mỗi 300 giây
	};
};

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local cfg = getgenv().PaganiConfigs or {}

-- Giới hạn FPS an toàn
pcall(function()
	if cfg["FPS Limit"] and type(setfpscap) == "function" then
		setfpscap(tonumber(cfg["FPS Limit"]) or 60)
	end
end)

-- Xóa giao diện cũ nếu bấm chạy lại nhiều lần (chống chồng UI)
if PlayerGui:FindFirstChild("PaganiUI") then
	PlayerGui.PaganiUI:Destroy()
end

-- Khởi tạo ScreenGui
local gui = Instance.new("ScreenGui")
gui.Name = "PaganiUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = PlayerGui

-- Nền chính
local bg = Instance.new("ImageLabel")
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
bg.BorderSizePixel = 0
bg.ScaleType = Enum.ScaleType.Crop
bg.Parent = gui

-- Nạp ảnh nền từ thư mục workspace nếu có
pcall(function()
	if type(isfile) == "function" and type(getcustomasset) == "function" then
		if isfile("pagani.jpg") then
			bg.Image = getcustomasset("pagani.jpg")
		elseif isfile("pagani.png") then
			bg.Image = getcustomasset("pagani.png")
		end
	end
end)

-- Lớp phủ tối làm nổi bật chữ
local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.4
overlay.BorderSizePixel = 0
overlay.Parent = bg

-- Tiêu đề
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.Position = UDim2.new(0, 0, 0.3, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.Text = "PAGANI HUB • NO KEY"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 34
title.Parent = overlay

-- Dòng hiển thị thông số
local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, 0, 0, 35)
info.Position = UDim2.new(0, 0, 0.4, 0)
info.BackgroundTransparency = 1
info.Font = Enum.Font.GothamBold
info.Text = "Đang chạy khung Pagani..."
info.TextColor3 = Color3.fromRGB(190, 220, 255)
info.TextSize = 18
info.Parent = overlay

-- Nút Ẩn / Hiện giao diện (bo góc nhẹ)
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 140, 0, 38)
toggle.Position = UDim2.new(0.5, -70, 0.85, 0)
toggle.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
toggle.Font = Enum.Font.GothamBold
toggle.Text = "Ẩn / Hiện UI"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 14
toggle.ZIndex = 10
toggle.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = toggle

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = toggle

toggle.MouseButton1Click:Connect(function()
	bg.Visible = not bg.Visible
end)

-- Vòng lặp cập nhật thông số nhân vật an toàn
task.spawn(function()
	while task.wait(1) do
		if not gui.Parent then break end
		pcall(function()
			local d = Player:FindFirstChild("Data")
			if d then
				local lvl = d:FindFirstChild("Level") and d.Level.Value or 0
				local beli = d:FindFirstChild("Beli") and d.Beli.Value or 0
				local frag = d:FindFirstChild("Fragments") and d.Fragments.Value or 0
				info.Text = "Level: " .. tostring(lvl) .. " | Beli: " .. tostring(beli) .. " | Frag: " .. tostring(frag)
			else
				info.Text = "Player: " .. Player.Name .. " | Pagani Ready"
			end
		end)
	end
end)

-- Tự động gửi báo cáo về Discord Webhook nếu có dán URL
if cfg["Webhook"] and type(cfg["Webhook"]["URL"]) == "string" and cfg["Webhook"]["URL"] ~= "" then
	task.spawn(function()
		local interval = tonumber(cfg["Webhook"]["Interval"]) or 300
		while task.wait(interval) do
			if not gui.Parent then break end
			pcall(function()
				local req = (syn and syn.request) or (http and http.request) or http_request or request
				if type(req) == "function" then
					req({
						Url = cfg["Webhook"]["URL"],
						Method = "POST",
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode({
							content = "**[Pagani Hub]** " .. Player.Name .. " — " .. info.Text
						})
					})
				end
			end)
		end
	end)
end
