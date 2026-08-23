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
        
        local Events = ReplicatedStorage:WaitForChild("Events")
        local AdminEvent = Events:WaitForChild("AdminEvent")
        
        AdminEvent:FireServer("ClearCardPool", selectedCardModule)
        task.wait(0.1)
        AdminEvent:FireServer("AddCardToVote", selectedCardModule)
        task.wait(0.1)
        AdminEvent:FireServer("TriggerCardVoteNow")
    end
})

MainTab:Divider()

local stupidbomb = false

local M_SmokeBombToggle = MainTab:Toggle({
    Title = "Twisteds Fear Me",
    Desc = "If a twisted spots you, you'll automatically use a smoke bomb",
    Type = "Toggle",
    Value = false,
    Callback = function(state) 
        stupidbomb = state
        
        if state then
            task.spawn(function()
                while stupidbomb do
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
                            local sluts = {"Slot1", "Slot2", "Slot3", "Slot4"}
                            local bombslut = nil
                            
                            for _, slotName in ipairs(sluts) do
                                local slot = inventory:FindFirstChild(slotName)
                                if slot and slot.Value == "SmokeBomb" then
                                    bombslut = slot
                                    break
                                end
                            end
                            
                            if bombslut then
                                local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
                                if eventsFolder then
                                    local itemEvent = eventsFolder:FindFirstChild("ItemEvent")
                                    if itemEvent then
                                        itemEvent:InvokeServer(char, bombslut)
                                    end
                                end
                            else
                                local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
                                if eventsFolder then
                                    local adminEvent = eventsFolder:FindFirstChild("AdminEvent")
                                    if adminEvent then
                                        adminEvent:FireServer("Item", "SmokeBomb")
                                        task.wait(0.15)
                                        
                                        for _, slotName in ipairs(sluts) do
                                            local slot = inventory:FindFirstChild(slotName)
                                            if slot and slot.Value == "SmokeBomb" then
                                                local itemEvent = eventsFolder:FindFirstChild("ItemEvent")
                                                if itemEvent then
                                                    itemEvent:InvokeServer(char, slot)
                                                end
                                                break
                                            end
                                        end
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

local stupidcandyspewer = false

local M_CandyToggle = MainTab:Toggle({
    Title = "CANDY!! CANDY FOR ALL!",
    Desc = "Infinitely hits you as Yatta, spewing Candy everywhere",
    Type = "Toggle",
    Value = false,
    Callback = function(state) 
        
        if not state then
            stupidcandyspewer = false
            return
        end
        
        local Players = game:GetService("Players")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
        M_CandyToggle.Value = false
            return
        end
        
        local char = localPlayer.Character or localPlayer.CharacterAdded:Wait()
        local infiniteHealth = char:GetAttribute("InfiniteHealth")
        
        if not infiniteHealth or infiniteHealth == false then
            local AdminEvent = ReplicatedStorage.Events.AdminEvent
            AdminEvent:FireServer("InfiniteHealth", localPlayer.Name)
        end
        
        stupidcandyspewer = true
        task.spawn(function()
            local AdminEvent = ReplicatedStorage.Events.AdminEvent
            while stupidcandyspewer do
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
