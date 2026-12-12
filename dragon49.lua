--==================================================
-- DRAGON HUB  |  UI อย่างเดียว (ยังไม่มีฟังก์ชัน)
--  - รันแล้ว UI จะยังไม่ขึ้น
--  - มือถือ: แตะ 3 นิ้วพร้อมกัน 2 ครั้ง เพื่อเปิด/ปิด
--  - คอม: กด RightControl เพื่อเปิด/ปิด
--  - ลากหน้าต่างได้ที่แถบด้านบน หรือไอคอนลูกศร 4 ทาง
--==================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "DragonHubUI"

--------------------------------------------------
-- ลบของเก่าที่อาจรันค้างอยู่
--------------------------------------------------
local parentGui = (gethui and gethui()) or CoreGui
pcall(function()
    for _, n in ipairs({ GUI_NAME, GUI_NAME .. "_Cursor" }) do
        local old = parentGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)
if getgenv and getgenv().DragonHubCleanup then
    pcall(getgenv().DragonHubCleanup)
end

local connections = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

--------------------------------------------------
-- สี / ขนาด
--------------------------------------------------
local C = {
    Bg        = Color3.fromRGB(22, 22, 22),
    Sidebar   = Color3.fromRGB(18, 18, 18),
    Line      = Color3.fromRGB(40, 40, 40),
    TabActive = Color3.fromRGB(34, 34, 34),
    Text      = Color3.fromRGB(235, 235, 235),
    SubText   = Color3.fromRGB(150, 150, 150),
    Red       = Color3.fromRGB(242, 96, 86),    -- แดงสวย
    Yellow    = Color3.fromRGB(248, 190, 66),   -- เหลืองทอง
    Green     = Color3.fromRGB(72, 226, 88),    -- เขียวสด
}
local W, H       = 760, 560
local SIDEBAR_W  = 250
local HEADER_H   = 60

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, ch in ipairs(children or {}) do ch.Parent = o end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, t) return new("UIStroke", { Color = col, Thickness = t or 1 }) end

--------------------------------------------------
-- ScreenGui + หน้าต่างหลัก
--------------------------------------------------
local ScreenGui = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, ScreenGui) end
ScreenGui.Parent = parentGui

local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W, H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.Bg,
    BorderSizePixel = 0,
    Visible = false,                 -- รันแล้วยังไม่ขึ้น
    ClipsDescendants = true,
    Parent = ScreenGui,
}, { corner(14), stroke(C.Line, 1) })

-- ย่อ/ขยายให้พอดีจอ (มือถือ)
local UIPrefs = { Size = 100, Locked = false }   -- Size = % ขนาดหน้าต่าง, Locked = ล็อกไม่ให้ลาก
local Scale = new("UIScale", { Parent = Main })
local function updateScale()
    local vp  = workspace.CurrentCamera.ViewportSize
    local fit = math.min((vp.X - 40) / W, (vp.Y - 40) / H)
    local base = math.clamp(fit, 0.45, 1.2)
    -- คูณตามที่ผู้ใช้ปรับ แต่ไม่ให้ใหญ่เกินจอ
    Scale.Scale = math.clamp(base * UIPrefs.Size / 100, 0.3, math.max(fit, 0.3))
end
updateScale()
connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)

--------------------------------------------------
-- แถบซ้าย (Sidebar)
--------------------------------------------------
local Sidebar = new("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, 0),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
    Parent = Main,
})
new("Frame", { -- เส้นแบ่งขวา
    Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ปุ่มไฟ 3 ดวง
local lights = new("Frame", {
    Size = UDim2.fromOffset(80, 16), Position = UDim2.fromOffset(16, 12),
    BackgroundTransparency = 1, Parent = Sidebar,
}, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 9) }) })
local function light(col)
    return new("TextButton", {
        Size = UDim2.fromOffset(16, 16), BackgroundColor3 = col, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, Parent = lights,
    }, { corner(8) })
end
-- เรียงเหมือนในรูป: เขียว | เหลือง | แดง
light(C.Green)
local MinBtn   = light(C.Yellow)
local CloseBtn = light(C.Red)

