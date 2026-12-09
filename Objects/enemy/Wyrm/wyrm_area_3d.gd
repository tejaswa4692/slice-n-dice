extends Area3D
class_name WyrmArea3D

var armed: bool = false
var body_in: bool = false
var player = null

func strike(duration: float = 0.3) -> void:
	print(player)
	if player != null:
		player.hit()
	#armed = true
	#for body in get_overlapping_bodies():
		#try_hit(body)
	#await get_tree().create_timer(duration).timeout
	#armed = false


func try_hit(body: Node3D) -> void:
	print(body)
	if armed and body.has_method("hit"):
		print("tried hitting")
		armed = false
		body.hit()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		print("player in ")
		player = body


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player = null
