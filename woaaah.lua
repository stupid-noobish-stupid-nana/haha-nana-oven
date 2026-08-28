local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local Window = WindUI:CreateWindow({
    Title = "Stupid Admin Panel For Deluxe Extra Stuff",
    Icon = "door-open",
    Folder = "StupidAdminDeluxe",
    
    Size = UDim2.fromOffset(580, 460),
    MinSize = Vector2.new(560, 350),
    MaxSize = Vector2.new(850, 560),
    ToggleKey = Enum.KeyCode.LeftControl,
    Transparent = true,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 200,
    HideSearchBar = false,
    ScrollBarEnabled = true,
    User = {
        Enabled = true,
        Anonymous = false,
        Callback = function()
        end,
    },
})
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("AdminEvent")
local TextEvent = game:GetService("ReplicatedStorage").Events.TextEvent
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local SettingsTab = Window:Tab({
    Title = "Settings",
    Icon = "cog",
    Locked = false,
})

Window:Divider()

SettingsTab:Toggle({
    Title = "Window Transparency",
    Desc = "Toggles on or off if you want Window Transparency",
    Type = "Toggle",
    Value = true,
    Callback = function(state)
        Window:ToggleTransparency(state)
    end,
})

SettingsTab:Divider()

local S_RandomParagraph_1 = SettingsTab:Paragraph({
    Title = "Stupid People Fact",
    Desc = "It was confirmed in 2025, that only stupid people are stupid. Smart people are smart. This knowledge came from confirmed sources, and is not fake news.",
})

SettingsTab:Divider()

local WindowKeybind = SettingsTab:Keybind({
    Title = "Keybind",
    Desc = "Keybind to open ui",
    Value = Window.ToggleKey,
    Callback = function(v)
        Window:SetToggleKey(Enum.KeyCode[v])
    end
})
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local MainTab = Window:Tab({
    Title = "Main",
    Icon = "play",
    Locked = false,
})

local M_InfiniteTapes = MainTab:Button({
    Title = "Infinite Tapes",
    Desc = "Gives you infinite tapes",
    Locked = false,
    Callback = function()
        AdminEvent:FireServer("GiveTapes", math.huge)
    end
})

MainTab:Divider()

local M_CardWarning = MainTab:Paragraph({
    Title = "Card Voting Warning",
    Desc = "You will have to click the button twice for it to actually pop up, why? I have no idea.",
})

local CardModules = ReplicatedStorage:WaitForChild("CardModules")

local cardMapping = {}
local cardNames = {}

local function isInArchive(obj)
    local parent = obj.Parent
    while parent do
        if parent.Name == "Archive" then
            return true
        end
        parent = parent.Parent
    end
    return false
end

for _, obj in ipairs(CardModules:GetDescendants()) do
    if obj:IsA("ModuleScript") and not isInArchive(obj) then
        local moduleName = obj.Name
        local displayName = moduleName
        
        local success, result = pcall(function()
            return require(obj)
        end)
        
        if success and result then
            if result.Name and type(result.Name) == "string" then
                displayName = result.Name
            elseif result.CardName and type(result.CardName) == "string" then
                displayName = result.CardName
            elseif result.DisplayName and type(result.DisplayName) == "string" then
                displayName = result.DisplayName
            end
        else
            if decompile then
                local success2, source = pcall(function()
                    return decompile(obj)
                end)
                if success2 and source then
                    local found = source:match('%.Name%s*=%s*"([^"]+)"') or 
                                  source:match('Name%s*=%s*"([^"]+)"') or
                                  source:match("t%.Name%s*=%s*'([^']+)'") or
                                  source:match("Name%s*=%s*'([^']+)'")
                    if found then
                        displayName = found
                    end
                end
            else
                local success3, source = pcall(function()
                    return obj.Source
                end)
                if success3 and source and source ~= "" then
                    local found = source:match('%.Name%s*=%s*"([^"]+)"') or 
                                  source:match('Name%s*=%s*"([^"]+)"')
                    if found then
                        displayName = found
                    end
                end
            end
        end
        
        cardMapping[displayName] = moduleName
        table.insert(cardNames, displayName)
    end
end

table.sort(cardNames)

local selectedCardModule = cardNames[1] and cardMapping[cardNames[1]] or nil

local M_CardDropdown = MainTab:Dropdown({
    Title = "Card Dropdown",
    Desc = "Shows you a list of cards you can select to activate",
    Values = cardNames,
    Value = { cardNames[1] or "None" },
    Multi = false,
    AllowNone = true,
    Callback = function(option) 
        selectedCardModule = cardMapping[option]
    end
})