new("Frame", { -- เส้นใต้ปุ่มไฟ
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 40),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ชื่อสคริปต์
local TitleArea = new("Frame", {
    Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 41),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("TextLabel", {
    Text = "DRAGON HUB V.1", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Right,   -- ชิดขอบขวา
    BackgroundTransparency = 1, Size = UDim2.new(1, -14, 0, 22),       -- เว้นขอบ 14px
    Position = UDim2.fromOffset(0, 24), Parent = TitleArea,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 111),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- รายการแท็บ
local TabList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -112 - 80), Position = UDim2.fromOffset(0, 120),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    Parent = Sidebar,
}, {
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
})

-- โปรไฟล์ผู้เล่น
local Profile = new("Frame", {
    Size = UDim2.new(1, 0, 0, 80), Position = UDim2.new(0, 0, 1, -80),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("Frame", {
    Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Profile,
})
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(20, 18),
    BackgroundColor3 = C.TabActive, BorderSizePixel = 0, Image = "", Parent = Profile,
}, { corner(22) })
task.spawn(function()
    local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    if ok then Avatar.Image = img end
end)
new("TextLabel", {
    Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(74, 20), Parent = Profile,
})
new("TextLabel", {
    Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 16), Position = UDim2.fromOffset(74, 40), Parent = Profile,
})

--------------------------------------------------
-- ฝั่งขวา: หัวข้อ + พื้นที่เนื้อหา (ว่างไว้ก่อน)
--------------------------------------------------
local Right = new("Frame", {
    Size = UDim2.new(1, -SIDEBAR_W, 1, 0), Position = UDim2.fromOffset(SIDEBAR_W, 0),
    BackgroundTransparency = 1, Parent = Main,
})
local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1, Parent = Right,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Header,
})
local PageTitle = new("TextLabel", {
    Text = "", Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = C.SubText,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(24, 0), Parent = Header,
})

-- ไอคอนลาก (ลูกศร 4 ทาง วาดจากเส้น)
local MoveIcon = new("Frame", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -46, 0.5, -14),
    BackgroundTransparency = 1, Parent = Header,
})
new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })
new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })

local Content = new("Frame", {
    Size = UDim2.new(1, 0, 1, -HEADER_H), Position = UDim2.fromOffset(0, HEADER_H),
    BackgroundTransparency = 1, Parent = Right,
})
-- เส้นแบ่งกลาง ซ้าย | ขวา
new("Frame", {
    Size = UDim2.new(0, 1, 1, -32), Position = UDim2.new(0.5, 0, 0, 16),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, ZIndex = 2, Parent = Content,
})

--------------------------------------------------
-- ระบบแท็บ
--------------------------------------------------
local Tabs, current = {}, nil
local order = 0

local function separator()
    order += 1
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
        LayoutOrder = order, Parent = TabList,
    }, {
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 6),
            BackgroundColor3 = C.Line, BorderSizePixel = 0 }),
    })
end

