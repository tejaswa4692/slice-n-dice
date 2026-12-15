extends Area3D
class_name WyrmArea3D

var armed: bool = false
var body_in: bool = false
var player = null

func _ready() -> void:
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)

func strike(duration: float = 0.0) -> void:
	for b in get_overlapping_bodies():
		if b.is_in_group("player"):
			b.hit(40)
			return

func try_hit(body: Node3D) -> void:
	if armed and body.has_method("hit"):
		print("tried hitting")
		armed = false
		body.hit(40)


func _on_body_entered(body: Node3D) -> void:
	
	print("entered something", body)
	if body.is_in_group("player"):
		print("player in ")
		player = body


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player = null
