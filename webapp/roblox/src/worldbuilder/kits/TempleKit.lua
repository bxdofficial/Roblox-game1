--!nonstrict
--[[
	TempleKit.lua  (ModuleScript — ServerStorage/WorldBuilder/kits)
	🏛️ طقم بناء "المعبد القديم" — أعمدة حجرية، بلاطات منقوشة، تماثيل،
	كتل متهدمة، شعلات، أشعة ضوء.
]]

local WB = require(script.Parent.Parent.WorldBuilder)
local Palettes = require(script.Parent.Parent.ThemePalettes)

local P = Palettes.temple
local Kit = {}

-- ============================================================
-- عمود حجري (قاعدة + جذع + تاج) — Geometry لو هيتوقف عليه
-- ============================================================
function Kit.column(parent, cf, height, isGeo)
	height = height or 12
	local m = WB.model("TempleColumn", parent)
	local function mk(props)
		local p
		if isGeo then
			p = WB.geoPart(props)
		else
			p = WB.decorPart(props)
		end
		return p
	end
	local base = mk({
		Name = "ColumnBase",
		Size = Vector3.new(4, 1.4, 4),
		CFrame = cf * CFrame.new(0, 0.7, 0),
		Parent = m,
	})
	Palettes.apply(base, P.play.carved)
	local shaft = WB.cylinder({
		Name = "ColumnShaft",
		Size = Vector3.new(height - 3, 2.8, 2.8),
		CFrame = cf * CFrame.new(0, (height - 3) / 2 + 1.4, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Parent = m,
	}, not isGeo)
	if isGeo then
		shaft.CanCollide = true; shaft.CanQuery = true; shaft.CanTouch = true
	end
	Palettes.apply(shaft, P.decor.column)
	local cap = mk({
		Name = "ColumnCap",
		Size = Vector3.new(4.2, 1.4, 4.2),
		CFrame = cf * CFrame.new(0, height - 0.7, 0),
		Parent = m,
	})
	Palettes.apply(cap, P.play.carved)
	return m, cap
end

-- ============================================================
-- قمة عمود كمنصة قفز (Geometry — أعمدة "أعمدة المعبد")
-- ============================================================
function Kit.columnPlatform(geoParent, decorParent, cf, topSize, height)
	topSize = topSize or 6
	height = height or 10
	local m = WB.model("ColumnPlatform", geoParent)
	local top = WB.geoPart({
		Name = "ColumnTop",
		Size = Vector3.new(topSize, 1.4, topSize),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(top, P.play.carved)
	-- جذع ديكوري تحت
	local shaft = WB.cylinder({
		Name = "ColumnShaft",
		Size = Vector3.new(height, topSize * 0.6, topSize * 0.6),
		CFrame = cf * CFrame.new(0, -height / 2 - 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Parent = decorParent,
	}, true)
	Palettes.apply(shaft, P.decor.column)
	return top, m
end

-- ============================================================
-- بلاطة أرضية منقوشة (Geometry)
-- ============================================================
function Kit.carvedSlab(geoParent, decorParent, cf, width, depth)
	width = width or 12
	depth = depth or 12
	local slab = WB.geoPart({
		Name = "CarvedSlab",
		Size = Vector3.new(width, 1.6, depth),
		CFrame = cf,
		Parent = geoParent,
	})
	Palettes.apply(slab, P.play.main)
	-- نقش ذهبي مركزي (ديكور)
	local inlay = WB.decorPart({
		Name = "GoldInlay",
		Size = Vector3.new(width * 0.4, 0.12, depth * 0.4),
		CFrame = cf * CFrame.new(0, 0.87, 0),
		Parent = decorParent,
	})
	Palettes.apply(inlay, P.decor.gold)
	return slab
end

-- ============================================================
-- تمثال حارس (ديكور — جسم مبسّط)
-- ============================================================
function Kit.statue(decorParent, cf, scale)
	scale = scale or 1
	local m = WB.model("GuardianStatue", decorParent)
	local pedestal = WB.decorPart({
		Name = "Pedestal",
		Size = Vector3.new(4, 2, 4) * scale,
		CFrame = cf * CFrame.new(0, scale, 0),
		Parent = m,
	})
	Palettes.apply(pedestal, P.play.carved)
	local body = WB.decorPart({
		Name = "StatueBody",
		Size = Vector3.new(2.4, 5, 1.8) * scale,
		CFrame = cf * CFrame.new(0, (2 + 2.5) * scale, 0),
		Parent = m,
	})
	Palettes.apply(body, P.decor.statue)
	local head = WB.ball({
		Name = "StatueHead",
		Size = Vector3.new(1.6, 1.6, 1.6) * scale,
		CFrame = cf * CFrame.new(0, (2 + 5.6) * scale, 0),
		Parent = m,
	}, true)
	Palettes.apply(head, P.decor.statue)
	-- عيون ذهبية مضيئة
	for _, side in ipairs({ -0.4, 0.4 }) do
		local eye = WB.decorPart({
			Name = "StatueEye",
			Size = Vector3.new(0.25, 0.25, 0.1) * scale,
			CFrame = cf * CFrame.new(side * scale, (2 + 5.7) * scale, -0.75 * scale),
			Material = Enum.Material.Neon,
			Color = P.decor.gold.Color,
			Parent = m,
		})
	end
	return m
end

-- ============================================================
-- كتلة متهدمة (ديكور مائل — إحساس الخراب)
-- ============================================================
function Kit.ruinBlock(decorParent, cf, scale)
	scale = scale or 1
	local r = WB.decorPart({
		Name = "RuinBlock",
		Size = Vector3.new(4, 3, 3.4) * scale,
		CFrame = cf * CFrame.Angles(math.rad(14), math.rad(25), math.rad(-8)),
		Parent = decorParent,
	})
	Palettes.apply(r, P.play.old)
	return r
end

-- ============================================================
-- شعلة (وعاء + لهب Neon + PointLight + Emitter اختياري)
-- track: TrackScaffold لمحاسبة ميزانية الـ Emitters (nil = بدون جزيئات)
-- ============================================================
function Kit.torch(decorParent, cf, track)
	local m = WB.model("Torch", decorParent)
	local bowl = WB.decorPart({
		Name = "TorchBowl",
		Size = Vector3.new(1.8, 1, 1.8),
		CFrame = cf * CFrame.new(0, 0.5, 0),
		Parent = m,
	})
	Palettes.apply(bowl, P.decor.gold)
	local flame = WB.ball({
		Name = "TorchFlame",
		Size = Vector3.new(1.2, 1.8, 1.2),
		CFrame = cf * CFrame.new(0, 1.8, 0),
		Transparency = 0.15,
		Parent = m,
	}, true)
	Palettes.apply(flame, P.decor.flame)
	WB.pointLight(flame, P.decor.flame.Color, 16, 1.6)
	if track then
		track:emitterBudgetUse(1)
		WB.emitter(flame, {
			Texture = "rbxasset://textures/particles/fire_main.dds",
			Rate = 8,
			Lifetime = NumberRange.new(0.5, 1),
			Speed = NumberRange.new(1.5, 3),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.8),
				NumberSequenceKeypoint.new(1, 0.2),
			}),
			Color = ColorSequence.new(Color3.fromRGB(255, 180, 80), Color3.fromRGB(255, 100, 40)),
			LightEmission = 0.8,
		})
	end
	return m
end

-- ============================================================
-- جسر حبال (Geometry deck + حبال ديكورية)
-- ============================================================
function Kit.ropeBridge(geoParent, decorParent, cf, width, length)
	width = width or 5
	length = length or 18
	local m = WB.model("RopeBridge", geoParent)
	local deck = WB.geoPart({
		Name = "BridgeDeck",
		Size = Vector3.new(width, 0.6, length),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(deck, P.play.old)
	for _, side in ipairs({ -1, 1 }) do
		local rope = WB.decorPart({
			Name = "BridgeRope",
			Size = Vector3.new(0.25, 0.25, length),
			CFrame = cf * CFrame.new(side * (width / 2 - 0.15), 1.6, 0),
			Material = Enum.Material.Fabric,
			Color = Color3.fromRGB(150, 120, 80),
			Parent = decorParent,
		})
		for i = 0, math.floor(length / 4) do
			local post = WB.decorPart({
				Name = "RopePost",
				Size = Vector3.new(0.35, 1.9, 0.35),
				CFrame = cf * CFrame.new(side * (width / 2 - 0.15), 0.95, -length / 2 + i * 4),
				Material = Enum.Material.Wood,
				Color = Color3.fromRGB(120, 90, 60),
				Parent = decorParent,
			})
		end
	end
	return deck, m
end

-- ============================================================
-- بوابة حجرية (قوس معبد — ديكور مدخل)
-- ============================================================
function Kit.stoneGate(decorParent, cf, width, height)
	width = width or 10
	height = height or 12
	local m = WB.model("StoneGate", decorParent)
	for _, side in ipairs({ -1, 1 }) do
		local post = WB.decorPart({
			Name = "GatePost",
			Size = Vector3.new(2, height, 2),
			CFrame = cf * CFrame.new(side * (width / 2), height / 2, 0),
			Parent = m,
		})
		Palettes.apply(post, P.decor.column)
	end
	local lintel = WB.decorPart({
		Name = "GateLintel",
		Size = Vector3.new(width + 4, 2, 2.6),
		CFrame = cf * CFrame.new(0, height + 1, 0),
		Parent = m,
	})
	Palettes.apply(lintel, P.play.carved)
	local inlay = WB.decorPart({
		Name = "LintelInlay",
		Size = Vector3.new(width, 0.6, 0.2),
		CFrame = cf * CFrame.new(0, height + 1, -1.35),
		Material = Enum.Material.Neon,
		Color = P.decor.gold.Color,
		Transparency = 0.3,
		Parent = m,
	})
	return m
end

-- ============================================================
-- نباتات متسلقة على سطح (ديكور)
-- ============================================================
function Kit.vines(decorParent, cf, width, height)
	width = width or 4
	height = height or 8
	local v = WB.decorPart({
		Name = "Vines",
		Size = Vector3.new(width, height, 0.3),
		CFrame = cf,
		Transparency = 0.1,
		Parent = decorParent,
	})
	Palettes.apply(v, P.decor.vines)
	return v
end

-- ============================================================
-- شعاع ضوء من فتحة سقف (Neon شفاف مائل)
-- ============================================================
function Kit.lightShaft(decorParent, cf, height, tiltDeg)
	height = height or 24
	tiltDeg = tiltDeg or 18
	local ray = WB.decorPart({
		Name = "LightShaft",
		Size = Vector3.new(4, height, 4),
		CFrame = cf * CFrame.Angles(0, 0, math.rad(tiltDeg)) * CFrame.new(0, height / 2, 0),
		Parent = decorParent,
	})
	Palettes.apply(ray, P.decor.lightRay)
	return ray
end

-- ============================================================
-- بلورة قلب المعبد (مركز مسار TRK_TEMPLEHEART)
-- ============================================================
function Kit.heartCrystal(decorParent, cf, scale)
	scale = scale or 1
	local m = WB.model("HeartCrystal", decorParent)
	local core = WB.ball({
		Name = "CrystalCore",
		Size = Vector3.new(4, 6, 4) * scale,
		CFrame = cf,
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 200, 90),
		Transparency = 0.2,
		Parent = m,
	}, true)
	WB.pointLight(core, core.Color, 30, 2.2)
	-- حلقة ذهبية حولها
	local ring = WB.cylinder({
		Name = "CrystalRing",
		Size = Vector3.new(0.6, 9 * scale, 9 * scale),
		CFrame = cf * CFrame.Angles(0, 0, math.rad(90)),
		Transparency = 0.35,
		Parent = m,
	}, true)
	Palettes.apply(ring, P.decor.gold)
	return m
end

return Kit