local function selectTab(tab)
    for _, t in ipairs(Tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        TweenService:Create(t.Button, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        t.Label.TextColor3 = on and C.Text or C.SubText
        t.Icon.TextColor3  = on and C.Text or C.SubText
    end
    current = tab
    PageTitle.Text = tab.Name
end

local function addTab(name, icon)
    order += 1
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.TabActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, LayoutOrder = order, Parent = TabList,
    }, { corner(12) })
    local ic = new("TextLabel", {
        Text = icon, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.SubText,
        BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 52),
        Position = UDim2.fromOffset(14, 0), Parent = btn,
    })
    local lb = new("TextLabel", {
        Text = name, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(52, 0), Parent = btn,
    })

    -- หน้าว่างของแท็บนี้ มีคอลัมน์ซ้าย/ขวาเตรียมไว้ใส่ฟังก์ชันทีหลัง
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        Visible = false, Parent = Content,
    }, { new("UIPadding", {
        PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
    }) })
    local function column(x)
        return new("Frame", {
            Size = UDim2.new(0.5, -16, 0, 0), Position = UDim2.new(x, x == 0 and 0 or 16, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page,
        }, { new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end

    local tab = { Name = name, Button = btn, Label = lb, Icon = ic, Page = page,
                  Left = column(0), Right = column(0.5) }
    table.insert(Tabs, tab)
    connect(btn.MouseButton1Click, function() selectTab(tab) end)
    return tab
end

-- หัวข้อทั้งหมด
-- ถ้าจะเพิ่มทีหลัง ใช้แบบนี้:
--   T.ชื่อ = addTab("ชื่อหัวข้อ", "ไอคอน")
--   separator()          -- เส้นคั่น
local T = {}
T.Home = addTab("หน้าหลัก", "🏠")
T.Settings = addTab("การตั้งค่า", "⚙️")
selectTab(T.Home)

--------------------------------------------------
-- ชิ้นส่วน UI: การ์ด / สวิตช์ / สไลเดอร์ / ช่องสี
--------------------------------------------------
local CARD_BG  = Color3.fromRGB(27, 27, 27)
local TRACK    = Color3.fromRGB(45, 45, 45)
local RAINBOW  = (function()
    local k = {}
    for i = 0, 6 do
        table.insert(k, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
    end
    return ColorSequence.new(k)
end)()

local function card(tab, side, title)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = CARD_BG, BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = tab[side],
    }, {
        corner(12), stroke(C.Line, 1),
        new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    new("TextLabel", {
        Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0, Parent = f,
    })
    return { Frame = f, Page = tab.Page, Order = 0 }
end

local function nextOrder(cd) cd.Order += 1 return cd.Order end

-- สวิตช์เปิด/ปิด
local function toggle(cd, text, default, onChange)
    local row = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -60, 1, 0), Parent = row,
    })
    local track = new("Frame", {
        Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -48, 0.5, -13),
        BackgroundColor3 = TRACK, BorderSizePixel = 0, Parent = row,
    }, { corner(13) })
    local knob = new("Frame", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.fromRGB(110, 110, 110), BorderSizePixel = 0, Parent = track,
    }, { corner(10) })

    local value = default
    local function set(v)
        value = v
        local ti = TweenInfo.new(0.15)
        TweenService:Create(knob, ti, {
            Position = v and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = v and Color3.new(1, 1, 1) or Color3.fromRGB(110, 110, 110),
        }):Play()
        TweenService:Create(track, ti, {
            BackgroundColor3 = v and Color3.fromRGB(80, 80, 80) or TRACK,
        }):Play()
        onChange(v)
    end
    connect(row.MouseButton1Click, function() set(not value) end)
    set(default)
    return set
end

-- สไลเดอร์ (rainbowBar = true จะเป็นแถบสีรุ้งไว้เลือกสี)
local function slider(cd, text, minV, maxV, default, fmt, onChange, rainbowBar)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 0, 18), Parent = holder,
    })
    local valLb = new("TextLabel", {
        Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(56, 18), Position = UDim2.new(1, -56, 0, 0), Parent = holder,
    })
    local bar = new("Frame", {
        Size = UDim2.new(1, -12, 0, 8), Position = UDim2.fromOffset(6, 30),
        BackgroundColor3 = rainbowBar and Color3.new(1, 1, 1) or TRACK,
        BorderSizePixel = 0, Parent = holder,
    }, { corner(4) })
    local fill
    if rainbowBar then
        new("UIGradient", { Color = RAINBOW, Parent = bar })
    else
        fill = new("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(200, 200, 200),
            BorderSizePixel = 0, Parent = bar,
        }, { corner(4) })
    end
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Parent = bar,
    }, { corner(9), stroke(Color3.fromRGB(20, 20, 20), 2) })
    -- พื้นที่แตะใหญ่ขึ้น กดง่ายบนมือถือ
    local hit = new("TextButton", {
        Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 16, 0, 32),
        Position = UDim2.fromOffset(-8, -12), Parent = bar,
    })

    local function set(v, silent)
        v = math.clamp(math.floor(v + 0.5), minV, maxV)
        local a = (v - minV) / (maxV - minV)
        knob.Position = UDim2.fromScale(a, 0.5)
        if fill then fill.Size = UDim2.fromScale(a, 1) end
        valLb.Text = fmt(v)
        if not silent then onChange(v) end
    end
    local function fromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(minV + a * (maxV - minV))
    end

    local active
    connect(hit.InputBegan, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        active = i
        cd.Page.ScrollingEnabled = false
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputChanged, function(i)
        if not active then return end
        if active.UserInputType == Enum.UserInputType.Touch then
            if i ~= active then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputEnded, function(i)
        if active and (i == active or i.UserInputType == Enum.UserInputType.MouseButton1) then
            active = nil
            cd.Page.ScrollingEnabled = true
        end
    end)

    set(default, true)
    return set
end

--------------------------------------------------
-- เคอร์เซอร์เมาส์
--------------------------------------------------
local Cursor = {
    Enabled = false,                 -- รันแล้วปิดไว้ก่อน
    Color   = Color3.new(1, 1, 1),
    Rainbow = false,
    Speed   = 3,
    Size    = 32,
}

