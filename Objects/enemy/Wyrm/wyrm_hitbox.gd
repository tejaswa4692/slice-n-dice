extends StaticBody3D
class_name WyrmHitbox

var wyrm: Wyrm

func take_damage(amount: float) -> void:
	wyrm.take_damage(amount)
