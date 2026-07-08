--!nonstrict
--[[
	GardenKit.lua  (ModuleScript — ServerStorage/WorldBuilder/kits)
	☁️ طقم بناء "الحديقة العائمة" — جزر عشبية، منصات حجرية، جسور خشبية،
	شلالات ديكورية، نباتات.

	كل دالة بتاخد (geoParent, decorParent, cf, ...) وترجع القطعة الرئيسية.
	Geometry = تصادم مفعّل · Decor = CanCollide/CanQuery/CanTouch = false.
]]

local WB = require(script.Parent.Parent.WorldBuilder)
local Palettes = require(script.Parent.Parent.ThemePalettes)

local P = Palettes.garden
local Kit = {}

-- ============================================================
-- جزيرة عشبية عائمة (منصة لعب رئيسية)
-- width/depth: سطح اللعب · القاع مخروطي ديكوري
-- ============================================================
function Kit.floatingIsland(geoParent, decorParent, cf, width, depth)
	width = width or 14
	depth = depth or 14
	local m = WB.model("FloatingIsland", geoParent)

	-- سطح اللعب (Geometry)
	local top = WB.geoPart({
		Name = "IslandTop",
		Size = Vector3.new(width, 1.6, depth),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(top, P.play.main)

	-- طبقة تربة + قاع صخري (Decor)
	local soil = WB.decorPart({
		Name = "IslandSoil",
		Size = Vector3.new(width * 0.92, 2.4, depth * 0.92),
		CFrame = cf * CFrame.new(0, -2, 0),
		Parent = decorParent,
	})
	Palettes.apply(soil, P.play.soil)
	local base = WB.decorPart({
		Name = "IslandBase",
		Size = Vector3.new(width * 0.55, 3.2, depth * 0.55),
		CFrame = cf * CFrame.new(0, -4.6, 0),
		Parent = decorParent,
	})
	Palettes.apply(base, P.decor.rock)

	return top, m
end

-- ============================================================
-- منصة حجرية بيضاء (بديل صلب للجزيرة)
-- ============================================================
function Kit.stonePlatform(geoParent, cf, width, depth)
	width = width or 10
	depth = depth or 10
	local p = WB.geoPart({
		Name = "StonePlatform",
		Size = Vector3.new(width, 1.4, depth),
		CFrame = cf,
		Parent = geoParent,
	})
	Palettes.apply(p, P.play.stone)
	return p
end

-- ============================================================
-- جسر خشبي (Geometry) بدرابزين ديكوري
-- ============================================================
function Kit.woodBridge(geoParent, decorParent, cf, width, length)
	width = width or 6
	length = length or 18
	local m = WB.model("WoodBridge", geoParent)
	local deck = WB.geoPart({
		Name = "BridgeDeck",
		Size = Vector3.new(width, 0.8, length),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(deck, P.play.wood)
	-- درابزين ديكوري (مش عائق)
	for _, side in ipairs({ -1, 1 }) do
		local rail = WB.decorPart({
			Name = "BridgeRail",
			Size = Vector3.new(0.4, 2.4, length),
			CFrame = cf * CFrame.new(side * (width / 2 - 0.2), 1.6, 0),
			Parent = decorParent,
		})
		Palettes.apply(rail, P.decor.trunk)
	end
	return deck, m
end

-- ============================================================
-- شلال ديكوري (زجاج شبه شفاف + بركة)
-- ============================================================
function Kit.waterfall(decorParent, cf, height, width)
	height = height or 20
	width = width or 6
	local m = WB.model("Waterfall", decorParent)
	local fall = WB.decorPart({
		Name = "WaterFall",
		Size = Vector3.new(width, height, 1),
		CFrame = cf * CFrame.new(0, height / 2, 0),
		Parent = m,
	})
	Palettes.apply(fall, P.decor.water)
	local pool = WB.decorPart({
		Name = "WaterPool",
		Size = Vector3.new(width + 4, 0.6, 5),
		CFrame = cf * CFrame.new(0, 0.3, 2.5),
		Parent = m,
	})
	Palettes.apply(pool, P.decor.water)
	return m
end

-- ============================================================
-- شجرة (جذع + كتلتين أوراق) — ديكور بالكامل
-- ============================================================
function Kit.tree(decorParent, cf, scale)
	scale = scale or 1
	local m = WB.model("Tree", decorParent)
	local trunk = WB.decorPart({
		Name = "Trunk",
		Size = Vector3.new(1.6, 8, 1.6) * scale,
		CFrame = cf * CFrame.new(0, 4 * scale, 0),
		Parent = m,
	})
	Palettes.apply(trunk, P.decor.trunk)
	local crown = WB.ball({
		Name = "Crown",
		Size = Vector3.new(8, 7, 8) * scale,
		CFrame = cf * CFrame.new(0, 9.5 * scale, 0),
		Parent = m,
	}, true)
	Palettes.apply(crown, P.decor.foliage)
	local crown2 = WB.ball({
		Name = "Crown2",
		Size = Vector3.new(5, 4.5, 5) * scale,
		CFrame = cf * CFrame.new(1.5 * scale, 12 * scale, 1 * scale),
		Parent = m,
	}, true)
	Palettes.apply(crown2, P.decor.foliage)
	return m
end

-- ============================================================
-- شجيرة زهور صغيرة
-- ============================================================
function Kit.flowerBush(decorParent, cf)
	local m = WB.model("FlowerBush", decorParent)
	local bush = WB.ball({
		Name = "Bush",
		Size = Vector3.new(3, 2.2, 3),
		CFrame = cf * CFrame.new(0, 1, 0),
		Parent = m,
	}, true)
	Palettes.apply(bush, P.decor.foliage)
	for i = 1, 3 do
		local f = WB.ball({
			Name = "Flower" .. i,
			Size = Vector3.new(0.7, 0.7, 0.7),
			CFrame = cf * CFrame.new(math.cos(i * 2.1) * 1.1, 2, math.sin(i * 2.1) * 1.1),
			Parent = m,
		}, true)
		Palettes.apply(f, P.decor.flower)
	end
	return m
end

-- ============================================================
-- صخرة بيضاء ديكورية
-- ============================================================
function Kit.rock(decorParent, cf, scale)
	scale = scale or 1
	local r = WB.decorPart({
		Name = "GardenRock",
		Size = Vector3.new(3.4, 2.4, 3) * scale,
		CFrame = cf * CFrame.Angles(math.rad(8), math.rad(30), math.rad(-5)),
		Parent = decorParent,
	})
	Palettes.apply(r, P.decor.rock)
	return r
end

-- ============================================================
-- ينبوع قفز بصري (منصة زنبركية شكلًا — بدون فيزياء متحركة)
-- ملاحظة: مجرد علامة بصرية؛ القفز عادي (قاعدة: ممنوع Trick parts)
-- ============================================================
function Kit.springMarker(decorParent, cf)
	local m = WB.model("SpringMarker", decorParent)
	local ring = WB.cylinder({
		Name = "SpringRing",
		Size = Vector3.new(0.3, 4.5, 4.5),
		CFrame = cf * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(140, 255, 170),
		Transparency = 0.35,
		Parent = m,
	}, true)
	return m
end

-- ============================================================
-- سحابة ديكورية (تحت الجزر — إحساس الارتفاع)
-- ============================================================
function Kit.cloud(decorParent, cf, scale)
	scale = scale or 1
	local m = WB.model("Cloud", decorParent)
	for i, off in ipairs({ Vector3.new(0, 0, 0), Vector3.new(4, -0.6, 1.5), Vector3.new(-3.6, -0.4, -1) }) do
		local puff = WB.ball({
			Name = "Puff" .. i,
			Size = Vector3.new(7, 4, 6) * scale,
			CFrame = cf * CFrame.new(off * scale),
			Material = Enum.Material.SmoothPlastic,
			Color = Color3.fromRGB(248, 250, 255),
			Transparency = 0.25,
			Parent = m,
		}, true)
	end
	return m
end

return Kit
