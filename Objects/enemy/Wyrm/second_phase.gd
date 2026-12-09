extends Node

enum State { DIVE, BURROW, EMERGE }

@export var start_speed: float = 8.0
@export var max_speed: float = 35.0
@export var acceleration: float = 6.0
@export var turn_rate: float = 2.5
@export var dive_depth: float = 15.0     
@export var peak_height: float = 20.0   
@export var emerge_distance: float = 15.0 
@export var burrow_timeout: float = 6.0   
@export_range(0.0, 1.5) var lead: float = 1.0 

@onready var wyrm: Wyrm = get_parent()
@onready var puke: Node = $Puke

@export var warn_distance: float = 40.0   # how far out the rumble starts, beyond emerge_distance
@export var shake_strength: float = 0.1   # max camera offset

var state := State.DIVE
var state_time: float = 0.0
var speed: float = 0.0
var heading := Vector3.FORWARD
var dive_flat := Vector3.FORWARD
var emerge_point := Vector3.ZERO

var surfaced: bool = false


func start() -> void:
	heading = -wyrm.global_basis.z
	speed = start_speed
	set_state(State.DIVE)


func run(delta: float) -> void:
	speed = move_toward(speed, max_speed, acceleration * delta)
	state_time += delta
	
	var pos := wyrm.global_position
	var ground := predict_ground_point(pos)
	var desired := heading
	var shake := 0.0
	
	match state:
		State.DIVE:
			desired = (dive_flat * 0.6 + Vector3.DOWN).normalized()
			if pos.y < wyrm.player.global_position.y - dive_depth:
				set_state(State.BURROW)
		State.BURROW:
			desired = (Vector3(ground.x, ground.y - dive_depth, ground.z) - pos).normalized()
			var flat_dist := Vector2(pos.x - ground.x, pos.z - ground.z).length()
			# rumble ramps up as it closes in
			shake = shake_strength * clampf(1.0 - (flat_dist - emerge_distance) / warn_distance, 0.0, 1.0)
			if flat_dist < emerge_distance or state_time > burrow_timeout:
				set_state(State.EMERGE)
		State.EMERGE:
			if pos.y < wyrm.player.global_position.y - 2.0:
				emerge_point = Vector3(ground.x, ground.y + peak_height, ground.z)
			elif not surfaced:
				surfaced = true
				
				print("trying strike")
				wyrm.touch.strike()
				
				puke.puke_all_over()
			desired = (emerge_point - pos).normalized()
			if pos.y > emerge_point.y - 2.0:
				set_state(State.DIVE)
				
	update_shake(shake)
	turn_toward(desired, delta)
	move(delta)
	wyrm.update_trail()



func set_state(new_state: State) -> void:
	state = new_state
	state_time = 0.0
	if state == State.DIVE:
		var flat := Vector3(heading.x, 0, heading.z)
		dive_flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.FORWARD
	elif state == State.EMERGE:
		puke.puke_all_over()
		surfaced = false


func turn_toward(desired: Vector3, delta: float) -> void:
	var angle := heading.angle_to(desired)
	if angle < 0.0001:
		return

	var axis := heading.cross(desired)
	if axis.length_squared() < 0.000001:
		axis = Vector3.UP
	heading = heading.rotated(axis.normalized(), minf(angle, turn_rate * delta))


func move(delta: float) -> void:
	wyrm.global_position += heading * speed * delta
	if absf(heading.dot(Vector3.UP)) < 0.999:
		wyrm.look_at(wyrm.global_position + heading, Vector3.UP)



func predict_ground_point(from: Vector3) -> Vector3:
	var p := wyrm.player
	var vel := Vector3(p.velocity.x, 0, p.velocity.z)
	var point := p.global_position
	for i in 2: 
		var t := from.distance_to(point) / maxf(speed, 1.0)
		point = p.global_position + vel * t * lead
	return point

func update_shake(strength: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	camera.h_offset = randf_range(-1.0, 1.0) * strength
	camera.v_offset = randf_range(-1.0, 1.0) * strength