local M_CardButton = MainTab:Button({
    Title = "Activate Card",
    Desc = "Activates card voting and makes it so you can select that card",
    Locked = false,
    Callback = function()
        if not selectedCardModule then
            warn("noob you're supposed to select a card from the dropdown!!")
            return
        end
        
        print("firing events for teh card:", selectedCardModule)
        
        AdminEvent:FireServer("ClearCardPool", selectedCardModule)
        task.wait(0.1)
        AdminEvent:FireServer("AddCardToVote", selectedCardModule)
        task.wait(0.1)
        AdminEvent:FireServer("TriggerCardVoteNow")
    end
})

MainTab:Divider()

local smokeBombRunning = false

local M_SmokeBombToggle = MainTab:Toggle({
    Title = "Twisteds Fear Me",
    Desc = "If a twisted spots you, you'll automatically use a smoke bomb",
    Type = "Toggle",
    Value = false,
    Callback = function(state) 
        smokeBombRunning = state
        
        if state then
            task.spawn(function()
                while smokeBombRunning do
                    local player = Players.LocalPlayer
                    local char = player.Character
                    
                    if not char then
                        task.wait(0.1)
                        continue
                    end
                    
                    local chaseCount = player:GetAttribute("ChaseCount")
                    
                    if chaseCount and chaseCount > 0 then
                        local inventory = char:FindFirstChild("Inventory")
                        
                        if inventory then
                            local slots = {"Slot1", "Slot2", "Slot3", "Slot4"}
                            local smokeBombSlot = nil
                            
                            for _, slotName in ipairs(slots) do
                                local slot = inventory:FindFirstChild(slotName)
                                if slot and slot.Value == "SmokeBomb" then
                                    smokeBombSlot = slot
                                    break
                                end
                            end
                            
                            if smokeBombSlot then
                                local itemEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("ItemEvent")
                                itemEvent:InvokeServer(char, smokeBombSlot)
                            else
                                AdminEvent:FireServer("Item", "SmokeBomb")
                                task.wait(0.15)
                                
                                for _, slotName in ipairs(slots) do
                                    local slot = inventory:FindFirstChild(slotName)
                                    if slot and slot.Value == "SmokeBomb" then
                                        local itemEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("ItemEvent")
                                        itemEvent:InvokeServer(char, slot)
                                        break
                                    end
                                end
                            end
                        end
                    end
                    
                    task.wait(0.1)
                end
            end)
        end
    end
})

MainTab:Divider()

local M_YattaWarning = MainTab:Paragraph({
    Title = "Danger Zone",
    Desc = "The feature below CAN lag servers! Be cautious when using, does not work when elevator is closed.",
})

local CandyLoopRunning = false

local M_CandyToggle = MainTab:Toggle({
    Title = "CANDY!! CANDY FOR ALL!",
    Desc = "Infinitely hits you as Yatta, spewing Candy everywhere",
    Type = "Toggle",
    Value = false,
    Callback = function(state) 
        
        if not state then
            CandyLoopRunning = false
            return
        end
        
        local localPlayer = Players.LocalPlayer
        
        local inGamePlayer = workspace.InGamePlayers:FindFirstChild(localPlayer.Name)
        if not inGamePlayer then
            WindUI:Notify({
                Title = "Couldn't run!",
                Content = "You're not playing as Yatta!",
                Duration = 4.5,
                Icon = "rbxassetid://134494635687464",
            })
            return
        end
        
        if inGamePlayer:GetAttribute("ToonName") ~= "Yatta" then
            WindUI:Notify({
                Title = "Couldn't run!",
                Content = "You're not playing as Yatta!",
                Duration = 4.5,
                Icon = "rbxassetid://134494635687464",
            })
            return
        end
        
        local char = localPlayer.Character or localPlayer.CharacterAdded:Wait()
        local infiniteHealth = char:GetAttribute("InfiniteHealth")
        
        if not infiniteHealth or infiniteHealth == false then
            AdminEvent:FireServer("InfiniteHealth", localPlayer.Name)
        end
        
        CandyLoopRunning = true
        task.spawn(function()
            while CandyLoopRunning do
                AdminEvent:FireServer("TriggerDamage")
                task.wait(0.02)
            end
        end)
    end
})
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local PlayerTab = Window:Tab({
    Title = "Player",
    Icon = "users-round",
    Locked = false,
})

local Players = game:GetService("Players")
local selectedPlayer = nil

local function getPlayerNames()
    local names = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        table.insert(names, plr.Name)
    end
    return names
end

local P_PlayerDropdown = PlayerTab:Dropdown({
    Title = "Player Dropdown",
    Desc = "Shows you a list of players you can use features on",
    Values = getPlayerNames(),
    Value = nil,
    Multi = false,
    AllowNone = true,
    Callback = function(option) 
        selectedPlayer = option
    end
})

Players.PlayerAdded:Connect(function()
    P_PlayerDropdown:Refresh(getPlayerNames())
end)

Players.PlayerRemoving:Connect(function()
    P_PlayerDropdown:Refresh(getPlayerNames())
end)

