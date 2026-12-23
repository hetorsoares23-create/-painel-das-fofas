-- Painel das Fofas — single-file Roblox client panel
-- Executor: Arceus X / Delta / Fluxus Mobile
-- Needs: Drawing, hookmetamethod, getrawmetatable

if getgenv().PainelDasFofasLoaded then
    pcall(function() getgenv().PainelDasFofasUnload() end)
end
getgenv().PainelDasFofasLoaded = true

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
            props = { Visible=false, From=Vector2