local CursorGui = new("ScreenGui", {
    Name = GUI_NAME .. "_Cursor", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 1000, Parent = parentGui,
})
local CursorImg = new("ImageLabel", {
    Image = "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(64, 64), Visible = false, ZIndex = 10, Parent = CursorGui,
})

local CursorCard = card(T.Settings, "Left", "เคอร์เซอร์เมาส์")

toggle(CursorCard, "เปิดเคอร์เซอร์", false, function(v)
    Cursor.Enabled = v
    -- แสดงเคอร์เซอร์เฉพาะตอนเปิดใช้งาน และ UI เปิดอยู่เท่านั้น
    CursorImg.Visible = v and Main.Visible
    if not (v and Main.Visible) then UserInputService.MouseIconEnabled = true end
end)

-- แถว "สี" + วงกลมแสดงสีปัจจุบัน
local colorRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
    LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
})
new("TextLabel", {
    Text = "สี", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 1, 0), Parent = colorRow,
})
local Preview = new("Frame", {
    Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -22, 0, 0),
    BackgroundColor3 = Cursor.Color, BorderSizePixel = 0, Parent = colorRow,
}, { corner(11), stroke(C.Line, 1) })

-- ช่องสีสำเร็จรูป + สายรุ้ง
local swatchGrid = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
}, { new("UIGridLayout", {
    CellSize = UDim2.fromOffset(26, 26), CellPadding = UDim2.fromOffset(7, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}) })

local PRESETS = {
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 60, 60),  Color3.fromRGB(255, 150, 40),
    Color3.fromRGB(255, 230, 50),  Color3.fromRGB(60, 220, 90),  Color3.fromRGB(50, 220, 230),
    Color3.fromRGB(60, 120, 255),  Color3.fromRGB(150, 80, 255), Color3.fromRGB(255, 90, 200),
    Color3.fromRGB(120, 120, 120), Color3.fromRGB(10, 10, 10),
}
local swatchStrokes = {}
local function markSwatch(sel)
    for s, st in pairs(swatchStrokes) do
        st.Color = (s == sel) and Color3.new(1, 1, 1) or C.Line
        st.Thickness = (s == sel) and 2 or 1
    end
end
local function makeSwatch(col, isRainbow, order)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = isRainbow and Color3.new(1, 1, 1) or col,
        LayoutOrder = order, Parent = swatchGrid,
    }, { corner(13) })
    if isRainbow then new("UIGradient", { Color = RAINBOW, Rotation = 45, Parent = b }) end
    swatchStrokes[b] = stroke(C.Line, 1)
    swatchStrokes[b].Parent = b
    connect(b.MouseButton1Click, function()
        Cursor.Rainbow = isRainbow
        if not isRainbow then Cursor.Color = col end
        markSwatch(b)
    end)
    return b
end
local firstSwatch
for i, col in ipairs(PRESETS) do
    local b = makeSwatch(col, false, i)
    if i == 1 then firstSwatch = b end
end
makeSwatch(nil, true, #PRESETS + 1)   -- ช่องสายรุ้ง
markSwatch(firstSwatch)

-- เลือกสีเองได้ทุกสีจากแถบสีรุ้ง
slider(CursorCard, "ปรับสีเอง", 0, 360, 0, function(v) return v .. "°" end, function(v)
    Cursor.Rainbow = false
    Cursor.Color = Color3.fromHSV(v / 360, 1, 1)
    markSwatch(nil)
end, true)

slider(CursorCard, "ความเร็วสายรุ้ง", 1, 10, Cursor.Speed, tostring, function(v)
    Cursor.Speed = v
end)

slider(CursorCard, "ขนาด", 16, 64, Cursor.Size, function(v) return v .. "px" end, function(v)
    Cursor.Size = v
end)

connect(game:GetService("RunService").RenderStepped, function()
    local col = Cursor.Rainbow
        and Color3.fromHSV((os.clock() * Cursor.Speed * 0.1) % 1, 1, 1)
        or Cursor.Color
    Preview.BackgroundColor3 = col
    -- ถ้า UI ถูกปิด -> ซ่อนเคอร์เซอร์ที่เราทำ และคืนเคอร์เซอร์เดิมของเกม
    if not (Cursor.Enabled and Main.Visible) then
        if CursorImg.Visible then CursorImg.Visible = false end
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
        return
    end
    CursorImg.Visible = true
    UserInputService.MouseIconEnabled = false
    local pos = UserInputService:GetMouseLocation()
    CursorImg.Position = UDim2.fromOffset(pos.X, pos.Y)
    CursorImg.Size = UDim2.fromOffset(Cursor.Size * 2, Cursor.Size * 2)
    CursorImg.ImageColor3 = col
end)

--------------------------------------------------
-- กันโปรดีดออกแมพ (Anti-Fling)
--------------------------------------------------
local RunService = game:GetService("RunService")

local AntiFling = {
    Enabled    = true,    -- รันแล้วเปิดไว้เลย
    MaxLinear  = 300,     -- ความเร็วเกินนี้ = โดนดีด
    MaxAngular = 100,     -- หมุนเร็วเกินนี้ = โดนดีด
    LastSafe   = nil,     -- ตำแหน่งปลอดภัยล่าสุด
    LastSave   = 0,
    Hum        = nil,
}

local function getChar()
    local ch   = LocalPlayer.Character
    local hum  = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    return hum, root
end

-- ปิดท่าล้ม/แร็กดอลตอนเปิดระบบ เพื่อไม่ให้ตัวเราม้วนไปกับแรงดีด
local function setRagdollStates(hum, enabled)
    if not hum then return end
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled) end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled) end)
end

