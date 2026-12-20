
-- LocalScript! Helye: StarterPlayer > StarterPlayerScripts (vagy StarterGui)
-- Server Script-ként vagy Workspace/ServerScriptService-ben NEM fut.
 
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
 
if not RunService:IsClient() then
    warn("[OGBrainrot] Ez a kód LocalScript-ként fut csak! Tedd StarterPlayerScripts-be.")
    return
end
 
local localPlayer = Players.LocalPlayer
local PlayerGui = localPlayer:WaitForChild("PlayerGui")
 
print("[OGBrainrot] Betöltés indul...")
 
-- OG Brainrot lista
local ogBrainrots = {
    "John Pork",
    "Meowl",
    "Strawberry Elephant"
}
 
-- Régi példányok takarítása újrafuttatás esetén
for _, guiName in ipairs({"OGBrainrotLauncher", "OGBrainrotSelector", "OGBrainrotTrade"}) do
    local existing = PlayerGui:FindFirstChild(guiName)
    if existing then
        existing:Destroy()
    end
end
 
-- ScreenGui létrehozó segédfüggvény: mindig a többi GUI FELETT jelenjen meg
local function newScreenGui(name, displayOrder)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = displayOrder
    gui.Parent = PlayerGui
    return gui
end
 
-- Kliensoldali állapotváltozók
local selectedBrainrot = nil
local tradeActive = false
local brainrotSelectorGui = nil
local tradeGui = nil
local myOfferContent = nil
local partnerOfferContent = nil
local myOfferItems = {}
local partnerOfferItems = {}
 
local openTradeWindow
local renderOffer
 
-- Kínálat újrarajzolása (kattintással törölhető elemekkel)
renderOffer = function(container, itemList)
    if not container then return end
 
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
 
    for index, brainrotName in ipairs(itemList) do
        local card = Instance.new("TextButton")
        card.Size = UDim2.new(1, 0, 0, 45)
        card.BackgroundColor3 = Color3.fromRGB(100, 150, 200)
        card.TextColor3 = Color3.new(1, 1, 1)
        card.Font = Enum.Font.GothamBold
        card.TextSize = 14
        card.Text = brainrotName
        card.LayoutOrder = index
        card.Parent = container
 
        card.MouseButton1Click:Connect(function()
            table.remove(itemList, index)
            renderOffer(container, itemList)
        end)
    end
end
 
-- Trade GUI létrehozása
local function createTradeGui()
    if tradeGui then
        tradeGui:Destroy()
    end
 
    tradeGui = newScreenGui("OGBrainrotTrade", 101)
    tradeGui.Enabled = false
 
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.Size = UDim2.new(0, 620, 0, 360)
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(32, 34, 42)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = tradeGui
 
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, 0, 0, 40)
    titleLabel.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
    titleLabel.BorderSizePixel = 0
    titleLabel.TextColor3 = Color3.new(1, 1, 1)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 18
    titleLabel.Text = "OG Brainrot Trade"
    titleLabel.Parent = mainFrame
 
    local function createPanel(name, titleText, xPos, width)
        local container = Instance.new("Frame")
        container.Name = name
        container.Size = UDim2.new(0, width, 0, 240)
        container.Position = UDim2.new(0, xPos, 0, 50)
        container.BackgroundColor3 = Color3.fromRGB(44, 47, 58)
        container.BorderSizePixel = 0
        container.Parent = mainFrame
 
        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, 0, 0, 30)
        header.BackgroundTransparency = 1
        header.TextColor3 = Color3.fromRGB(220, 220, 220)
        header.Font = Enum.Font.GothamBold
        header.TextSize = 14
        header.Text = titleText
        header.Parent = container
 
        local content = Instance.new("ScrollingFrame")
        content.Name = "Content"
        content.Size = UDim2.new(1, -16, 1, -38)
        content.Position = UDim2.new(0, 8, 0, 34)
        content.BackgroundTransparency = 1
        content.BorderSizePixel = 0
        content.ScrollBarThickness = 4
        content.CanvasSize = UDim2.new(0, 0, 0, 0)
        content.AutomaticCanvasSize = Enum.AutomaticSize.Y
        content.Parent = container
 
        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = content
 
        return content
    end
 
    local menuContent = createPanel("ItemMenu", "Menü", 15, 180)
    myOfferContent = createPanel("MyOffer", "Te ajánlatod", 210, 190)
    partnerOfferContent = createPanel("PartnerOffer", "Partner ajánlata", 415, 190)
 
    for i, brainrot in ipairs(ogBrainrots) do
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 0, 45)
        button.BackgroundColor3 = Color3.fromRGB(100, 150, 200)
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 14
        button.Text = "+ " .. brainrot
        button.LayoutOrder = i
        button.Parent = menuContent
 
        button.MouseButton1Click:Connect(function()
            table.insert(myOfferItems, brainrot)
            renderOffer(myOfferContent, myOfferItems)
        end)
    end
 
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 180, 0, 40)
    closeBtn.Position = UDim2.new(0.5, -90, 1, -52)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.Text = "Trade lezárása"
    closeBtn.Parent = mainFrame
 
    closeBtn.MouseButton1Click:Connect(function()
        tradeGui.Enabled = false
        tradeActive = false
    end)
