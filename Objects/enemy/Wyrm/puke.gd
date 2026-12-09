extends Node

@export var puke_numbers: int = 30
@export var puke_force: float = 50.0

@onready var puke_scene: PackedScene = preload("uid://ogdtb8r7hjlm")
@onready var wyrm: Wyrm = owner as Wyrm
@export var spread_force: float = 2.0   # sideways impulse
@export var spawn_radius: float = 10.0    # random offset around the mouth


func puke_all_over() -> void:
	var mouth := wyrm.segments[0].global_position
	for i in puke_numbers:
		var puke: RigidBody3D = puke_scene.instantiate()
		get_tree().root.add_child(puke)

		var dir := Vector2.from_angle(randf() * TAU)
		puke.global_position = mouth + Vector3(dir.x, 0, dir.y) * randf() * spawn_radius
		puke.apply_impulse(Vector3(dir.x * spread_force, puke_force, dir.y * spread_force) * randf_range(0.5, 1.0))
