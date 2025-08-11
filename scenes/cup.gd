extends StaticBody2D

class_name Cup

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	pass
	
	
func vanish() -> void:
	animation_player.play("vanish")
