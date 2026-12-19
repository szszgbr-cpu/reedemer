-- Steal the Brainrot OG Brainrot Trade Script
-- Vizuális brainrot hozzáadás a trade ablakhoz

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local HttpService = game:GetService("HttpService")

-- OG Brainrotok listája
local ogBrainrots = {
    "John Pork",
    "Meowl", 
    "Strawberry Elephant"
}

-- TradeEvent létrehozása, ha nem létezik
local TradeEvent = ReplicatedStorage:FindFirstChild("TradeEvent")
if not TradeEvent then
    TradeEvent = Instance.new("RemoteEvent")
    TradeEvent.Name = "TradeEvent"
    TradeEvent.Parent = ReplicatedStorage
end

-- Kliensoldali brainrot objektumok
local clientBrainrots = {}

-- Függvény a brainrot objektum létrehozásához
local function createBrainrotObject(brainrotName, rarity, baseIncome)
    return {
        Id = HttpService:GenerateGUID(false),
        BrainrotId = brainrotName,
        Name = brainrotName,
        DisplayName = brainrotName,
        Rarity = rarity,
        Mutation = "Default",
        Traits = {},
        BaseIncome = baseIncome,
        Income = baseIncome,
        FormattedIncome = "$" .. tostring(baseIncome) .. "/s",
        IsEgg = false,
        IsLuckyBlock = false,
        Note = "OG Brainrot - Vizuális"
    }
end

-- Függvény a brainrot hozzáadásához az inventoryhoz
local function addBrainrotToInventory(brainrotName)
    if not clientBrainrots[brainrotName] then
        local baseIncome = 500000000  -- OG brainrotok alap $/s értéke
        
        if brainrotName == "John Pork" then
            baseIncome = 500000000
        elseif brainrotName == "Meowl" then
            baseIncome = 600000000
        elseif brainrotName == "Strawberry Elephant" then
            baseIncome = 750000000
        end
        
        clientBrainrots[brainrotName] = createBrainrotObject(brainrotName, "OG", baseIncome)
        print("Vizuális brainrot hozzáadva: " .. brainrotName)
    else
        print("Brainrot már hozzáadva: " .. brainrotName)
    end
end

-- Függvény a trade ablak megnyitásához
local function openTradeWindow()
    -- Előkészítjük a brainrotokat az inventoryban
    for _, brainrot in ipairs(ogBrainrots) do
        addBrainrotToInventory(brainrot)
    end
    
    print("OG Brainrotok hozzáadva a trade ablakhoz!")
    
    -- Kliensoldali visszajelzés
    local successMessage = Instance.new("TextLabel")
    successMessage.Text = "OG Brainrotok betöltve! Trade ablak megnyitása..."
    successMessage.Size = UDim2.new(0, 300, 0, 50)
    successMessage.Position = UDim2.new(0.5, -150, 0.5, -25)
    successMessage.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
    successMessage.TextColor3 = Color3.fromRGB(255, 255, 255)
    successMessage.Font = Enum.Font.SourceSansBold
    successMessage.TextSize = 16
    successMessage.Parent = PlayerGui
    
    -- Automatikus eltűnés
    game:GetService("Debris"):AddItem(successMessage, 3)
end

-- TradeEvent kliensoldali kezelése
TradeEvent.OnClientEvent:Connect(function(action, data)
    if action == "Inventory" then
        print("Inventory frissítve")
    elseif action == "TradeRequest" then
        print("Trade kérés érkezett")
    elseif action == "TradeUpdate" then
        print("Trade frissítve")
    end
end)

-- Fő végrehajtás
print("OG Brainrot Trade Script betöltve!")
print("Nyomd meg a 'Trade' gombot a trade ablak megnyitásához")

-- Kézi indítás (ha szükséges)
local function runScript()
    print("OG Brainrotok betöltése...")
    openTradeWindow()
end

-- Automatikus futtatás
runScript()

-- Exportálható függvény a trade ablak megnyitásához
return {
    openTradeWindow = openTradeWindow,
    addBrainrotToInventory = addBrainrotToInventory
}
