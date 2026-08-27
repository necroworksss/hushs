--[[
    HUSHED V1 - PURE UI FRAMEWORK
    Focus: Aesthetics, Dragging, Hover States, Square Look
]]

local Hushed = {}

-- [[ THEME (Deep Grays, Sharp Edges) ]]
Hushed.Theme = {
    Background = Color3.fromRGB(18, 18, 22),       -- Main Window
    Topbar = Color3.fromRGB(22, 22, 26),           -- Top Drag Bar
    Sidebar = Color3.fromRGB(15, 15, 18),          -- Tab List Background
    Element = Color3.fromRGB(24, 24, 28),          -- Button/Input Background
    ElementHover = Color3.fromRGB(32, 32, 38),     -- Hover State
    Stroke = Color3.fromRGB(45, 45, 50),           -- 1px Borders
    Accent = Color3.fromRGB(120, 120, 140),        -- Active Tab Indicator
    TextPrimary = Color3.fromRGB(240, 240, 240),   -- Main Text
    TextDim = Color3.fromRGB(140, 140, 150)        -- Placeholders / Inactive
}

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- Clean old UI if it exists
if CoreGui:FindFirstChild("HushedUI") then
    CoreGui.HushedUI:Destroy()
end

-- Helper for Hover Effects
local function AddHover(element, normal, hover)
    element.MouseEnter:Connect(function()
        TweenService:Create(element, TweenInfo.new(0.15), {BackgroundColor3 = hover}):Play()
    end)
    element.MouseLeave:Connect(function()
        TweenService:Create(element, TweenInfo.new(0.15), {BackgroundColor3 = normal}):Play()
    end)
end

