-- Painel das Fofas — single-file Roblox client panel
-- Executor: Arceus X / Delta / Fluxus Mobile
-- Needs: Drawing (ou shim incluso), hookmetamethod, getrawmetatable

if getgenv().PainelDasFofasLoaded then
    pcall(function() getgenv().PainelDasFofasUnload() end)
end
getgenv().PainelDasFofasLoaded = true

-- ===================== COMPAT SHIM =====================
if not newcclosure then newcclosure = function(f) return f end end
if not getnamecallmethod then getnamecallmethod = function() return "" end end
if not setreadonly then setreadonly = function() end end

if not gethui then
    function gethui()
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then return cg end
        return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end
end

if not Drawing then
    local parent
    pcall(function() parent = gethui() end)
    if not parent then
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        parent = ok and cg or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end

    local guiDraw = Instance.new("ScreenGui")
    guiDraw.Name = "PainelDasFofasDraw"
    guiDraw.ResetOnSpawn = false
    guiDraw.IgnoreGuiInset = true
    guiDraw.DisplayOrder = 998
    guiDraw.Parent = parent

    local function makeObj(kind)
        local inst, stroke, props, sync

        if kind == "Square" then
            inst = Instance.new("Frame")
            inst.BackgroundTransparency = 1
            inst.BorderSizePixel = 0
            stroke = Instance.new("UIStroke")
            stroke.Parent = inst
            props = { Visible=false, Position=Vector2.new(), Size=Vector2.new(),
                      Color=Color3.new(1,1,1), Thickness=1, Filled=false }
            sync = function()
                inst.Visible = props.Visible
                inst.Position = UDim2.new(0, props.Position.X, 0, props.Position.Y)
                inst.Size = UDim2.new(0, props.Size.X, 0, props.Size.Y)
                inst.BackgroundColor3 = props.Color
                inst.BackgroundTransparency = props.Filled and 0 or 1
                stroke.Color = props.Color
                stroke.Thickness = props.Thickness
                stroke.Enabled = not props.Filled
            end
        elseif kind == "Text" then
            inst = Instance.new("TextLabel")
            inst.BackgroundTransparency = 1
            inst.BorderSizePixel = 0
            inst.Font = Enum.Font.GothamBold
            inst.TextColor3 = Color3.new(1,1,1)
            stroke = Instance.new("UIStroke")
            stroke.Parent = inst
            props = { Visible=false, Text="", Position=Vector2.new(), Size=13,
                      Center=true, Color=Color3.new(1,1,1), Outline=true }
            sync = function()
                inst.Visible = props.Visible
                inst.Text = props.Text
                inst.TextSize = props.Size
                inst.TextColor3 = props.Color
                inst.Position = UDim2.new(0, props.Position.X, 0, props.Position.Y)
                inst.AnchorPoint = props.Center and Vector2.new(0.5, 0.5) or Vector2.new(0, 0)
                inst.Size = UDim2.new(0, 120, 0, 20)
                inst.TextXAlignment = Enum.TextXAlignment.Center
                stroke.Enabled = props.Outline
                stroke.Color = Color3.new(0,0,0)
                stroke.Thickness = 1
            end
        elseif kind == "Line" then
            inst = Instance.new("Frame")
            inst.BackgroundColor3 = Color3.new(1,1,1)
            inst.BorderSizePixel = 0
            stroke = Instance.new("UIStroke")
            stroke.Parent = inst
            props = { Visible=false, From=Vector2.new(), To=Vector2.new(),
                      Thickness=1, Color=Color3.new(1,1,1) }
            sync = function()
                inst.Visible = props.Visible
                local dx = props.To.X - props.From.X
                local dy = props.To.Y - props.From.Y
                local len = math.sqrt(dx*dx + dy*dy)
                local mid = (props.From + props.To) / 2
                local t = math.max(1, props.Thickness)
                inst.Size = UDim2.new(0, len, 0, t)
                inst.Position = UDim2.new(0, mid.X - len/2, 0, mid.Y - t/2)
                inst.Rotation = math.deg(math.atan2(dy, dx))
                inst.BackgroundColor3 = props.Color
                stroke.Enabled = false
            end
        elseif kind == "Circle" then
            inst = Instance.new("Frame")
            inst.BackgroundTransparency = 1
            inst.BorderSizePixel = 0
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = inst
            stroke = Instance.new("UIStroke")
            stroke.Parent = inst
            props = { Visible=false, Position=Vector2.new(), Radius=50,
                      Color=Color3.new(1,1,1), Thickness=1, Transparency=0.4,
                      Filled=false, NumSides=64 }
            sync = function()
                local d = props.Radius * 2
                inst.Visible = props.Visible
                inst.Size = UDim2.new(0, d, 0, d)
                inst.Position = UDim2.new(0, props.Position.X - props.Radius,
                                          0, props.Position.Y - props.Radius)
                inst.BackgroundColor3 = props.Color
                inst.BackgroundTransparency = props.Filled and props.Transparency or 1
                stroke.Enabled = not props.Filled
                stroke.Color = props.Color
                stroke.Thickness = props.Thickness
                stroke.Transparency = props.Transparency
            end
        end

        inst.Parent = guiDraw
        sync()

        local methods = {}
        function methods.Remove()
            pcall(function() inst:Destroy() end)
            props.Visible = false
        end

        return setmetatable({}, {
            __index = function(_, k)
                if methods[k] then return methods[k] end
                return props[k]
            end,
            __newindex = function(_, k, v)
                props[k] = v
                sync()
            end,
        })
    end

    Drawing = { new = makeObj }
