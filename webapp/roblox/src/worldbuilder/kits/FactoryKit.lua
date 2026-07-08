--!nonstrict
--[[
	FactoryKit.lua  (ModuleScript — ServerStorage/WorldBuilder/kits)
	⚙️ طقم بناء "المصنع" — منصات معدنية مشبّكة، أنابيب (مستقيمة/كوع)،
	خزانات، سيور ثابتة ديكورية، أعمدة بخار.
]]

local WB = require(script.Parent.Parent.WorldBuilder)
local Palettes = require(script.Parent.Parent.ThemePalettes)

local P = Palettes.factory
local Kit = {}

-- ============================================================
-- منصة معدنية مشبّكة (Geometry) + إطار تحذيري
-- ============================================================
function Kit.gratePlatform(geoParent, decorParent, cf, width, depth)
	width = width or 12
	depth = depth or 12
	local m = WB.model("GratePlatform", geoParent)
	local top = WB.geoPart({
		Name = "GrateTop",
		Size = Vector3.new(width, 1, depth),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(top, P.play.grate)
	-- شريط تحذير أصفر على الحافة الأمامية والخلفية (ديكور)
	for _, zSide in ipairs({ -1, 1 }) do
		local stripe = WB.decorPart({
			Name = "WarnStripe",
			Size = Vector3.new(width, 0.15, 1),
			CFrame = cf * CFrame.new(0, 0.58, zSide * (depth / 2 - 0.5)),
			Parent = decorParent,
		})
		Palettes.apply(stripe, P.decor.warnStripe)
	end
	-- دعامات سفلية ديكورية
	for _, corner in ipairs({ Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, 1) }) do
		local leg = WB.decorPart({
			Name = "GrateLeg",
			Size = Vector3.new(0.8, 6, 0.8),
			CFrame = cf * CFrame.new(corner.X * (width / 2 - 1), -3.5, corner.Z * (depth / 2 - 1)),
			Parent = decorParent,
		})
		Palettes.apply(leg, P.decor.pipe)
	end
	return top, m
end

-- ============================================================
-- أنبوبة مستقيمة — تُستخدم Geometry (مشي فوقها) أو Decor
-- axis: "X" أو "Z" (اتجاه الامتداد الأفقي)
-- ============================================================
function Kit.pipeStraight(parent, cf, length, radius, isGeo, rusty)
	length = length or 16
	radius = radius or 1.5
	local props = {
		Name = "PipeStraight",
		Size = Vector3.new(length, radius * 2, radius * 2),
		CFrame = cf * CFrame.Angles(0, math.rad(90), 0), -- محور الأسطوانة X → نلفّه ليمتد على Z المحلي
		Parent = parent,
	}
	local pipe = WB.cylinder(props, not isGeo)
	if isGeo then
		pipe.CanCollide = true; pipe.CanQuery = true; pipe.CanTouch = true
	end
	Palettes.apply(pipe, rusty and P.decor.pipeRust or P.decor.pipe)
	return pipe
end

-- ============================================================
-- كوع أنبوبة (90°) — ديكوري (كرة وصل + امتدادين قصيرين)
-- ============================================================
function Kit.pipeElbow(decorParent, cf, radius, rusty)
	radius = radius or 1.5
	local m = WB.model("PipeElbow", decorParent)
	local spec = rusty and P.decor.pipeRust or P.decor.pipe
	local joint = WB.ball({
		Name = "ElbowJoint",
		Size = Vector3.new(radius * 2.4, radius * 2.4, radius * 2.4),
		CFrame = cf,
		Parent = m,
	}, true)
	Palettes.apply(joint, spec)
	local a = WB.cylinder({
		Name = "ElbowA",
		Size = Vector3.new(radius * 3, radius * 2, radius * 2),
		CFrame = cf * CFrame.new(0, 0, radius * 1.5) * CFrame.Angles(0, math.rad(90), 0),
		Parent = m,
	}, true)
	Palettes.apply(a, spec)
	local b = WB.cylinder({
		Name = "ElbowB",
		Size = Vector3.new(radius * 3, radius * 2, radius * 2),
		CFrame = cf * CFrame.new(0, radius * 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Parent = m,
	}, true)
	Palettes.apply(b, spec)
	return m
end

-- ============================================================
-- خزان صناعي (ديكور كبير)
-- ============================================================
function Kit.tank(decorParent, cf, radius, height)
	radius = radius or 5
	height = height or 14
	local m = WB.model("Tank", decorParent)
	local body = WB.cylinder({
		Name = "TankBody",
		Size = Vector3.new(height, radius * 2, radius * 2),
		CFrame = cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Parent = m,
	}, true)
	Palettes.apply(body, P.decor.tank)
	local cap = WB.ball({
		Name = "TankCap",
		Size = Vector3.new(radius * 2, radius * 1.2, radius * 2),
		CFrame = cf * CFrame.new(0, height, 0),
		Parent = m,
	}, true)
	Palettes.apply(cap, P.decor.tank)
	-- شريط تحذير حول الخزان
	local band = WB.cylinder({
		Name = "TankBand",
		Size = Vector3.new(1, radius * 2.1, radius * 2.1),
		CFrame = cf * CFrame.new(0, height * 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Parent = m,
	}, true)
	Palettes.apply(band, P.decor.warnStripe)
	return m
end

-- ============================================================
-- سير ناقل ثابت (ديكوري الشكل — سطحه Geometry قابل للمشي)
-- ملاحظة: ثابت تمامًا (قاعدة: ممنوع أجزاء متحركة غير متزامنة)
-- ============================================================
function Kit.conveyor(geoParent, decorParent, cf, width, length)
	width = width or 6
	length = length or 18
	local m = WB.model("Conveyor", geoParent)
	local belt = WB.geoPart({
		Name = "BeltTop",
		Size = Vector3.new(width, 0.8, length),
		CFrame = cf,
		Parent = m,
	})
	Palettes.apply(belt, P.decor.belt)
	-- بكرات جانبية ديكورية
	local rollers = math.floor(length / 4)
	for i = 1, rollers do
		local roller = WB.cylinder({
			Name = "Roller" .. i,
			Size = Vector3.new(width + 0.6, 1, 1),
			CFrame = cf * CFrame.new(0, -0.7, -length / 2 + (i - 0.5) * (length / rollers)),
			Parent = decorParent,
		}, true)
		Palettes.apply(roller, P.decor.pipe)
	end
	-- إطار جانبي
	for _, side in ipairs({ -1, 1 }) do
		local frame = WB.decorPart({
			Name = "BeltFrame",
			Size = Vector3.new(0.5, 1.4, length),
			CFrame = cf * CFrame.new(side * (width / 2 + 0.25), -0.3, 0),
			Parent = decorParent,
		})
		Palettes.apply(frame, P.play.rust)
	end
	return belt, m
end

-- ============================================================
-- عمود بخار: فوهة + ParticleEmitter (يُحاسب من ميزانية الـ 6)
-- track: TrackScaffold — لمحاسبة الميزانية (اختياري لو Decor لوبي)
-- ============================================================
function Kit.steamVent(decorParent, cf, track)
	local m = WB.model("SteamVent", decorParent)
	local nozzle = WB.cylinder({
		Name = "VentNozzle",
		Size = Vector3.new(1.2, 2.4, 2.4),
		CFrame = cf * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Parent = m,
	}, true)
	Palettes.apply(nozzle, P.decor.pipeRust)
	if track then
		track:emitterBudgetUse(1)
	end
	WB.emitter(nozzle, {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Rate = 6,
		Lifetime = NumberRange.new(1.2, 2.2),
		Speed = NumberRange.new(3, 5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.2),
			NumberSequenceKeypoint.new(1, 3.5),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(220, 220, 220)),
		EmissionDirection = Enum.NormalId.Right,
	})
	return m
end

-- ============================================================
-- كشاف صناعي برتقالي (ديكور + PointLight)
-- ============================================================
function Kit.workLight(decorParent, cf)
	local m = WB.model("WorkLight", decorParent)
	local lamp = WB.decorPart({
		Name = "LampHead",
		Size = Vector3.new(1.6, 1.2, 1),
		CFrame = cf,
		Transparency = 0.1,
		Parent = m,
	})
	Palettes.apply(lamp, P.decor.lampOrange)
	WB.pointLight(lamp, lamp.Color, 20, 1.8)
	local mount = WB.decorPart({
		Name = "LampMount",
		Size = Vector3.new(0.5, 2.4, 0.5),
		CFrame = cf * CFrame.new(0, -1.6, 0),
		Parent = m,
	})
	Palettes.apply(mount, P.decor.pipe)
	return m
end

-- ============================================================
-- حاجز أمان صناعي (Geometry منخفض)
-- ============================================================
function Kit.safetyRail(geoParent, cf, length)
	length = length or 10
	local rail = WB.geoPart({
		Name = "SafetyRail",
		Size = Vector3.new(0.4, 2.2, length),
		CFrame = cf * CFrame.new(0, 1.1, 0),
		Parent = geoParent,
	})
	Palettes.apply(rail, P.decor.warnStripe)
	return rail
end

return Kit
