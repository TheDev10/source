
--================================================
-- NEMO HUB | ANIME PIXEL LEGENDS
-- VIDEO-INSPIRED GEMS EDITION
-- Local-only gem preview simulator
--================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("NEMO_HUB")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(20, 15, 43),
    panel = Color3.fromRGB(35, 26, 76),
    sidebar = Color3.fromRGB(26, 20, 57),
    purple = Color3.fromRGB(113, 73, 205),
    cyan = Color3.fromRGB(65, 204, 255),
    white = Color3.fromRGB(245, 240, 255),
    muted = Color3.fromRGB(160, 150, 195),
    green = Color3.fromRGB(57, 207, 116)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function tween(obj, props, t)
    TweenService:Create(
        obj,
        TweenInfo.new(t or 0.2, Enum.EasingStyle.Quart),
        props
    ):Play()
end

local function numberText(n)
    local s = tostring(math.floor(n))
    while true do
        local r, count = s:gsub(
            "^(-?%d+)(%d%d%d)", "%1,%2"
        )
        s = r
        if count == 0 then break end
    end
    return s
end

local gui = make("ScreenGui", {
    Name = "NEMO_HUB",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999999
}, pg)

--================================================
-- LOADING SCREEN
--================================================

local loading = make("Frame", {
    Size = UDim2.fromScale(1,1),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
}, gui)

make("TextLabel", {
    Size = UDim2.new(1,0,0,65),
    Position = UDim2.new(0,0,0.32,0),
    BackgroundTransparency = 1,
    Text = "N E M O  HUB",
    TextColor3 = C.cyan,
    TextSize = 36,
    Font = Enum.Font.GothamBlack
}, loading)

