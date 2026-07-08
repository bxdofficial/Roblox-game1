--!nonstrict
--[[
	ThemePalettes.lua  (ModuleScript — ServerStorage/WorldBuilder)
	لوحات الألوان والخامات المركزية للثيمات الأربعة:
	☁️ garden · 🌃 city · ⚙️ factory · 🏛️ temple
	+ ألوان الصعوبة (🟢🟡🔴) وألوان النظام (Checkpoints/Kill/Secrets).
]]

local Palettes = {}

-- ============================================================
-- ألوان النظام الموحّدة (لا تتغير بين الثيمات)
-- ============================================================
Palettes.System = {
	SpawnPad      = Color3.fromRGB(80, 200, 120),
	StartGate     = Color3.fromRGB(90, 220, 255),
	FinishGate    = Color3.fromRGB(255, 215, 0),
	Checkpoint    = Color3.fromRGB(64, 156, 255),
	CheckpointLit = Color3.fromRGB(120, 220, 255),
	KillVolume    = Color3.fromRGB(255, 40, 40),
	SecretTrigger = Color3.fromRGB(190, 90, 255),
}

Palettes.Difficulty = {
	Easy   = Color3.fromRGB(70, 200, 90),    -- 🟢
	Medium = Color3.fromRGB(245, 195, 50),   -- 🟡
	Hard   = Color3.fromRGB(230, 60, 60),    -- 🔴
}

-- ============================================================
-- ☁️ الحديقة العائمة — عشب زاهي، صخور بيضاء، شلالات، دفء
-- ============================================================
Palettes.garden = {
	name = "garden",
	displayName = "الحديقة العائمة",
	emoji = "☁️",
	-- منصات اللعب
	play = {
		main   = { Material = Enum.Material.Grass,       Color = Color3.fromRGB(106, 190, 82)  },
		alt    = { Material = Enum.Material.LeafyGrass,  Color = Color3.fromRGB(88, 172, 74)   },
		stone  = { Material = Enum.Material.Marble,      Color = Color3.fromRGB(235, 235, 228) },
		wood   = { Material = Enum.Material.WoodPlanks,  Color = Color3.fromRGB(168, 122, 76)  },
		soil   = { Material = Enum.Material.Ground,      Color = Color3.fromRGB(126, 96, 68)   },
	},
	decor = {
		rock     = { Material = Enum.Material.Rock,       Color = Color3.fromRGB(226, 224, 216) },
		foliage  = { Material = Enum.Material.LeafyGrass, Color = Color3.fromRGB(64, 150, 62)   },
		flower   = { Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 150, 190) },
		water    = { Material = Enum.Material.Glass,      Color = Color3.fromRGB(120, 200, 255), Transparency = 0.35 },
		trunk    = { Material = Enum.Material.Wood,       Color = Color3.fromRGB(120, 84, 56)   },
	},
	light = {
		ambient        = Color3.fromRGB(150, 165, 180),
		outdoorAmbient = Color3.fromRGB(160, 170, 150),
		sunAngle       = 45,
		fogColor       = Color3.fromRGB(205, 225, 250),
		fogEnd         = 900,
		atmosphereDensity = 0.28,
		atmosphereColor   = Color3.fromRGB(199, 224, 255),
	},
}

-- ============================================================
-- 🌃 مدينة النيون — ليل، Neon أزرق/بنفسجي/وردي، مطر خفيف
-- ============================================================
Palettes.city = {
	name = "city",
	displayName = "مدينة النيون",
	emoji = "🌃",
	play = {
		main   = { Material = Enum.Material.Concrete,   Color = Color3.fromRGB(58, 60, 72)    },
		alt    = { Material = Enum.Material.Slate,      Color = Color3.fromRGB(44, 46, 58)    },
		metal  = { Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(96, 100, 112) },
		glass  = { Material = Enum.Material.Glass,      Color = Color3.fromRGB(70, 90, 130), Transparency = 0.25 },
	},
	decor = {
		neonBlue   = { Material = Enum.Material.Neon, Color = Color3.fromRGB(60, 170, 255)  },
		neonPurple = { Material = Enum.Material.Neon, Color = Color3.fromRGB(170, 80, 255)  },
		neonPink   = { Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 80, 180)  },
		building   = { Material = Enum.Material.Concrete, Color = Color3.fromRGB(34, 36, 46) },
		metalDark  = { Material = Enum.Material.Metal, Color = Color3.fromRGB(52, 54, 62)    },
		screen     = { Material = Enum.Material.Neon,  Color = Color3.fromRGB(30, 220, 200)  },
	},
	light = {
		ambient        = Color3.fromRGB(40, 45, 70),
		outdoorAmbient = Color3.fromRGB(35, 38, 60),
		sunAngle       = -30, -- ليل
		fogColor       = Color3.fromRGB(18, 20, 38),
		fogEnd         = 650,
		atmosphereDensity = 0.42,
		atmosphereColor   = Color3.fromRGB(52, 48, 92),
	},
}

