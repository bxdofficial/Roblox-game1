--!nonstrict
--[[
	CityKit.lua  (ModuleScript — ServerStorage/WorldBuilder/kits)
	🌃 طقم بناء "مدينة النيون" — أسطح مباني ليلية، لافتات نيون،
	وحدات تكييف، جسور معدنية، أعمدة إنارة.
]]

local WB = require(script.Parent.Parent.WorldBuilder)
local Palettes = require(script.Parent.Parent.ThemePalettes)

local P = Palettes.city
local Kit = {}

local NEONS = { "neonBlue", "neonPurple", "neonPink" }

local function neonSpec(i)
	return P.decor[NEONS[((i or 1) - 1) % #NEONS + 1]]
end

-- ============================================================
-- سطح مبنى (منصة لعب) + جسم المبنى ديكوري تحته + حافة (Parapet)
-- ============================================================
function Kit.rooftop(geoParent, decorParent, cf, width, depth, bodyHeight)
	width = width or 16
	depth = depth or 16
	bodyHeight = bodyHeight or 24
	local m = WB.model("Rooftop", geoParent)

	local top = WB.geoPart({
		Name = "RoofTop",
		Size = Vector3.new(width, 1.4, depth),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(top, P.play.main)

	-- جسم المبنى (ديكور — تحت السطح)
	local body = WB.decorPart({
		Name = "BuildingBody",
		Size = Vector3.new(width - 1, bodyHeight, depth - 1),
		CFrame = cf * CFrame.new(0, -bodyHeight / 2 - 0.7, 0),
		Parent = decorParent,
	})
	Palettes.apply(body, P.decor.building)
	-- شبابيك مضيئة (شريطين Neon)
	for i = 1, 2 do
		local win = WB.decorPart({
			Name = "WindowStrip" .. i,
			Size = Vector3.new(width - 3, 1.2, 0.2),
			CFrame = cf * CFrame.new(0, -4 - (i - 1) * 6, -(depth - 1) / 2 - 0.05),
			Transparency = 0.15,
			Parent = decorParent,
		})
		Palettes.apply(win, neonSpec(i))
	end

	-- حافة السطح (Geometry منخفضة — تمنع السقوط العرضي على الأطراف الجانبية)
	for _, side in ipairs({ -1, 1 }) do
		local parapet = WB.geoPart({
			Name = "Parapet",
			Size = Vector3.new(1, 1.6, depth),
			CFrame = cf * CFrame.new(side * (width / 2 - 0.5), 1.5, 0),
			Parent = m,
		})
		Palettes.apply(parapet, P.play.alt)
	end
	return top, m
end

-- ============================================================
-- لافتة نيون (لوحة + إطار مضيء + PointLight)
-- ============================================================
function Kit.neonSign(decorParent, cf, text, colorIndex, w, h)
	w = w or 8
	h = h or 4
	local m = WB.model("NeonSign", decorParent)
	local spec = neonSpec(colorIndex)
	local board = WB.decorPart({
		Name = "SignBoard",
		Size = Vector3.new(w, h, 0.5),
		CFrame = cf,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(16, 16, 22),
		Parent = m,
	})
	local frame = WB.decorPart({
		Name = "SignFrame",
		Size = Vector3.new(w + 0.5, h + 0.5, 0.3),
		CFrame = cf * CFrame.new(0, 0, 0.15),
		Transparency = 0.1,
		Parent = m,
	})
	Palettes.apply(frame, spec)
	if text then
		WB.surfaceText(board, Enum.NormalId.Front, text, spec.Color)
	end
	WB.pointLight(frame, spec.Color, 16, 1.6)
	return m
end

-- ============================================================
-- وحدة تكييف (AC Unit) — عائق منخفض حقيقي على السطح (Geometry)
-- ============================================================
function Kit.acUnit(geoParent, cf, scale)
	scale = scale or 1
	local m = WB.model("ACUnit", geoParent)
	local box = WB.geoPart({
		Name = "ACBox",
		Size = Vector3.new(4, 3, 3) * scale,
		CFrame = cf * CFrame.new(0, 1.5 * scale, 0),
		Parent = m,
	})
	Palettes.apply(box, P.play.metal)
	local fan = WB.cylinder({
		Name = "ACFan",
		Size = Vector3.new(0.3, 2.2 * scale, 2.2 * scale),
		CFrame = cf * CFrame.new(0, 1.5 * scale, -1.55 * scale) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.Metal,
		Color = Color3.fromRGB(30, 30, 34),
		Parent = m,
	}, true)
	return box, m
end

-- ============================================================
-- جسر معدني بين سطحين (Geometry)
-- ============================================================
function Kit.metalBridge(geoParent, decorParent, cf, width, length)
	width = width or 5
	length = length or 16
	local m = WB.model("MetalBridge", geoParent)
	local deck = WB.geoPart({
		Name = "BridgeDeck",
		Size = Vector3.new(width, 0.6, length),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(deck, P.play.metal)
	-- حواف نيون إرشادية
	for _, side in ipairs({ -1, 1 }) do
		local edge = WB.decorPart({
			Name = "BridgeEdge",
			Size = Vector3.new(0.3, 0.3, length),
			CFrame = cf * CFrame.new(side * (width / 2 - 0.15), 0.45, 0),
			Transparency = 0.2,
			Parent = decorParent,
		})
		Palettes.apply(edge, P.decor.neonBlue)
	end
	return deck, m
end

-- ============================================================
-- عمود إنارة شارع (ديكور + PointLight)
-- ============================================================
function Kit.streetLamp(decorParent, cf, colorIndex)
	local m = WB.model("StreetLamp", decorParent)
	local pole = WB.decorPart({
		Name = "LampPole",
		Size = Vector3.new(0.5, 9, 0.5),
		CFrame = cf * CFrame.new(0, 4.5, 0),
		Parent = m,
	})
	Palettes.apply(pole, P.decor.metalDark)
	local head = WB.decorPart({
		Name = "LampHead",
		Size = Vector3.new(1.4, 0.5, 1.4),
		CFrame = cf * CFrame.new(0, 9.2, 0),
		Transparency = 0.1,
		Parent = m,
	})
	Palettes.apply(head, neonSpec(colorIndex))
	WB.pointLight(head, head.Color, 18, 1.4)
	return m
end

-- ============================================================
-- برج خلفية بعيد (Decor خشن — LOD منخفض، جزء واحد + تاج نيون)
-- ============================================================
function Kit.bgTower(decorParent, cf, width, height, colorIndex)
	width = width or 20
	height = height or 90
	local m = WB.model("BgTower", decorParent)
	local body = WB.decorPart({
		Name = "TowerBody",
		Size = Vector3.new(width, height, width),
		CFrame = cf * CFrame.new(0, height / 2, 0),
		Parent = m,
	})
	Palettes.apply(body, P.decor.building)
	local crown = WB.decorPart({
		Name = "TowerCrown",
		Size = Vector3.new(width + 1, 1.2, width + 1),
		CFrame = cf * CFrame.new(0, height + 0.6, 0),
		Transparency = 0.15,
		Parent = m,
	})
	Palettes.apply(crown, neonSpec(colorIndex))
	return m
end

-- ============================================================
-- شاشة إعلانية كبيرة (Billboard)
-- ============================================================
function Kit.billboard(decorParent, cf, text, w, h)
	w = w or 12
	h = h or 6
	local m = WB.model("Billboard", decorParent)
	local screen = WB.decorPart({
		Name = "Screen",
		Size = Vector3.new(w, h, 0.6),
		CFrame = cf,
		Transparency = 0.05,
		Parent = m,
	})
	Palettes.apply(screen, P.decor.screen)
	if text then
		WB.surfaceText(screen, Enum.NormalId.Front, text, Color3.fromRGB(10, 20, 24), 0.9)
	end
	-- قوائم حمل
	for _, side in ipairs({ -1, 1 }) do
		local leg = WB.decorPart({
			Name = "BillboardLeg",
			Size = Vector3.new(0.6, 5, 0.6),
			CFrame = cf * CFrame.new(side * (w / 2 - 1), -h / 2 - 2.5, 0),
			Parent = m,
		})
		Palettes.apply(leg, P.decor.metalDark)
	end
	return m
end

-- ============================================================
-- سلم صعود جانبي (Geometry — درجات فعلية بديل التسلق)
-- ============================================================
function Kit.fireEscape(geoParent, cf, steps, stepH)
	steps = steps or 4
	stepH = stepH or 3
	local m = WB.model("FireEscape", geoParent)
	for i = 1, steps do
		local st = WB.geoPart({
			Name = "EscapeStep" .. i,
			Size = Vector3.new(4, 0.6, 3),
			CFrame = cf * CFrame.new(0, i * stepH, -(i - 1) * 3.4),
			Parent = m,
		})
		Palettes.apply(st, P.play.metal)
	end
	return m
end

return Kit