local function setAntiFling(v)
    AntiFling.Enabled  = v
    AntiFling.LastSafe = nil
    AntiFling.Hum      = nil
    local hum = getChar()
    setRagdollStates(hum, not v)
end

-- 1) ไม่ชนผู้เล่นคนอื่น (ฝั่งเรา) คนที่พุ่งมาจะทะลุตัวเราแทนที่จะดีดเรา
connect(RunService.Stepped, function()
    if not AntiFling.Enabled then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- 2) ถ้าโดนดีดแรงผิดปกติ -> หยุดความเร็ว + วาร์ปกลับตำแหน่งปลอดภัย
connect(RunService.Heartbeat, function()
    if not AntiFling.Enabled then return end
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 then return end

    if hum ~= AntiFling.Hum then
        AntiFling.Hum = hum
        AntiFling.LastSafe = nil
        setRagdollStates(hum, false)
    end

    local lin = root.AssemblyLinearVelocity.Magnitude
    local ang = root.AssemblyAngularVelocity.Magnitude
    local fellOut = root.Position.Y < workspace.FallenPartsDestroyHeight + 30

    if lin > AntiFling.MaxLinear or ang > AntiFling.MaxAngular or fellOut then
        root.AssemblyLinearVelocity  = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if AntiFling.LastSafe then
            root.CFrame = AntiFling.LastSafe
        end
        return
    end

    local now = os.clock()
    if now - AntiFling.LastSave > 0.2 and lin < AntiFling.MaxLinear * 0.5 then
        AntiFling.LastSave = now
        AntiFling.LastSafe = root.CFrame
    end
end)

local AntiCard = card(T.Settings, "Right", "กันโปรดีดออกแมพ")
toggle(AntiCard, "เปิดกันโปรดีดออกแมพ", true, setAntiFling)
new("TextLabel", {
    Text = "กันคนอื่นหวี่ง/ดีดเราออกแมพ ถ้าโดนแรงผิดปกติจะหยุดตัวและพากลับจุดเดิม",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AntiCard), Parent = AntiCard.Frame,
})

--------------------------------------------------
-- ปรับ UI: ขนาด + ล็อก/ปลดล็อกตำแหน่ง
--------------------------------------------------
local UICard = card(T.Settings, "Right", "ปรับ UI")

-- ขนาดจะมีผลตอนปล่อยนิ้ว/เมาส์ (กันสไลเดอร์สั่นเพราะหน้าต่างขยายตามระหว่างลาก)
local pendingSize
slider(UICard, "ขนาด UI", 50, 150, UIPrefs.Size, function(v) return v .. "%" end, function(v)
    pendingSize = v
end)
connect(UserInputService.InputEnded, function(i)
    if pendingSize and (i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch) then
        UIPrefs.Size = pendingSize
        pendingSize = nil
        updateScale()
    end
end)

toggle(UICard, "ล็อก UI (ห้ามลากย้าย)", false, function(v)
    UIPrefs.Locked = v
end)

