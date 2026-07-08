--!nonstrict
--[[
	Lobby.lua  (ModuleScript — ServerStorage/WorldBuilder)
	🏠 لوبي "الشبح المطارد":
	- منصة مركزية ثمانية الشكل + سماء مفتوحة
	- 10 بوابات مسارات (إطار بثيم المسار + لون الصعوبة 🟢🟡🔴)
	- ملعب باركور تدريبي صغير حوالين اللوبي ("مفيش لحظة ملل")
	- منصة تمثال البطل الأسبوعي الذهبية + شاشة "أخبار أشباحك"

	يبني في: workspace/Lobby/ { Geometry, Decor, Portals, Parkour, HeroPlinth, SpawnLocation }
]]

local WB = require(script.Parent.WorldBuilder)
local Palettes = require(script.Parent.ThemePalettes)
local WorldLayout = require(script.Parent.WorldLayout)

local GardenKit = require(script.Parent.kits.GardenKit)
local CityKit = require(script.Parent.kits.CityKit)
local FactoryKit = require(script.Parent.kits.FactoryKit)
local TempleKit = require(script.Parent.kits.TempleKit)

local Lobby = {}

local ORIGIN = WorldLayout.LOBBY_ORIGIN
local PLAT_RADIUS = 60

local THEME_KITS = {
	garden = GardenKit,
	city = CityKit,
	factory = FactoryKit,
	temple = TempleKit,
}

local function at(x, y, z, yawDeg)
	return ORIGIN * WB.cf(x, y, z, yawDeg)
end

