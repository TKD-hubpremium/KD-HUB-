--[[
    KD HUB CẦU VỒNG – FREE (70-80%) | PREMIUM (85-90%)
    Key free: 48h/lần, dùng 3h
    Key premium: tkdpremium001 (vô hạn, điều chỉnh bán kính 1-300)
    Nút đăng xuất để chuyển đổi tài khoản
--]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local rainbowColors = {
    Color3.fromRGB(255,0,0), Color3.fromRGB(255,165,0),
    Color3.fromRGB(255,255,0), Color3.fromRGB(0,255,0),
    Color3.fromRGB(0,0,255), Color3.fromRGB(75,0,130),
    Color3.fromRGB(238,130,238)
}
local function makeRainbowText(label)
    spawn(function()
        local idx = 1
        while label and label.Parent do
            idx = idx % 7 + 1
            label.TextColor3 = rainbowColors[idx]
            task.wait(0.15)
        end
    end)
end

local freeKeyCooldown = 48 * 60 * 60
local freeKeyDuration = 3 * 60 * 60
local lastFreeKeyTime = _G.KDHub_LastFreeKey or 0
local userType = "none"
local keyActive = false
local expiryTime = nil

local aimEnabled = true
local autoReset = false
local circlePart = nil
local circleEnabled = false
local circleRadius = 15
local circleHeight = 0.2
local maxRadius = 300
local aimMode = "Normal"
local customAimDistance = 60

local function logout()
    if circlePart then circlePart:Destroy(); circlePart = nil end
    circleEnabled = false
    keyActive = false
    userType = "none"
    expiryTime = nil
    for _, v in pairs(screenGui:GetChildren()) do if v ~= loginFrame then v:Destroy() end end
    loginFrame.Visible = true
    loginStatus.Text = "🔒 Đã đăng xuất"
end

local function formatTime(sec)
    local h = math.floor(sec/3600)
    local m = math.floor((sec%3600)/60)
    local s = sec%60
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function createCircle(radius)
    if circlePart then circlePart:Destroy() end
    local c = Instance.new("Part")
    c.Size = Vector3.new(radius*2, circleHeight, radius*2)
    c.Shape = Enum.PartType.Cylinder
    c.Anchored = false
    c.CanCollide = false
    c.Transparency = 0.4
    c.Material = Enum.Material.Neon
    c.Color = rainbowColors[1]
    c.Parent = workspace
    local box = Instance.new("SelectionBox")
    box.Adornee = c
    box.Color3 = rainbowColors[1]
    box.LineThickness = 0.1
    box.Transparency = 0.5
    box.Parent = c
    return c
end

local function updateCirclePos()
    if not circleEnabled or not circlePart then return end
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if root then
        circlePart.Position = Vector3.new(root.Position.X, root.Position.Y+0.1, root.Position.Z)
    end
end

local function getClosestTarget()
    if not circleEnabled or not circlePart then return nil end
    local center = circlePart.Position
    local closest, minDist = nil, math.huge
    for _, other in pairs(Players:GetPlayers()) do
        if other ~= player then
            local oChar = other.Character
            if oChar then
                local root = oChar:FindFirstChild("HumanoidRootPart") or oChar:FindFirstChild("Torso")
                if root then
                    local dist = (root.Position - center).Magnitude
                    if dist <= circleRadius and dist < minDist then
                        minDist = dist
                        closest = oChar
                    end
                end
            end
        end
    end
    return closest
end

local function aimAt(targetChar)
    if not keyActive or not aimEnabled or not targetChar then return end
    local char = player.Character
    if not char then return end
    local tRoot = targetChar:FindFirstChild("HumanoidRootPart") or targetChar:FindFirstChild("Torso")
    local mRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not tRoot or not mRoot then return end
    if (mRoot.Position - tRoot.Position).Magnitude > (userType=="premium" and customAimDistance or 60) then return end
    mRoot.CFrame = CFrame.new(mRoot.Position, tRoot.Position)
    camera.CFrame = CFrame.new(camera.CFrame.Position, tRoot.Position)
end

local function silentAim(targetChar)
    _G.KDHub_CurrentTarget = targetChar
end

local function useSkill()
    if not keyActive or not circleEnabled then return end
    local target = getClosestTarget()
    if not target then return end
    if aimMode == "Normal" then aimAt(target) else silentAim(target) end
    local hitRate = (userType=="premium") and math.random(85,90) or math.random(70,80)
    local roll = math.random(1,100)
    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(0,200,0,50)
    msg.Position = UDim2.new(0.5,-100,0.7,0)
    msg.BackgroundTransparency = 0.5
    msg.BackgroundColor3 = Color3.fromRGB(0,0,0)
    msg.TextScaled = true
    msg.Parent = player.PlayerGui
    msg.Text = (roll <= hitRate) and ("🔥 TRÚNG! ("..hitRate.."%) 🔥") or ("❌ TRƯỢT! ("..hitRate.."%) ❌")
    msg.TextColor3 = (roll <= hitRate) and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
    game:GetService("Debris"):AddItem(msg, 1)
end

local function checkAutoReset()
    if not autoReset then return end
    local char = player.Character
    if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health <= 0 then
        player:LoadCharacter()
    end
end

local antiAFKEnabled = true
local lastAFKTime = os.time()
local function antiAFK()
    if not antiAFKEnabled then return end
    local now = os.time()
    if now - lastAFKTime >= math.random(110, 170) then
        lastAFKTime = now
        local char = player.Character
        if char and char:FindFirstChild("Humanoid") then
            local hum = char.Humanoid
            local origPos = char.HumanoidRootPart.CFrame
            local dir = origPos.LookVector * 0.5
            hum:MoveTo(origPos.Position + dir)
            task.wait(0.2)
            hum:MoveTo(origPos.Position)
        end
    end
end

-- GUI LOGIN
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KDHubRainbow"
screenGui.Parent = player:WaitForChild("PlayerGui")

local loginFrame = Instance.new("Frame")
loginFrame.Size = UDim2.new(0,400,0,480)
loginFrame.Position = UDim2.new(0.5,-200,0.5,-240)
loginFrame.BackgroundColor3 = Color3.fromRGB(10,30,10)
loginFrame.BackgroundTransparency = 0.05
loginFrame.BorderSizePixel = 0
loginFrame.ClipsDescendants = true
loginFrame.Parent = screenGui
local loginCorner = Instance.new("UICorner")
loginCorner.CornerRadius = UDim.new(0,25)
loginCorner.Parent = loginFrame
local loginStroke = Instance.new("UIStroke")
loginStroke.Thickness = 4
loginStroke.Color = rainbowColors[1]
loginStroke.Transparency = 0.2
loginStroke.Parent = loginFrame
spawn(function() local idx=1; while true do idx=idx%7+1; loginStroke.Color=rainbowColors[idx]; task.wait(0.15) end end)

local loginHeader = Instance.new("Frame")
loginHeader.Size = UDim2.new(1,0,0,70)
loginHeader.BackgroundColor3 = Color3.fromRGB(0,200,0)
loginHeader.BackgroundTransparency = 0.15
loginHeader.Parent = loginFrame
local loginTitle = Instance.new("TextLabel")
loginTitle.Size = UDim2.new(0.8,0,1,0)
loginTitle.Position = UDim2.new(0,20,0,0)
loginTitle.BackgroundTransparency = 1
loginTitle.Text = "🌈 KD HUB – GET KEY 🌈"
loginTitle.TextSize = 24
loginTitle.Font = Enum.Font.GothamBold
loginTitle.Parent = loginHeader
makeRainbowText(loginTitle)

local avatarFrame = Instance.new("Frame")
avatarFrame.Size = UDim2.new(1,-40,0,120)
avatarFrame.Position = UDim2.new(0,20,0,90)
avatarFrame.BackgroundColor3 = Color3.fromRGB(20,40,20)
avatarFrame.BackgroundTransparency = 0.3
avatarFrame.Parent = loginFrame
local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.new(0,100,0,100)
avatarImg.Position = UDim2.new(0.5,-50,0.5,-50)
avatarImg.BackgroundColor3 = Color3.fromRGB(10,30,10)
avatarImg.BorderSizePixel = 2
avatarImg.BorderColor3 = Color3.fromRGB(0,200,0)
avatarImg.ScaleType = Enum.ScaleType.Fit
avatarImg.Parent = avatarFrame
pcall(function()
    local uid = player.UserId
    local thumb = Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420)
    if thumb and thumb ~= "" then avatarImg.Image = thumb end
end)
local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(1,0,0,30)
nameLabel.Position = UDim2.new(0,0,1,-30)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = player.Name
nameLabel.TextSize = 16
nameLabel.Font = Enum.Font.GothamBold
nameLabel.Parent = avatarFrame
makeRainbowText(nameLabel)

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(0.8,0,0,45)
keyBox.Position = UDim2.new(0.1,0,0,230)
keyBox.PlaceholderText = "Nhập key premium tại đây..."
keyBox.BackgroundColor3 = Color3.fromRGB(15,35,15)
keyBox.TextColor3 = Color3.fromRGB(255,255,255)
keyBox.TextSize = 16
keyBox.Font = Enum.Font.GothamBold
keyBox.BorderSizePixel = 0
keyBox.Parent = loginFrame

