-- ==================== 军团检测器 最终版（好友名字API查询） ====================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local PAID_GAMEPASS_IDS = {
    177727924, 219362545, 219365289,
    675374363, 780971964, 843898710,
    845544180, 911009867, 1008856268,
    1181064428, 1181388387, 1543291091,
    1889855207, 1890797185, 1893694701,
}

local function resolveUserId(input)
    if not input or input == "" then return nil end
    local id = tonumber(input)
    if id then return id end
    local plr = Players:FindFirstChild(input)
    if plr then return plr.UserId end
    local ok, uid = pcall(function() return Players:GetUserIdFromNameAsync(input) end)
    if ok and uid then return uid end
    return nil
end

local function ownsGamepass(userId, gamepassId)
    local ok, result = pcall(function()
        return game:HttpGet("https://inventory.roblox.com/v1/users/" .. userId .. "/items/GamePass/" .. gamepassId)
    end)
    if ok and result and result ~= "" and result ~= "null" then
        local data = HttpService:JSONDecode(result)
        return data.data and #data.data > 0
    end
    return false
end

local function getRegimentCount(plr, userId)
    local count = 0
    if plr then
        local folder = plr:FindFirstChild("UnlockedRegiments")
        for _, gpId in ipairs(PAID_GAMEPASS_IDS) do
            local bv = folder and folder:FindFirstChild(tostring(gpId))
            if bv and bv:IsA("BoolValue") and bv.Value == true then count = count + 1 end
        end
    else
        for _, gpId in ipairs(PAID_GAMEPASS_IDS) do
            if ownsGamepass(userId, gpId) then count = count + 1 end
        end
    end
    return count
end

-- 通过UserId获取用户名（在线直接用，离线用API）
local function getUserName(userId)
    local plr = Players:GetPlayerByUserId(userId)
    if plr then
        return plr.DisplayName .. " (@" .. plr.Name .. ")"
    end
    
    local ok, result = pcall(function()
        return game:HttpGet("https://users.roblox.com/v1/users/" .. userId)
    end)
    if ok and result and result ~= "" then
        local data = HttpService:JSONDecode(result)
        return (data.displayName or data.name or "?") .. " (@" .. (data.name or "?") .. ")"
    end
    return "ID:" .. userId
end

local cachedFriends = {}
local cachedFriendCount = 0
local checkedFriends = {}

local function loadFriendList(userId)
    cachedFriends = {}
    cachedFriendCount = 0
    
    local ok, result = pcall(function()
        return game:HttpGet("https://friends.roblox.com/v1/users/" .. userId .. "/friends?userSort=1&limit=200")
    end)
    if not ok or not result or result == "" or result == "null" then return false end
    
    local data = HttpService:JSONDecode(result)
    local friends = data.data or data
    if type(friends) ~= "table" then return false end
    
    for _, f in ipairs(friends) do
        table.insert(cachedFriends, f)
    end
    cachedFriendCount = #cachedFriends
    return true
end

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "RegimentScanner"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 340, 0, 32)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
header.BorderSizePixel = 0
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 6)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "军团检测器"
title.TextColor3 = Color3.fromRGB(220, 220, 220)
title.TextSize = 12
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 24, 0, 24)
toggleBtn.Position = UDim2.new(1, -28, 0, 4)
toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
toggleBtn.Text = "▲"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 12
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = header
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 4)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 0, 360)
content.Position = UDim2.new(0, 0, 0, 32)
content.BackgroundTransparency = 1
content.Parent = frame

local searchInput = Instance.new("TextBox")
searchInput.Size = UDim2.new(1, -62, 0, 28)
searchInput.Position = UDim2.new(0, 6, 0, 4)
searchInput.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
searchInput.TextColor3 = Color3.fromRGB(255, 255, 255)
searchInput.PlaceholderText = "搜索用户名或UserID"
searchInput.PlaceholderColor3 = Color3.fromRGB(140, 140, 155)
searchInput.Font = Enum.Font.Gotham
searchInput.TextSize = 10
searchInput.BorderSizePixel = 0
searchInput.Parent = content
Instance.new("UICorner", searchInput).CornerRadius = UDim.new(0, 4)