-- ============================================================
-- 3.1 المنصة المركزية + الأرضية + الأجواء
-- ============================================================
local function buildCentralPlatform(geo, decor)
	-- قرص مركزي (أسطوانة مفلطحة)
	local disk = WB.cylinder({
		Name = "LobbyDisk",
		Size = Vector3.new(3, PLAT_RADIUS * 2, PLAT_RADIUS * 2),
		CFrame = at(0, -1.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Marble,
		Color = Color3.fromRGB(235, 235, 240),
		Parent = geo,
	})
	disk.CanCollide = true; disk.CanQuery = true; disk.CanTouch = true

	-- حلقة محيطية مضيئة
	local rim = WB.cylinder({
		Name = "LobbyRim",
		Size = Vector3.new(1, PLAT_RADIUS * 2 + 4, PLAT_RADIUS * 2 + 4),
		CFrame = at(0, -0.6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(90, 200, 255),
		Transparency = 0.35,
		Parent = decor,
	}, true)

	-- دائرة مركزية بشعار اللعبة
	local center = WB.decorPart({
		Name = "CenterEmblem",
		Size = Vector3.new(14, 0.2, 14),
		CFrame = at(0, 0.11, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(140, 120, 255),
		Transparency = 0.25,
		Parent = decor,
	})

	-- SpawnLocation
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = at(0, 0.5, 14)
	spawn.Anchored = true
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Color = Color3.fromRGB(80, 200, 120)
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = geo

	-- سحب ديكورية تحت اللوبي (إحساس التحليق)
	for i = 1, 6 do
		local ang = i * math.pi / 3
		GardenKit.cloud(decor, at(math.cos(ang) * 48, -14 - (i % 3) * 4, math.sin(ang) * 48), 1.4)
	end
	return disk
end

-- ============================================================
-- 3.2 بوابات المسارات العشرة
-- بوابة = قوس بثيم المسار + توهج بلون الصعوبة + لوحة اسم + Trigger
-- ============================================================
local function buildPortal(portalsFolder, decor, trackDef, angleDeg)
	local rad = math.rad(angleDeg)
	-- البوابة على محيط المنصة، بتبص للمركز
	local cf = at(math.cos(rad) * (PLAT_RADIUS - 8), 0, math.sin(rad) * (PLAT_RADIUS - 8), -angleDeg - 90)

	local m = WB.model("Portal_" .. trackDef.id, portalsFolder)
	m:SetAttribute("TrackId", trackDef.id)

	local pal = Palettes.get(trackDef.theme)
	local diffColor = Palettes.difficultyColor(trackDef.difficulty)

	-- منصة صغيرة أمام البوابة
	local pad = WB.geoPart({
		Name = "PortalPad",
		Size = Vector3.new(10, 0.6, 8),
		CFrame = cf * CFrame.new(0, 0.3, 3),
		Parent = m,
	})
	Palettes.apply(pad, pal.play.main)

	-- إطار البوابة (قائمتين + عارضة) بخامة الثيم
	local frameSpec = pal.play.alt or pal.play.main
	for _, side in ipairs({ -1, 1 }) do
		local post = WB.geoPart({
			Name = "PortalPost",
			Size = Vector3.new(1.6, 11, 1.6),
			CFrame = cf * CFrame.new(side * 5, 5.5, 0),
			Parent = m,
		})
		Palettes.apply(post, frameSpec)
	end
	local top = WB.geoPart({
		Name = "PortalTop",
		Size = Vector3.new(11.6, 1.6, 1.6),
		CFrame = cf * CFrame.new(0, 11.3, 0),
		Parent = m,
	})
	Palettes.apply(top, frameSpec)

	-- سطح البوابة المتوهج بلون الصعوبة
	local surface = WB.decorPart({
		Name = "PortalSurface",
		Size = Vector3.new(9.6, 10, 0.4),
		CFrame = cf * CFrame.new(0, 5.5, 0),
		Material = Enum.Material.Neon,
		Color = diffColor,
		Transparency = 0.45,
		Parent = m,
	})
	WB.pointLight(surface, diffColor, 18, 1.4)

	-- لوحة الاسم فوق البوابة
	local sign = WB.decorPart({
		Name = "PortalSign",
		Size = Vector3.new(11, 2.4, 0.5),
		CFrame = cf * CFrame.new(0, 13.4, 0),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(20, 22, 30),
		Parent = m,
	})
	WB.surfaceText(sign, Enum.NormalId.Back,
		string.format("%s %s", pal.emoji, trackDef.displayName), diffColor)

	-- Trigger الدخول
	local trigger = WB.triggerVolume({
		Name = "PortalTrigger",
		Size = Vector3.new(9, 10, 3),
		CFrame = cf * CFrame.new(0, 5, 0),
		Parent = m,
	})
	trigger:SetAttribute("TrackId", trackDef.id)

	-- لمسة ثيم جانبية
	local kit = THEME_KITS[trackDef.theme]
	if trackDef.theme == "garden" then
		kit.flowerBush(decor, cf * CFrame.new(7.5, 0, 2))
	elseif trackDef.theme == "city" then
		kit.streetLamp(decor, cf * CFrame.new(7.5, 0, 2), 1)
	elseif trackDef.theme == "factory" then
		kit.workLight(decor, cf * CFrame.new(7.5, 4, 2))
	elseif trackDef.theme == "temple" then
		kit.torch(decor, cf * CFrame.new(7.5, 0, 2), nil)
	end

	return m
end

local function buildPortals(portalsFolder, decor)
	-- 10 بوابات موزعة على قوسين جانبيين (نسيب الجنوب للسباون والشمال للتمثال)
	local angles = { 210, 240, 270, 300, 330, 30, 60, 90, 120, 150 }
	for i, trackDef in ipairs(WorldLayout.TRACKS) do
		buildPortal(portalsFolder, decor, trackDef, angles[i])
	end
end

-- ============================================================
-- 3.3 ملعب الباركور التدريبي (حلقة قفزات حوالين المنصة)
-- ============================================================
local function buildParkour(parkourFolder, decor)
	-- جزر قفز عائمة حول اللوبي على مستوى أخفض قليلًا — دايرة كاملة
	local hops = 14
	local R = PLAT_RADIUS + 14
	for i = 1, hops do
		local ang = (i / hops) * math.pi * 2
		local y = -2 + math.sin(i * 1.7) * 1.5 -- تموّج بسيط ≤3.5
		local size = 6 + (i % 3) * 2 -- 6-10 ستود (موبايل)
		local plat = WB.geoPart({
			Name = "HopIsland" .. i,
			Size = Vector3.new(size, 1.2, size),
			CFrame = at(math.cos(ang) * R, y, math.sin(ang) * R),
			Material = Enum.Material.Grass,
			Color = Color3.fromRGB(106, 190, 82),
			Parent = parkourFolder,
		})
		-- قاعدة ديكورية
		local base = WB.decorPart({
			Name = "HopBase" .. i,
			Size = Vector3.new(size * 0.6, 2.5, size * 0.6),
			CFrame = plat.CFrame * CFrame.new(0, -1.9, 0),
			Material = Enum.Material.Rock,
			Color = Color3.fromRGB(226, 224, 216),
			Parent = decor,
		})
	end

	-- جسرين وصول من المنصة الرئيسية لحلقة الباركور
	for _, ang in ipairs({ 0, 180 }) do
		local rad = math.rad(ang)
		local bridge = WB.geoPart({
			Name = "ParkourBridge" .. ang,
			Size = Vector3.new(4, 0.8, 16),
			CFrame = at(math.cos(rad) * (PLAT_RADIUS + 7), -1, math.sin(rad) * (PLAT_RADIUS + 7), -ang - 90)
				* CFrame.Angles(0, math.rad(90), 0),
			Material = Enum.Material.WoodPlanks,
			Color = Color3.fromRGB(168, 122, 76),
			Parent = parkourFolder,
		})
	end

	-- برج قفزات رأسي صغير (تدريب stairRise)
	local towerBase = at(0, 0, -PLAT_RADIUS - 26)
	for i = 1, 5 do
		local st = WB.geoPart({
			Name = "TowerStep" .. i,
			Size = Vector3.new(8 - i * 0.5, 1.2, 6),
			CFrame = towerBase * CFrame.new((i % 2 == 0) and 3 or -3, i * 3, -i * 4),
			Material = Enum.Material.Marble,
			Color = Color3.fromRGB(235, 235, 228),
			Parent = parkourFolder,
		})
	end
	-- قمة البرج: منصة مكافأة بصرية
	local peak = WB.geoPart({
		Name = "TowerPeak",
		Size = Vector3.new(8, 1.4, 8),
		CFrame = towerBase * CFrame.new(0, 18, -24),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 215, 0),
		Parent = parkourFolder,
	})
	WB.pointLight(peak, peak.Color, 16, 1.2)
end

-- ============================================================
-- 3.4 منصة تمثال البطل الأسبوعي + شاشة "أخبار أشباحك"
-- ============================================================
local function buildHeroPlinth(heroFolder, decor)
	local cf = at(0, 0, -PLAT_RADIUS + 16)

	-- قاعدة ذهبية ثلاثية الطبقات
	for i, size in ipairs({ 16, 12, 8 }) do
		local layer = WB.geoPart({
			Name = "PlinthLayer" .. i,
			Size = Vector3.new(size, 1.4, size),
			CFrame = cf * CFrame.new(0, (i - 1) * 1.4 + 0.7, 0),
			Material = Enum.Material.Metal,
			Color = Color3.fromRGB(212, 175, 55),
			Parent = heroFolder,
		})
	end

	-- منصة عرض التمثال (المكان اللي GhostStatueService بيبني فيه الرِج)
	local stand = WB.geoPart({
		Name = "HeroStand",
		Size = Vector3.new(6, 0.6, 6),
		CFrame = cf * CFrame.new(0, 4.5, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 230, 120),
		Transparency = 0.2,
		Parent = heroFolder,
	})
	stand:SetAttribute("IsHeroStatueAnchor", true)
	WB.pointLight(stand, Color3.fromRGB(255, 220, 120), 24, 2)

	-- عمودين شعلة على الجانبين
	TempleKit.torch(decor, cf * CFrame.new(-9, 4.2, 0), nil)
	TempleKit.torch(decor, cf * CFrame.new(9, 4.2, 0), nil)

	-- شاشة "أخبار أشباحك" خلف التمثال
	local screenBack = WB.decorPart({
		Name = "NewsScreenBody",
		Size = Vector3.new(18, 9, 0.8),
		CFrame = cf * CFrame.new(0, 9, -8),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(14, 16, 24),
		Parent = decor,
	})
	local screenFace = WB.decorPart({
		Name = "GhostNewsScreen",
		Size = Vector3.new(17, 8, 0.2),
		CFrame = cf * CFrame.new(0, 9, -7.5),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(30, 220, 200),
		Transparency = 0.1,
		Parent = decor,
	})
	screenFace:SetAttribute("IsGhostNewsScreen", true)
	WB.surfaceText(screenFace, Enum.NormalId.Front, "👻 أخبار أشباحك\nGhost News", Color3.fromRGB(10, 30, 32), 0.85)

	-- لوحة "بطل الأسبوع"
	local title = WB.decorPart({
		Name = "HeroTitle",
		Size = Vector3.new(10, 1.8, 0.4),
		CFrame = cf * CFrame.new(0, 6.4, 3.4),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(24, 20, 10),
		Parent = decor,
	})
	WB.surfaceText(title, Enum.NormalId.Back, "🏆 بطل الأسبوع", Color3.fromRGB(255, 215, 0))
end

-- ============================================================
-- الدالة الرئيسية
-- ============================================================
function Lobby.build()
	local old = workspace:FindFirstChild("Lobby")
	if old then old:Destroy() end

	local root = WB.folder("Lobby", workspace)
	local geo = WB.folder("Geometry", root)
	local decor = WB.folder("Decor", root)
	local portals = WB.folder("Portals", root)
	local parkour = WB.folder("Parkour", root)
	local hero = WB.folder("HeroPlinth", root)

	buildCentralPlatform(geo, decor)
	buildPortals(portals, decor)
	buildParkour(parkour, decor)
	buildHeroPlinth(hero, decor)

	-- KillFloor تحت اللوبي (السقوط من الباركور = رجوع)
	local kill = WB.triggerVolume({
		Name = "LobbyKillFloor",
		Size = Vector3.new(400, 20, 400),
		CFrame = ORIGIN * CFrame.new(0, -80, 0),
		Parent = root,
	})
	kill:SetAttribute("IsKillVolume", true)

	local parts = WB.countParts(root)
	print(("[Lobby] ✅ اكتمل البناء — Parts: %d · Portals: %d · Parkour hops: 14")
		:format(parts, #portals:GetChildren()))
	return root
end

return Lobby
