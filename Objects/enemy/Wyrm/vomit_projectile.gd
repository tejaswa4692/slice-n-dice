extends Node3D
class_name Vomit_Projectile

@export var speed: float = 50
@export var lifetime: float = 6.0
@export var lead_time: float = 0.5

@onready var splat = preload("uid://cklpcji6k8r3n")
@onready var hit_loc: RayCast3D = $HitLoc

var direction: Vector3 = Vector3.FORWARD

func _ready() -> void:
	set_process(false)

func set_track(player: CharacterBody3D, from: Vector3) -> void:
	global_position = from
	var flat_velocity := Vector3(player.velocity.x, 0.0, player.velocity.z)
	var aim_point := player.global_position + flat_velocity * lead_time
	direction = (aim_point - from).normalized()
	if absf(direction.dot(Vector3.UP)) < 0.999:
		look_at(global_position + direction, Vector3.UP)
	set_process(true)



func _process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	global_position += direction * speed * delta

func spawn_splat(location: Vector3) -> void:
	var splat_inst: Node3D = splat.instantiate()
	get_tree().current_scene.add_child(splat_inst)
	splat_inst.global_position = location
	splat_inst.scale *= 5

func _on_hit_box_body_entered(body: Node3D) -> void:
	if body.is_in_group("world"):
		
		hit_loc.target_position = hit_loc.to_local(hit_loc.global_position + Vector3.DOWN * 5.0)
		hit_loc.force_raycast_update()
		
		var collision_pt: Vector3 = hit_loc.get_collision_point()
		spawn_splat(collision_pt)
		queue_free()

func take_damage(damage) -> void:
	queue_free()
