class_name MovementComponent
extends Node

## Character fall speed
@export var gravity = 1000
@export var speed = 100
@export var jump_height = -300
@export var jump_horizontal = 100
@export var target: CharacterBody2D
@export var anim: AnimatedSprite2D 

enum State {
	Idle,
	Run,
	Jump
}

var current_state

func _ready():
	current_state = State.Idle
	print(target)

func _physics_process(delta: float) -> void:
	falling(delta)
	idle(delta)
	jump(delta)
	run(delta)
	
	animation_state()
	target.move_and_slide()
	
func falling(delta: float) -> void:
	# CHECK IF PLAYER'S ON THE FLOOR
	if !target.is_on_floor():
		target.velocity.y += gravity * delta
		current_state = State.Jump

func idle(delta):
	if target.is_on_floor():
		current_state = State.Idle

func run(delta):
	if !target.is_on_floor():
		return
	
	var direction = Input.get_axis("move_left", "move_right")
	
	if direction:
		target.velocity.x = direction * speed
	else:
		target.velocity.x = move_toward(target.velocity.x, 0, speed)
		
	if direction != 0:
		current_state = State.Run
		anim.flip_h = false if direction > 0 else true
	else:
		current_state = State.Idle


func jump(delta):
	if target.is_on_floor():
		if Input.is_action_just_pressed("jump"):
			target.velocity.y = jump_height
			current_state = State.Jump
	if !target.is_on_floor() and current_state == State.Jump:
		var direction = Input.get_axis("move_left", "move_right")
		target.velocity.x += direction * jump_horizontal * delta

func animation_state():
	match current_state:
		State.Idle:
			anim.play("idle")
		State.Run:
			anim.play("run")
		State.Jump:
			anim.play("falling")
