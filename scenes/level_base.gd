extends Node2D

@onready var marker_2d: Marker2D = $Marker2D
@onready var water: Area2D = $Water
@onready var water_splash: AudioStreamPlayer2D = $WaterSplash

var animal_instance = preload('res://scenes/angry_bird.tscn')
var animal

func _ready() -> void:
	spawn_animal()
	water.body_entered.connect(on_body_entered)
	
	
func spawn_animal():
	animal = animal_instance.instantiate()
	animal.position = marker_2d.position
	add_child(animal)
	animal.animal_died.connect(on_animal_died)
	
	
func on_animal_died() -> void:
	get_tree().create_timer(0.5).timeout.connect(spawn_animal)
	
	
func on_body_entered(body: Node2D) -> void:
	water_splash.play()
	animal.on_screen_exited()
