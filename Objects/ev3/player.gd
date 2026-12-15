extends CharacterBody3D
class_name Player

@onready var walk_controller: PlayerWalkController = $PlayerWalkController
var invincible := false
@onready var playermesh: Node3D = $rig
@onready var ragdoll: ragdoll_sim = $PlayerArmatureFuckery

@onready var health_bar: ProgressBar = $UI/HealthBar


var canmove: bool = true

func _ready() -> void:
	$UI/TextEdit.hide() # REmove later
	$Step1.play()

func _physics_process(delta: float) -> void:
	#if ragdoll.ragdoll_status: # Didnt work bruh this is so lame
		#move_and_slide()
		#return
	if PlayerRefrence.player_health <= 0:
		$UI/TextEdit.show()
		return
	walk_controller.apply_gravity(self, delta)
	if canmove:
		walk_controller.update(self, delta)
	else:
		walk_controller.stop(self, delta)
	move_and_slide()
	walk_controller.lean(playermesh, delta)
	walk_controller.update_animation(delta)

func iframe_on() -> void:
	invincible = true
	print(invincible, "iframe on")
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)

func iframe_off() -> void:
	invincible = false
	print(invincible, "iframe off")
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)

func hit(damage) -> void:
	if invincible:
		return
	PlayerRefrence.player_health -= damage
	print(PlayerRefrence.player_health)
	Engine.time_scale = 0.05
	await get_tree().create_timer(0.15, true, false, true).timeout
	Engine.time_scale = 1.0
	await get_tree().create_timer(0.15).timeout
