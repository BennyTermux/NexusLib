--[[
    ╔═══════════════════════════════════════════════════════════════╗
    ║              N E X U S L I B  —  UI Framework                ║
    ║              Premium Roblox Interface Library v1.0            ║
    ╠═══════════════════════════════════════════════════════════════╣
    ║  Features:                                                    ║
    ║   • Window / Tab / Sidebar system                             ║
    ║   • Toggles, Buttons, Sliders, Dropdowns, Keybinds           ║
    ║   • Text Inputs, Labels, Sections, Dividers                   ║
    ║   • Notification system (Success/Info/Warning/Error)          ║
    ║   • Floating toggle button with pulse glow                    ║
    ║   • Draggable window + floating button                        ║
    ║   • Smooth tweened animations throughout                      ║
    ║   • iOS-style toggle switches with squish physics             ║
    ║   • Ripple effects on buttons                                 ║
    ║   • Theme system with full colour customisation               ║
    ║   • Mobile / touch friendly                                   ║
    ║   • Clean reusable API                                        ║
    ╚═══════════════════════════════════════════════════════════════╝

    USAGE EXAMPLE — paste the usage block at the bottom into your
    own LocalScript after requiring / loading this module.
--]]

-- ════════════════════════════════════════════════════════
-- SERVICES
-- ════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ════════════════════════════════════════════════════════
-- LIBRARY TABLE
-- ════════════════════════════════════════════════════════
local NexusLib = {}
NexusLib.__index = NexusLib

-- ════════════════════════════════════════════════════════
-- DEFAULT THEME
-- ════════════════════════════════════════════════════════
NexusLib.DefaultTheme = {
    -- Backgrounds
    Background          = Color3.fromRGB(11, 11, 15),
    SecondaryBg         = Color3.fromRGB(16, 16, 22),
    TertiaryBg          = Color3.fromRGB(24, 24, 32),
    SidebarBg           = Color3.fromRGB(9,   9, 13),
    HeaderBg            = Color3.fromRGB(8,   8, 11),
    DropdownBg          = Color3.fromRGB(18, 18, 26),
    -- Text
    Text                = Color3.fromRGB(235, 235, 242),
    SubText             = Color3.fromRGB(130, 130, 150),
    -- Accent
    Accent              = Color3.fromRGB(72, 255, 115),
    AccentDark          = Color3.fromRGB(35, 160, 65),
    AccentGlow          = Color3.fromRGB(50, 200, 85),
    -- Controls
    Stroke              = Color3.fromRGB(38, 38, 52),
    Hover               = Color3.fromRGB(28, 28, 38),
    ButtonBg            = Color3.fromRGB(20, 20, 28),
    ButtonHover         = Color3.fromRGB(30, 30, 42),
    ToggleOn            = Color3.fromRGB(72, 255, 115),
    ToggleOff           = Color3.fromRGB(42, 42, 58),
    SliderFill          = Color3.fromRGB(72, 255, 115),
    SliderBg            = Color3.fromRGB(28, 28, 40),
    -- Section / Divider
    SectionText         = Color3.fromRGB(72, 255, 115),
    DividerColor        = Color3.fromRGB(32, 32, 46),
    TabIndicator        = Color3.fromRGB(72, 255, 115),
    -- Notifications
    NotifSuccess        = Color3.fromRGB(72, 255, 115),
    NotifWarning        = Color3.fromRGB(255, 195, 50),
    NotifError          = Color3.fromRGB(255, 70,  70),
    NotifInfo           = Color3.fromRGB(80, 160, 255),
}

-- ════════════════════════════════════════════════════════
-- INTERNAL UTILITIES
-- ════════════════════════════════════════════════════════