--------------------------------------------------
-- พื้นหลัง UI เป็นรูป (รูปฝังอยู่ในสคริปต์นี้เลย ไม่ต้องอัปโหลด)
--------------------------------------------------
-- ถ้าอยากใช้รูปอื่น: อัปโหลดเป็น Image บน Roblox แล้วใส่ "rbxassetid://เลขไอดี" ตรงนี้
local BG_ASSET_ID = ""

local BG_B64 = [=[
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
]=]

local function b64decode(s)
    s = s:gsub("%s+", "")
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = { [61] = 0 }   -- "=" ถือเป็น 0
    for i = 1, 64 do lookup[string.byte(chars, i)] = i - 1 end
    local pad = (s:sub(-2) == "==") and 2 or (s:sub(-1) == "=" and 1 or 0)
    local out, n = {}, 0
    for i = 1, #s, 4 do
        local a, b, c, d = string.byte(s, i, i + 3)
        local v = lookup[a] * 262144 + lookup[b] * 4096 + lookup[c] * 64 + lookup[d]
        n += 1
        out[n] = string.char(v // 65536, (v // 256) % 256, v % 256)
    end
    local res = table.concat(out)
    return pad > 0 and res:sub(1, #res - pad) or res
end

local function loadBgAsset()
    if BG_ASSET_ID ~= "" then return BG_ASSET_ID end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and getAsset) then return nil end   -- executor ไม่รองรับ
    local ok, res = pcall(function()
        writefile("dragonhub_bg.jpg", b64decode(BG_B64))
        return getAsset("dragonhub_bg.jpg")
    end)
    return ok and res or nil
end

local BG = { Enabled = true, Bright = 30 }   -- Bright = ความสว่างของรูป (%)

local BgImg = new("ImageLabel", {
    Name = "Background", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Crop, ZIndex = 0, Visible = false, Parent = Main,
}, { corner(14) })

local bgReady = false
function BG.Apply()
    local show = BG.Enabled and bgReady
    BgImg.Visible = show
    local g = math.floor(255 * BG.Bright / 100)
    BgImg.ImageColor3 = Color3.fromRGB(g, g, g)
    Sidebar.BackgroundTransparency = show and 0.35 or 0
end
BG.Apply()

task.spawn(function()
    local asset = loadBgAsset()
    if asset then
        BgImg.Image = asset
        bgReady = true
    end
    BG.Apply()
end)

local BgCard = card(T.Settings, "Right", "พื้นหลัง UI")
toggle(BgCard, "เปิดรูปพื้นหลัง", true, function(v)
    BG.Enabled = v
    BG.Apply()
end)
slider(BgCard, "ความสว่างรูป", 5, 80, BG.Bright, function(v) return v .. "%" end, function(v)
    BG.Bright = v
    BG.Apply()
end)

--------------------------------------------------
-- AFK: กันเด้งออกเซิร์ฟ (Roblox เตะคนที่ไม่ขยับประมาณ 20 นาที)
--------------------------------------------------
local AFK = { Enabled = true }   -- รันแล้วเปิดไว้เลย

connect(LocalPlayer.Idled, function()
    if not AFK.Enabled then return end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

local AFKCard = card(T.Settings, "Right", "AFK")
toggle(AFKCard, "เปิดกันเด้งออกเซิร์ฟ", true, function(v)
    AFK.Enabled = v
end)
new("TextLabel", {
    Text = "ยืน AFK ได้นาน ๆ โดยไม่โดนเตะเพราะไม่ขยับ (กันได้เฉพาะระบบเตะของ Roblox)",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AFKCard), Parent = AFKCard.Frame,
})

--------------------------------------------------
-- เปิด/ปิด UI
--------------------------------------------------
local function setVisible(v) Main.Visible = v end
local function toggleUI() setVisible(not Main.Visible) end

connect(CloseBtn.MouseButton1Click, function() setVisible(false) end)
connect(MinBtn.MouseButton1Click,   function() setVisible(false) end)

connect(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightControl then toggleUI() end
end)

--------------------------------------------------
-- ลากหน้าต่าง (ระบบเดียว ไม่เด้ง)
--------------------------------------------------
do
    local dragging, dragInput, startPos, startMouse

    local function clampPos(x, y)
        local vp = ScreenGui.AbsoluteSize
        local sz = Main.AbsoluteSize
        x = math.clamp(x, sz.X / 2, math.max(sz.X / 2, vp.X - sz.X / 2))
        y = math.clamp(y, sz.Y / 2, math.max(sz.Y / 2, vp.Y - sz.Y / 2))
        return x, y
    end

    local function beginDrag(i)
        if dragging or UIPrefs.Locked then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging, dragInput = true, i
        local abs = Main.AbsolutePosition - ScreenGui.AbsolutePosition + Main.AbsoluteSize / 2
        startPos = abs
        startMouse = Vector2.new(i.Position.X, i.Position.Y)
    end

    connect(Header.InputBegan, beginDrag)
    connect(TitleArea.InputBegan, beginDrag)

    connect(UserInputService.InputChanged, function(i)
        if not dragging then return end
        if dragInput.UserInputType == Enum.UserInputType.Touch then
            if i ~= dragInput then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local d = Vector2.new(i.Position.X, i.Position.Y) - startMouse
        local x, y = clampPos(startPos.X + d.X, startPos.Y + d.Y)
        Main.Position = UDim2.fromOffset(x, y)
    end)

    connect(UserInputService.InputEnded, function(i)
        if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
        end
    end)
end

--------------------------------------------------
-- แตะ 3 นิ้ว "พร้อมกัน" 2 ครั้ง เพื่อเปิด/ปิด (มือถือ)
--------------------------------------------------
do
    local REQUIRED_FINGERS = 3
    local REQUIRED_TAPS    = 2
    local SIMUL_WINDOW     = 0.2   -- นิ้วทั้ง 3 ต้องแตะลงภายในเวลานี้
    local MAX_HOLD         = 0.5   -- นิ้วที่นับเป็น "แตะ" ต้องปล่อยภายในเวลานี้
    local TAP_GAP          = 1.0   -- เวลาสูงสุดระหว่างการแตะ 3 นิ้วรอบที่ 1 กับ 2

    -- นิ้วที่ค้างอยู่ (เช่น นิ้วที่เดินด้วยจอยสติ๊ก) จะไม่ถูกนับ เพราะไม่ใช่การ "แตะ"
    -- นับเฉพาะนิ้วที่แตะแล้วปล่อยเร็ว จึงแตะ 3 นิ้วระหว่างเดินได้
    local down = {}            -- [input] = เวลาที่แตะลง (นิ้วที่ยังไม่ปล่อย)
    local taps = {}            -- { start = เวลาที่แตะลง } ของนิ้วที่แตะเร็วและปล่อยแล้ว
    local tapCount, lastTap = 0, 0

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        down[input] = os.clock()
    end)

    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        local startT = down[input]
        down[input] = nil
        if not startT then return end

        local now = os.clock()
        if now - startT > MAX_HOLD then return end   -- ค้างนาน = นิ้วเดิน/ลาก ไม่ใช่การแตะ
        table.insert(taps, { start = startT })

        -- ทิ้งการแตะเก่า
        for i = #taps, 1, -1 do
            if now - taps[i].start > 2 then table.remove(taps, i) end
        end

        -- ยังมีนิ้วที่เพิ่งแตะลงพร้อมกันและยังไม่ปล่อย -> รอให้ปล่อยครบก่อนค่อยนับ
        for _, t in pairs(down) do
            if math.abs(t - startT) <= SIMUL_WINDOW then return end
        end

        -- รวมนิ้วที่แตะลงพร้อมกัน (ภายใน SIMUL_WINDOW)
        local group = {}
        for i, tp in ipairs(taps) do
            if math.abs(tp.start - startT) <= SIMUL_WINDOW then table.insert(group, i) end
        end
        for k = #group, 1, -1 do table.remove(taps, group[k]) end

        if #group ~= REQUIRED_FINGERS then
            tapCount = 0
            return
        end

        if now - lastTap > TAP_GAP then tapCount = 0 end
        lastTap = now
        tapCount += 1
        if tapCount >= REQUIRED_TAPS then
            tapCount = 0
            toggleUI()
        end
    end)
end

--------------------------------------------------
-- เก็บกวาดเมื่อรันซ้ำ
--------------------------------------------------
local function cleanup()
    pcall(setAntiFling, false)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() ScreenGui:Destroy() end)
    pcall(function() CursorGui:Destroy() end)
    UserInputService.MouseIconEnabled = true
end
if getgenv then getgenv().DragonHubCleanup = cleanup end

-- ไว้ใช้ตอนเพิ่มฟังก์ชันทีหลัง: T.<ชื่อ>.Left / T.<ชื่อ>.Right คือคอลัมน์ซ้าย/ขวาของแต่ละแท็บ
return T