local searchBtn = Instance.new("TextButton")
searchBtn.Size = UDim2.new(0, 50, 0, 28)
searchBtn.Position = UDim2.new(1, -56, 0, 4)
searchBtn.BackgroundColor3 = Color3.fromRGB(0, 90, 160)
searchBtn.Text = "搜索"
searchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBtn.TextSize = 10
searchBtn.Font = Enum.Font.GothamBold
searchBtn.Parent = content
Instance.new("UICorner", searchBtn).CornerRadius = UDim.new(0, 4)

local serverBtn = Instance.new("TextButton")
serverBtn.Size = UDim2.new(0.48, 0, 0, 24)
serverBtn.Position = UDim2.new(0, 6, 0, 38)
serverBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
serverBtn.Text = "服务器玩家"
serverBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
serverBtn.TextSize = 9
serverBtn.Font = Enum.Font.Gotham
serverBtn.Parent = content
Instance.new("UICorner", serverBtn).CornerRadius = UDim.new(0, 4)

local paidBtn = Instance.new("TextButton")
paidBtn.Size = UDim2.new(0.48, 0, 0, 24)
paidBtn.Position = UDim2.new(0.52, 0, 0, 38)
paidBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 60)
paidBtn.Text = "扫描氪金玩家"
paidBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
paidBtn.TextSize = 9
paidBtn.Font = Enum.Font.GothamBold
paidBtn.Parent = content
Instance.new("UICorner", paidBtn).CornerRadius = UDim.new(0, 4)

local showBtn = Instance.new("TextButton")
showBtn.Size = UDim2.new(1, -12, 0, 20)
showBtn.Position = UDim2.new(0, 6, 0, 66)
showBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
showBtn.Text = "显示未解锁: 关"
showBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
showBtn.TextSize = 9
showBtn.Font = Enum.Font.Gotham
showBtn.Parent = content
Instance.new("UICorner", showBtn).CornerRadius = UDim.new(0, 4)

local randomBtn = Instance.new("TextButton")
randomBtn.Size = UDim2.new(0.48, 0, 0, 24)
randomBtn.Position = UDim2.new(0, 6, 0, 90)
randomBtn.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
randomBtn.Text = "随机抽查5个好友"
randomBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
randomBtn.TextSize = 9
randomBtn.Font = Enum.Font.GothamBold
randomBtn.Parent = content
Instance.new("UICorner", randomBtn).CornerRadius = UDim.new(0, 4)

local newBatchBtn = Instance.new("TextButton")
newBatchBtn.Size = UDim2.new(0.48, 0, 0, 24)
newBatchBtn.Position = UDim2.new(0.52, 0, 0, 90)
newBatchBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 80)
newBatchBtn.Text = "换一批(不重复)"
newBatchBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
newBatchBtn.TextSize = 9
newBatchBtn.Font = Enum.Font.Gotham
newBatchBtn.Parent = content
Instance.new("UICorner", newBatchBtn).CornerRadius = UDim.new(0, 4)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -12, 0, 16)
statusLabel.Position = UDim2.new(0, 6, 0, 118)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
statusLabel.TextSize = 9
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = content

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -12, 0, 224)
scroll.Position = UDim2.new(0, 6, 0, 136)
scroll.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = content
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 4)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 1)
listLayout.Parent = scroll

-- ===== 逻辑 =====
local expanded = true
local showLocked = false
local currentTargetId = nil
local currentTargetName = nil

local function setExpanded(state)
    expanded = state
    toggleBtn.Text = expanded and "▲" or "▼"
    local target = expanded and UDim2.new(0, 340, 0, 394) or UDim2.new(0, 340, 0, 32)
    TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = target
    }):Play()
end

