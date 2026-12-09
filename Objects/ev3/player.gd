extends CharacterBody3D
class_name Player

@onready var walk_controller: PlayerWalkController = $PlayerWalkController

@onready var playermesh: Node3D = $rig


var canmove: bool = true

func _ready() -> void:
	$UI/TextEdit.hide() # REmove later
	$Step1.play()

func _physics_process(delta: float) -> void:
	walk_controller.apply_gravity(self, delta)
	if canmove:
		walk_controller.update(self, delta)
	else:
		walk_controller.stop(self, delta)
	move_and_slide()
	walk_controller.lean(playermesh, delta)
	walk_controller.update_animation(delta)

func iframe_on() -> void:
	set_collision_mask_value(1, false) 

func iframe_off() -> void:
	set_collision_mask_value(1, true)

func hit() -> void:
	$UI/TextEdit.show()
	await get_tree().create_timer(0.4).timeout
	$UI/TextEdit.hide()
	print("Hit")