local P_InfiniteStaminaButton = PlayerTab:Button({
    Title = "Infinite Stamina",
    Desc = "Gives infinite stamina to target",
    Locked = false,
    Callback = function()
        if selectedPlayer then
            AdminEvent:FireServer("InfiniteStamina", selectedPlayer)
        end
    end
})

local P_InfiniteHealth = PlayerTab:Button({
    Title = "Infinite Health",
    Desc = "Gives infinite health to target",
    Locked = false,
    Callback = function()
        if selectedPlayer then
            AdminEvent:FireServer("InfiniteHealth", selectedPlayer)
        end
    end
})

local P_Respawn = PlayerTab:Button({
    Title = "Respawn",
    Desc = "Respawns the targeted player",
    Locked = false,
    Callback = function()
        if selectedPlayer then
            AdminEvent:FireServer("Respawn", selectedPlayer)
        end
    end
})
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local TwistedTab = Window:Tab({
    Title = "Twisted",
    Icon = "heart-crack",
    Locked = false,
})

local T_RandomInfo = TwistedTab:Paragraph({
    Title = "Info",
    Desc = "Most of these are just preset twisted spawns to try out.",
})

TwistedTab:Divider()

local T_ChristmasDisaster = TwistedTab:Button({
    Title = "Christmas Disaster",
    Desc = "Queues spawns for all Christmas twisteds and selects a Christmas map",
    Locked = false,
    Callback = function()
        AdminEvent:FireServer("QueueSpawn", "BobetteMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "GingerMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "CoalMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "RudieMonster", "guaranteed")
        AdminEvent:FireServer("NextFloor", "ChristmasMap")
        task.wait(0.15)
        firesignal(TextEvent.OnClientEvent, "Queued: The Christmas Disaster")
    end
})

local T_MainHorrors = TwistedTab:Button({
    Title = "Main Horrors",
    Desc = "Queues spawns for all Main twisteds",
    Locked = false,
    Callback = function()
        AdminEvent:FireServer("QueueSpawn", "AstroMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "BassieMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "BobetteMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "GourdyMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "PebbleMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "ShellyMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "SproutMonster", "guaranteed")
        AdminEvent:FireServer("QueueSpawn", "VeeMonster", "guaranteed")
        task.wait(0.15)
        firesignal(TextEvent.OnClientEvent, "Queued: Main Horrors")
    end
})


-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
local MiscTab = Window:Tab({
    Title = "Misc",
    Icon = "puzzle",
    Locked = false,
})

local ItemsFolder = game:GetService("ReplicatedStorage"):WaitForChild("Items")
local LocalPlayer = game:GetService("Players").LocalPlayer

local function formatName(name)
    local formatted = name:gsub("(%l)(%u)", "%1 %2")
    return formatted
end

local itemMapping = {}
local itemNames = {}

for _, item in ipairs(ItemsFolder:GetChildren()) do
    if item:IsA("Model") and item.Name ~= "Tape" and item.Name ~= "Ornament" then
        local displayName = formatName(item.Name)
        itemMapping[displayName] = item.Name
        table.insert(itemNames, displayName)
    end
end

table.sort(itemNames)

local selectedItem = itemNames[1] and itemMapping[itemNames[1]] or nil

local MSC_ItemDropdown = MiscTab:Dropdown({
    Title = "Item Dropdown",
    Desc = "Lists all items in game",
    Values = itemNames,
    Value = { itemNames[1] or "None" },
    Multi = false,
    AllowNone = true,
    Callback = function(option) 
        selectedItem = itemMapping[option]
    end
})

local autoGiveRunning = false
local pendingGive = false

local MSC_AutoGiveItem = MiscTab:Toggle({
    Title = "Automatically get Item",
    Desc = "Gives you the selected item anytime slot 1 is empty",
    Type = "Toggle",
    Value = false,
    Callback = function(state) 
        autoGiveRunning = state
        
        if state then
            task.spawn(function()
                while autoGiveRunning do
                    local char = LocalPlayer.Character
                    local inventory = char and char:FindFirstChild("Inventory")
                    local slot = inventory and inventory:FindFirstChild("Slot1")
                    local value = slot and slot.Value
                    local isEmpty = not value or value == "" or value == "None"
                    
                    if isEmpty and selectedItem and not pendingGive then
                        pendingGive = true
                        AdminEvent:FireServer("Item", selectedItem)
                        
                        task.spawn(function()
                            task.wait(0.15)
                            pendingGive = false
                        end)
                    end
                    
                    task.wait(0.05)
                end
            end)
        end
    end
})

MiscTab:Divider()

local MSC_NoCooldownInfo = MiscTab:Paragraph({
    Title = "Tiny Warning",
    Desc = "No cooldown does not stay when you become a new toon, you will need to hit the button again when respawning / becoming another toon.",
})

local MSC_NoCooldown = MiscTab:Button({
    Title = "No Ability Cooldown",
    Desc = "Stops ability cooldowns",
    Locked = false,
    Callback = function() 
        AdminEvent:FireServer("ResetCooldown")
    end
})
