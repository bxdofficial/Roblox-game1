--!nonstrict
--[[
	TrackScaffold.lua  (ModuleScript — ServerStorage/WorldBuilder)
	مولّد الهيكل الإلزامي لأي مسار:

	workspace/Tracks/<TrackId>/
	├── Start          (SpawnPad + StartGate)
	├── Finish         (FinishGate)
	├── Checkpoints    (CP1..CPn)
	├── KillVolumes
	├── SecretTriggers
	├── Geometry
	├── Decor
	└── TrackMeta      (Configuration + Attributes)

	الاستخدام:
		local t = TrackScaffold.new(trackDef)   -- trackDef من WorldLayout.TRACKS
		t:spawnPad(cf) · t:startGate(cf) · t:checkpoint(cf) · t:finishGate(cf)
		t:killVolume(cf, size) · t:secretTrigger(cf, size, name)
		t.geometry / t.decor  → مجلدات البناء
		t:emitterBudgetUse(n) → محاسبة ميزانية الـ 6 Emitters
		t:finalize()          → تقرير + فحوصات ذاتية
]]

local WB = require(script.Parent.WorldBuilder)
local Palettes = require(script.Parent.ThemePalettes)

local TrackScaffold = {}
TrackScaffold.__index = TrackScaffold

local MAX_EMITTERS = 6
local MAX_EXTENT = 600

-- ============================================================
-- إنشاء الهيكل
-- ============================================================

function TrackScaffold.new(trackDef, tracksRoot)
	local self = setmetatable({}, TrackScaffold)
	self.def = trackDef
	self.origin = trackDef.origin

	tracksRoot = tracksRoot or workspace:FindFirstChild("Tracks") or WB.folder("Tracks", workspace)

	-- امسح النسخة القديمة إن وجدت (إعادة بناء آمنة)
	local old = tracksRoot:FindFirstChild(trackDef.id)
	if old then old:Destroy() end

	local root = WB.folder(trackDef.id, tracksRoot)
	self.root = root

	self.start          = WB.folder("Start", root)
	self.finish         = WB.folder("Finish", root)
	self.checkpoints    = WB.folder("Checkpoints", root)
	self.killVolumes    = WB.folder("KillVolumes", root)
	self.secretTriggers = WB.folder("SecretTriggers", root)
	self.geometry       = WB.folder("Geometry", root)
	self.decor          = WB.folder("Decor", root)

	-- TrackMeta: Configuration + Attributes الإلزامية (متوافقة مع TrackRegistry.lua)
	self.meta = WB.config("TrackMeta", root, {
		DisplayName   = trackDef.displayName,
		Difficulty    = trackDef.difficulty,
		TargetTimeMs  = trackDef.targetTimeMs,
		DevGhostTimeMs = trackDef.devGhostTimeMs,
		MinPhysicalMs = trackDef.minPhysicalMs,
		Theme         = trackDef.theme,
		Order         = trackDef.order or 0,
	})

	self.cpCount = 0
	self.emittersUsed = 0
	self.palette = Palettes.get(trackDef.theme)

	return self
end

-- ============================================================
-- تحويل الإحداثيات المحلية → عالمية (نسبةً للـ Origin)
-- ============================================================

--- localCf: CFrame محلي نسبةً لـ Origin المسار
function TrackScaffold:toWorld(localCf)
	return self.origin * localCf
end

--- اختصار: إحداثيات محلية + دوران Y
function TrackScaffold:at(x, y, z, yawDeg)
	return self:toWorld(WB.cf(x, y, z, yawDeg))
end

-- ============================================================
-- عناصر النظام
-- ============================================================

--- منصة السباون (12×1×12) + علامة
function TrackScaffold:spawnPad(localCf)
	local pad = WB.geoPart({
		Name = "SpawnPad",
		Size = Vector3.new(12, 1, 12),
		CFrame = self:toWorld(localCf),
		Material = Enum.Material.SmoothPlastic,
		Color = Palettes.System.SpawnPad,
		Parent = self.start,
	})
	local ring = WB.decorPart({
		Name = "SpawnRing",
		Size = Vector3.new(13, 0.2, 13),
		CFrame = pad.CFrame * CFrame.new(0, 0.6, 0),
		Material = Enum.Material.Neon,
		Color = Palettes.difficultyColor(self.def.difficulty),
		Transparency = 0.3,
		Parent = self.start,
	})
	ring.Shape = Enum.PartType.Cylinder
	ring.CFrame = ring.CFrame * CFrame.Angles(0, 0, math.rad(90))
	ring.Size = Vector3.new(0.2, 13, 13)
	self._spawnPad = pad
	return pad
end

--- بوابة البداية: قوس + Trigger شفاف
function TrackScaffold:startGate(localCf, width, height)
	width = width or 12
	height = height or 10
	local cf = self:toWorld(localCf)
	local gate = WB.model("StartGate", self.start)
	-- قائمتين + عارضة
	for _, side in ipairs({ -1, 1 }) do
		WB.geoPart({
			Name = "GatePost",
			Size = Vector3.new(1.5, height, 1.5),
			CFrame = cf * CFrame.new(side * (width / 2), height / 2, 0),
			Material = Enum.Material.SmoothPlastic,
			Color = Palettes.System.StartGate,
			Parent = gate,
		})
	end
	WB.decorPart({
		Name = "GateTop",
		Size = Vector3.new(width + 3, 1.5, 1.5),
		CFrame = cf * CFrame.new(0, height + 0.75, 0),
		Material = Enum.Material.Neon,
		Color = Palettes.System.StartGate,
		Parent = gate,
	})
	WB.triggerVolume({
		Name = "StartTrigger",
		Size = Vector3.new(width, height, 2),
		CFrame = cf * CFrame.new(0, height / 2, 0),
		Parent = gate,
	})
	return gate