end

-- ===================== SERVICES =====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VIM = game:GetService("VirtualInputManager")

local LP = Players.LocalPlayer
local Cam = Workspace.CurrentCamera

-- ===================== CONFIG =====================
local Cfg = {
    uiKey = Enum.KeyCode.RightShift,
    aimKey = Enum.KeyCode.F1,
    espKey = Enum.KeyCode.F2,
    silentKey = Enum.KeyCode.E,
    fov = 180,
    smooth = 0.25,
    espThick = 1,
    teamCheck = true,
    wallCheck = true,
    aim = false,
    silent = false,
    esp = true,
    fly = false,
    flySpeed = 60,
    speed = 16,
    jump = 50,
    infJump = false,
    autoFire = false,
    antiAfk = true,
    fullbright = false,
    noClip = false,
}

local Conns = {}
local Draws = {}
local OrigNamecall = nil
local FlyBV = nil
local ESPCache = {}

local function addConn(c)
    table.insert(Conns, c)
    return c
end

local function getChar(plr)
    local ch = plr and plr.Character
    if not ch then return nil end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return ch, hrp, hum
end

local function w2s(pos)
    local v, on = Cam:WorldToViewportPoint(pos)
    if not on or v.Z <= 0 then return nil end
    return Vector2.new(v.X, v.Y), v.Z
end

local function targets()
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local ch, hrp, hum = getChar(p)
            if ch then
                local skip = Cfg.teamCheck and LP.Team and p.Team == LP.Team
                if not skip then
                    table.insert(out, { plr = p, ch = ch, hrp = hrp, hum = hum })
                end
            end
        end
    end
    return out
end

local function los(hrp)
    if not Cfg.wallCheck then return true end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character, hrp.Parent }
    local res = Workspace:Raycast(Cam.CFrame.Position, hrp.Position - Cam.CFrame.Position, rp)
    return res == nil
end

local function bestTarget()
    local vp = Cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bd = nil, Cfg.fov
    for _, t in ipairs(targets()) do
        local sp = w2s(t.hrp.Position + Vector3.new(0, 1.5, 0))
        if sp then
            local d = (sp - center).Magnitude
            if d < bd and los(t.hrp) then
                best, bd = t, d
            end
        end
    end
    return best
end

-- ===================== UI =====================
local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local gui = mk("ScreenGui", {
    Name = "PainelDasFofasUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
}, gethui())

local main = mk("Frame", {
    Size = UDim2.new(0, 420, 0, 470),
    Position = UDim2.new(0, 40, 0, 40),
    BackgroundColor3 = Color3.fromRGB(18, 18, 22),
    BorderSizePixel = 0,
}, gui)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, main)