make("TextLabel", {
    Size = UDim2.new(1,0,0,25),
    Position = UDim2.new(0,0,0.44,0),
    BackgroundTransparency = 1,
    Text = "ANIME PIXEL LEGENDS",
    TextColor3 = C.white,
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, loading)

local loadStatus = make("TextLabel", {
    Size = UDim2.new(1,0,0,25),
    Position = UDim2.new(0,0,0.50,0),
    BackgroundTransparency = 1,
    Text = "Initializing NEMO...",
    TextColor3 = C.muted,
    TextSize = 12,
    Font = Enum.Font.Gotham
}, loading)

local barBack = make("Frame", {
    Size = UDim2.new(0.65,0,0,9),
    Position = UDim2.new(0.175,0,0.56,0),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, loading)
corner(barBack, 10)

local bar = make("Frame", {
    Size = UDim2.new(0,0,1,0),
    BackgroundColor3 = C.cyan,
    BorderSizePixel = 0
}, barBack)
corner(bar, 10)

local percent = make("TextLabel", {
    Size = UDim2.new(1,0,0,25),
    Position = UDim2.new(0,0,0.59,0),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = C.white,
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, loading)

local duration = math.random(15,30)

for i = 1,100 do
    bar.Size = UDim2.new(i/100,0,1,0)
    percent.Text = i .. "%"

    if i < 30 then
        loadStatus.Text = "Loading interface..."
    elseif i < 65 then
        loadStatus.Text = "Preparing gem panel..."
    elseif i < 90 then
        loadStatus.Text = "Setting up NEMO..."
    else
        loadStatus.Text = "Almost ready..."
    end

    task.wait(duration/100)
end

loading:Destroy()

--================================================
-- MAIN WINDOW
--================================================

local main = make("Frame", {
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5),
    Size = UDim2.fromOffset(455,285),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, gui)
corner(main, 13)

make("UIStroke", {
    Color = C.purple,
    Thickness = 2
}, main)

local camera = workspace.CurrentCamera

local function resize()
    if not camera then return end
    local v = camera.ViewportSize
    main.Size = UDim2.fromOffset(
        math.min(455,v.X*0.94),
        math.min(350,v.Y*0.72)
    )
end

resize()
if camera then
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

-- HEADER
local header = make("Frame", {
    Size = UDim2.new(1,0,0,42),
    BackgroundColor3 = C.sidebar,
    BorderSizePixel = 0
}, main)

make("TextLabel", {
    Position = UDim2.new(0,13,0,0),
    Size = UDim2.new(1,-55,1,0),
    BackgroundTransparency = 1,
    Text = "💎  NemoHub",
    TextColor3 = C.cyan,
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local close = make("TextButton", {
    Size = UDim2.fromOffset(29,29),
    Position = UDim2.new(1,-35,0,6),
    BackgroundColor3 = C.purple,
    Text = "×",
    TextColor3 = C.white,
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, header)
corner(close,8)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- TOUCH DRAG
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local d = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + d.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + d.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- BODY
local body = make("Frame", {
    Position = UDim2.new(0,0,0,42),
    Size = UDim2.new(1,0,1,-42),
    BackgroundTransparency = 1
}, main)

local sidebar = make("Frame", {
    Size = UDim2.new(0,108,1,0),
    BackgroundColor3 = C.sidebar,
    BorderSizePixel = 0
}, body)

make("UIListLayout", {
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)

local content = make("Frame", {
    Position = UDim2.new(0,108,0,0),
    Size = UDim2.new(1,-108,1,0),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, body)

local pageButtons = {}

local function clear()
    for _,v in ipairs(content:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
end

local function text(parent, value, pos, size, color, font, align)
    return make("TextLabel", {
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = color or C.white,
        TextSize = 12,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parent)
end

local function pageButton(name, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1,-12,0,36),
        BackgroundColor3 = C.sidebar,
        Text = name,
        TextColor3 = C.white,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, sidebar)
    corner(b,7)
    pageButtons[name] = b

    b.MouseButton1Click:Connect(function()
        for _,other in pairs(pageButtons) do
            tween(other,{BackgroundColor3=C.sidebar})
        end
        tween(b,{BackgroundColor3=C.purple})
        callback()
    end)
end

local previewGems = 0

--================================================
-- GEMS PAGE
--================================================

local function gemsPage()
    clear()

    text(content,"GEMS DUPER",
        UDim2.new(0,15,0,10),
        UDim2.new(1,-25,0,30),
        C.cyan,Enum.Font.GothamBlack)

    text(content,"LOCAL GEM PREVIEW",
        UDim2.new(0,15,0,39),
        UDim2.new(1,-25,0,18),
        C.muted,Enum.Font.GothamBold)

    local amount = make("TextBox", {
        Position = UDim2.new(0,15,0,64),
        Size = UDim2.new(1,-30,0,38),
        BackgroundColor3 = C.sidebar,
        Text = "",
        PlaceholderText = "Enter gem amount...",
        PlaceholderColor3 = C.muted,
        TextColor3 = C.white,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false
    }, content)
    corner(amount,8)

    local dupe = make("TextButton", {
        Position = UDim2.new(0,15,0,110),
        Size = UDim2.new(1,-30,0,39),
        BackgroundColor3 = C.cyan,
        Text = "DUPE GEMS",
        TextColor3 = C.bg,
        TextSize = 13,
        Font = Enum.Font.GothamBlack,
        AutoButtonColor = false
    }, content)
    corner(dupe,8)

    local quick = make("Frame", {
        Position = UDim2.new(0,15,0,158),
        Size = UDim2.new(1,-30,0,30),
        BackgroundTransparency = 1
    }, content)

    local quickLayout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0,4),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, quick)

    local balance = text(content,
        "💎  PREVIEW BALANCE: " .. numberText(previewGems),
        UDim2.new(0,15,0,200),
        UDim2.new(1,-30,0,25),
        C.white,Enum.Font.GothamBold)

    local reset = make("TextButton", {
        Position = UDim2.new(0,15,0,232),
        Size = UDim2.new(1,-30,0,29),
        BackgroundColor3 = C.sidebar,
        Text = "RESET COUNTER",
        TextColor3 = C.muted,
        TextSize = 10,
        Font = Enum.Font.GothamBold
    }, content)
    corner(reset,7)

    local function update(amountToAdd)
        previewGems = previewGems + amountToAdd
        balance.Text = "💎  PREVIEW BALANCE: " .. numberText(previewGems)
    end

    dupe.MouseButton1Click:Connect(function()
        local n = tonumber(amount.Text)
        if n and n > 0 and n <= 1000000000 then
            update(math.floor(n))
            amount.Text = ""
            dupe.Text = "PREVIEW UPDATED!"
            task.delay(0.8,function()
                if dupe.Parent then dupe.Text = "DUPE GEMS" end
            end)
        else
            dupe.Text = "ENTER A VALID AMOUNT"
            task.delay(1,function()
                if dupe.Parent then dupe.Text = "DUPE GEMS" end
            end)
        end
    end)

    for _,n in ipairs({1000,10000,100000,1000000}) do
        local b = make("TextButton", {
            Size = UDim2.new(0.25,-4,1,0),
            BackgroundColor3 = C.sidebar,
            Text = numberText(n),
            TextColor3 = C.white,
            TextSize = 9,
            Font = Enum.Font.GothamBold
        }, quick)
        corner(b,6)

        b.MouseButton1Click:Connect(function()
            amount.Text = tostring(n)
        end)
    end

    reset.MouseButton1Click:Connect(function()
        previewGems = 0
        balance.Text = "💎  PREVIEW BALANCE: 0"
    end)

    text(content,"Preview only — does not change real game gems.",
        UDim2.new(0,15,0,265),
        UDim2.new(1,-30,0,18),
        C.muted,Enum.Font.Gotham)
end

--================================================
-- HOME PAGE
--================================================

local function homePage()
    clear()

    text(content,"WELCOME TO NEMO",
        UDim2.new(0,15,0,18),
        UDim2.new(1,-30,0,35),
        C.cyan,Enum.Font.GothamBlack)

    text(content,"ANIME PIXEL LEGENDS",
        UDim2.new(0,15,0,55),
        UDim2.new(1,-30,0,25),
        C.white,Enum.Font.GothamBold)

    text(content,"Classic Gems Edition",
        UDim2.new(0,15,0,85),
        UDim2.new(1,-30,0,25),
        C.muted)

    local open = make("TextButton", {
        Position = UDim2.new(0,15,0,125),
        Size = UDim2.new(1,-30,0,42),
        BackgroundColor3 = C.cyan,
        Text = "OPEN GEMS PANEL",
        TextColor3 = C.bg,
        TextSize = 12,
        Font = Enum.Font.GothamBlack
    }, content)
    corner(open,8)

    open.MouseButton1Click:Connect(function()
        for _,b in pairs(pageButtons) do
            tween(b,{BackgroundColor3=C.sidebar})
        end
        tween(pageButtons["GEMS DUPER"],{BackgroundColor3=C.purple})
        gemsPage()
    end)
end

local function settingsPage()
    clear()

    text(content,"SETTINGS",
        UDim2.new(0,15,0,15),
        UDim2.new(1,-30,0,30),
        C.cyan,Enum.Font.GothamBlack)

    local reset = make("TextButton", {
        Position = UDim2.new(0,15,0,60),
        Size = UDim2.new(1,-30,0,38),
        BackgroundColor3 = C.sidebar,
        Text = "RESET GEM PREVIEW",
        TextColor3 = C.white,
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, content)
    corner(reset,8)

    reset.MouseButton1Click:Connect(function()
        previewGems = 0
        gemsPage()
    end)
end

pageButton("HOME",homePage)
pageButton("GEMS DUPER",gemsPage)
pageButton("SETTINGS",settingsPage)

homePage()

print("NEMO HUB - VIDEO INSPIRED GEMS EDITION LOADED")
