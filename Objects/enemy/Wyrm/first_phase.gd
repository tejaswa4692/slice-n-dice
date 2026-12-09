extends Node

@export var speed: float = 8.0
@export var turn_rate: float = 1.2
@export var orbit_radius: float = 25.0
@export var orbit_height: float = 14.0
@export var height_variation: float = 4.0
@export var orbit_clockwise: bool = true
@export var correction_strength: float = 1.0

@onready var wyrm: Wyrm = get_parent()

var heading := Vector3.FORWARD
var time: float = 0.0


func start() -> void:
	heading = -wyrm.global_basis.z


func run(delta: float) -> void:
	time += delta
	turn_toward(get_desired_direction(), delta)
	move(delta)
	wyrm.update_trail()


func get_desired_direction() -> Vector3:
	var to_player := wyrm.player.global_position - wyrm.global_position
	var flat := Vector3(to_player.x, 0, to_player.z)
	var radial_out := -flat.normalized() if flat.length_squared() > 0.0001 else Vector3.RIGHT
	var tangent := Vector3(-radial_out.z, 0, radial_out.x)
	if not orbit_clockwise:
		tangent = -tangent

	var target_height := wyrm.player.global_position.y + orbit_height + sin(time * 0.4) * height_variation
	var radial_err := clampf((orbit_radius - flat.length()) / orbit_radius, -1.0, 1.0)
	var height_err := clampf((target_height - wyrm.global_position.y) / orbit_height, -1.0, 1.0)

	return (tangent + radial_out * radial_err * correction_strength + Vector3.UP * height_err * correction_strength).normalized()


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