local head = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = Color3.fromRGB(28, 28, 34),
    BorderSizePixel = 0,
}, main)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, head)

mk("TextLabel", {
    Text = "  Painel das Fofas",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(235, 235, 240),
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
}, head)

local minBtn = mk("TextButton", {
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(200, 200, 210),
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 36, 1, 0),
    Position = UDim2.new(1, -36, 0, 0),
}, head)

do
    local drag, dStart, sPos = false, nil, nil
    addConn(head.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, dStart, sPos = true, i.Position, main.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then drag = false end
            end)
        end
    end))
    addConn(UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end))
end

local tabsBar = mk("Frame", {
    Size = UDim2.new(1, -16, 0, 30),
    Position = UDim2.new(0, 8, 0, 42),
    BackgroundTransparency = 1,
}, main)

local content = mk("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -84),
    Position = UDim2.new(0, 8, 0, 78),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)

local pages, tabBtns = {}, {}
local tabNames = { "Aim", "ESP", "Movement", "Misc" }

local function switchTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabBtns) do
        b.BackgroundColor3 = (n == name) and Color3.fromRGB(60, 120, 220) or Color3.fromRGB(30, 30, 38)
    end
end

for i, name in ipairs(tabNames) do
    local b = mk("TextButton", {
        Text = name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(230, 230, 235),
        BackgroundColor3 = Color3.fromRGB(30, 30, 38),
        BorderSizePixel = 0,
        Size = UDim2.new(0.24, 0, 1, 0),
        Position = UDim2.new((i - 1) * 0.25, 0, 0, 0),
    }, tabsBar)
    mk("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
    tabBtns[name] = b
    b.MouseButton1Click:Connect(function() switchTab(name) end)
    pages[name] = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
    }, content)
end

local yOff = 4
local function row(page)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        Position = UDim2.new(0, 0, 0, yOff),
        BackgroundColor3 = Color3.fromRGB(24, 24, 30),
        BorderSizePixel = 0,
    }, pages[page])
    mk("UICorner", { CornerRadius = UDim.new(0, 6) }, f)
    yOff = yOff + 38
    return f
end