end
 
-- Trade ablak megnyitása
openTradeWindow = function(initialBrainrot)
    if not tradeGui or not tradeGui.Parent then
        createTradeGui()
    end
 
    if initialBrainrot then
        table.insert(myOfferItems, initialBrainrot)
        renderOffer(myOfferContent, myOfferItems)
    end
 
    tradeGui.Enabled = true
    tradeActive = true
end
 
-- Brainrot választó GUI
local function createBrainrotSelector()
    if brainrotSelectorGui and brainrotSelectorGui.Parent then
        brainrotSelectorGui.Enabled = true
        return
    end
 
    brainrotSelectorGui = newScreenGui("OGBrainrotSelector", 102)
 
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.Size = UDim2.new(0, 300, 0, 360)
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = brainrotSelectorGui
 
    local header = Instance.new("TextLabel")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    header.BorderSizePixel = 0
    header.Text = "OG Brainrot Kiválasztó"
    header.TextColor3 = Color3.fromRGB(255, 215, 0)
    header.Font = Enum.Font.SourceSansBold
    header.TextSize = 18
    header.Parent = mainFrame
 
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "ScrollFrame"
    scrollFrame.Size = UDim2.new(1, 0, 1, -90)
    scrollFrame.Position = UDim2.new(0, 0, 0, 40)
    scrollFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 4
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.Parent = mainFrame
 
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = scrollFrame
 
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scrollFrame
 
    for i, brainrot in ipairs(ogBrainrots) do
        local button = Instance.new("TextButton")
        button.Name = "BrainrotButton_" .. brainrot
        button.Size = UDim2.new(1, 0, 0, 35)
        button.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        button.Text = brainrot
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Font = Enum.Font.SourceSansBold
        button.TextSize = 15
        button.LayoutOrder = i
        button.Parent = scrollFrame
 
        button.MouseButton1Click:Connect(function()
            selectedBrainrot = brainrot
            brainrotSelectorGui.Enabled = false
            openTradeWindow(brainrot)
        end)
    end
 
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 100, 0, 32)
    closeButton.Position = UDim2.new(0.5, -50, 1, -42)
    closeButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    closeButton.Text = "Bezár"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.TextSize = 14
    closeButton.Parent = mainFrame
 
    closeButton.MouseButton1Click:Connect(function()
        brainrotSelectorGui.Enabled = false
    end)
end
 
-- Indító gombok
local launcherGui = newScreenGui("OGBrainrotLauncher", 100)
 
local startButton = Instance.new("TextButton")
startButton.Size = UDim2.new(0, 160, 0, 45)
startButton.Position = UDim2.new(0, 20, 0.5, -25)
startButton.BackgroundColor3 = Color3.fromRGB(45, 160, 85)
startButton.TextColor3 = Color3.new(1, 1, 1)
startButton.Font = Enum.Font.GothamBold
startButton.TextSize = 16
startButton.Text = "Trade indítása"
startButton.Parent = launcherGui
 
startButton.MouseButton1Click:Connect(function()
    createBrainrotSelector()
end)
 
local testButton = Instance.new("TextButton")
testButton.Size = UDim2.new(0, 160, 0, 45)
testButton.Position = UDim2.new(0, 20, 0.5, 30)
testButton.BackgroundColor3 = Color3.fromRGB(75, 100, 200)
testButton.TextColor3 = Color3.new(1, 1, 1)
testButton.Font = Enum.Font.GothamBold
testButton.TextSize = 16
testButton.Text = "Teszt brainrot"
testButton.Parent = launcherGui
 
testButton.MouseButton1Click:Connect(function()
    if selectedBrainrot then
        openTradeWindow(selectedBrainrot)
    else
        warn("Előbb válassz egy brainrotot a 'Trade indítása' menüben!")
    end
end)
 
print("[OGBrainrot] Trade Script (vizuális) sikeresen betöltve!")
 