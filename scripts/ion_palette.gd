extends RefCounted
## Locked IonCore art direction. Reuse these colors across world, characters, effects, and UI.

const VOID := Color("#070b1b")
const DEEP_INDIGO := Color("#10172f")
const MIDNIGHT_TEAL := Color("#102b38")
const HORIZON_TEAL := Color("#183e50")
const SKY_GLOW := Color("#24586a")
const CYAN := Color("#55e8f2")
const CYAN_BRIGHT := Color("#a0fbff")
const CYAN_DEEP := Color("#087f9b")
const ION_VIOLET := Color("#9b70ff")
const VIOLET_DEEP := Color("#513c91")
const AMBER := Color("#ffb45f")
const AMBER_DARK := Color("#a95e36")
const SOIL := Color("#17252b")
const SOIL_MID := Color("#26363a")
const BASALT := Color("#26313c")
const MOSS := Color("#315c55")
const MOSS_GLOW := Color("#4bc6a1")
const CRYSTAL_CYAN := Color("#6df5f2")
const CRYSTAL_VIOLET := Color("#b18aff")
const CRYSTAL_AMBER := Color("#ffc078")
const GLASS_DARK := Color(0.025, 0.055, 0.085, 0.88)
const GLASS_EDGE := Color(0.24, 0.78, 0.86, 0.72)
const TEXT_PRIMARY := Color("#e7f7fa")
const TEXT_MUTED := Color("#9dbbc4")
const TEXT_ACCENT := Color("#75dce7")

static func crystal_color(kind: String) -> Color:
	match kind:
		"violet", "Auralith Bloom":
			return CRYSTAL_VIOLET
		"amber", "Cinder Ore":
			return CRYSTAL_AMBER
		"moss", "Mireglass":
			return MOSS_GLOW
		_:
			return CRYSTAL_CYAN

static func glow_color(kind: String) -> Color:
	return crystal_color(kind) * 0.72
