--// WindUI

local WindUI = loadstring(game:HttpGet(

    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"

))()

--// Services

local Services = setmetatable({}, {

    __index = function(Self, Service)

        return cloneref(game:GetService(Service))

    end

})

local Players = Services.Players

local LocalPlayer = Players.LocalPlayer

--// Chess modules

local App = require(game.ReplicatedStorage.ChessClient.App)

local mastermindbotplayer = require(game.ReplicatedStorage.Chess.VortexBot)

local BoardHelper = require(game.ReplicatedStorage.Chess.Engine)

--// Settings

local Enabled = true

local ShowArrow = true

local Lasttimeplayed = -1

local CurrentMove = "Waiting..."

local CurrentStatus = "Join a Game"

--// Window

local Window = WindUI:CreateWindow({

    Title = "QuickX Hub",

    Icon = "chess",

    Author = "Move Assist",

    Folder = "ChessMoveAssist",

    Theme = "Dark",

    Size = UDim2.fromOffset(520, 400),

    MinSize = Vector2.new(400, 300),

    ToggleKey = Enum.KeyCode.RightShift,

    Resizable = true

})

local MainTab = Window:Tab({

    Title = "Move Assist",

    Icon = "chess"

})

local SettingsTab = Window:Tab({

    Title = "Settings",

    Icon = "settings"

})

--// Status

MainTab:Section({

    Title = "Game Status"

})

local StatusParagraph = MainTab:Paragraph({

    Title = "Status",

    Desc = "Join a Game"

})

local MoveParagraph = MainTab:Paragraph({

    Title = "Best Move",

    Desc = "Waiting..."

})

--// Controls

MainTab:Section({

    Title = "Controls"

})

MainTab:Toggle({

    Title = "Enable Move Assist",

    Desc = "Enable or disable move calculation",

    Value = true,

    Callback = function(value)

        Enabled = value

        if not value then

            pcall(function()

                App.board:setArrow("best", nil)

            end)

            CurrentStatus = "Disabled"

        end

    end

})

MainTab:Toggle({

    Title = "Show Best Move Arrow",

    Desc = "Display the recommended move on the board",

    Value = true,

    Callback = function(value)

        ShowArrow = value

        if not value then

            pcall(function()

                App.board:setArrow("best", nil)

            end)

        end

    end

})

MainTab:Button({

    Title = "Clear Arrow",

    Icon = "eraser",

    Callback = function()

        pcall(function()

            App.board:setArrow("best", nil)

        end)

    end

})

MainTab:Button({

    Title = "Reset Move Detection",

    Icon = "refresh-cw",

    Callback = function()

        Lasttimeplayed = -1

        CurrentMove = "Waiting..."

        pcall(function()

            App.board:setArrow("best", nil)

        end)

    end

})

--// Settings

SettingsTab:Section({

    Title = "Information"

})

SettingsTab:Paragraph({

    Title = "Chess Move Assist",

    Desc = "Displays the recommended chess move using the Chess Engine."

})

SettingsTab:Paragraph({

    Title = "Hotkey",

    Desc = "RightShift - Toggle WindUI"

})

--// Main logic

local function clearArrow()

    pcall(function()

        App.board:setArrow("best", nil)

    end)

end

task.spawn(function()

    while task.wait(0.25) do

        if not Enabled then

            continue

        end

        local session = App.session

        if not session

            or session.kind ~= "online"

            or session.over then

            CurrentStatus = "Join a Game"

            CurrentMove = "None"

            Lasttimeplayed = -1

            clearArrow()

        elseif not session:isMyTurn() then

            if #session.ucis ~= Lasttimeplayed then

                clearArrow()

                Lasttimeplayed = -1

            end

            CurrentStatus = "Waiting for opponent"

        elseif #session.ucis ~= Lasttimeplayed then

            local success, move = pcall(function()

                return mastermindbotplayer.think(

                    session.startFen,

                    table.clone(session.ucis),

                    { rating = 1200 },

                    {}

                )

            end)

            if success and move then

                local from = move:sub(1, 2)

                local to = move:sub(3, 4)

                CurrentMove = from .. " > " .. to

                if ShowArrow then

                    pcall(function()

                        App.board:setArrow(

                            "best",

                            BoardHelper.algToIndex64(from),

                            BoardHelper.algToIndex64(to),

                            Color3.fromRGB(120, 230, 130),

                            0.2

                        )

                    end)

                else

                    clearArrow()

                end

                Lasttimeplayed = #session.ucis

                CurrentStatus = "Your turn"

            else

                CurrentStatus = "Calculation error"

            end

        end

        -- Update UI

        pcall(function()

            StatusParagraph:SetDesc(CurrentStatus)

            MoveParagraph:SetDesc(CurrentMove)

        end)

    end

end)
