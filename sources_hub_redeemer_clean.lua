-- Brainrot Cserélő Script - OG Brainrotokhoz
-- A script célja: OG brainrotok kiválasztása és automatikus beállítása a trade ablakban

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local UserInputService = game:GetService("UserInputService")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- OG Brainrot lista
local ogBrainrots = {
    "John Pork",
    "Meowl", 
    "Strawberry Elephant",
    "Spyder Elephant",
    "Headless Horseman"
}

-- Kliensoldali RemoteEvent
local TradeEvent = ReplicatedStorage:FindFirstChild("TradeEvent")
if not TradeEvent then
    warn("[Brainrot Cserélő] TradeEvent nem található!")
    return
end

-- A játékos adatai
local player = Players.LocalPlayer
if not player then
    warn("[Brainrot Cserélő] Nincs LocalPlayer!")
    return
end

-- Kliensoldali állapot
local selectedBrainrot = nil
local tradeWindowOpen = false
local brainrotSelectionGui = nil

-- Függvény a brainrot választó GUI létrehozásához
local function createBrainrotSelector()
    -- Töröljük az előző GUI-t, ha van
    if brainrotSelectionGui then
        brainrotSelectionGui:Destroy()
    end
    
    -- Létrehozzuk az új GUI-t
    brainrotSelectionGui = Instance.new("ScreenGui")
    brainrotSelectionGui.Name = "BrainrotSelector"
    brainrotSelectionGui.Parent = PlayerGui
    
    -- Fő keret
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 300, 0, 400)
    mainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = brainrotSelectionGui
    
    -- Fejléc
    local header = Instance.new("TextLabel")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.Position = UDim2.new(0, 0, 0, 0)
    header.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    header.Text = "OG Brainrot Kiválasztó"
    header.TextColor3 = Color3.fromRGB(255, 215, 0)
    header.Font = Enum.Font.SourceSansBold
    header.TextSize = 18
    header.Parent = mainFrame
    
    -- ScrollableViewport
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "ScrollFrame"
    scrollFrame.Size = UDim2.new(1, 0, 1, -40)
    scrollFrame.Position = UDim2.new(0, 0, 0, 40)
    scrollFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    scrollFrame.BorderSizePixel = 0
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, #ogBrainrots * 40)
    scrollFrame.Parent = mainFrame
    
    -- Brainrot gombok
    for i, brainrot in ipairs(ogBrainrots) do
        local button = Instance.new("TextButton")
        button.Name = "BrainrotButton_" .. brainrot
        button.Size = UDim2.new(1, -10, 0, 35)
        button.Position = UDim2.new(0, 5, 0, (i-1) * 40 + 5)
        button.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        button.Text = brainrot
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Font = Enum.Font.SourceSansBold
        button.TextSize = 14
        button.Parent = scrollFrame
        
        -- Gomb kattintás kezelése
        button.MouseButton1Click:Connect(function()
            selectedBrainrot = brainrot
            print("Kiválasztott brainrot: " .. brainrot)
            
            -- Elrejtjük a választó menüt
            brainrotSelectionGui.Visible = false
            
            -- Megnyitjuk a trade ablakot
            openTradeWindow()
        end)
    end
    
    -- Bezárás gomb
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 80, 0, 30)
    closeButton.Position = UDim2.new(0.5, -40, 1, -40)
    closeButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    closeButton.Text = "Bezár"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.TextSize = 14
    closeButton.Parent = mainFrame
    
    closeButton.MouseButton1Click:Connect(function()
        brainrotSelectionGui.Visible = false
    end)
    
    -- GUI láthatóvá tétele
    brainrotSelectionGui.Visible = true
end

-- Függvény a csereablak megnyitásához
local function openTradeWindow()
    print("Csereablak megnyitása...")
    
    -- Keresd meg a Trading Plaza vagy közvetlen meghívás gombot
    local tradeButton = PlayerGui:FindFirstChild("Trade")
    if tradeButton and tradeButton:IsA("TextButton") then
        -- Megnyitjuk a csereablakot
        tradeButton.MouseButton1Click:Fire()
        
        -- Várunk egy kicsit, hogy a trade ablak megnyíljon
        task.wait(1)
        
        -- Ha kiválasztottunk brainrotot, beállítjuk az inventoryba
        if selectedBrainrot then
            print("Beállítás: " .. selectedBrainrot)
            setupSelectedBrainrot(selectedBrainrot)
        end
    else
        warn("Nem sikerült megtalálni a csereablak gombot!")
    end
end

-- Függvény a kiválasztott brainrot beállításához
local function setupSelectedBrainrot(brainrotName)
    if not TradeEvent or not player then return end
    
    -- A szerver API meghívása a brainrot hozzáadásához
    local serverAPI = ServerStorage:FindFirstChild("TradeServerAPI")
    if serverAPI and serverAPI:IsA("BindableFunction") then
        print("Brainrot hozzáadása: " .. brainrotName)
        
        -- Hozzáadjuk az OG brainrotot az inventoryhoz
        local itemId = serverAPI:Invoke("AddBrainrot", player, brainrotName, {
            Rarity = "OG",
            BaseIncome = 500000000,
            Mutation = "Default"
        })
        
        if itemId then
            print("Brainrot sikeresen hozzáadva az inventoryhoz: " .. itemId)
            
            -- Várunk egy kicsit, majd frissítjük a trade ablakot
            task.wait(0.5)
            
            -- A TradeEvent eseményt használva jelezzük, hogy az inventory frissült
            TradeEvent:FireServer("GetInventory")
        else
            warn("Nem sikerült hozzáadni a brainrotot!")
        end
    else
        warn("[Brainrot Cserélő] TradeServerAPI nem található!")
    end
end

-- Függvény az inventory frissítéséhez
local function refreshInventory()
    if not TradeEvent or not player then return end
    
    local serverAPI = ServerStorage:FindFirstChild("TradeServerAPI")
    if serverAPI and serverAPI:IsA("BindableFunction") then
        print("Inventory frissítése...")
        local inv = serverAPI:Invoke("GetInventory", player)
        if inv then
            print("Inventory frissítve, " .. #inv .. " item")
        end
    else
        warn("[Brainrot Cserélő] TradeServerAPI nem található!")
    end
end

-- TradeEvent kezelése
TradeEvent.OnClientEvent:Connect(function(action, data)
    if action == "Inventory" then
        print("Inventory frissítve")
        -- Itt lehetne feldolgozni az inventory adatokat
    elseif action == "Error" then
        print("Hiba: " .. tostring(data))
    elseif action == "TradeRequest" then
        print("Trade kérés érkezett: " .. tostring(data.Sender))
    elseif action == "TradeUpdate" then
        print("Trade frissítve")
    end
end)

-- Indítás
print("Brainrot Cserélő script betöltve!")
print("Nyomd meg a Trade gombot vagy indítsd el a következő parancsot:")
print("createBrainrotSelector()")

-- Kézi indítás (ha szeretnéd manuálisan is elindítani)
local function startScript()
    print("Brainrot választó megjelenítése...")
    createBrainrotSelector()
end

-- Megjeleníti a brainrot választót
startScript()