local loginBtn = Instance.new("TextButton")
loginBtn.Size = UDim2.new(0.6,0,0,50)
loginBtn.Position = UDim2.new(0.2,0,0,300)
loginBtn.Text = "🚀 ĐĂNG NHẬP PREMIUM 🚀"
loginBtn.BackgroundColor3 = Color3.fromRGB(200,150,0)
loginBtn.TextColor3 = Color3.fromRGB(255,255,255)
loginBtn.TextSize = 18
loginBtn.Font = Enum.Font.GothamBold
loginBtn.Parent = loginFrame
makeRainbowText(loginBtn)

local freeBtn2 = Instance.new("TextButton")
freeBtn2.Size = UDim2.new(0.8,0,0,45)
freeBtn2.Position = UDim2.new(0.1,0,0,370)
freeBtn2.Text = "🍌 NHẬN KEY FREE (48h/lần) 🍌"
freeBtn2.BackgroundColor3 = Color3.fromRGB(0,150,0)
freeBtn2.TextColor3 = Color3.fromRGB(255,255,255)
freeBtn2.TextSize = 16
freeBtn2.Font = Enum.Font.GothamBold
freeBtn2.Parent = loginFrame
makeRainbowText(freeBtn2)

local loginStatus = Instance.new("TextLabel")
loginStatus.Size = UDim2.new(1,-40,0,40)
loginStatus.Position = UDim2.new(0,20,1,-55)
loginStatus.BackgroundTransparency = 1
loginStatus.Text = "🔒 Chưa đăng nhập"
loginStatus.TextSize = 14
loginStatus.Font = Enum.Font.Gotham
loginStatus.Parent = loginFrame
makeRainbowText(loginStatus)

