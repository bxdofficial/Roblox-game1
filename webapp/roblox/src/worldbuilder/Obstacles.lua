--!nonstrict
--[[
	Obstacles.lua  (ModuleScript — ServerStorage/WorldBuilder)
	قاموس العقبات المعتمد من وثيقة LEVEL-DESIGN-1.3 §4.

	كل دالة بتاخد:
	- track:   TrackScaffold instance (بتبني في track.geometry)
	- localCf: CFrame محلي لبداية العقبة (نسبةً لـ Origin المسار)
	- opts:    باراميترات العقبة

	قواعد صارمة مطبّقة:
	- أقصى فجوة قفز = 7 ستود (بيتحقق منها بـ assert)
	- عرض المنصات حسب الصعوبة: 🟢 8-12 / 🟡 5-8 / 🔴 3-6
	- كل الأجزاء Anchored وبدون Scripts

	كل دالة بترجع CFrame محلي لنهاية العقبة → تسلسل البناء chainable.
]]

local WB = require(script.Parent.WorldBuilder)
local Palettes = require(script.Parent.ThemePalettes)

local Obstacles = {}

local MAX_JUMP = 7

-- عرض المنصات الافتراضي حسب الصعوبة
local WIDTH_BY_DIFF = { Easy = 10, Medium = 7, Hard = 5 }

local function playSpec(track, key)
	return track.palette.play[key] or track.palette.play.main
end

local function defaultWidth(track)
	return WIDTH_BY_DIFF[track.def.difficulty] or 8
end

-- ============================================================
-- 1) gap() — فجوة قفز بسيطة بين منصتين
--    opts: gap (≤7), width, length, matKey
-- ============================================================
function Obstacles.gap(track, localCf, opts)
	opts = opts or {}
	local gapDist = opts.gap or 5
	assert(gapDist <= MAX_JUMP, ("[Obstacles.gap] فجوة %d > الحد الأقصى 7"):format(gapDist))
	local width = opts.width or defaultWidth(track)
	local length = opts.length or 10
	local spec = playSpec(track, opts.matKey or "main")

	-- منصة الوصول
	local p = WB.geoPart({
		Name = "GapLanding",
		Size = Vector3.new(width, 1.2, length),
		CFrame = track:toWorld(localCf * CFrame.new(0, 0, -(gapDist + length / 2))),
		Parent = track.geometry,
	})
	Palettes.apply(p, spec)
	return localCf * CFrame.new(0, 0, -(gapDist + length))
end

-- ============================================================
-- 2) pillarChain() — سلسلة أعمدة/منصات قفز متتابعة
--    opts: count, gap (≤7), topSize, rise (فرق ارتفاع لكل عمود), matKey
-- ============================================================
function Obstacles.pillarChain(track, localCf, opts)
	opts = opts or {}
	local count = opts.count or 4
	local gapDist = opts.gap or 5
	assert(gapDist <= MAX_JUMP, ("[Obstacles.pillarChain] فجوة %d > 7"):format(gapDist))
	local topSize = opts.topSize or defaultWidth(track) * 0.8
	local rise = opts.rise or 0
	assert(math.abs(rise) <= 3.5, "[Obstacles.pillarChain] ارتفاع القفزة الرأسي > 3.5")
	local spec = playSpec(track, opts.matKey or "alt")

	local cursor = localCf
	for i = 1, count do
		cursor = cursor * CFrame.new(0, rise, -(gapDist + topSize))
		local top = WB.geoPart({
			Name = "Pillar" .. i,
			Size = Vector3.new(topSize, 1.2, topSize),
			CFrame = track:toWorld(cursor),
			Parent = track.geometry,
		})
		Palettes.apply(top, spec)
		-- جسم العمود (ديكوري تحت المنصة)
		local h = math.min(14, 8 + i)
		local body = WB.decorPart({
			Name = "PillarBody" .. i,
			Size = Vector3.new(topSize * 0.7, h, topSize * 0.7),
			CFrame = track:toWorld(cursor * CFrame.new(0, -h / 2 - 0.6, 0)),
			Parent = track.decor,
		})
		Palettes.apply(body, track.palette.play.main)
	end
	return cursor
