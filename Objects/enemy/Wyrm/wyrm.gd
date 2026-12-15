extends Node3D
class_name Wyrm

signal vibration_finished

const TRAIL_STEP: float = 0.25

@export var segment_count: int = 14
@export var segment_spacing: float = 1.1
@export var head_size: float = 1.8
@export var tail_size: float = 0.6

@export_group("Wave")
@export var wave_amplitude: float = 0.6
@export var wave_frequency: float = 2.5
@export var wave_phase: float = 0.5

@export_group("Death")
@export var vibrate_strength: float = 1.0
@export var vibrate_duration: float = 5.0

@export_group("Health")
@export var health: float = 1000.0:
	set(value):
		health = value
		if health_bar:
			health_bar.value = value
@export_range(0.0, 1.0) var phase_two_threshold: float = 0.5
@export_flags_3d_physics var hitbox_layer: int = 1
@export_flags_3d_physics var player_mask: int = 0 

@onready var health_bar: HSlider = $Control/HealthBar
@onready var phases: Array[Node] = [$FirstPhase, $SecondPhase]

@export var touch_radius: float = 0.7

var touch: WyrmArea3D

var player: Player
var segments: Array[MeshInstance3D] = []
var trail: Array[Vector3] = []
var boss_phase: int = 0
var wave_time: float = 0.0
var vibrate_time: float = 0.0
var dying: bool = false


func _ready() -> void:
	health_bar.max_value = health
	health_bar.value = health
	create_segments()
	create_trail()
	await get_tree().process_frame
	player = PlayerRefrence.player
	phases[boss_phase].start()


func _process(delta: float) -> void:
	if player == null:
		return
	if dying:
		vibrate_time += delta
		if vibrate_time >= vibrate_duration:
			explode()
			return
	else:
		wave_time = fmod(wave_time + wave_frequency * delta, TAU)
		phases[boss_phase].run(delta)
	update_body()


func take_damage(damage: float) -> void:
	if dying:
		return
	health -= damage
	if health <= 0.0:
		dying = true
	elif boss_phase == 0 and health <= health_bar.max_value * phase_two_threshold:
		boss_phase = 1
		phases[1].start()


func create_segments() -> void:
	for i in segment_count:
		var size := lerpf(head_size, tail_size, float(i) / maxf(segment_count - 1, 1))
		segments.append(make_segment(size))
	create_touch()

func create_touch() -> void:
	var sphere := SphereShape3D.new()
	sphere.radius = touch_radius 
	var shape := CollisionShape3D.new()
	shape.shape = sphere
	touch = WyrmArea3D.new()
	touch.collision_layer = 0
	touch.collision_mask = player_mask
	touch.add_child(shape)
	segments[0].add_child(touch)
	print("touch created under ", touch.get_parent(), " radius ", sphere.radius)

func make_segment(size: float) -> MeshInstance3D:
	var segment := MeshInstance3D.new()
	segment.mesh = SphereMesh.new()
	segment.top_level = true
	segment.scale = Vector3.ONE * size
	add_child(segment)
	var sphere := SphereShape3D.new()
	sphere.radius = 0.5
	var shape := CollisionShape3D.new()
	shape.shape = sphere
	var hitbox := WyrmHitbox.new()
	hitbox.wyrm = self
	hitbox.collision_layer = hitbox_layer
	hitbox.collision_mask = 1
	hitbox.add_child(shape)
	segment.add_child(hitbox)
	
	segment.global_position = global_position
	return segment


func create_trail() -> void:
	var point_count := int(segment_count * segment_spacing / TRAIL_STEP) + 10
	for i in point_count:
		trail.append(global_position + Vector3.BACK * TRAIL_STEP * i)


func update_trail() -> void:
	if trail[0].distance_to(global_position) >= TRAIL_STEP:
		trail.push_front(global_position)
		trail.pop_back()


func point_along_trail(distance: float) -> Vector3:
	var previous := global_position
	for point in trail:
		var step := previous.distance_to(point)
		if step > 0.0 and step >= distance:
			return previous.lerp(point, distance / step)
		distance -= step
		previous = point
	return previous


func update_body() -> void:
	var shake := vibrate_strength * vibrate_time / vibrate_duration if dying else 0.0
	var up := global_basis.y
	
	for i in segments.size():
		var wave := sin(wave_time - i * wave_phase) * wave_amplitude
		var pos := point_along_trail(i * segment_spacing) + up * wave
		if dying:
			pos += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake
		segments[i].global_position = pos


func explode() -> void:
	vibration_finished.emit()
	for segment in segments:
		for j in 3:
			var blast = PlayerRefrence.explosion.instantiate()
			get_tree().root.add_child(blast)
			blast.global_position = segment.global_position + Vector3(
				randf_range(-20, 20), randf_range(-20, 20), randf_range(-20, 20))
			if blast.has_method("explode"):
				blast.explode()
	queue_free()
