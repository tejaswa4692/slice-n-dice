extends Node

@export var bullet_scene: PackedScene
@export var muzzle: Node3D
@export var spread: float = 0.02

var shoot := false
@onready var rateoffire: Timer = $RateofFire

func spawn_bullets():
	if not rateoffire.is_stopped():
		return
	rateoffire.start()
	var bullet: Projectile = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	var basis: Basis = muzzle.global_transform.basis
	var dir: Vector3 = basis.x
	dir = dir.rotated(basis.x, randf_range(-spread, spread))
	dir = dir.rotated(basis.y, randf_range(-spread, spread))
	bullet.launch(muzzle.global_position, dir, get_parent())

func _process(delta: float) -> void:
	if Input.is_action_pressed("shoot"):
		shoot = true
		spawn_bullets()
	else:
		shoot = false
