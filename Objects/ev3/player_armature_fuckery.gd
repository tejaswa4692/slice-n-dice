extends Node
class_name ragdoll_sim

@onready var player_skelly: Skeleton3D = $"../rig/Skeleton3D"
@onready var sim: PhysicalBoneSimulator3D = $"../rig/Skeleton3D/PhysicalBoneSimulator3D"
@onready var anim_tree: AnimationTree = $"../AnimationTree2"
var ragdoll_status: bool = false

func get_def_bones() -> Array[StringName]:
	var result: Array[StringName] = []
	for i in player_skelly.get_bone_count():
		var n := player_skelly.get_bone_name(i)
		if n.begins_with("DEF-"):
			result.append(StringName(n))
	return result

func ragdoll() -> void:
	var bones := get_def_bones()
	ragdoll_status = true
	anim_tree.active = false
	sim.physical_bones_start_simulation(bones)
	print("simulating: ", sim.is_simulating_physics())

func stop_ragdoll() -> void:
	ragdoll_status = false
	sim.physical_bones_stop_simulation()
	anim_tree.active = true


func _on_button_pressed() -> void:
	print("trying")
	if ragdoll_status:
		stop_ragdoll()
	else:
		ragdoll()
