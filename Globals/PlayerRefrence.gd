extends Node

@onready var player = get_tree().get_first_node_in_group("player")
@onready var explosion = preload("uid://ddkvsfssgnohj")
var player_health: int = 100:
	set(value):
		player_health = value
		player.health_bar.value = value