end

-- ============================================================
-- 3) slideBar() — عارضة انزلاق (لازم الانحناء/الانزلاق تحتها)
--    opts: clearance (ارتفاع الفراغ ~3), width, length (طول الممر)
-- ============================================================
function Obstacles.slideBar(track, localCf, opts)
	opts = opts or {}
	local clearance = opts.clearance or 3
	local width = opts.width or defaultWidth(track)
	local length = opts.length or 14
	local spec = playSpec(track, opts.matKey or "main")

	-- أرضية الممر
	local floor = WB.geoPart({
		Name = "SlideFloor",
		Size = Vector3.new(width, 1.2, length),
		CFrame = track:toWorld(localCf * CFrame.new(0, 0, -length / 2)),
		Parent = track.geometry,
	})
	Palettes.apply(floor, spec)

	-- العارضة (Geometry — بتصادم، بتجبرك تنزلق)
	local bar = WB.geoPart({
		Name = "SlideBar",
		Size = Vector3.new(width, 1.5, 1.5),
		CFrame = track:toWorld(localCf * CFrame.new(0, clearance + 1.5, -length / 2)),
		Material = Enum.Material.Metal,
		Color = Palettes.difficultyColor(track.def.difficulty),
		Parent = track.geometry,
	})
	-- سقف مانع للقفز فوق العارضة
	WB.geoPart({
		Name = "SlideCeil",
		Size = Vector3.new(width, 1, 6),
		CFrame = track:toWorld(localCf * CFrame.new(0, clearance + 6, -length / 2)),
		Transparency = 0.7,
		Material = Enum.Material.Glass,
		Color = bar.Color,
		Parent = track.geometry,
	})
	return localCf * CFrame.new(0, 0, -length)
end

-- ============================================================
-- 4) wallJumpCorridor() — ممر قفز حائطي متعرّج (zig-zag)
--    opts: segments, width (عرض الممر), segLen, rise
-- ============================================================
function Obstacles.wallJumpCorridor(track, localCf, opts)
	opts = opts or {}
	local segments = opts.segments or 3
	local width = opts.width or 8
	local segLen = opts.segLen or 10
	local rise = opts.rise or 2
	assert(rise <= 3.5, "[Obstacles.wallJumpCorridor] rise > 3.5")
	local spec = playSpec(track, opts.matKey or "alt")

	local cursor = localCf
	for i = 1, segments do
		local side = (i % 2 == 0) and 1 or -1
		cursor = cursor * CFrame.new(side * (width * 0.4), rise, -segLen)
		local plat = WB.geoPart({
			Name = "WallStep" .. i,
			Size = Vector3.new(width * 0.55, 1.2, segLen * 0.7),
			CFrame = track:toWorld(cursor),
			Parent = track.geometry,
		})
		Palettes.apply(plat, spec)
		-- حائط جانبي للارتداد (Geometry)
		local wall = WB.geoPart({
			Name = "WallSide" .. i,
			Size = Vector3.new(1, 8, segLen * 0.9),
			CFrame = track:toWorld(cursor * CFrame.new(-side * (width * 0.5 + 0.5), 3.5, 0)),
			Parent = track.geometry,
		})
		Palettes.apply(wall, track.palette.play.main)
	end
	return cursor
end

