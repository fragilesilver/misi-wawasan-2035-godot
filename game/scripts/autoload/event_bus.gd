extends Node
## Global typed EventBus autoload (Call Down, Signal Up).

signal phase_changed(phase_name: String, turn_number: int)
signal unit_selected(unit: Node)
signal part_broken(unit: Node, part_name: String)
signal pilot_ejected(unit: Node)
signal frame_captured(unit: Node)
signal skill_chain_triggered(attacker: Node, skills: Array[String])
signal battle_ended(victory: bool, rank: String)
