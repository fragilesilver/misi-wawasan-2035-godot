class_name FactionPalette
extends RefCounted
## Complete Phase 2.1 Art Bible 5-tone armor ramps & trim/optic accents for all 8 factions/pilots.

static func get_palette(key: String) -> Dictionary:
	match key:
		"hadi":
			return {
				"ramp": [Color("#1A2230"), Color("#3B4B61"), Color("#7A8EA3"), Color("#CBD5E1"), Color("#F8FAFC")],
				"trim": Color("#E6B84C"), "optic": Color("#4CE0D2"),
			}
		"nura":
			return {
				"ramp": [Color("#0D2B33"), Color("#165A66"), Color("#249399"), Color("#64D2D6"), Color("#D7F9F8")],
				"trim": Color("#FF7B54"), "optic": Color("#6FFFE9"),
			}
		"surya":
			return {
				"ramp": [Color("#1E1D1B"), Color("#46433E"), Color("#736E65"), Color("#A8A297"), Color("#DFDCD5")],
				"trim": Color("#E88D2A"), "optic": Color("#FFD166"),
			}
		"meiling":
			return {
				"ramp": [Color("#1A2A28"), Color("#3A5A53"), Color("#739B8F"), Color("#B7D3C6"), Color("#EDF7F2")],
				"trim": Color("#E6B84C"), "optic": Color("#5EEAD4"),
			}
		"iskandar":
			return {
				"ramp": [Color("#0D1B36"), Color("#1B3668"), Color("#2E589E"), Color("#5E8CD4"), Color("#BBD6FA")],
				"trim": Color("#E6B84C"), "optic": Color("#6FFFE9"),
			}
		"zaki":
			return {
				"ramp": [Color("#142218"), Color("#27422E"), Color("#436B49"), Color("#749C6E"), Color("#BDD6AE")],
				"trim": Color("#D4A359"), "optic": Color("#80FFDB"),
			}
		"meridian":
			return {
				"ramp": [Color("#111116"), Color("#272732"), Color("#474759"), Color("#7A7A91"), Color("#B8B8CC")],
				"trim": Color("#E63946"), "optic": Color("#FF9E9E"),
			}
		"hantu":
			return {
				"ramp": [Color("#0C0818"), Color("#21153B"), Color("#3D2466"), Color("#7B4BB8"), Color("#C79EFF")],
				"trim": Color("#A855F7"), "optic": Color("#6FFFE9"),
			}
		"diraja_gold":
			return {
				"ramp": [Color("#2B210B"), Color("#5C4414"), Color("#9A7422"), Color("#E6B84C"), Color("#FFF7D6")],
				"trim": Color("#F8FAFC"), "optic": Color("#38BDF8"),
			}
		"temburong_camo":
			return {
				"ramp": [Color("#0B1D14"), Color("#183E2A"), Color("#2C6B47"), Color("#549A6E"), Color("#A7E3BC")],
				"trim": Color("#D4A359"), "optic": Color("#6FFFE9"),
			}
		"seria_desert":
			return {
				"ramp": [Color("#291D12"), Color("#583E26"), Color("#966E46"), Color("#C9A273"), Color("#EFE0C4")],
				"trim": Color("#FB923C"), "optic": Color("#38BDF8"),
			}
		"obsidian_spec":
			return {
				"ramp": [Color("#090B10"), Color("#171C26"), Color("#2A3342"), Color("#475569"), Color("#94A3B8")],
				"trim": Color("#38BDF8"), "optic": Color("#22D3EE"),
			}
		"kampong_teal":
			return {
				"ramp": [Color("#082026"), Color("#0F4C5C"), Color("#1B7F8C"), Color("#48B8C0"), Color("#BFF4F6")],
				"trim": Color("#E6B84C"), "optic": Color("#FDE047"),
			}
		"crimson_ace":
			return {
				"ramp": [Color("#24090E"), Color("#591521"), Color("#991B2E"), Color("#DC2638"), Color("#FCA5A5")],
				"trim": Color("#FACC15"), "optic": Color("#6FFFE9"),
			}
		_:
			return {
				"ramp": [Color("#1A2230"), Color("#3B4B61"), Color("#7A8EA3"), Color("#CBD5E1"), Color("#F8FAFC")],
				"trim": Color("#E6B84C"), "optic": Color("#4CE0D2"),
			}


static func get_palette_label(key: String) -> String:
	match key:
		"diraja_gold": return "DIRAJA GOLD"
		"temburong_camo": return "TEMBURONG CAMO"
		"seria_desert": return "SERIA DESERT"
		"obsidian_spec": return "OBSIDIAN SPEC"
		"kampong_teal": return "KAMPONG TEAL"
		"crimson_ace": return "CRIMSON ACE"
		_: return key.to_upper()


static func apply_to_material(mat: ShaderMaterial, key: String) -> void:
	var p := get_palette(key)
	var ramp: Array = p["ramp"]
	for i in range(5):
		mat.set_shader_parameter("ramp_%d" % i, ramp[i])
	mat.set_shader_parameter("trim_color", p["trim"])
	mat.set_shader_parameter("optic_color", p["optic"])