-- ============================================================
-- 5) ledgeGrab() — حافة تسلّق: حائط + حافة رفيعة فوقه
--    opts: wallHeight (≤6 عشان يتقفز بمساعدة الحافة), width
-- ============================================================
function Obstacles.ledgeGrab(track, localCf, opts)
	opts = opts or {}
	local wallHeight = opts.wallHeight or 5
	assert(wallHeight <= 6.5, "[Obstacles.ledgeGrab] حائط أعلى من قدرة القفز+الحافة")
	local width = opts.width or defaultWidth(track)
	local spec = playSpec(track, opts.matKey or "main")

	-- درجة وسطية (نص المسافة — تضمن قابلية العبور موبايل)
	local step = WB.geoPart({
		Name = "LedgeStep",
		Size = Vector3.new(width, 1, 3),
		CFrame = track:toWorld(localCf * CFrame.new(0, wallHeight * 0.45, -2.5)),
		Parent = track.geometry,
	})
	Palettes.apply(step, playSpec(track, "alt"))

	-- الحائط
	local wall = WB.geoPart({
		Name = "LedgeWall",
		Size = Vector3.new(width, wallHeight, 2),
		CFrame = track:toWorld(localCf * CFrame.new(0, wallHeight / 2, -6)),
		Parent = track.geometry,
	})
	Palettes.apply(wall, spec)

	-- سطح أعلى الحائط
	local top = WB.geoPart({
		Name = "LedgeTop",
		Size = Vector3.new(width, 1.2, 8),
		CFrame = track:toWorld(localCf * CFrame.new(0, wallHeight + 0.6, -10)),
		Parent = track.geometry,
	})
	Palettes.apply(top, spec)
	return localCf * CFrame.new(0, wallHeight + 1.2, -14)
end

-- ============================================================
-- 6) secretTunnel() — نفق سرّي جانبي (اختصار) + SecretTrigger
--    قاعدة الدمج: النفق يرجع لنفس الخط (Merge Rule) — المُنادي مسؤول
--    عن وضع مخرجه قبل CP مشترك.
--    opts: length, drop, side (-1/1), name
-- ============================================================
function Obstacles.secretTunnel(track, localCf, opts)
	opts = opts or {}
	local length = opts.length or 24
	local drop = opts.drop or -2
	local side = opts.side or 1
	local name = opts.name or ("Secret" .. (#track.secretTriggers:GetChildren() + 1))
	local spec = playSpec(track, opts.matKey or "alt")

	local entry = localCf * CFrame.new(side * 8, drop, -4)

	-- أرضية النفق
	local floor = WB.geoPart({
		Name = "SecretFloor",
		Size = Vector3.new(6, 1, length),
		CFrame = track:toWorld(entry * CFrame.new(0, 0, -length / 2)),
		Parent = track.geometry,
	})
	Palettes.apply(floor, spec)
	-- جدران + سقف (نفق فعلي)
	for _, s in ipairs({ -1, 1 }) do
		local w = WB.geoPart({
			Name = "SecretWall",
			Size = Vector3.new(1, 7, length),
			CFrame = track:toWorld(entry * CFrame.new(s * 3.5, 3.5, -length / 2)),
			Parent = track.geometry,
		})
		Palettes.apply(w, track.palette.play.main)
	end
	local ceil = WB.geoPart({
		Name = "SecretCeil",
		Size = Vector3.new(8, 1, length),
		CFrame = track:toWorld(entry * CFrame.new(0, 7.5, -length / 2)),
		Parent = track.geometry,
	})
	Palettes.apply(ceil, track.palette.play.main)

	-- علامة سرية ديكورية عند المدخل
	WB.decorPart({
		Name = "SecretMark",
		Size = Vector3.new(0.4, 3, 3),
		CFrame = track:toWorld(entry * CFrame.new(0, 3, 1)),
		Material = Enum.Material.Neon,
		Color = Palettes.System.SecretTrigger,
		Transparency = 0.4,
		Parent = track.decor,
	})

	-- الـ SecretTrigger داخل النفق
	track:secretTrigger(entry * CFrame.new(0, 3, -length / 2), Vector3.new(6, 6, 4), name)

	-- نهاية النفق: نقطة الرجوع للخط الرئيسي
	return entry * CFrame.new(-side * 8, -drop, -length - 4)
end

-- ============================================================
-- 7) breatherRun() — ممر جري مستقيم (لحظة تنفّس بين المقاطع)
--    opts: length, width
-- ============================================================
function Obstacles.breatherRun(track, localCf, opts)
	opts = opts or {}
	local length = opts.length or 20
	local width = opts.width or defaultWidth(track) + 2
	local spec = playSpec(track, opts.matKey or "main")

	local run = WB.geoPart({
		Name = "BreatherRun",
		Size = Vector3.new(width, 1.2, length),
		CFrame = track:toWorld(localCf * CFrame.new(0, 0, -length / 2)),
		Parent = track.geometry,
	})
	Palettes.apply(run, spec)
	return localCf * CFrame.new(0, 0, -length)
end

-- ============================================================
-- 8) stairRise() — درج صعود (بديل آمن للقفزات الرأسية)
--    opts: steps, stepH (≤3.5), stepD, width
-- ============================================================
function Obstacles.stairRise(track, localCf, opts)
	opts = opts or {}
	local steps = opts.steps or 4
	local stepH = opts.stepH or 3
	assert(stepH <= 3.5, "[Obstacles.stairRise] درجة أعلى من 3.5")
	local stepD = opts.stepD or 5
	local width = opts.width or defaultWidth(track)
	local spec = playSpec(track, opts.matKey or "alt")

	local cursor = localCf
	for i = 1, steps do
		cursor = cursor * CFrame.new(0, stepH, -stepD)
		local st = WB.geoPart({
			Name = "Stair" .. i,
			Size = Vector3.new(width, 1.2, stepD),
			CFrame = track:toWorld(cursor),
			Parent = track.geometry,
		})
		Palettes.apply(st, spec)
	end
	return cursor