end

--- بوابة النهاية: قوس ذهبي + Trigger
function TrackScaffold:finishGate(localCf, width, height)
	width = width or 12
	height = height or 10
	local cf = self:toWorld(localCf)
	local gate = WB.model("FinishGate", self.finish)
	for _, side in ipairs({ -1, 1 }) do
		WB.geoPart({
			Name = "GatePost",
			Size = Vector3.new(1.8, height, 1.8),
			CFrame = cf * CFrame.new(side * (width / 2), height / 2, 0),
			Material = Enum.Material.Metal,
			Color = Palettes.System.FinishGate,
			Parent = gate,
		})
	end
	WB.decorPart({
		Name = "GateTop",
		Size = Vector3.new(width + 3.6, 2, 2),
		CFrame = cf * CFrame.new(0, height + 1, 0),
		Material = Enum.Material.Neon,
		Color = Palettes.System.FinishGate,
		Parent = gate,
	})
	WB.triggerVolume({
		Name = "FinishTrigger",
		Size = Vector3.new(width, height, 3),
		CFrame = cf * CFrame.new(0, height / 2, 0),
		Parent = gate,
	})
	return gate
end

--- Checkpoint: منصة + عمود ضوئي + Trigger — تسمية تلقائية CP1..CPn
function TrackScaffold:checkpoint(localCf, padSize)
	self.cpCount += 1
	local name = "CP" .. self.cpCount
	local cf = self:toWorld(localCf)
	local cp = WB.model(name, self.checkpoints)
	cp:SetAttribute("Index", self.cpCount)

	padSize = padSize or Vector3.new(10, 1, 10)
	WB.geoPart({
		Name = "Pad",
		Size = padSize,
		CFrame = cf,
		Material = Enum.Material.SmoothPlastic,
		Color = Palettes.System.Checkpoint,
		Parent = cp,
	})
	local beacon = WB.decorPart({
		Name = "Beacon",
		Size = Vector3.new(0.8, 14, 0.8),
		CFrame = cf * CFrame.new(0, 7.5, -padSize.Z / 2 + 0.6),
		Material = Enum.Material.Neon,
		Color = Palettes.System.CheckpointLit,
		Transparency = 0.25,
		Parent = cp,
	})
	WB.pointLight(beacon, Palettes.System.CheckpointLit, 14, 1.2)
	WB.triggerVolume({
		Name = "Trigger",
		Size = Vector3.new(padSize.X + 2, 12, padSize.Z + 2),
		CFrame = cf * CFrame.new(0, 6, 0),
		Parent = cp,
	})
	return cp
end

--- KillVolume: منطقة موت غير مرئية
function TrackScaffold:killVolume(localCf, size, name)
	local kv = WB.triggerVolume({
		Name = name or ("Kill" .. (#self.killVolumes:GetChildren() + 1)),
		Size = size,
		CFrame = self:toWorld(localCf),
		Parent = self.killVolumes,
	})
	kv:SetAttribute("IsKillVolume", true)
	return kv
end

--- KillPlane سفلي يغطي المسار بالكامل (تحت أدنى منصة)
function TrackScaffold:killFloor(yLevel, extent)
	extent = extent or MAX_EXTENT
	return self:killVolume(
		WB.cf(0, yLevel, 0),
		Vector3.new(extent * 2, 20, extent * 2),
		"KillFloor"
	)
end

--- SecretTrigger: منطقة اكتشاف سرّية
function TrackScaffold:secretTrigger(localCf, size, secretName)
	local st = WB.triggerVolume({
		Name = secretName or ("Secret" .. (#self.secretTriggers:GetChildren() + 1)),
		Size = size,
		CFrame = self:toWorld(localCf),
		Parent = self.secretTriggers,
	})
	st:SetAttribute("IsSecret", true)
	return st
end

-- ============================================================
-- ميزانية الـ ParticleEmitters (≤ 6 لكل مسار)
-- ============================================================

function TrackScaffold:emitterBudgetUse(n)
	n = n or 1
	assert(self.emittersUsed + n <= MAX_EMITTERS,
		("[%s] تجاوز ميزانية الـ ParticleEmitters (%d/%d)"):format(self.def.id, self.emittersUsed + n, MAX_EMITTERS))
	self.emittersUsed += n
	return self.emittersUsed
end

-- ============================================================
-- الإنهاء + الفحص الذاتي
-- ============================================================

function TrackScaffold:finalize()
	local report = {
		trackId = self.def.id,
		parts = WB.countParts(self.root),
		checkpoints = self.cpCount,
		emitters = self.emittersUsed,
		maxExtent = WB.maxOffsetFromOrigin(self.root, self.origin),
		ok = true,
		issues = {},
	}
	if report.maxExtent > MAX_EXTENT then
		report.ok = false
		table.insert(report.issues, ("تجاوز حد ±600: %.1f ستود"):format(report.maxExtent))
	end
	if self.cpCount < 1 then
		report.ok = false
		table.insert(report.issues, "لا يوجد أي Checkpoint")
	end
	if not self._spawnPad then
		report.ok = false
		table.insert(report.issues, "لا يوجد SpawnPad")
	end
	print(("[TrackScaffold] %s — Parts: %d · CPs: %d · Emitters: %d/%d · Extent: %.0f/±600 · %s"):format(
		report.trackId, report.parts, report.checkpoints, report.emitters, MAX_EMITTERS,
		report.maxExtent, report.ok and "✅" or ("❌ " .. table.concat(report.issues, " | "))))
	return report
end

TrackScaffold.MAX_EMITTERS = MAX_EMITTERS
TrackScaffold.MAX_EXTENT = MAX_EXTENT

return TrackScaffold