-- ============================================================
-- ⚙️ المصنع — معدن صدئ، أنابيب، بخار، برتقالي صناعي
-- ============================================================
Palettes.factory = {
	name = "factory",
	displayName = "المصنع",
	emoji = "⚙️",
	play = {
		main   = { Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(130, 126, 116) },
		alt    = { Material = Enum.Material.Metal,        Color = Color3.fromRGB(110, 104, 96)  },
		rust   = { Material = Enum.Material.CorrodedMetal, Color = Color3.fromRGB(140, 92, 60)  },
		grate  = { Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(88, 86, 82)    },
	},
	decor = {
		pipe      = { Material = Enum.Material.Metal,         Color = Color3.fromRGB(96, 88, 80)  },
		pipeRust  = { Material = Enum.Material.CorrodedMetal, Color = Color3.fromRGB(150, 96, 58) },
		tank      = { Material = Enum.Material.Metal,         Color = Color3.fromRGB(78, 96, 88)  },
		warnStripe = { Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(240, 190, 40) },
		lampOrange = { Material = Enum.Material.Neon,         Color = Color3.fromRGB(255, 150, 50) },
		belt      = { Material = Enum.Material.Rubber,        Color = Color3.fromRGB(40, 40, 42)  },
	},
	light = {
		ambient        = Color3.fromRGB(70, 58, 48),
		outdoorAmbient = Color3.fromRGB(80, 64, 50),
		sunAngle       = 15,
		fogColor       = Color3.fromRGB(60, 50, 42),
		fogEnd         = 550,
		atmosphereDensity = 0.5,
		atmosphereColor   = Color3.fromRGB(120, 90, 60),
	},
}

-- ============================================================
-- 🏛️ المعبد — حجر رملي، أعمدة، نباتات، أشعة ضوء، غبار ذهبي
-- ============================================================
Palettes.temple = {
	name = "temple",
	displayName = "المعبد القديم",
	emoji = "🏛️",
	play = {
		main   = { Material = Enum.Material.Sandstone,  Color = Color3.fromRGB(214, 186, 140) },
		alt    = { Material = Enum.Material.Limestone,  Color = Color3.fromRGB(198, 176, 138) },
		carved = { Material = Enum.Material.Slate,      Color = Color3.fromRGB(178, 152, 112) },
		old    = { Material = Enum.Material.Cobblestone, Color = Color3.fromRGB(166, 144, 108) },
	},
	decor = {
		column   = { Material = Enum.Material.Sandstone, Color = Color3.fromRGB(226, 200, 156) },
		vines    = { Material = Enum.Material.LeafyGrass, Color = Color3.fromRGB(74, 140, 66)  },
		gold     = { Material = Enum.Material.Metal,     Color = Color3.fromRGB(212, 175, 55)  },
		flame    = { Material = Enum.Material.Neon,      Color = Color3.fromRGB(255, 170, 60)  },
		statue   = { Material = Enum.Material.Slate,     Color = Color3.fromRGB(150, 132, 100) },
		lightRay = { Material = Enum.Material.Neon,      Color = Color3.fromRGB(255, 236, 180), Transparency = 0.75 },
	},
	light = {
		ambient        = Color3.fromRGB(96, 84, 62),
		outdoorAmbient = Color3.fromRGB(120, 104, 76),
		sunAngle       = 60,
		fogColor       = Color3.fromRGB(160, 140, 100),
		fogEnd         = 700,
		atmosphereDensity = 0.38,
		atmosphereColor   = Color3.fromRGB(220, 190, 130),
	},
}

-- ============================================================
-- Helpers
-- ============================================================

Palettes.ALL_THEMES = { "garden", "city", "factory", "temple" }

--- إرجاع لوحة ثيم بالاسم (مع خطأ واضح لو غلط)
function Palettes.get(themeName)
	local p = Palettes[themeName]
	assert(p and type(p) == "table" and p.name, "[ThemePalettes] ثيم غير معروف: " .. tostring(themeName))
	return p
end

--- تطبيق خامة/لون من اللوحة على Part في سطر واحد
function Palettes.apply(part, spec)
	part.Material = spec.Material
	part.Color = spec.Color
	if spec.Transparency then
		part.Transparency = spec.Transparency
	end
	return part
end

--- لون الصعوبة من اسمها
function Palettes.difficultyColor(difficulty)
	return Palettes.Difficulty[difficulty] or Palettes.Difficulty.Easy
end

return Palettes