-- [[ UI CONSTRUCTOR ]]
function Hushed:CreateWindow(Config)
    local HushedGui = Instance.new("ScreenGui", CoreGui)
    HushedGui.Name = "HushedUI"

    -- Main Frame
    local Main = Instance.new("Frame", HushedGui)
    Main.Size = UDim2.new(0, 560, 0, 380)
    Main.Position = UDim2.new(0.5, -280, 0.5, -190)
    Main.BackgroundColor3 = Hushed.Theme.Background
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = Hushed.Theme.Stroke
    MainStroke.Thickness = 1

    -- Topbar (Draggable)
    local Topbar = Instance.new("Frame", Main)
    Topbar.Size = UDim2.new(1, 0, 0, 35)
    Topbar.BackgroundColor3 = Hushed.Theme.Topbar
    Topbar.BorderSizePixel = 0
    
    local TopbarStroke = Instance.new("UIStroke", Topbar)
    TopbarStroke.Color = Hushed.Theme.Stroke
    TopbarStroke.Thickness = 1

    local Title = Instance.new("TextLabel", Topbar)
    Title.Size = UDim2.new(1, -20, 1, 0)
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "HUSHED V1  //  " .. string.upper(Config.Name or "INTERFACE")
    Title.TextColor3 = Hushed.Theme.TextPrimary
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 12
    Title.TextXAlignment = Enum.TextXAlignment.Left

    -- Dragging Logic
    local dragging, dragInput, dragStart, startPos
    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Topbar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Sidebar
    local Sidebar = Instance.new("Frame", Main)
    Sidebar.Position = UDim2.new(0, 0, 0, 35)
    Sidebar.Size = UDim2.new(0, 140, 1, -35)
    Sidebar.BackgroundColor3 = Hushed.Theme.Sidebar
    Sidebar.BorderSizePixel = 0
    
    local SidebarStroke = Instance.new("UIStroke", Sidebar)
    SidebarStroke.Color = Hushed.Theme.Stroke
    SidebarStroke.Thickness = 1

    local TabList = Instance.new("UIListLayout", Sidebar)
    TabList.Padding = UDim.new(0, 0)

    -- Tab Container
    local Container = Instance.new("Frame", Main)
    Container.Position = UDim2.new(0, 140, 0, 35)
    Container.Size = UDim2.new(1, -140, 1, -35)
    Container.BackgroundTransparency = 1

    local activeTabLine = nil

    return {
        CreateTab = function(self, tabName)
            local Page = Instance.new("ScrollingFrame", Container)
            Page.Size = UDim2.new(1, 0, 1, 0)
            Page.BackgroundTransparency = 1
            Page.BorderSizePixel = 0
            Page.ScrollBarThickness = 0
            Page.Visible = false
            
            local PageLayout = Instance.new("UIListLayout", Page)
            PageLayout.Padding = UDim.new(0, 8)
            PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
            
            local PagePadding = Instance.new("UIPadding", Page)
            PagePadding.PaddingTop = UDim.new(0, 12)
            PagePadding.PaddingLeft = UDim.new(0, 12)
            PagePadding.PaddingRight = UDim.new(0, 12)

            local TabBtn = Instance.new("TextButton", Sidebar)
            TabBtn.Size = UDim2.new(1, 0, 0, 35)
            TabBtn.BackgroundColor3 = Hushed.Theme.Sidebar
            TabBtn.BorderSizePixel = 0
            TabBtn.Text = "   " .. tabName
            TabBtn.TextColor3 = Hushed.Theme.TextDim
            TabBtn.Font = Enum.Font.GothamMedium
            TabBtn.TextSize = 12
            TabBtn.TextXAlignment = Enum.TextXAlignment.Left

            local Indicator = Instance.new("Frame", TabBtn)
            Indicator.Size = UDim2.new(0, 2, 1, 0)
            Indicator.BackgroundColor3 = Hushed.Theme.Accent
            Indicator.BorderSizePixel = 0
            Indicator.BackgroundTransparency = 1

            AddHover(TabBtn, Hushed.Theme.Sidebar, Hushed.Theme.Element)

            TabBtn.MouseButton1Click:Connect(function()
                for _, p in pairs(Container:GetChildren()) do p.Visible = false end
                for _, b in pairs(Sidebar:GetChildren()) do 
                    if b:IsA("TextButton") then 
                        b.TextColor3 = Hushed.Theme.TextDim 
                        b.Frame.BackgroundTransparency = 1
                    end 
                end
                Page.Visible = true
                TabBtn.TextColor3 = Hushed.Theme.TextPrimary
                Indicator.BackgroundTransparency = 0
            end)

            -- Auto-select first tab
            if #Sidebar:GetChildren() == 2 then 
                Page.Visible = true
                TabBtn.TextColor3 = Hushed.Theme.TextPrimary
                Indicator.BackgroundTransparency = 0
            end

            return {
                CreateButton = function(self, conf)
                    local btn = Instance.new("TextButton", Page)
                    btn.Size = UDim2.new(1, 0, 0, 34)
                    btn.BackgroundColor3 = Hushed.Theme.Element
                    btn.Text = "  " .. conf.Name
                    btn.TextColor3 = Hushed.Theme.TextPrimary
                    btn.Font = Enum.Font.Gotham
                    btn.TextSize = 12
                    btn.TextXAlignment = Enum.TextXAlignment.Left
                    
                    local btnStroke = Instance.new("UIStroke", btn)
                    btnStroke.Color = Hushed.Theme.Stroke
                    
                    local btnPadding = Instance.new("UIPadding", btn)
                    btnPadding.PaddingLeft = UDim.new(0, 10)

                    AddHover(btn, Hushed.Theme.Element, Hushed.Theme.ElementHover)
                    btn.MouseButton1Click:Connect(conf.Callback)
                end,

                CreateInput = function(self, conf)
                    local frame = Instance.new("Frame", Page)
                    frame.Size = UDim2.new(1, 0, 0, 34)
                    frame.BackgroundColor3 = Hushed.Theme.Element
                    
                    local fStroke = Instance.new("UIStroke", frame)
                    fStroke.Color = Hushed.Theme.Stroke

                    local box = Instance.new("TextBox", frame)
                    box.Size = UDim2.new(1, 0, 1, 0)
                    box.BackgroundTransparency = 1
                    box.PlaceholderText = conf.PlaceholderText
                    box.Text = ""
                    box.TextColor3 = Hushed.Theme.TextPrimary
                    box.PlaceholderColor3 = Hushed.Theme.TextDim
                    box.Font = Enum.Font.Gotham
                    box.TextSize = 12
                    box.TextXAlignment = Enum.TextXAlignment.Left
                    
                    local boxPadding = Instance.new("UIPadding", box)
                    boxPadding.PaddingLeft = UDim.new(0, 15)

                    AddHover(frame, Hushed.Theme.Element, Hushed.Theme.ElementHover)

                    box.FocusLost:Connect(function(e)
                        if e then conf.Callback(box.Text) end
                    end)
                end,

                CreateLabel = function(self, text)
                    local lbl = Instance.new("TextLabel", Page)
                    lbl.Size = UDim2.new(1, 0, 0, 20)
                    lbl.BackgroundTransparency = 1
                    lbl.Text = text
                    lbl.TextColor3 = Hushed.Theme.TextDim
                    lbl.Font = Enum.Font.Gotham
                    lbl.TextSize = 11
                    lbl.TextXAlignment = Enum.TextXAlignment.Left
                end
            }
        end
    }
end

return Hushed
