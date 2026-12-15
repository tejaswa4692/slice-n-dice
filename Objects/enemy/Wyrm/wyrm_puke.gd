extends RigidBody3D
@onready var splat = preload("uid://cklpcji6k8r3n")

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	for i in state.get_contact_count():
		var other = state.get_contact_collider_object(i)
		if other and other.is_in_group("world"):
			var pos: Vector3 = state.get_contact_local_position(i)  # global space
			call_deferred("_hit_world", pos)
			return

func spawn_splat(location: Vector3) -> void:
	var splat_inst: Node3D = splat.instantiate()
	get_tree().current_scene.add_child(splat_inst)
	splat_inst.global_position = location
	splat_inst.scale *= 5


func _hit_world(pos: Vector3) -> void:
	spawn_splat(pos)
	queue_free()
