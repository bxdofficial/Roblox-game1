--!nonstrict
--[[
	WorldBuilder.lua  (ModuleScript — ServerStorage/WorldBuilder)
	نواة البناء الإجرائي للعبة "الشبح المطارد" (Ghost Chaser).

	القواعد الصارمة المطبّقة هنا:
	- كل Geometry: Anchored = true، بدون Scripts.
	- كل Decor: CanCollide/CanQuery/CanTouch = false.
	- دوال إنشاء من سطر واحد مع Material/Color/CFrame.
]]

local WB = {}

-- ============================================================
-- أدوات داخلية
-- ============================================================

local function applyProps(part, props)
	if not props then return end
	for k, v in pairs(props) do
		if k ~= "Parent" and k ~= "Attributes" then
			part[k] = v
		end
	end
	if props.Attributes then
		for a, av in pairs(props.Attributes) do
			part:SetAttribute(a, av)
		end
	end
	if props.Parent then
		part.Parent = props.Parent
	end
end

-- ============================================================
-- إنشاء الأجزاء الأساسية
-- ============================================================

--- ينشئ Part عام (Anchored افتراضيًا)
function WB.part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	applyProps(p, props)
	return p
end

--- Geometry: جزء لعب صلب (تصادم مفعّل، Anchored)
function WB.geoPart(props)
	local p = WB.part(props)
	p.CanCollide = true
	p.CanQuery = true
	p.CanTouch = true
	p.Anchored = true
	return p
end

--- Decor: جزء ديكوري (تصادم/استعلام/لمس مطفيين بالكامل)
function WB.decorPart(props)
	local p = WB.part(props)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Anchored = true
	return p
end

--- Wedge (منحدر)
function WB.wedge(props, decor)
	local w = Instance.new("WedgePart")
	w.Anchored = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	applyProps(w, props)
	if decor then
		w.CanCollide = false; w.CanQuery = false; w.CanTouch = false
	end
	return w
end

--- Cylinder (أسطوانة — محورها X في Roblox)
function WB.cylinder(props, decor)
	local c = Instance.new("Part")
	c.Shape = Enum.PartType.Cylinder
	c.Anchored = true
	c.TopSurface = Enum.SurfaceType.Smooth
	c.BottomSurface = Enum.SurfaceType.Smooth
	applyProps(c, props)
	if decor then
		c.CanCollide = false; c.CanQuery = false; c.CanTouch = false
	end
	return c
end

--- Ball (كرة)
function WB.ball(props, decor)
	local b = Instance.new("Part")
	b.Shape = Enum.PartType.Ball
	b.Anchored = true
	applyProps(b, props)
	if decor then
		b.CanCollide = false; b.CanQuery = false; b.CanTouch = false
	end
	return b
end

--- منطقة غير مرئية (Trigger/KillVolume): CanCollide=false لكن CanTouch=true
function WB.triggerVolume(props)
	local t = Instance.new("Part")
	t.Anchored = true
	t.CanCollide = false
	t.CanQuery = false
	t.CanTouch = true
	t.Transparency = 1
	applyProps(t, props)
	return t
end

-- ============================================================
-- مجلدات وهيكلة
-- ============================================================

function WB.folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

function WB.model(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

function WB.config(name, parent, attributes)
	local c = Instance.new("Configuration")
	c.Name = name
	if attributes then
		for k, v in pairs(attributes) do
			c:SetAttribute(k, v)
		end
	end
	c.Parent = parent
	return c
end

-- ============================================================
-- مساعدات هندسية
-- ============================================================

--- CFrame من موضع + دوران Y بالدرجات
function WB.cf(x, y, z, yawDeg)
	local cf = CFrame.new(x, y, z)
	if yawDeg and yawDeg ~= 0 then
		cf = cf * CFrame.Angles(0, math.rad(yawDeg), 0)
	end
	return cf
end

--- نص SurfaceGui بسيط على وجه جزء (للوحات/اللافتات)
function WB.surfaceText(part, face, text, textColor, bgTransparency)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 32
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = bgTransparency or 1
	label.BackgroundColor3 = Color3.new(0, 0, 0)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = textColor or Color3.new(1, 1, 1)
	label.Text = text
	label.Parent = gui
	return gui
end

--- PointLight ديكوري
function WB.pointLight(parent, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color or Color3.new(1, 1, 1)
	l.Range = range or 12
	l.Brightness = brightness or 1
	l.Parent = parent
	return l
end

--- ParticleEmitter (يُحاسَب ضمن ميزانية 6 لكل مسار — TrackScaffold بيعدّها)
function WB.emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	for k, v in pairs(props or {}) do
		e[k] = v
	end
	e.Parent = parent
	return e
end

--- عدّ الأجزاء (BasePart) داخل Instance
function WB.countParts(root)
	local n = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

--- حدود Bounding Box نسبةً لـ Origin (لفحص ±600)
function WB.maxOffsetFromOrigin(root, origin)
	local maxOff = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			local rel = origin:PointToObjectSpace(d.Position)
			local half = d.Size / 2
			maxOff = math.max(maxOff,
				math.abs(rel.X) + half.X,
				math.abs(rel.Y) + half.Y,
				math.abs(rel.Z) + half.Z)
		end
	end
	return maxOff
end

return WB