toggleBtn.MouseButton1Click:Connect(function() setExpanded(not expanded) end)

showBtn.MouseButton1Click:Connect(function()
    showLocked = not showLocked
    showBtn.Text = showLocked and "显示未解锁: 开" or "显示未解锁: 关"
    showBtn.BackgroundColor3 = showLocked and Color3.fromRGB(0, 80, 50) or Color3.fromRGB(40, 40, 40)
    showBtn.TextColor3 = showLocked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
end)

local function clear()
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("TextLabel") or c:IsA("TextButton") then c:Destroy() end
    end
end

local function add(text, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color or Color3.fromRGB(200, 200, 200)
    lbl.TextSize = 9
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Parent = scroll
    return lbl
end

local function searchPlayer(username)
    clear()
    cachedFriends = {}
    cachedFriendCount = 0
    checkedFriends = {}
    statusLabel.Text = "搜索中..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
    
    local userId = resolveUserId(username)
    if not userId then
        statusLabel.Text = "未找到: " .. username
        statusLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
        return
    end
    
    currentTargetId = userId
    currentTargetName = username
    
    local inServer = Players:GetPlayerByUserId(userId)
    local displayName = getUserName(userId)
    
    statusLabel.Text = "已找到: " .. displayName
    statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    
    add("用户: " .. displayName .. " (ID: " .. userId .. ")", Color3.fromRGB(100, 200, 255))
    add(inServer and "在线" or "离线", inServer and Color3.fromRGB(0, 255, 130) or Color3.fromRGB(255, 180, 50))
    add("---", Color3.fromRGB(60, 60, 60))
    
    local count = getRegimentCount(inServer, userId)
    for _, gpId in ipairs(PAID_GAMEPASS_IDS) do
        local owned = false
        if inServer then
            local folder = inServer:FindFirstChild("UnlockedRegiments")
            local bv = folder and folder:FindFirstChild(tostring(gpId))
            owned = bv and bv:IsA("BoolValue") and bv.Value == true
        else
            owned = ownsGamepass(userId, gpId)
        end
        if owned then
            add(" 已拥有: " .. gpId, Color3.fromRGB(0, 255, 130))
        elseif showLocked then
            add(" 未拥有: " .. gpId, Color3.fromRGB(120, 120, 120))
        end
    end
    add("---", Color3.fromRGB(60, 60, 60))
    add("总计: " .. count .. "/15", Color3.fromRGB(0, 255, 130))
end

local function listServerPlayers()
    clear()
    statusLabel.Text = "服务器玩家"
    
    local players = Players:GetPlayers()
    add("服务器玩家 (" .. #players .. "人)", Color3.fromRGB(100, 200, 255))
    add("---", Color3.fromRGB(60, 60, 60))
    
    for _, plr in ipairs(players) do
        local count = getRegimentCount(plr, nil)
        local color = count > 0 and Color3.fromRGB(0, 255, 130) or Color3.fromRGB(180, 180, 180)
        add(plr.DisplayName .. " (@" .. plr.Name .. ") | " .. count .. "/15", color)
    end
end

local function scanPaidUsers()
    clear()
    statusLabel.Text = "扫描中..."
    
    local whales = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local count = 0
        local unlocked, locked = {}, {}
        local folder = plr:FindFirstChild("UnlockedRegiments")
        for _, gpId in ipairs(PAID_GAMEPASS_IDS) do
            local bv = folder and folder:FindFirstChild(tostring(gpId))
            if bv and bv:IsA("BoolValue") and bv.Value == true then
                count = count + 1
                table.insert(unlocked, gpId)
            else
                table.insert(locked, gpId)
            end
        end
        if count > 0 then table.insert(whales, {name = plr.DisplayName .. " (@" .. plr.Name .. ")", unlocked = unlocked, locked = locked, n = count}) end
    end
    
    add("氪金玩家: " .. #whales .. "人", Color3.fromRGB(100, 200, 255))
    add("---", Color3.fromRGB(60, 60, 60))
    if #whales == 0 then add("未发现", Color3.fromRGB(255, 80, 80)) return end
    for _, d in ipairs(whales) do
        add(d.name .. " | " .. d.n .. "/15", Color3.fromRGB(0, 255, 130))
        for _, id in ipairs(d.unlocked) do add(" 已拥有: " .. id, Color3.fromRGB(0, 255, 130)) end
        if showLocked then for _, id in ipairs(d.locked) do add(" 未拥有: " .. id, Color3.fromRGB(120, 120, 120)) end end
    end
end

-- 随机抽查好友
local function randomCheck()
    if not currentTargetId then
        statusLabel.Text = "请先搜索一个玩家"
        return
    end
    
    if cachedFriendCount == 0 then
        statusLabel.Text = "加载好友列表..."
        local ok = loadFriendList(currentTargetId)
        if not ok or cachedFriendCount == 0 then
            add("无好友或列表私密", Color3.fromRGB(255, 80, 80))
            statusLabel.Text = "失败"
            return
        end
        checkedFriends = {}
    end
    
    clear()
    
    local available = {}
    for _, f in ipairs(cachedFriends) do
        if not checkedFriends[f.id] then
            table.insert(available, f)
        end
    end
    
    if #available == 0 then
        add("所有好友都已查过", Color3.fromRGB(255, 200, 100))
        add("点击换一批重新开始", Color3.fromRGB(150, 150, 150))
        statusLabel.Text = "全部查完"
        return
    end
    
    local batchSize = math.min(5, #available)
    local selected = {}
    
    for i = 1, batchSize do
        local idx = math.random(1, #available)
        table.insert(selected, available[idx])
        table.remove(available, idx)
    end
    
    statusLabel.Text = "扫描中..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
    
    add(currentTargetName .. " 的随机好友 (" .. batchSize .. "人)", Color3.fromRGB(100, 200, 255))
    add("已查: " .. #checkedFriends + batchSize .. "/" .. cachedFriendCount, Color3.fromRGB(150, 150, 150))
    add("---", Color3.fromRGB(60, 60, 60))
    
    for _, f in ipairs(selected) do
        local fid = f.id
        
        -- 用 getUserName 获取名字（在线直接拿，离线API查）
        local name = getUserName(fid)
        
        local labelRef = add(" " .. name .. " [?]", Color3.fromRGB(200, 200, 200))
        
        task.spawn(function()
            local count = 0
            for _, gpId in ipairs(PAID_GAMEPASS_IDS) do
                if ownsGamepass(fid, gpId) then count = count + 1 end
            end
            checkedFriends[fid] = true
            
            pcall(function()
                if labelRef then
                    if count > 0 then
                        labelRef.Text = " " .. name .. " | " .. count .. "/15"
                        labelRef.TextColor3 = Color3.fromRGB(0, 255, 130)
                    else
                        labelRef.Text = " " .. name .. " | 0/15"
                        labelRef.TextColor3 = Color3.fromRGB(120, 120, 120)
                    end
                end
            end)
        end)
    end
end

searchBtn.MouseButton1Click:Connect(function()
    local q = searchInput.Text:match("^%s*(.-)%s*$")
    if q ~= "" then searchPlayer(q) end
end)

searchInput.FocusLost:Connect(function(ep)
    if ep then
        local q = searchInput.Text:match("^%s*(.-)%s*$")
        if q ~= "" then searchPlayer(q) end
    end
end)

serverBtn.MouseButton1Click:Connect(listServerPlayers)
paidBtn.MouseButton1Click:Connect(scanPaidUsers)

randomBtn.MouseButton1Click:Connect(randomCheck)

newBatchBtn.MouseButton1Click:Connect(function()
    checkedFriends = {}
    randomCheck()
end)

-- 拖拽
local dragging, dragInput, dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        dragInput = nil
    end
end)

setExpanded(true)
