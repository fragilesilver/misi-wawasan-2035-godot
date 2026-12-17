class_name SkillData
extends Resource
## Battle Skill Resource for sequential FM3-style Skill Chains.

enum Kind {
	TARGET_ARM, TARGET_LEG, TARGET_BODY, DOUBLE_TAP, OVERCLOCK, SHOCK_EJECT, EMP_SURGE,
	SHIELD_BRACE, EMERGENCY_HOLD, FIRST_STRIKE, AEGIS_BRACE, COUNTER_SURGE,
	HEX_BREAKER, EAGLE_EYE, KERIS_FLURRY, AP_SIPHON
}

@export var id: String = ""
@export var display_name: String = ""
@export var kind: Kind = Kind.DOUBLE_TAP
@export var trigger_rate: float = 0.20
@export var dmg_mult: float = 1.0
@export var offensive: bool = true
@export var allowed_families: Array[int] = []
@export var description: String = ""


static func make(
	p_id: String, p_name: String, p_kind: Kind, p_rate: float, p_mult: float,
	p_off: bool, p_fams: Array[int], p_desc: String = ""
) -> SkillData:
	var s := SkillData.new()
	s.id = p_id
	s.display_name = p_name
	s.kind = p_kind
	s.trigger_rate = p_rate
	s.dmg_mult = p_mult
	s.offensive = p_off
	s.allowed_families = p_fams
	s.description = p_desc
	return s
