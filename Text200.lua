-- ===============================
-- AUTOMÁTICO: CLICK DERECHO + CLICK IZQUIERDO PEGADOS + R
-- ===============================

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local VirtualInputManager = game:GetService("VirtualInputManager")
local player = Players.LocalPlayer
local character = nil
local currentTool = nil

-- Funciones para clicks y R
local function ClickDerecho()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 0)  -- presiona derecho
    task.wait(1.5)  -- mantener 1.5s
    VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 0) -- soltar derecho
end

local function ClickIzquierdo()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end

local function PressR()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
end

-- Loop principal
local function RunLoop()
    while true do
        if currentTool and currentTool.Name ~= "Knife" then
            -- 1️⃣ Click derecho comienza
            spawn(ClickDerecho) -- se ejecuta en paralelo, derecho dura 1.5s

            -- 2️⃣ Espera 0.5s y activa click izquierdo mientras derecho sigue
            task.wait(0.5)
            ClickIzquierdo()
            
            -- 3️⃣ Espera que termine click derecho antes de presionar R
            task.wait(1)  -- ya pasaron 0.5s, quedan 1s para completar 1.5s
            PressR()
            
            -- 4️⃣ Espera exactamente 2 segundos antes del siguiente loop
            task.wait(2)
        else
            task.wait(0.5) -- si no hay tool válida
        end
    end
end

-- Detectar tool activa
local function OnToolDetected(tool)
    currentTool = tool
end

-- Detectar character y tools
local function OnCharacterAdded(char)
    character = char
    currentTool = nil

    -- Revisar tools existentes
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            OnToolDetected(child)
        end
    end

    -- Detectar nuevas tools
    character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            OnToolDetected(child)
        end
    end)
end

player.CharacterAdded:Connect(OnCharacterAdded)
if player.Character then
    OnCharacterAdded(player.Character)
end

-- Inicia loop
RunLoop()
