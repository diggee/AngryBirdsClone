extends RigidBody2D

@onready var arrow: Sprite2D = $Arrow
@onready var visible_on_screen_notifier_2d: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@onready var label: Label = $Label
@onready var stretch_sound_2d: AudioStreamPlayer2D = $StretchSound2D
@onready var launch_sound_2d: AudioStreamPlayer2D = $LaunchSound2D
@onready var kick_sound_2d: AudioStreamPlayer2D = $KickSound2D


enum BirdState {READY, DRAG, RELEASE}
const DRAG_LIM_MAX: Vector2 = Vector2(0, 60)
const DRAG_LIM_MIN: Vector2 = Vector2(-60, 0)
const IMPULSE: float = 15.0

var state: BirdState = BirdState.READY
var start: Vector2 = Vector2.ZERO
var drag_start: Vector2 = Vector2.ZERO
var dragged_vector: Vector2 = Vector2.ZERO
var arrow_scale: Vector2 = Vector2.ZERO

signal animal_died

func _ready() -> void:
	input_event.connect(on_input_detected) 
	visible_on_screen_notifier_2d.screen_exited.connect(on_screen_exited)
	sleeping_state_changed.connect(on_sleeping_state_changed)
	body_entered.connect(on_body_entered)
	
	arrow_scale = arrow.scale
	arrow.visible = false
	start = position


func _process(_delta: float) -> void:
	pass
	
	
func _physics_process(_delta: float) -> void:
	update_state()
	update_debug_label()
	
	
func update_debug_label() -> void:
	var ds: String = "ST:%s SL:%s FR:%s\n" % [
		BirdState.keys()[state], sleeping, freeze
	]
	ds += "start vector: %.1f, %.1f\n" % [drag_start.x, drag_start.y]
	ds += "dragged vector: %.1f, %.1f" % [dragged_vector.x, dragged_vector.y]
	label.text = ds
	
	
func start_dragging() -> void:
	arrow.visible = true
	drag_start = get_global_mouse_position()
	
	
func calculate_impulse() -> Vector2:
	return dragged_vector * -IMPULSE
	
	
func start_release() -> void:
	arrow.visible = false
	launch_sound_2d.play()
	freeze = false
	apply_central_impulse(calculate_impulse())
	
	
func handle_dragging() -> void:
	var new_drag_vector: Vector2 = get_global_mouse_position() - drag_start
	new_drag_vector = new_drag_vector.clamp(DRAG_LIM_MIN, DRAG_LIM_MAX)
	var diff: Vector2 = new_drag_vector - dragged_vector
	if diff.length() > 0 and !stretch_sound_2d.playing:
		stretch_sound_2d.play()
		
	dragged_vector = new_drag_vector
	position = start + dragged_vector
	arrow.rotation = PI + dragged_vector.angle()
	arrow.scale = Vector2(lerp(arrow_scale.x, arrow_scale.x*4, clamp(calculate_impulse().length()/1500.0, 0.0, 1.0)), 
	lerp(arrow_scale.x, arrow_scale.x*2, clamp(calculate_impulse().length()/1500.0, 0.0, 1.0)))
	
	
func change_state(new_state: BirdState) -> void:
	if state == new_state:
		return
		
	state = new_state
	match state:
		BirdState.DRAG:
			start_dragging()
		BirdState.RELEASE:
			start_release()


func update_state() -> void:
	match state:
		BirdState.DRAG:
			handle_dragging()
			
			
func on_input_detected(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("drag") and state == BirdState.READY:
		change_state(BirdState.DRAG)
	
	
func _unhandled_input(event: InputEvent) -> void:
	if state == BirdState.DRAG and event.is_action_released("drag"):
		call_deferred('change_state', BirdState.RELEASE)
		

func on_screen_exited():
	animal_died.emit()
	call_deferred('queue_free')


func on_sleeping_state_changed():
	for body in get_colliding_bodies():
		if body is Cup:
			body.call_deferred('vanish')
	
	
func on_body_entered(body: Node) -> void:
	kick_sound_2d.play()
