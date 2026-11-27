---------------------------------------------------------------------
-- Core: library table, services, fonts, shared colours
---------------------------------------------------------------------
local SlimeUI = {
    Version = "2.0.0",
    Author = "SlimexDev",
    Repository = "https://github.com/SlimexDev/SlimeUI",
    Folder = "SlimeUI",
    Flags = {},
    Options = {},
    KeyInfo = nil,
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local env = (typeof(getgenv) == "function" and getgenv()) or _G
local NSK = NumberSequenceKeypoint.new
local CSK = ColorSequenceKeypoint.new
local RGB = Color3.fromRGB

local W_REG, W_MED, W_SEMI, W_BOLD =
    Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold
local FONT_BODY = "rbxasset://fonts/families/BuilderSans.json"
local FONT_ROUND = "rbxasset://fonts/families/FredokaOne.json"
local FONT_MONO = "rbxasset://fonts/families/RobotoMono.json"

-- Font for a kind of text: "body", "round" (Slime titles), "mono" (Tech labels)
local function F(weight, family)
    return Font.new(family or FONT_BODY, weight or W_REG)
end

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local RED = RGB(255, 92, 92)
local AMBER = RGB(255, 194, 61)