local function giveFreeKey()
    local now = os.time()
    if lastFreeKeyTime == 0 then
        lastFreeKeyTime = now
        _G.KDHub_LastFreeKey = now
        return true
    end
    if now - lastFreeKeyTime >= freeKeyCooldown then
        lastFreeKeyTime = now
        _G.KDHub_LastFreeKey = now
        return true
    else
        local remain = freeKeyCooldown - (now - lastFreeKeyTime)
        local h = math.floor(remain/3600)
        local m = math.floor((remain%3600)/60)
        return false, h, m
    end
end

local function createFreeGUI()
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0,430,0,620)
    mainFrame.Position = UDim2.new(0.5,-215,0.5,-310)
    mainFrame.BackgroundColor3 = Color3.fromRGB(10,30,10)
    mainFrame.BackgroundTransparency = 0.05
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,25)
    corner.Parent = mainFrame
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 4
    stroke.Color = rainbowColors[1]
    stroke.Transparency = 0.2
    stroke.Parent = mainFrame
    spawn(function() local idx=1; while true do idx=idx%7+1; stroke.Color=rainbowColors[idx]; task.wait(0.15) end end)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1,0,0,70)
    header.BackgroundColor3 = Color3.fromRGB(0,200,0)
    header.BackgroundTransparency = 0.15
    header.Parent = mainFrame
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.8,0,1,0)
    title.Position = UDim2.new(0,20,0,0)
    title.BackgroundTransparency = 1
    title.Text = "🌈 KD HUB – FREE (70-80%) 🌈"
    title.TextSize = 22
    title.Font = Enum.Font.GothamBold
    title.Parent = header
    makeRainbowText(title)

    local timeFrame = Instance.new("Frame")
    timeFrame.Size = UDim2.new(0,360,0,80)
    timeFrame.Position = UDim2.new(0.5,-180,0,90)
    timeFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)
    timeFrame.BackgroundTransparency = 0.4
    timeFrame.Parent = mainFrame
    local timeLabel = Instance.new("TextLabel")
    timeLabel.Size = UDim2.new(1,0,1,0)
    timeLabel.BackgroundTransparency = 1
    timeLabel.Text = ""
    timeLabel.TextSize = 40
    timeLabel.Font = Enum.Font.GothamBold
    timeLabel.Parent = timeFrame
    makeRainbowText(timeLabel)

    local circleBtn = Instance.new("TextButton")
    circleBtn.Size = UDim2.new(0.8,0,0,50)
    circleBtn.Position = UDim2.new(0.1,0,0,200)
    circleBtn.Text = "⭕ BẬT VÒNG TRÒN"
    circleBtn.BackgroundColor3 = Color3.fromRGB(0,150,0)
    circleBtn.TextColor3 = Color3.fromRGB(255,255,255)
    circleBtn.TextSize = 18
    circleBtn.Font = Enum.Font.GothamBold
    circleBtn.Parent = mainFrame
    makeRainbowText(circleBtn)

    local aimToggle = Instance.new("TextButton")
    aimToggle.Size = UDim2.new(0.8,0,0,50)
    aimToggle.Position = UDim2.new(0.1,0,0,270)
    aimToggle.Text = "🎯 AIM KHI XOAY: BẬT"
    aimToggle.BackgroundColor3 = Color3.fromRGB(0,150,0)
    aimToggle.TextColor3 = Color3.fromRGB(255,255,255)
    aimToggle.TextSize = 18
    aimToggle.Font = Enum.Font.GothamBold
    aimToggle.Parent = mainFrame
    makeRainbowText(aimToggle)

    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(0.8,0,0,50)
    resetBtn.Position = UDim2.new(0.1,0,0,340)
    resetBtn.Text = "🔄 AUTO RESET: TẮT"
    resetBtn.BackgroundColor3 = Color3.fromRGB(30,30,40)
    resetBtn.TextColor3 = Color3.fromRGB(255,255,255)
    resetBtn.TextSize = 18
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.Parent = mainFrame
    makeRainbowText(resetBtn)

    local logoutBtn = Instance.new("TextButton")
    logoutBtn.Size = UDim2.new(0.5,0,0,45)
    logoutBtn.Position = UDim2.new(0.25,0,0,410)
    logoutBtn.Text = "🚪 ĐĂNG XUẤT"
    logoutBtn.BackgroundColor3 = Color3.fromRGB(150,50,50)
    logoutBtn.TextColor3 = Color3.fromRGB(255,255,255)
    logoutBtn.TextSize = 18
    logoutBtn.Font = Enum.Font.GothamBold
    logoutBtn.Parent = mainFrame
    makeRainbowText(logoutBtn)

    local closeBtn = Instance.new("ImageButton")
    closeBtn.Size = UDim2.new(0,40,0,40)
    closeBtn.Position = UDim2.new(1,-55,0,15)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255,50,50)
    closeBtn.BackgroundTransparency = 0.3
    closeBtn.Image = "rbxassetid://6023426919"
    closeBtn.ImageColor3 = Color3.fromRGB(255,255,255)
    closeBtn.Parent = mainFrame
    closeBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end)

    local function updateTimer()
        if userType == "free" and expiryTime then
            local remain = expiryTime - os.time()
            if remain <= 0 then
                timeLabel.Text = "⏰ HẾT HẠN"
                keyActive = false
                logout()
            else
                timeLabel.Text = formatTime(remain)
            end
        end
    end
    spawn(function() while true do updateTimer(); task.wait(1) end end)

    circleBtn.MouseButton1Click:Connect(function()
        if not keyActive then return end
        circleEnabled = not circleEnabled
        if circleEnabled then
            circlePart = createCircle(circleRadius)
            updateCirclePos()
            circleBtn.Text = "⭕ TẮT VÒNG TRÒN"
            circleBtn.BackgroundColor3 = Color3.fromRGB(200,50,50)
        else
            if circlePart then circlePart:Destroy(); circlePart = nil end
            circleBtn.Text = "⭕ BẬT VÒNG TRÒN"
            circleBtn.BackgroundColor3 = Color3.fromRGB(0,150,0)
        end
    end)
    aimToggle.MouseButton1Click:Connect(function()
        aimEnabled = not aimEnabled
        aimToggle.Text = aimEnabled and "🎯 AIM KHI XOAY: BẬT" or "🎯 AIM KHI XOAY: TẮT"
        aimToggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(0,150,0) or Color3.fromRGB(150,0,0)
    end)
    resetBtn.MouseButton1Click:Connect(function()
        autoReset = not autoReset
        resetBtn.Text = autoReset and "🔄 AUTO RESET: BẬT" or "🔄 AUTO RESET: TẮT"
        resetBtn.BackgroundColor3 = autoReset and Color3.fromRGB(0,150,0) or Color3.fromRGB(30,30,40)
    end)
    logoutBtn.MouseButton1Click:Connect(function()
        logout()
    end)

    RunService.RenderStepped:Connect(function()
        if keyActive then
            checkAutoReset()
            updateCirclePos()
            if aimEnabled and circleEnabled then
                local target = getClosestTarget()
                if target then aimAt(target) end
            end
        end
    end)
    return mainFrame
