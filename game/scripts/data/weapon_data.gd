class_name WeaponData
extends Resource
## Typed Weapon Resource supporting all 5 Misi Wawasan weapon families & 4 damage types.

enum Family { MELEE, ASSAULT, RAIL, MISSILE, EMP }
enum DamageType { IMPACT, PIERCE, THERMAL, EMP }

@export var id: String = ""
@export var display_name: String = ""
@export var family: Family = Family.ASSAULT
@export var damage_type: DamageType = DamageType.PIERCE
@export var power_per_hit: int = 20
@export var hits: int = 4
@export var base_accuracy: int = 78
@export var ap_cost: int = 4
@export var min_range: int = 1
@export var max_range: int = 3
@export var weight: int = 18
@export var eject_bonus: float = 0.0
@export var ap_drain: int = 0
@export var arm_sprite_key: String = "arm_rifle"
@export var vfx_muzzle: String = "muzzle_smg"
@export var vfx_impact: String = "bullet_impact"
@export var sfx_fire: String = "sfx_wpn_rifle_shot"


static func make(
	p_id: String, p_name: String, p_fam: Family, p_dtype: DamageType,
	p_pow: int, p_hits: int, p_acc: int, p_ap: int, p_min_r: int, p_max_r: int,
	p_wt: int, p_sprite: String, p_muzzle: String, p_impact: String, p_sfx: String,
	p_eject: float = 0.0, p_ap_drain: int = 0
) -> WeaponData:
	var w := WeaponData.new()
	w.id = p_id
	w.display_name = p_name
	w.family = p_fam
	w.damage_type = p_dtype
	w.power_per_hit = p_pow
	w.hits = p_hits
	w.base_accuracy = p_acc
	w.ap_cost = p_ap
	w.min_range = p_min_r
	w.max_range = p_max_r
	w.weight = p_wt
	w.arm_sprite_key = p_sprite
	w.vfx_muzzle = p_muzzle
	w.vfx_impact = p_impact
	w.sfx_fire = p_sfx
	w.eject_bonus = p_eject
	w.ap_drain = p_ap_drain
	return w
