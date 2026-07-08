--!nonstrict
--[[
	WorldLayout.lua  (ModuleScript — ServerStorage/WorldBuilder)
	خريطة العالم: مواضع Origins للوبي والمسارات العشرة.

	قاعدة صارمة: كل مسار داخل ±600 ستود من Origin بتاعه (ضغط Int16 للشبح).
	المسارات متباعدة 2000 ستود عن بعضها عشان مفيش أي تداخل بصري أو فيزيائي.

	جدول §0 من CONTENT-3.1: القيم الرسمية للمسارات العشرة.
]]

local WorldLayout = {}

-- اللوبي في مركز العالم
WorldLayout.LOBBY_ORIGIN = CFrame.new(0, 200, 0)

-- شبكة المسارات: صفّين × 5 أعمدة، تباعد 2000 ستود، مرفوعة عن اللوبي
local SPACING = 2000
local TRACK_Y = 500

local function slot(col, row)
	return CFrame.new((col - 3) * SPACING, TRACK_Y + row * 300, (row == 0 and -1 or 1) * SPACING * 2)
end

-- ============================================================
-- تعريف المسارات العشرة (القيم من جدول §0 في CONTENT-3.1)
-- TargetTimeMs = الزمن المستهدف · DevGhostTimeMs = شبح المطوّر
-- MinPhysicalMs = أقل زمن فيزيائي ممكن (Anti-cheat floor)
-- ============================================================
WorldLayout.TRACKS = {
	-- ===== 🟢 الخضراء =====
	{
		id = "TRK_FIRSTLEAP", displayName = "أول قفزة",
		theme = "garden", difficulty = "Easy",
		targetTimeMs = 35000, devGhostTimeMs = 31000, minPhysicalMs = 22000,
		origin = slot(1, 0), order = 1,
	},
	{
		id = "TRK_NEONSTREET", displayName = "شارع النيون",
		theme = "city", difficulty = "Easy",
		targetTimeMs = 42000, devGhostTimeMs = 37000, minPhysicalMs = 26000,
		origin = slot(2, 0), order = 2,
	},
	{
		id = "TRK_SPRINGPATH", displayName = "ممر الينابيع",
		theme = "garden", difficulty = "Easy",
		targetTimeMs = 40000, devGhostTimeMs = 35000, minPhysicalMs = 25000,
		origin = slot(3, 0), order = 3,
	},
	-- ===== 🟡 الصفراء =====
	{
		id = "TRK_PIPEWORKS", displayName = "خط الأنابيب",
		theme = "factory", difficulty = "Medium",
		targetTimeMs = 55000, devGhostTimeMs = 48000, minPhysicalMs = 34000,
		origin = slot(4, 0), order = 4,
	},
	{
		id = "TRK_FACTORYRUN", displayName = "مجرى المصنع",
		theme = "factory", difficulty = "Medium",
		targetTimeMs = 65000, devGhostTimeMs = 57000, minPhysicalMs = 40000,
		origin = slot(5, 0), order = 5,
	},
	{
		id = "TRK_WINDISLES", displayName = "جزر الرياح",
		theme = "garden", difficulty = "Medium",
		targetTimeMs = 72000, devGhostTimeMs = 63000, minPhysicalMs = 45000,
		origin = slot(1, 1), order = 6,
	},
	{
		id = "TRK_TEMPLECOLUMNS", displayName = "أعمدة المعبد",
		theme = "temple", difficulty = "Medium",
		targetTimeMs = 80000, devGhostTimeMs = 70000, minPhysicalMs = 50000,
		origin = slot(2, 1), order = 7,
	},
	-- ===== 🔴 الحمراء =====
	{
		id = "TRK_TEMPLEHEART", displayName = "قلب المعبد",
		theme = "temple", difficulty = "Hard",
		targetTimeMs = 95000, devGhostTimeMs = 83000, minPhysicalMs = 60000,
		origin = slot(3, 1), order = 8,
	},
	{
		id = "TRK_NEONPEAKS", displayName = "قمم النيون",
		theme = "city", difficulty = "Hard",
		targetTimeMs = 105000, devGhostTimeMs = 92000, minPhysicalMs = 66000,
		origin = slot(4, 1), order = 9,
	},
	{
		id = "TRK_FACTORYCORE", displayName = "نواة المصنع",
		theme = "factory", difficulty = "Hard",
		targetTimeMs = 115000, devGhostTimeMs = 101000, minPhysicalMs = 72000,
		origin = slot(5, 1), order = 10,
	},
}

-- ============================================================
-- Helpers
-- ============================================================

--- تعريف مسار بالـ Id
function WorldLayout.getTrack(trackId)
	for _, t in ipairs(WorldLayout.TRACKS) do
		if t.id == trackId then
			return t
		end
	end
	error("[WorldLayout] مسار غير معروف: " .. tostring(trackId))
end

--- قائمة الـ Ids بالترتيب
function WorldLayout.trackIds()
	local ids = {}
	for _, t in ipairs(WorldLayout.TRACKS) do
		table.insert(ids, t.id)
	end
	return ids
end

--- الحد الأقصى للإزاحة عن الـ Origin (قاعدة Int16)
WorldLayout.MAX_TRACK_EXTENT = 600

return WorldLayout