end

local function createPremiumGUI()
    local premiumFrame = Instance.new("Frame")
    premiumFrame.Size = UDim2.new(0,450,0,700)
    premiumFrame.Position = UDim2.new(0.5,-225,0.5,-350)
    premiumFrame.BackgroundColor3 = Color3.fromRGB(10,30,10)
    premiumFrame.BackgroundTransparency = 0.05
    premiumFrame.BorderSizePixel = 0
    premiumFrame.ClipsDescendants = true
    premiumFrame.Parent = screenGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,25)
    corner.Parent = premiumFrame
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 4
    stroke.Color = rainbowColors[1]
    stroke.Transparency = 0.2
    stroke.Parent = premiumFrame
    spawn(function() local idx=1; while true do idx=idx%7+1; stroke.Color=rainbowColors[idx]; task.wait(0.15) end end)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1,0,0,70)
    header.BackgroundColor3 = Color3.fromRGB(200,150,0)
    header.BackgroundTransparency = 0.2
    header.Parent = premiumFrame
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.8,0,1,0)
    title.Position = UDim2.new(0,20,0,0)
    title.BackgroundTransparency = 1
    title.Text = "👑 KD HUB PREMIUM (85-90%) 👑"
    title.TextSize = 24
    title.Font = Enum.Font.GothamBold
    title.Parent = header
    makeRainbowText(title)

    local timeFrame = Instance.new("Frame")
    timeFrame.Size = UDim2.new(0,360,0,80)
    timeFrame.Position = UDim2.new(0.5,-180,0,85)
    timeFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)
    timeFrame.BackgroundTransparency = 0.4
    timeFrame.Parent = premiumFrame
    local timeLabel = Instance.new("TextLabel")
    timeLabel.Size = UDim2.new(1,0,1,0)
    timeLabel.BackgroundTransparency = 1
    timeLabel.Text = "♾️ PREMIUM ♾️"
    timeLabel.TextSize = 45
    timeLabel.Font = Enum.Font.GothamBold
    timeLabel.Parent = timeFrame
    makeRainbowText(timeLabel)

    local radiusLabel = Instance.new("TextLabel")
    radiusLabel.Size = UDim2.new(0.8,0,0,30)
    radiusLabel.Position = UDim2.new(0.1,0,0,185)
    radiusLabel.BackgroundTransparency = 1
    radiusLabel.Text = "📏 Bán kính vòng tròn: " .. circleRadius
    radiusLabel.TextColor3 = Color3.fromRGB(255,255,255)
    radiusLabel.TextSize = 16
    radiusLabel.Font = Enum.Font.GothamBold
    radiusLabel.Parent = premiumFrame
    makeRainbowText(radiusLabel)

    local radiusSlider = Instance.new("TextButton")
    radiusSlider.Size = UDim2.new(0.8,0,0,35)
    radiusSlider.Position = UDim2.new(0.1,0,0,220)
    radiusSlider.Text = "⬅️  " .. circleRadius .. "  ➡️"
    radiusSlider.BackgroundColor3 = Color3.fromRGB(30,30,40)
    radiusSlider.TextColor3 = Color3.fromRGB(255,255,255)
    radiusSlider.TextSize = 16
    radiusSlider.Font = Enum.Font.GothamBold
    radiusSlider.Parent = premiumFrame
    makeRainbowText(radiusSlider)

    local function updateRadiusDisplay()
        radiusLabel.Text = "📏 Bán kính vòng tròn: " .. circleRadius
        radiusSlider.Text = "⬅️  " .. circleRadius .. "  ➡️"
        if circleEnabled and circlePart then
            local old = circlePart
            circlePart = createCircle(circleRadius)
            old:Destroy()
            updateCirclePos()
        end
    end
    radiusSlider.MouseButton1Click:Connect(function(