local function addToggle(page, label, getter, setter)
    local r = row(page)
    mk("TextLabel", {
        Text = "  " .. label,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(220, 220, 228),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -70, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    local st = getter()
    local btn = mk("TextButton", {
        Text = st and "ON" or "OFF",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundColor3 = st and Color3.fromRGB(60, 170, 90) or Color3.fromRGB(60, 60, 70),
        BorderSizePixel = 0,
        Size = UDim2.new(0, 54, 0, 24),
        Position = UDim2.new(1, -62, 0.5, -12),
    }, r)
    mk("UICorner", { CornerRadius = UDim.new(0, 5) }, btn)
    btn.MouseButton1Click:Connect(function()
        local nv = not getter()
        setter(nv)
        btn.Text = nv and "ON" or "OFF"
        btn.BackgroundColor3 = nv and Color3.fromRGB(60, 170, 90) or Color3.fromRGB(60, 60, 70)
    end)
end

local function addSlider(page, label, min, max, getter, setter)
    local r = row(page)
    mk("TextLabel", {
        Text = "  " .. label,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(220, 220, 228),
        BackgroundTransparency = 1,
        Size = UDim2.new(0.45, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    local vl = mk("TextLabel", {
        Text = tostring(getter()),
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(120, 180, 255),
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 48, 1, 0),
        Position = UDim2.new(1, -52, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Right,
    }, r)
    local bar = mk("Frame", {
        Size = UDim2.new(0, 120, 0, 8),
        Position = UDim2.new(1, -180, 0.5, -4),
        BackgroundColor3 = Color3.fromRGB(45, 45, 55),
        BorderSizePixel = 0,
    }, r)
    mk("UICorner", { CornerRadius = UDim.new(0, 4) }, bar)
    local fill = mk("Frame", {
        Size = UDim2.new((getter() - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(70, 130, 230),
        BorderSizePixel = 0,
    }, bar)
    mk("UICorner", { CornerRadius = UDim.new(0, 4) }, fill)
    bar.InputBegan:Connect(function(input)
        local function upd(io)
            local rel = math.clamp((io.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local v = math.floor(min + rel * (max - min))
            fill.Size = UDim2.new(rel, 0, 1, 0)
            vl.Text = tostring(v)
            setter(v)
        end
        upd(input)
        local c
        c = UIS.InputChanged:Connect(function(io)
            if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then
                upd(io)
            end
        end)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and c then c:Disconnect() end
        end)
    end)
end

addToggle("Aim", "Camera Aimbot", function() return Cfg.aim end, function(v) Cfg.aim = v end)
addToggle("Aim", "Raycast Redirect", function() return Cfg.silent end, function(v) Cfg.silent = v end)
addToggle("Aim", "Team Check", function() return Cfg.teamCheck end, function(v) Cfg.teamCheck = v end)
addToggle("Aim", "Wall Check", function() return Cfg.wallCheck end, function(v) Cfg.wallCheck = v end)
addSlider("Aim", "FOV Radius", 40, 500, function() return Cfg.fov end, function(v) Cfg.fov = v end)
addSlider("Aim", "Aim Smooth", 1, 100, function() return math.floor(Cfg.smooth * 100) end, function(v) Cfg.smooth = v / 100 end)

addToggle("ESP", "ESP Enabled", function() return Cfg.esp end, function(v) Cfg.esp = v end)
addSlider("ESP", "ESP Thickness", 1, 4, function() return Cfg.espThick end, function(v) Cfg.espThick = v end)

addToggle("Movement", "Fly", function() return Cfg.fly end, function(v) Cfg.fly = v end)
addSlider("Movement", "Fly Speed", 20, 200, function() return Cfg.flySpeed end, function(v) Cfg.flySpeed = v end)
addToggle("Movement", "Infinite Jump", function() return Cfg.infJump end, function(v) Cfg.infJump = v end)
addSlider("Movement", "Walk Speed", 16, 200, function() return Cfg.speed end, function(v)
    Cfg.speed = v
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = v end
end)
addSlider("Movement", "Jump Power", 50, 200, function() return Cfg.jump end, function(v)
    Cfg.jump = v
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.JumpPower = v end
end)

addToggle("Misc", "Auto Fire", function() return Cfg.autoFire end, function(v) Cfg.autoFire = v end)
addToggle("Misc", "Idle Kick Prevention", function() return Cfg.antiAfk end, function(v) Cfg.antiAfk = v end)
addToggle("Misc", "Fullbright", function() return Cfg.fullbright end, function(v) Cfg.fullbright = v end)
addToggle("Misc", "No-Clip", function() return Cfg.noClip end, function(v) Cfg.noClip = v end)

switchTab("Aim")

minBtn.MouseButton1Click:Connect(function()
    content.Visible = not content.Visible
    tabsBar.Visible = content.Visible
    main.Size = content.Visible and UDim2.new(0, 420, 0, 470) or UDim2.new(0, 420, 0, 36)
end)

-- ===================== DRAWING =====================
local DLib = Drawing or (getgenv and getgenv().Drawing)
local function newDraw(cls)
    if not DLib then return nil end
    local ok, o = pcall(DLib.new, cls)
    if ok and o then table.insert(Draws, o) end
    return ok and o or nil
end

local fovCircle = newDraw("Circle")
if fovCircle then
    fovCircle.Thickness = 1
    fovCircle.Color = Color3.fromRGB(255, 255, 255)
    fovCircle.Transparency = 0.4
    fovCircle.NumSides = 64
    fovCircle.Filled = false
    fovCircle.Visible = false
end

-- ===================== RAYCAST HOOK =====================
local function setupHook()
    if not hookmetamethod or not getrawmetatable then return end
    local mt = getrawmetatable(game)
    local old = mt.__namecall
    OrigNamecall = old
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if Cfg.silent and (method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList") then
            if self == Workspace or self == Cam then
                local t = bestTarget()
                if t then
                    local head = t.hrp.Position + Vector3.new(0, 1.5, 0)
                    local origin = Cam.CFrame.Position
                    local dir = (head - origin).Unit * 1000
                    if method == "Raycast" then
                        return old(self, origin, dir, ...)
                    end
  
