extends Area3D
class_name Projectile

@export var speed: float = 80.0
@export var lifetime: float = 2.0
@export var damage: float = 5.0

var direction: Vector3 = Vector3.FORWARD
var shooter: Node = null
var age: float = 0.0

func launch(from: Vector3, dir: Vector3, who: Node = null) -> void:
	global_position = from
	direction = dir.normalized()
	shooter = who
	look_at(from + direction)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	age += delta
	if age >= lifetime:
		queue_free()

func _on_body_entered(body: Node3D) -> void:
	if body == shooter:
		return
	explode()
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()

func explode() -> void:
	var explosion_inst = PlayerRefrence.explosion.instantiate()
	get_tree().get_root().add_child(explosion_inst)
	explosion_inst.global_position = global_position
	explosion_inst.explode()
	pass