-- Smooth tween helper
local function Tween(obj, props, dur, style, dir)
    local info = TweenInfo.new(
        dur   or 0.25,
        style or Enum.EasingStyle.Quart,
        dir   or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- UICorner helper
local function Corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

-- UIStroke helper
local function Stroke(parent, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color         = color or Color3.fromRGB(38, 38, 52)
    s.Thickness     = thick or 1
    s.Transparency  = trans or 0
    s.Parent        = parent
    return s
end

-- UIGradient helper
local function Gradient(parent, c0, c1, rot)
    local g = Instance.new("UIGradient")
    g.Color    = ColorSequence.new(c0, c1)
    g.Rotation = rot or 90
    g.Parent   = parent
    return g
end

-- Ripple effect for buttons
local function Ripple(host, accentColor)
    host.ClipsDescendants = true
    local r = Instance.new("Frame")
    r.BackgroundColor3    = accentColor
    r.BackgroundTransparency = 0.78
    r.Size     = UDim2.new(0, 0, 0, 0)
    r.AnchorPoint = Vector2.new(0.5, 0.5)
    r.Position = UDim2.new(0.5, 0, 0.5, 0)
    r.ZIndex   = host.ZIndex + 10
    r.BorderSizePixel = 0
    Corner(r, 100)
    r.Parent = host
    local sz = host.AbsoluteSize.X * 2.8
    Tween(r, {
        Size = UDim2.new(0, sz, 0, sz),
        BackgroundTransparency = 1
    }, 0.5, Enum.EasingStyle.Quart).Completed:Connect(function()
        r:Destroy()
    end)
end

-- Make any frame draggable by a handle
local function MakeDraggable(frame, handle)
    local dragging, start, origin = false, nil, nil
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            start    = i.Position
            origin   = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (
            i.UserInputType == Enum.UserInputType.MouseMovement or
            i.UserInputType == Enum.UserInputType.Touch
        ) then
            local d = i.Position - start
            frame.Position = UDim2.new(
                origin.X.Scale, origin.X.Offset + d.X,
                origin.Y.Scale, origin.Y.Offset + d.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- Safely get / create ScreenGui under CoreGui or PlayerGui
local function GetScreenGui(name)
    pcall(function()
        local old = CoreGui:FindFirstChild(name)
        if old then old:Destroy() end
    end)
    local sg = Instance.new("ScreenGui")
    sg.Name            = name
    sg.ResetOnSpawn    = false
    sg.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
    sg.IgnoreGuiInset  = true
    sg.DisplayOrder    = 999
    local ok = pcall(function() sg.Parent = CoreGui end)
    if not ok then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    return sg
end

-- ════════════════════════════════════════════════════════
-- CREATE WINDOW
-- ════════════════════════════════════════════════════════
function NexusLib.CreateWindow(cfg)
    cfg = cfg or {}

    -- Build theme (merge user overrides onto defaults)
    local T = {}
    for k, v in pairs(NexusLib.DefaultTheme) do T[k] = v end
    if cfg.Theme then
        for k, v in pairs(cfg.Theme) do T[k] = v end
    end

    local ScreenGui = GetScreenGui("NexusLib_" .. (cfg.Title or "UI"))

    -- ══════════════════════════════════════
    -- NOTIFICATION LAYER  (top-right corner)
    -- ══════════════════════════════════════
    local NotifHolder = Instance.new("Frame")
    NotifHolder.Name                  = "NotifHolder"
    NotifHolder.BackgroundTransparency = 1
    NotifHolder.Size     = UDim2.new(0, 310, 1, 0)
    NotifHolder.Position = UDim2.new(1, -320, 0, 10)
    NotifHolder.Parent   = ScreenGui

    local NotifList = Instance.new("UIListLayout")
    NotifList.SortOrder           = Enum.SortOrder.LayoutOrder
    NotifList.VerticalAlignment   = Enum.VerticalAlignment.Top
    NotifList.Padding             = UDim.new(0, 8)
    NotifList.Parent              = NotifHolder

    -- ══════════════════════════════════════
    -- FLOATING TOGGLE BUTTON
    -- ══════════════════════════════════════
    local FloatFrame = Instance.new("Frame")
    FloatFrame.Name             = "NexusToggle"
    FloatFrame.Size             = UDim2.new(0, 48, 0, 48)
    FloatFrame.Position         = UDim2.new(0, 18, 0.5, -24)
    FloatFrame.BackgroundColor3 = T.SidebarBg
    FloatFrame.BorderSizePixel  = 0
    FloatFrame.ZIndex           = 200
    Corner(FloatFrame, 11)
    Stroke(FloatFrame, T.Accent, 1.5, 0)
    FloatFrame.Parent = ScreenGui

    -- Outer glow ring
    local FloatGlow = Instance.new("ImageLabel")
    FloatGlow.Size               = UDim2.new(1, 28, 1, 28)
    FloatGlow.Position           = UDim2.new(0.5, 0, 0.5, 0)
    FloatGlow.AnchorPoint        = Vector2.new(0.5, 0.5)
    FloatGlow.BackgroundTransparency = 1
    FloatGlow.Image              = "rbxassetid://5028857084"
    FloatGlow.ImageColor3        = T.Accent
    FloatGlow.ImageTransparency  = 0.55
    FloatGlow.ZIndex             = 199
    FloatGlow.Parent             = FloatFrame

    local FloatIcon = Instance.new("TextLabel")
    FloatIcon.Size               = UDim2.new(1, 0, 1, 0)
    FloatIcon.BackgroundTransparency = 1
    FloatIcon.Text               = cfg.Icon or "✦"
    FloatIcon.TextColor3         = T.Accent
    FloatIcon.TextSize           = 20
    FloatIcon.Font               = Enum.Font.GothamBold
    FloatIcon.ZIndex             = 201
    FloatIcon.Parent             = FloatFrame

    local FloatBtn = Instance.new("TextButton")
    FloatBtn.Size               = UDim2.new(1, 0, 1, 0)
    FloatBtn.BackgroundTransparency = 1
    FloatBtn.Text               = ""
    FloatBtn.ZIndex             = 202
    FloatBtn.Parent             = FloatFrame

    MakeDraggable(FloatFrame, FloatBtn)

    -- Heartbeat pulse on glow
    local _pulseConn = RunService.Heartbeat:Connect(function()
        FloatGlow.ImageTransparency = 0.45 + math.sin(tick() * 2.2) * 0.18
    end)

    -- ══════════════════════════════════════
    -- MAIN WINDOW FRAME
    -- ══════════════════════════════════════
    local WIN_W = cfg.Width  or 660
    local WIN_H = cfg.Height or 470

    local WinFrame = Instance.new("Frame")
    WinFrame.Name             = "NexusWindow"
    WinFrame.Size             = UDim2.new(0, 0, 0, 0)         -- animates open
    WinFrame.Position         = UDim2.new(0.5, -(WIN_W/2), 0.5, -(WIN_H/2))
    WinFrame.BackgroundColor3 = T.Background
    WinFrame.BorderSizePixel  = 0
    WinFrame.ZIndex           = 10
    WinFrame.ClipsDescendants = true
    Corner(WinFrame, 14)
    Stroke(WinFrame, T.Stroke, 1, 0)
    WinFrame.Parent = ScreenGui

    -- Subtle gradient wash
    Gradient(WinFrame, Color3.fromRGB(14, 14, 20), Color3.fromRGB(9, 9, 13), 145)

    -- Top accent line
    local TopLine = Instance.new("Frame")
    TopLine.Size             = UDim2.new(1, 0, 0, 2)
    TopLine.BackgroundColor3 = T.Accent
    TopLine.BackgroundTransparency = 0.25
    TopLine.BorderSizePixel  = 0
    TopLine.ZIndex           = 30
    TopLine.Parent           = WinFrame

    -- ── HEADER ──────────────────────────────────────────
    local Header = Instance.new("Frame")
    Header.Name             = "Header"
    Header.Size             = UDim2.new(1, 0, 0, 60)
    Header.BackgroundColor3 = T.HeaderBg
    Header.BorderSizePixel  = 0
    Header.ZIndex           = 20
    Header.Parent           = WinFrame
    Gradient(Header, Color3.fromRGB(11, 11, 16), Color3.fromRGB(7, 7, 11), 90)

    -- Header bottom rule
    local HRule = Instance.new("Frame")
    HRule.Size             = UDim2.new(1, 0, 0, 1)
    HRule.Position         = UDim2.new(0, 0, 1, -1)
    HRule.BackgroundColor3 = T.Stroke
    HRule.BorderSizePixel  = 0
    HRule.ZIndex           = 21
    HRule.Parent           = Header

    -- Avatar / icon badge
    local AvatarBox = Instance.new("Frame")
    AvatarBox.Size             = UDim2.new(0, 38, 0, 38)
    AvatarBox.Position         = UDim2.new(0, 12, 0.5, -19)
    AvatarBox.BackgroundColor3 = T.TertiaryBg
    AvatarBox.BorderSizePixel  = 0
    AvatarBox.ZIndex           = 22
    Corner(AvatarBox, 9)
    Stroke(AvatarBox, T.Accent, 1.5, 0.2)
    AvatarBox.Parent = Header

    local AvatarText = Instance.new("TextLabel")
    AvatarText.Size               = UDim2.new(1, 0, 1, 0)
    AvatarText.BackgroundTransparency = 1
    AvatarText.Text               = cfg.Icon or "◈"
    AvatarText.TextColor3         = T.Accent
    AvatarText.TextSize           = 17
    AvatarText.Font               = Enum.Font.GothamBold
    AvatarText.ZIndex             = 23
    AvatarText.Parent             = AvatarBox

    -- Title
    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size               = UDim2.new(0, 320, 0, 24)
    TitleLbl.Position           = UDim2.new(0, 60, 0, 10)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text               = cfg.Title or "NexusLib"
    TitleLbl.TextColor3         = T.Text
    TitleLbl.TextSize           = 15
    TitleLbl.Font               = Enum.Font.GothamBold
    TitleLbl.TextXAlignment     = Enum.TextXAlignment.Left
    TitleLbl.ZIndex             = 22
    TitleLbl.Parent             = Header

    -- Subtitle / username
    local SubLbl = Instance.new("TextLabel")
    SubLbl.Size               = UDim2.new(0, 320, 0, 16)
    SubLbl.Position           = UDim2.new(0, 60, 0, 35)
    SubLbl.BackgroundTransparency = 1
    SubLbl.Text               = cfg.Subtitle or ""
    SubLbl.TextColor3         = T.SubText
    SubLbl.TextSize           = 11
    SubLbl.Font               = Enum.Font.Gotham
    SubLbl.TextXAlignment     = Enum.TextXAlignment.Left
    SubLbl.ZIndex             = 22
    SubLbl.Parent             = Header

    -- Window control buttons (close / minimise)
    local function WinCtrlBtn(xOff, bg, symbol, hoverBg)
        local b = Instance.new("TextButton")
        b.Size               = UDim2.new(0, 26, 0, 26)
        b.Position           = UDim2.new(1, xOff, 0.5, -13)
        b.BackgroundColor3   = bg
        b.BackgroundTransparency = 0.45
        b.Text               = symbol
        b.TextColor3         = bg
        b.TextSize           = 11
        b.Font               = Enum.Font.GothamBold
        b.BorderSizePixel    = 0
        b.ZIndex             = 28
        Corner(b, 6)
        b.Parent = Header
        b.MouseEnter:Connect(function() Tween(b, {BackgroundTransparency = 0.1, BackgroundColor3 = hoverBg}, 0.15) end)
        b.MouseLeave:Connect(function() Tween(b, {BackgroundTransparency = 0.45, BackgroundColor3 = bg}, 0.15) end)
        return b
    end

    local CloseBtn = WinCtrlBtn(-40, Color3.fromRGB(255, 70, 70),  "✕", Color3.fromRGB(255, 90, 90))
    local MinBtn   = WinCtrlBtn(-72, Color3.fromRGB(255, 190, 40), "─", Color3.fromRGB(255, 210, 60))

    MakeDraggable(WinFrame, Header)

    -- Optional status banner
    local HEADER_BOTTOM = 60
    if cfg.StatusBar then
        local SB = Instance.new("Frame")
        SB.Size             = UDim2.new(1, 0, 0, 24)
        SB.Position         = UDim2.new(0, 0, 0, 60)
        SB.BackgroundColor3 = T.Accent
        SB.BackgroundTransparency = 0.86
        SB.BorderSizePixel  = 0
        SB.ZIndex           = 18
        SB.Parent           = WinFrame
        local SBText = Instance.new("TextLabel")
        SBText.Size               = UDim2.new(1, 0, 1, 0)
        SBText.BackgroundTransparency = 1
        SBText.Text               = cfg.StatusBar
        SBText.TextColor3         = T.Accent
        SBText.TextSize           = 11
        SBText.Font               = Enum.Font.Gotham
        SBText.ZIndex             = 19
        SBText.Parent             = SB
        HEADER_BOTTOM = 84
    end

    -- ── CONTENT AREA ────────────────────────────────────
    local Content = Instance.new("Frame")
    Content.Name             = "Content"
    Content.Size             = UDim2.new(1, 0, 1, -HEADER_BOTTOM)
    Content.Position         = UDim2.new(0, 0, 0, HEADER_BOTTOM)
    Content.BackgroundTransparency = 1
    Content.ZIndex           = 11
    Content.ClipsDescendants = true
    Content.Parent           = WinFrame

    -- ── SIDEBAR ─────────────────────────────────────────
    local Sidebar = Instance.new("Frame")
    Sidebar.Name             = "Sidebar"
    Sidebar.Size             = UDim2.new(0, 115, 1, 0)
    Sidebar.BackgroundColor3 = T.SidebarBg
    Sidebar.BorderSizePixel  = 0
    Sidebar.ZIndex           = 12
    Sidebar.Parent           = Content

    -- Sidebar right rule
    local SRule = Instance.new("Frame")
    SRule.Size             = UDim2.new(0, 1, 1, 0)
    SRule.Position         = UDim2.new(1, -1, 0, 0)
    SRule.BackgroundColor3 = T.Stroke
    SRule.BorderSizePixel  = 0
    SRule.ZIndex           = 14
    SRule.Parent           = Sidebar

    -- Sidebar tab list layout
    local SideLayout = Instance.new("UIListLayout")
    SideLayout.SortOrder         = Enum.SortOrder.LayoutOrder
    SideLayout.Padding           = UDim.new(0, 3)
    SideLayout.Parent            = Sidebar

    local SidePad = Instance.new("UIPadding")
    SidePad.PaddingTop   = UDim.new(0, 12)
    SidePad.PaddingLeft  = UDim.new(0, 8)
    SidePad.PaddingRight = UDim.new(0, 8)
    SidePad.Parent       = Sidebar

    -- Active tab indicator pill
    local TabPill = Instance.new("Frame")
    TabPill.Name             = "TabPill"
    TabPill.Size             = UDim2.new(0, 3, 0, 28)
    TabPill.BackgroundColor3 = T.TabIndicator
    TabPill.BorderSizePixel  = 0
    TabPill.ZIndex           = 25
    TabPill.Visible          = false
    Corner(TabPill, 3)
    TabPill.Parent = Sidebar

    -- Pill glow
    local PillGlow = Instance.new("ImageLabel")
    PillGlow.Size              = UDim2.new(1, 14, 1, 14)
    PillGlow.Position          = UDim2.new(0.5, 0, 0.5, 0)
    PillGlow.AnchorPoint       = Vector2.new(0.5, 0.5)
    PillGlow.BackgroundTransparency = 1
    PillGlow.Image             = "rbxassetid://5028857084"
    PillGlow.ImageColor3       = T.Accent
    PillGlow.ImageTransparency = 0.5
    PillGlow.ZIndex            = 24
    PillGlow.Parent            = TabPill

    -- ── MAIN PANEL ──────────────────────────────────────
    local Panel = Instance.new("Frame")
    Panel.Name             = "Panel"
    Panel.Size             = UDim2.new(1, -115, 1, 0)
    Panel.Position         = UDim2.new(0, 115, 0, 0)
    Panel.BackgroundTransparency = 1
    Panel.ZIndex           = 12
    Panel.ClipsDescendants = true
    Panel.Parent           = Content

    -- ════════════════════════════════════════════════════
    -- WINDOW OBJECT (returned to caller)
    -- ════════════════════════════════════════════════════
    local Window      = {
        Tabs      = {},
        ActiveTab = nil,
        Theme     = T,
        Gui       = ScreenGui,
        Frame     = WinFrame,
    }

    local winVisible  = true
    local minimised   = false

    -- Animate open
    task.spawn(function()
        Tween(WinFrame, {
            Size = UDim2.new(0, WIN_W, 0, WIN_H),
        }, 0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end)

    -- ── TOGGLE VISIBILITY ────────────────────────────────
    function Window:ToggleVisibility()
        winVisible = not winVisible
        if winVisible then
            WinFrame.Visible = true
            Tween(WinFrame, {
                Size = UDim2.new(0, WIN_W, 0, WIN_H),
                BackgroundTransparency = 0,
            }, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Tween(FloatIcon, {TextColor3 = T.Accent}, 0.2)
        else
            Tween(WinFrame, {
                Size = UDim2.new(0, WIN_W, 0, 0),
                BackgroundTransparency = 0.4,
            }, 0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            .Completed:Connect(function() WinFrame.Visible = false end)
            Tween(FloatIcon, {TextColor3 = T.SubText}, 0.2)
        end
    end

    FloatBtn.MouseButton1Click:Connect(function()
        Ripple(FloatFrame, T.Accent)
        Window:ToggleVisibility()
    end)

    -- ── CLOSE ────────────────────────────────────────────
    CloseBtn.MouseButton1Click:Connect(function()
        Window:Destroy()
    end)

    -- ── MINIMISE ─────────────────────────────────────────
    MinBtn.MouseButton1Click:Connect(function()
        minimised = not minimised
        if minimised then
            Tween(WinFrame, {Size = UDim2.new(0, WIN_W, 0, 60)}, 0.28, Enum.EasingStyle.Quart)
        else
            Tween(WinFrame, {Size = UDim2.new(0, WIN_W, 0, WIN_H)}, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end
    end)

    -- ════════════════════════════════════════════════════
    -- SELECT TAB
    -- ════════════════════════════════════════════════════
    function Window:SelectTab(name)
        for _, td in ipairs(self.Tabs) do
            local isActive = td.Name == name
            td.Tab.Frame.Visible = isActive

            if isActive then
                Tween(td.Tab.Btn, {BackgroundTransparency = 0, BackgroundColor3 = T.TertiaryBg}, 0.2)
                Tween(td.Tab.Lbl, {TextColor3 = T.Accent, TextSize = 13.5}, 0.2)

                -- Move the pill indicator
                TabPill.Visible = true
                local relY = td.Tab.Btn.AbsolutePosition.Y - Sidebar.AbsolutePosition.Y + (td.Tab.Btn.AbsoluteSize.Y / 2) - 14
                Tween(TabPill, {
                    Position = UDim2.new(1, -3, 0, relY),
                }, 0.22, Enum.EasingStyle.Back)

                self.ActiveTab = name
            else
                Tween(td.Tab.Btn, {BackgroundTransparency = 1, BackgroundColor3 = T.TertiaryBg}, 0.2)
                Tween(td.Tab.Lbl, {TextColor3 = T.SubText, TextSize = 13}, 0.2)
            end
        end
    end

    -- ════════════════════════════════════════════════════
    -- ADD TAB
    -- ════════════════════════════════════════════════════
    function Window:AddTab(tabCfg)
        if type(tabCfg) == "string" then tabCfg = {Name = tabCfg} end
        tabCfg = tabCfg or {}

        local tName = tabCfg.Name  or "Tab"
        local tIcon = tabCfg.Icon or ""

        -- Sidebar button
        local Btn = Instance.new("TextButton")
        Btn.Size               = UDim2.new(1, 0, 0, 36)
        Btn.BackgroundColor3   = T.TertiaryBg
        Btn.BackgroundTransparency = 1
        Btn.Text               = ""
        Btn.BorderSizePixel    = 0
        Btn.ZIndex             = 16
        Btn.LayoutOrder        = #self.Tabs + 1
        Corner(Btn, 7)
        Btn.Parent = Sidebar

        local BtnRowLayout = Instance.new("UIListLayout")
        BtnRowLayout.FillDirection      = Enum.FillDirection.Horizontal
        BtnRowLayout.VerticalAlignment  = Enum.VerticalAlignment.Center
        BtnRowLayout.Padding            = UDim.new(0, 5)
        BtnRowLayout.Parent             = Btn

        local BtnPad = Instance.new("UIPadding")
        BtnPad.PaddingLeft = UDim.new(0, 10)
        BtnPad.Parent      = Btn

        -- Optional icon
        if tIcon ~= "" then
            local Ico = Instance.new("TextLabel")
            Ico.Size               = UDim2.new(0, 14, 1, 0)
            Ico.BackgroundTransparency = 1
            Ico.Text               = tIcon
            Ico.TextColor3         = T.SubText
            Ico.TextSize           = 13
            Ico.Font               = Enum.Font.GothamBold
            Ico.ZIndex             = 17
            Ico.Name               = "Icon"
            Ico.Parent             = Btn
        end

        local Lbl = Instance.new("TextLabel")
        Lbl.Size               = UDim2.new(1, -30, 1, 0)
        Lbl.BackgroundTransparency = 1
        Lbl.Text               = tName
        Lbl.TextColor3         = T.SubText
        Lbl.TextSize           = 13
        Lbl.Font               = Enum.Font.Gotham
        Lbl.TextXAlignment     = Enum.TextXAlignment.Left
        Lbl.ZIndex             = 17
        Lbl.Name               = "Label"
        Lbl.Parent             = Btn

        -- Scrollable content pane for this tab
        local TabScroll = Instance.new("ScrollingFrame")
        TabScroll.Name                  = "Tab_" .. tName
        TabScroll.Size                  = UDim2.new(1, 0, 1, 0)
        TabScroll.BackgroundTransparency = 1
        TabScroll.BorderSizePixel       = 0
        TabScroll.ScrollBarThickness    = 3
        TabScroll.ScrollBarImageColor3  = T.Accent
        TabScroll.ScrollBarImageTransparency = 0.4
        TabScroll.CanvasSize            = UDim2.new(0, 0, 0, 0)
        TabScroll.AutomaticCanvasSize   = Enum.AutomaticSize.Y
        TabScroll.ZIndex                = 13
        TabScroll.Visible               = false
        TabScroll.Parent                = Panel

        local TabLayout = Instance.new("UIListLayout")
        TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
        TabLayout.Padding   = UDim.new(0, 5)
        TabLayout.Parent    = TabScroll

        local TabPadding = Instance.new("UIPadding")
        TabPadding.PaddingTop    = UDim.new(0, 12)
        TabPadding.PaddingBottom = UDim.new(0, 16)
        TabPadding.PaddingLeft   = UDim.new(0, 12)
        TabPadding.PaddingRight  = UDim.new(0, 14)
        TabPadding.Parent        = TabScroll

        -- Tab data
        local Tab = { Btn = Btn, Lbl = Lbl, Frame = TabScroll, _n = 0, _T = T }

        Btn.MouseButton1Click:Connect(function() self:SelectTab(tName) end)
        Btn.MouseEnter:Connect(function()
            if self.ActiveTab ~= tName then
                Tween(Btn, {BackgroundTransparency = 0.72}, 0.15)
                Tween(Lbl, {TextColor3 = T.Text}, 0.15)
            end
        end)
        Btn.MouseLeave:Connect(function()
            if self.ActiveTab ~= tName then
                Tween(Btn, {BackgroundTransparency = 1}, 0.15)
                Tween(Lbl, {TextColor3 = T.SubText}, 0.15)
            end
        end)

        table.insert(self.Tabs, { Name = tName, Tab = Tab })
        if #self.Tabs == 1 then self:SelectTab(tName) end

        -- ─────────────────────────────────────────────
        -- TAB : ADD SECTION
        -- ─────────────────────────────────────────────
        function Tab:AddSection(sName)
            self._n = self._n + 1
            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 26)
            F.BackgroundTransparency = 1
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            F.Parent           = TabScroll

            local Line = Instance.new("Frame")
            Line.Size             = UDim2.new(1, 0, 0, 1)
            Line.Position         = UDim2.new(0, 0, 0.5, 0)
            Line.BackgroundColor3 = self._T.DividerColor
            Line.BorderSizePixel  = 0
            Line.ZIndex           = 15
            Line.Parent           = F

            local Chip = Instance.new("Frame")
            Chip.AutomaticSize   = Enum.AutomaticSize.X
            Chip.Size            = UDim2.new(0, 0, 1, 0)
            Chip.Position        = UDim2.new(0, 0, 0, 0)
            Chip.BackgroundColor3 = self._T.Background
            Chip.BorderSizePixel = 0
            Chip.ZIndex          = 16
            Chip.Parent          = F

            local SLbl = Instance.new("TextLabel")
            SLbl.AutomaticSize      = Enum.AutomaticSize.X
            SLbl.Size               = UDim2.new(0, 0, 1, 0)
            SLbl.BackgroundTransparency = 1
            SLbl.Text               = "  " .. (sName or "Section") .. "  "
            SLbl.TextColor3         = self._T.SectionText
            SLbl.TextSize           = 10
            SLbl.Font               = Enum.Font.GothamBold
            SLbl.ZIndex             = 17
            SLbl.Parent             = Chip

            return F
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD LABEL
        -- ─────────────────────────────────────────────
        function Tab:AddLabel(text)
            self._n = self._n + 1
            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 20)
            F.BackgroundTransparency = 1
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            F.Parent           = TabScroll

            local L = Instance.new("TextLabel")
            L.Size               = UDim2.new(1, 0, 1, 0)
            L.BackgroundTransparency = 1
            L.Text               = text or ""
            L.TextColor3         = self._T.SubText
            L.TextSize           = 12
            L.Font               = Enum.Font.Gotham
            L.TextXAlignment     = Enum.TextXAlignment.Left
            L.ZIndex             = 15
            L.TextWrapped        = true
            L.Parent             = F

            local obj = { Frame = F }
            function obj:SetText(t) L.Text = t end
            function obj:SetColor(c) L.TextColor3 = c end
            return obj
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD DIVIDER
        -- ─────────────────────────────────────────────
        function Tab:AddDivider()
            self._n = self._n + 1
            local D = Instance.new("Frame")
            D.Size             = UDim2.new(1, 0, 0, 1)
            D.BackgroundColor3 = self._T.DividerColor
            D.BorderSizePixel  = 0
            D.ZIndex           = 14
            D.LayoutOrder      = self._n
            D.Parent           = TabScroll
            return D
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD BUTTON
        -- ─────────────────────────────────────────────
        function Tab:AddButton(bCfg)
            bCfg = bCfg or {}
            self._n = self._n + 1

            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 40)
            F.BackgroundColor3 = self._T.ButtonBg
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            Corner(F, 8)
            Stroke(F, self._T.Stroke, 1, 0)
            F.Parent = TabScroll

            local BLbl = Instance.new("TextLabel")
            BLbl.Size               = UDim2.new(1, -46, 1, 0)
            BLbl.Position           = UDim2.new(0, 14, 0, 0)
            BLbl.BackgroundTransparency = 1
            BLbl.Text               = bCfg.Text or "Button"
            BLbl.TextColor3         = self._T.Text
            BLbl.TextSize           = 13
            BLbl.Font               = Enum.Font.Gotham
            BLbl.TextXAlignment     = Enum.TextXAlignment.Left
            BLbl.ZIndex             = 15
            BLbl.Parent             = F

            local Arrow = Instance.new("TextLabel")
            Arrow.Size               = UDim2.new(0, 24, 1, 0)
            Arrow.Position           = UDim2.new(1, -32, 0, 0)
            Arrow.BackgroundTransparency = 1
            Arrow.Text               = "›"
            Arrow.TextColor3         = self._T.SubText
            Arrow.TextSize           = 18
            Arrow.Font               = Enum.Font.GothamBold
            Arrow.ZIndex             = 15
            Arrow.Parent             = F

            local BB = Instance.new("TextButton")
            BB.Size               = UDim2.new(1, 0, 1, 0)
            BB.BackgroundTransparency = 1
            BB.Text               = ""
            BB.ZIndex             = 16
            BB.Parent             = F

            local db = false
            BB.MouseEnter:Connect(function()
                Tween(F, {BackgroundColor3 = self._T.ButtonHover}, 0.15)
                Tween(Arrow, {TextColor3 = self._T.Accent}, 0.15)
            end)
            BB.MouseLeave:Connect(function()
                Tween(F, {BackgroundColor3 = self._T.ButtonBg}, 0.15)
                Tween(Arrow, {TextColor3 = self._T.SubText}, 0.15)
            end)
            BB.MouseButton1Click:Connect(function()
                if db then return end
                db = true
                Ripple(F, self._T.Accent)
                Tween(F, {BackgroundColor3 = Color3.fromRGB(40, 80, 50)}, 0.12)
                .Completed:Connect(function()
                    Tween(F, {BackgroundColor3 = self._T.ButtonBg}, 0.22)
                end)
                if bCfg.Callback then task.spawn(bCfg.Callback) end
                task.delay(0.35, function() db = false end)
            end)

            local obj = { Frame = F }
            function obj:SetText(t) BLbl.Text = t end
            return obj
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD TOGGLE  (iOS-style switch)
        -- ─────────────────────────────────────────────
        function Tab:AddToggle(tgCfg)
            tgCfg = tgCfg or {}
            self._n = self._n + 1

            local state = tgCfg.Default or false

            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 42)
            F.BackgroundColor3 = self._T.ButtonBg
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            Corner(F, 8)
            Stroke(F, self._T.Stroke, 1, 0)
            F.Parent = TabScroll

            local TLbl = Instance.new("TextLabel")
            TLbl.Size               = UDim2.new(1, -72, 1, 0)
            TLbl.Position           = UDim2.new(0, 14, 0, 0)
            TLbl.BackgroundTransparency = 1
            TLbl.Text               = tgCfg.Text or "Toggle"
            TLbl.TextColor3         = self._T.Text
            TLbl.TextSize           = 13
            TLbl.Font               = Enum.Font.Gotham
            TLbl.TextXAlignment     = Enum.TextXAlignment.Left
            TLbl.ZIndex             = 15
            TLbl.Parent             = F

            -- Track
            local Track = Instance.new("Frame")
            Track.Size             = UDim2.new(0, 46, 0, 26)
            Track.Position         = UDim2.new(1, -58, 0.5, -13)
            Track.BackgroundColor3 = state and self._T.ToggleOn or self._T.ToggleOff
            Track.BorderSizePixel  = 0
            Track.ZIndex           = 15
            Corner(Track, 13)
            Track.Parent = F

            -- Track inner glow
            local TGlow = Instance.new("ImageLabel")
            TGlow.Size              = UDim2.new(1, 18, 1, 18)
            TGlow.Position          = UDim2.new(0.5, 0, 0.5, 0)
            TGlow.AnchorPoint       = Vector2.new(0.5, 0.5)
            TGlow.BackgroundTransparency = 1
            TGlow.Image             = "rbxassetid://5028857084"
            TGlow.ImageColor3       = self._T.Accent
            TGlow.ImageTransparency = state and 0.55 or 1
            TGlow.ZIndex            = 14
            TGlow.Parent            = Track

            -- Knob
            local Knob = Instance.new("Frame")
            Knob.Size             = UDim2.new(0, 20, 0, 20)
            Knob.AnchorPoint      = Vector2.new(0, 0.5)
            Knob.Position         = state
                and UDim2.new(1, -23, 0.5, 0)
                or  UDim2.new(0,   3, 0.5, 0)
            Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            Knob.BorderSizePixel  = 0
            Knob.ZIndex           = 16
            Corner(Knob, 10)
            Knob.Parent = Track

            -- Knob shadow
            local KShadow = Instance.new("ImageLabel")
            KShadow.Size              = UDim2.new(1, 8, 1, 8)
            KShadow.Position          = UDim2.new(0.5, 0, 0.5, 2)
            KShadow.AnchorPoint       = Vector2.new(0.5, 0.5)
            KShadow.BackgroundTransparency = 1
            KShadow.Image             = "rbxassetid://5028857084"
            KShadow.ImageColor3       = Color3.fromRGB(0, 0, 0)
            KShadow.ImageTransparency = 0.65
            KShadow.ZIndex            = 15
            KShadow.Parent            = Knob

            -- Invisible full-frame click target
            local TB = Instance.new("TextButton")
            TB.Size               = UDim2.new(1, 0, 1, 0)
            TB.BackgroundTransparency = 1
            TB.Text               = ""
            TB.ZIndex             = 17
            TB.Parent             = F

            local function ApplyToggle()
                local kPos = state and UDim2.new(1, -23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                Tween(Knob, {Position = kPos}, 0.22, Enum.EasingStyle.Back)
                Tween(Track, {BackgroundColor3 = state and self._T.ToggleOn or self._T.ToggleOff}, 0.2)
                Tween(TGlow, {ImageTransparency = state and 0.55 or 1}, 0.2)
                -- Squish physics
                Tween(Knob, {Size = UDim2.new(0, 24, 0, 20)}, 0.08)
                .Completed:Connect(function()
                    Tween(Knob, {Size = UDim2.new(0, 20, 0, 20)}, 0.18, Enum.EasingStyle.Back)
                end)
            end

            TB.MouseButton1Click:Connect(function()
                state = not state
                ApplyToggle()
                if tgCfg.Callback then task.spawn(tgCfg.Callback, state) end
            end)
            F.MouseEnter:Connect(function() Tween(F, {BackgroundColor3 = self._T.ButtonHover}, 0.15) end)
            F.MouseLeave:Connect(function() Tween(F, {BackgroundColor3 = self._T.ButtonBg},    0.15) end)

            local obj = { Frame = F }
            function obj:SetState(s)
                state = s
                ApplyToggle()
            end
            function obj:GetState() return state end
            return obj
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD SLIDER
        -- ─────────────────────────────────────────────
        function Tab:AddSlider(sCfg)
            sCfg = sCfg or {}
            self._n = self._n + 1

            local Min  = sCfg.Min       or 0
            local Max  = sCfg.Max       or 100
            local Inc  = sCfg.Increment or 1
            local val  = math.clamp(sCfg.Default or Min, Min, Max)

            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 56)
            F.BackgroundColor3 = self._T.ButtonBg
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            Corner(F, 8)
            Stroke(F, self._T.Stroke, 1, 0)
            F.Parent = TabScroll

            local SLbl = Instance.new("TextLabel")
            SLbl.Size               = UDim2.new(1, -70, 0, 22)
            SLbl.Position           = UDim2.new(0, 14, 0, 8)
            SLbl.BackgroundTransparency = 1
            SLbl.Text               = sCfg.Text or "Slider"
            SLbl.TextColor3         = self._T.Text
            SLbl.TextSize           = 13
            SLbl.Font               = Enum.Font.Gotham
            SLbl.TextXAlignment     = Enum.TextXAlignment.Left
            SLbl.ZIndex             = 15
            SLbl.Parent             = F

            local VLbl = Instance.new("TextLabel")
            VLbl.Size               = UDim2.new(0, 52, 0, 22)
            VLbl.Position           = UDim2.new(1, -62, 0, 8)
            VLbl.BackgroundTransparency = 1
            VLbl.Text               = tostring(val)
            VLbl.TextColor3         = self._T.Accent
            VLbl.TextSize           = 13
            VLbl.Font               = Enum.Font.GothamBold
            VLbl.TextXAlignment     = Enum.TextXAlignment.Right
            VLbl.ZIndex             = 15
            VLbl.Parent             = F

            -- Track background
            local TrackBg = Instance.new("Frame")
            TrackBg.Size             = UDim2.new(1, -28, 0, 6)
            TrackBg.Position         = UDim2.new(0, 14, 1, -18)
            TrackBg.BackgroundColor3 = self._T.SliderBg
            TrackBg.BorderSizePixel  = 0
            TrackBg.ZIndex           = 15
            Corner(TrackBg, 3)
            TrackBg.Parent = F

            -- Fill
            local alpha0 = (val - Min) / (Max - Min)
            local Fill = Instance.new("Frame")
            Fill.Size             = UDim2.new(alpha0, 0, 1, 0)
            Fill.BackgroundColor3 = self._T.SliderFill
            Fill.BorderSizePixel  = 0
            Fill.ZIndex           = 16
            Corner(Fill, 3)
            Gradient(Fill, self._T.Accent, self._T.AccentDark, 0)
            Fill.Parent = TrackBg

            -- Handle
            local Handle = Instance.new("Frame")
            Handle.Size             = UDim2.new(0, 16, 0, 16)
            Handle.AnchorPoint      = Vector2.new(0.5, 0.5)
            Handle.Position         = UDim2.new(alpha0, 0, 0.5, 0)
            Handle.BackgroundColor3 = Color3.fromRGB(240, 250, 245)
            Handle.BorderSizePixel  = 0
            Handle.ZIndex           = 17
            Corner(Handle, 8)
            Handle.Parent = TrackBg

            local HGlow = Instance.new("ImageLabel")
            HGlow.Size              = UDim2.new(1, 14, 1, 14)
            HGlow.Position          = UDim2.new(0.5, 0, 0.5, 0)
            HGlow.AnchorPoint       = Vector2.new(0.5, 0.5)
            HGlow.BackgroundTransparency = 1
            HGlow.Image             = "rbxassetid://5028857084"
            HGlow.ImageColor3       = self._T.Accent
            HGlow.ImageTransparency = 0.55
            HGlow.ZIndex            = 16
            HGlow.Parent            = Handle

            -- Invisible drag zone
            local DragZone = Instance.new("TextButton")
            DragZone.Size               = UDim2.new(1, 0, 0, 28)
            DragZone.Position           = UDim2.new(0, 0, 1, -22)
            DragZone.BackgroundTransparency = 1
            DragZone.Text               = ""
            DragZone.ZIndex             = 18
            DragZone.Parent             = F

            local draggingSlider = false

            local function SetVal(px)
                local tX = TrackBg.AbsolutePosition.X
                local tW = TrackBg.AbsoluteSize.X
                local a  = math.clamp((px - tX) / tW, 0, 1)
                local raw = Min + (Max - Min) * a
                val = math.clamp(math.round(raw / Inc) * Inc, Min, Max)
                VLbl.Text = tostring(val)
                local fa = (val - Min) / (Max - Min)
                Tween(Fill,   {Size     = UDim2.new(fa, 0, 1, 0)}, 0.05)
                Tween(Handle, {Position = UDim2.new(fa, 0, 0.5, 0)}, 0.05)
                if sCfg.Callback then task.spawn(sCfg.Callback, val) end
            end

            DragZone.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch then
                    draggingSlider = true
                    SetVal(i.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(i)
                if draggingSlider and (
                    i.UserInputType == Enum.UserInputType.MouseMovement or
                    i.UserInputType == Enum.UserInputType.Touch
                ) then SetVal(i.Position.X) end
            end)
            UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch then
                    draggingSlider = false
                end
            end)

            F.MouseEnter:Connect(function()
                Tween(F,      {BackgroundColor3 = self._T.ButtonHover}, 0.15)
                Tween(Handle, {Size = UDim2.new(0, 19, 0, 19)}, 0.18, Enum.EasingStyle.Back)
            end)
            F.MouseLeave:Connect(function()
                Tween(F,      {BackgroundColor3 = self._T.ButtonBg}, 0.15)
                if not draggingSlider then
                    Tween(Handle, {Size = UDim2.new(0, 16, 0, 16)}, 0.15)
                end
            end)

            local obj = {}
            function obj:SetValue(v)
                val = math.clamp(v, Min, Max)
                VLbl.Text = tostring(val)
                local fa = (val - Min) / (Max - Min)
                Tween(Fill,   {Size     = UDim2.new(fa, 0, 1, 0)}, 0.2)
                Tween(Handle, {Position = UDim2.new(fa, 0, 0.5, 0)}, 0.2)
            end
            function obj:GetValue() return val end
            return obj
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD DROPDOWN
        -- ─────────────────────────────────────────────
        function Tab:AddDropdown(dCfg)
            dCfg = dCfg or {}
            self._n = self._n + 1

            local opts     = dCfg.Options or {}
            local selected = dCfg.Default or (opts[1] or "None")
            local opened   = false

            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 42)
            F.BackgroundColor3 = self._T.ButtonBg
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            F.ClipsDescendants = false
            Corner(F, 8)
            Stroke(F, self._T.Stroke, 1, 0)
            F.Parent = TabScroll

            local DLbl = Instance.new("TextLabel")
            DLbl.Size               = UDim2.new(0.52, 0, 1, 0)
            DLbl.Position           = UDim2.new(0, 14, 0, 0)
            DLbl.BackgroundTransparency = 1
            DLbl.Text               = dCfg.Text or "Dropdown"
            DLbl.TextColor3         = self._T.Text
            DLbl.TextSize           = 13
            DLbl.Font               = Enum.Font.Gotham
            DLbl.TextXAlignment     = Enum.TextXAlignment.Left
            DLbl.ZIndex             = 15
            DLbl.Parent             = F

            -- Pill showing current value
            local Pill = Instance.new("Frame")
            Pill.Size             = UDim2.new(0, 124, 0, 28)
            Pill.Position         = UDim2.new(1, -136, 0.5, -14)
            Pill.BackgroundColor3 = self._T.TertiaryBg
            Pill.BorderSizePixel  = 0
            Pill.ZIndex           = 15
            Corner(Pill, 6)
            Stroke(Pill, self._T.Stroke, 1, 0.2)
            Pill.Parent = F

            local PillLbl = Instance.new("TextLabel")
            PillLbl.Size               = UDim2.new(1, -26, 1, 0)
            PillLbl.Position           = UDim2.new(0, 8, 0, 0)
            PillLbl.BackgroundTransparency = 1
            PillLbl.Text               = selected
            PillLbl.TextColor3         = self._T.Accent
            PillLbl.TextSize           = 12
            PillLbl.Font               = Enum.Font.Gotham
            PillLbl.TextXAlignment     = Enum.TextXAlignment.Left
            PillLbl.TextTruncate       = Enum.TextTruncate.AtEnd
            PillLbl.ZIndex             = 16
            PillLbl.Parent             = Pill

            local Chevron = Instance.new("TextLabel")
            Chevron.Size               = UDim2.new(0, 22, 1, 0)
            Chevron.Position           = UDim2.new(1, -24, 0, 0)
            Chevron.BackgroundTransparency = 1
            Chevron.Text               = "⌄"
            Chevron.TextColor3         = self._T.SubText
            Chevron.TextSize           = 14
            Chevron.Font               = Enum.Font.GothamBold
            Chevron.ZIndex             = 16
            Chevron.Parent             = Pill

            -- Dropdown list panel
            local List = Instance.new("Frame")
            List.Size             = UDim2.new(0, 134, 0, 0)
            List.Position         = UDim2.new(1, -136, 1, 6)
            List.BackgroundColor3 = self._T.DropdownBg
            List.BorderSizePixel  = 0
            List.ZIndex           = 60
            List.ClipsDescendants = true
            List.Visible          = false
            Corner(List, 8)
            Stroke(List, self._T.Stroke, 1, 0)
            List.Parent = F

            local ListLayout = Instance.new("UIListLayout")
            ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
            ListLayout.Padding   = UDim.new(0, 2)
            ListLayout.Parent    = List

            local ListPad = Instance.new("UIPadding")
            ListPad.PaddingTop    = UDim.new(0, 5)
            ListPad.PaddingBottom = UDim.new(0, 5)
            ListPad.PaddingLeft   = UDim.new(0, 5)
            ListPad.PaddingRight  = UDim.new(0, 5)
            ListPad.Parent        = List

            local function BuildList()
                for _, c in ipairs(List:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                for i, opt in ipairs(opts) do
                    local OBtn = Instance.new("TextButton")
                    OBtn.Size               = UDim2.new(1, 0, 0, 28)
                    OBtn.BackgroundColor3   = self._T.TertiaryBg
                    OBtn.BackgroundTransparency = opt == selected and 0 or 1
                    OBtn.Text               = opt
                    OBtn.TextColor3         = opt == selected and self._T.Accent or self._T.Text
                    OBtn.TextSize           = 12
                    OBtn.Font               = Enum.Font.Gotham
                    OBtn.BorderSizePixel    = 0
                    OBtn.ZIndex             = 61
                    OBtn.LayoutOrder        = i
                    Corner(OBtn, 5)
                    OBtn.Parent = List

                    OBtn.MouseEnter:Connect(function()
                        if opt ~= selected then
                            Tween(OBtn, {BackgroundTransparency = 0.6}, 0.1)
                        end
                    end)
                    OBtn.MouseLeave:Connect(function()
                        if opt ~= selected then
                            Tween(OBtn, {BackgroundTransparency = 1}, 0.1)
                        end
                    end)
                    OBtn.MouseButton1Click:Connect(function()
                        selected = opt
                        PillLbl.Text = opt
                        BuildList()
                        opened = false
                        Tween(List, {Size = UDim2.new(0, 134, 0, 0)}, 0.18)
                        .Completed:Connect(function() List.Visible = false end)
                        Tween(Chevron, {Rotation = 0}, 0.18)
                        if dCfg.Callback then task.spawn(dCfg.Callback, selected) end
                    end)
                end
            end
            BuildList()

            -- Click zone over entire row
            local DB = Instance.new("TextButton")
            DB.Size               = UDim2.new(1, 0, 1, 0)
            DB.BackgroundTransparency = 1
            DB.Text               = ""
            DB.ZIndex             = 17
            DB.Parent             = F

            DB.MouseButton1Click:Connect(function()
                opened = not opened
                if opened then
                    local h = math.min(#opts * 30 + 12, 164)
                    List.Visible = true
                    List.Size = UDim2.new(0, 134, 0, 0)
                    Tween(List, {Size = UDim2.new(0, 134, 0, h)}, 0.28, Enum.EasingStyle.Back)
                    Tween(Chevron, {Rotation = 180}, 0.2)
                else
                    Tween(List, {Size = UDim2.new(0, 134, 0, 0)}, 0.18)
                    .Completed:Connect(function() List.Visible = false end)
                    Tween(Chevron, {Rotation = 0}, 0.18)
                end
            end)
            F.MouseEnter:Connect(function() Tween(F, {BackgroundColor3 = self._T.ButtonHover}, 0.15) end)
            F.MouseLeave:Connect(function() Tween(F, {BackgroundColor3 = self._T.ButtonBg},    0.15) end)

            local obj = {}
            function obj:SetOptions(o) opts = o; BuildList() end
            function obj:GetSelected() return selected end
            function obj:SetSelected(s)
                selected = s; PillLbl.Text = s; BuildList()
            end
            return obj
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD KEYBIND
        -- ─────────────────────────────────────────────
        function Tab:AddKeybind(kCfg)
            kCfg = kCfg or {}
            self._n = self._n + 1

            local key      = kCfg.Default or Enum.KeyCode.Unknown
            local listening = false

            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 42)
            F.BackgroundColor3 = self._T.ButtonBg
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            Corner(F, 8)
            Stroke(F, self._T.Stroke, 1, 0)
            F.Parent = TabScroll

            local KLbl = Instance.new("TextLabel")
            KLbl.Size               = UDim2.new(0.58, 0, 1, 0)
            KLbl.Position           = UDim2.new(0, 14, 0, 0)
            KLbl.BackgroundTransparency = 1
            KLbl.Text               = kCfg.Text or "Keybind"
            KLbl.TextColor3         = self._T.Text
            KLbl.TextSize           = 13
            KLbl.Font               = Enum.Font.Gotham
            KLbl.TextXAlignment     = Enum.TextXAlignment.Left
            KLbl.ZIndex             = 15
            KLbl.Parent             = F

            local KBtn = Instance.new("TextButton")
            KBtn.Size               = UDim2.new(0, 84, 0, 26)
            KBtn.Position           = UDim2.new(1, -94, 0.5, -13)
            KBtn.BackgroundColor3   = self._T.TertiaryBg
            KBtn.Text               = key == Enum.KeyCode.Unknown and "None" or key.Name
            KBtn.TextColor3         = self._T.Accent
            KBtn.TextSize           = 11
            KBtn.Font               = Enum.Font.GothamBold
            KBtn.BorderSizePixel    = 0
            KBtn.ZIndex             = 16
            Corner(KBtn, 6)
            Stroke(KBtn, self._T.Stroke, 1, 0.25)
            KBtn.Parent = F

            KBtn.MouseButton1Click:Connect(function()
                if listening then return end
                listening = true
                KBtn.Text       = "..."
                KBtn.TextColor3 = self._T.SubText
                local conn
                conn = UserInputService.InputBegan:Connect(function(i, gp)
                    if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                    key             = i.KeyCode
                    KBtn.Text       = key.Name
                    KBtn.TextColor3 = self._T.Accent
                    listening       = false
                    conn:Disconnect()
                    if kCfg.Callback then task.spawn(kCfg.Callback, key) end
                end)
            end)

            -- Global press listener
            UserInputService.InputBegan:Connect(function(i, gp)
                if gp or listening then return end
                if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == key then
                    if kCfg.OnPress then task.spawn(kCfg.OnPress) end
                end
            end)

            local obj = {}
            function obj:GetKey() return key end
            return obj
        end

        -- ─────────────────────────────────────────────
        -- TAB : ADD TEXT INPUT
        -- ─────────────────────────────────────────────
        function Tab:AddInput(iCfg)
            iCfg = iCfg or {}
            self._n = self._n + 1

            local F = Instance.new("Frame")
            F.Size             = UDim2.new(1, 0, 0, 56)
            F.BackgroundColor3 = self._T.ButtonBg
            F.BorderSizePixel  = 0
            F.ZIndex           = 14
            F.LayoutOrder      = self._n
            Corner(F, 8)
            Stroke(F, self._T.Stroke, 1, 0)
            F.Parent = TabScroll

            local ILbl = Instance.new("TextLabel")
            ILbl.Size               = UDim2.new(1, -14, 0, 20)
            ILbl.Position           = UDim2.new(0, 14, 0, 7)
            ILbl.BackgroundTransparency = 1
            ILbl.Text               = iCfg.Text or "Input"
            ILbl.TextColor3         = self._T.Text
            ILbl.TextSize           = 12
            ILbl.Font               = Enum.Font.Gotham
            ILbl.TextXAlignment     = Enum.TextXAlignment.Left
            ILbl.ZIndex             = 15
            ILbl.Parent             = F

            local Box = Instance.new("TextBox")
            Box.Size               = UDim2.new(1, -28, 0, 24)
            Box.Position           = UDim2.new(0, 14, 1, -30)
            Box.BackgroundColor3   = self._T.TertiaryBg
            Box.Text               = iCfg.Default or ""
            Box.PlaceholderText    = iCfg.Placeholder or "Type here..."
            Box.TextColor3         = self._T.Text
            Box.PlaceholderColor3  = self._T.SubText
            Box.TextSize           = 12
            Box.Font               = Enum.Font.Gotham
            Box.BorderSizePixel    = 0
            Box.ClearTextOnFocus   = false
            Box.ZIndex             = 15
            Corner(Box, 5)
            local bStroke = Stroke(Box, self._T.Stroke, 1, 0.3)
            local bPad = Instance.new("UIPadding")
            bPad.PaddingLeft = UDim.new(0, 8)
            bPad.Parent = Box
            Box.Parent = F

            Box.Focused:Connect(function()
                Tween(Box, {BackgroundColor3 = self._T.Hover}, 0.15)
                bStroke.Color = self._T.Accent
            end)
            Box.FocusLost:Connect(function(enter)
                Tween(Box, {BackgroundColor3 = self._T.TertiaryBg}, 0.15)
                bStroke.Color = self._T.Stroke
                if iCfg.Callback then task.spawn(iCfg.Callback, Box.Text, enter) end
            end)

            local obj = {}
            function obj:GetText()  return Box.Text end
            function obj:SetText(t) Box.Text = t end
            return obj
        end

        return Tab
    end

    -- ════════════════════════════════════════════════════
    -- NOTIFICATIONS
    -- ════════════════════════════════════════════════════
    local notifIdx = 0
    function Window:Notify(nCfg)
        nCfg = nCfg or {}
        notifIdx = notifIdx + 1

        local nType    = nCfg.Type     or "Info"
        local dur      = nCfg.Duration or 4.5
        local accent   = T.NotifInfo
        local ico      = "ℹ"

        if nType == "Success" then accent = T.NotifSuccess; ico = "✓"
        elseif nType == "Warning" then accent = T.NotifWarning; ico = "⚠"
        elseif nType == "Error"   then accent = T.NotifError;   ico = "✕" end

        local NF = Instance.new("Frame")
        NF.Name             = "Notif_" .. notifIdx
        NF.Size             = UDim2.new(1, 0, 0, 72)
        NF.BackgroundColor3 = T.SecondaryBg
        NF.BackgroundTransparency = 0.08
        NF.BorderSizePixel  = 0
        NF.ZIndex           = 300
        NF.LayoutOrder      = notifIdx
        NF.Position         = UDim2.new(0, 40, 0, 0)   -- starts off-screen right
        Corner(NF, 10)
        Stroke(NF, T.Stroke, 1, 0)
        NF.Parent = NotifHolder

        -- Left accent bar
        local AB = Instance.new("Frame")
        AB.Size             = UDim2.new(0, 3, 1, -18)
        AB.Position         = UDim2.new(0, 10, 0.5, 0)
        AB.AnchorPoint      = Vector2.new(0, 0.5)
        AB.BackgroundColor3 = accent
        AB.BorderSizePixel  = 0
        AB.ZIndex           = 301
        Corner(AB, 2)
        AB.Parent = NF

        -- Icon badge
        local IB = Instance.new("TextLabel")
        IB.Size               = UDim2.new(0, 28, 0, 28)
        IB.Position           = UDim2.new(0, 20, 0.5, -14)
        IB.BackgroundColor3   = accent
        IB.BackgroundTransparency = 0.78
        IB.Text               = ico
        IB.TextColor3         = accent
        IB.TextSize           = 14
        IB.Font               = Enum.Font.GothamBold
        IB.ZIndex             = 302
        Corner(IB, 14)
        IB.Parent = NF

        -- Title
        local NT = Instance.new("TextLabel")
        NT.Size               = UDim2.new(1, -68, 0, 22)
        NT.Position           = UDim2.new(0, 56, 0, 12)
        NT.BackgroundTransparency = 1
        NT.Text               = nCfg.Title or nType
        NT.TextColor3         = T.Text
        NT.TextSize           = 13
        NT.Font               = Enum.Font.GothamBold
        NT.TextXAlignment     = Enum.TextXAlignment.Left
        NT.ZIndex             = 302
        NT.Parent             = NF

        -- Message
        local NM = Instance.new("TextLabel")
        NM.Size               = UDim2.new(1, -68, 0, 20)
        NM.Position           = UDim2.new(0, 56, 0, 34)
        NM.BackgroundTransparency = 1
        NM.Text               = nCfg.Message or ""
        NM.TextColor3         = T.SubText
        NM.TextSize           = 11
        NM.Font               = Enum.Font.Gotham
        NM.TextXAlignment     = Enum.TextXAlignment.Left
        NM.TextTruncate       = Enum.TextTruncate.AtEnd
        NM.ZIndex             = 302
        NM.Parent             = NF

        -- Progress bar
        local PBg = Instance.new("Frame")
        PBg.Size             = UDim2.new(1, -20, 0, 2)
        PBg.Position         = UDim2.new(0, 10, 1, -5)
        PBg.BackgroundColor3 = T.Stroke
        PBg.BorderSizePixel  = 0
        PBg.ZIndex           = 302
        Corner(PBg, 1)
        PBg.Parent = NF

        local PFill = Instance.new("Frame")
        PFill.Size             = UDim2.new(1, 0, 1, 0)
        PFill.BackgroundColor3 = accent
        PFill.BorderSizePixel  = 0
        PFill.ZIndex           = 303
        Corner(PFill, 1)
        PFill.Parent = PBg

        -- Slide-in
        Tween(NF, {Position = UDim2.new(0, 0, 0, 0)}, 0.32, Enum.EasingStyle.Back)
        -- Progress drain
        Tween(PFill, {Size = UDim2.new(0, 0, 1, 0)}, dur, Enum.EasingStyle.Linear)
        -- Slide-out + destroy
        task.delay(dur, function()
            Tween(NF, {Position = UDim2.new(0, 40, 0, 0), BackgroundTransparency = 1}, 0.28)
            .Completed:Connect(function() NF:Destroy() end)
        end)
    end

    -- ════════════════════════════════════════════════════
    -- SET THEME
    -- ════════════════════════════════════════════════════
    function Window:SetTheme(newT)
        for k, v in pairs(newT) do T[k] = v end
    end

    -- ════════════════════════════════════════════════════
    -- DESTROY
    -- ════════════════════════════════════════════════════
    function Window:Destroy()
        _pulseConn:Disconnect()
        Tween(WinFrame, {
            Size = UDim2.new(0, WIN_W, 0, 0),
            BackgroundTransparency = 1
        }, 0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        .Completed:Connect(function() ScreenGui:Destroy() end)
        Tween(FloatFrame, {BackgroundTransparency = 1}, 0.28)
        .Completed:Connect(function() FloatFrame:Destroy() end)
    end

    return Window
end