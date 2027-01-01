extends CharacterBody2D
@onready var anim = $AnimatedSprite2D

const GRAVITY = 1000
const SPEED = 100
const JUMP = -300
const JUMP_HORIZONTAL = 100

enum State {
	Falling,
	Idle,
	Run,
	Jump
}

var current_state
var shoot_state

func _ready():
	current_state = State.Idle
	shoot_state = false
	
func _process(delta):
	pass
	
func _physics_process(delta: float) -> void:
	player_falling(delta)
	player_idle(delta)
	player_run(delta)
	player_jump(delta)
	player_shoot(delta)
	
	
	animation_state()
	move_and_slide()
	
	print(shoot_state)
	
func player_falling(delta: float) -> void:
	# CHECK IF PLAYER'S ON THE FLOOR
	if !is_on_floor():
		velocity.y += GRAVITY * delta
		current_state = State.Jump

func player_idle(delta):
	if is_on_floor():
		current_state = State.Idle
		
func player_run(delta):
	if !is_on_floor():
		return
	
	var direction = Input.get_axis("move_left", "move_right")
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	if direction != 0:
		current_state = State.Run
		anim.flip_h = false if direction > 0 else true
	else:
		current_state = State.Idle
		
func player_jump(delta):
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP
			current_state = State.Jump
	if !is_on_floor() and current_state == State.Jump:
		var direction = Input.get_axis("move_left", "move_right")
		velocity.x += direction * JUMP_HORIZONTAL * delta
		
		
func player_shoot(delta):
	if Input.is_action_pressed("shoot"):
		shoot_state = true
	else:
		shoot_state = false
		
func animation_state():
	match current_state:
		State.Idle:
			if shoot_state == true:
				anim.play("shoot")
			else:
				anim.play("idle")
		State.Run:
			if shoot_state == true:
				anim.play("shoot_run")
			else:
				anim.play("run")
		State.Jump:
			if shoot_state == true:
				anim.play("shoot_jump")
			else:
				anim.play("falling")