end

-- ============================================================
-- 9) narrowBeam() — عارضة مشي رفيعة (توازن)
--    opts: length, beamWidth (≥2 موبايل), drop kill تحتية اختيارية
-- ============================================================
function Obstacles.narrowBeam(track, localCf, opts)
	opts = opts or {}
	local length = opts.length or 16
	local beamWidth = math.max(opts.beamWidth or 3, 2) -- موبايل: ≥2
	local spec = playSpec(track, opts.matKey or "main")

	local beam = WB.geoPart({
		Name = "NarrowBeam",
		Size = Vector3.new(beamWidth, 1, length),
		CFrame = track:toWorld(localCf * CFrame.new(0, 0, -length / 2)),
		Parent = track.geometry,
	})
	Palettes.apply(beam, spec)
	return localCf * CFrame.new(0, 0, -length)
end

-- ============================================================
-- 10) turnPlatform() — منصة تغيير اتجاه (يمين/يسار 90°)
--    opts: size, turnDeg (90 أو -90)
-- ============================================================
function Obstacles.turnPlatform(track, localCf, opts)
	opts = opts or {}
	local size = opts.size or defaultWidth(track) + 4
	local turnDeg = opts.turnDeg or 90
	local spec = playSpec(track, opts.matKey or "main")

	local plat = WB.geoPart({
		Name = "TurnPlatform",
		Size = Vector3.new(size, 1.2, size),
		CFrame = track:toWorld(localCf * CFrame.new(0, 0, -size / 2)),
		Parent = track.geometry,
	})
	Palettes.apply(plat, spec)
	-- سهم إرشادي ديكوري
	WB.decorPart({
		Name = "TurnArrow",
		Size = Vector3.new(3, 0.2, 3),
		CFrame = track:toWorld(localCf * CFrame.new(0, 0.75, -size / 2) * CFrame.Angles(0, math.rad(turnDeg > 0 and -45 or 45), 0)),
		Material = Enum.Material.Neon,
		Color = Palettes.difficultyColor(track.def.difficulty),
		Transparency = 0.2,
		Parent = track.decor,
	})
	return localCf * CFrame.new(0, 0, -size / 2) * CFrame.Angles(0, math.rad(turnDeg), 0)
end

return Obstacles
