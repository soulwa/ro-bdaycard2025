class_name Player extends CharacterBody2D

@export var speed: int

var last_input_left: int
var last_input_right: int
var last_input_up: int
var last_input_down: int

var facedir: int = 1

var interact_target: Node2D

var active := true

var talked_to: Array[Node2D] = []

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.frame_changed.connect(func():
		if sprite.animation == "walk" and sprite.frame == 1:
			AudioManager.play_footstep()
	)

func update_interact_target(new_target: Node2D):
	interact_target = new_target

func clear_interact_target(old_target: Node2D):
	if interact_target == old_target:
		interact_target = null

func pause():
	active = false
	$AnimatedSprite2D.stop()

func _physics_process(delta: float) -> void:
	if !active:
		return
	
	#region INPUT
	var time = Time.get_ticks_msec()
	
	var input_move_left = Input.is_action_pressed("left")
	var input_move_right = Input.is_action_pressed("right")
	var input_move_up = Input.is_action_pressed("up")
	var input_move_down = Input.is_action_pressed("down")
	
	# tiebreakers for movement
	last_input_left = time if Input.is_action_just_pressed("left") else last_input_left
	last_input_right = time if Input.is_action_just_pressed("right") else last_input_right
	last_input_up = time if Input.is_action_just_pressed("up") else last_input_up
	last_input_down = time if Input.is_action_just_pressed("down") else last_input_down
	
	var input_direction = Vector2.ZERO
	if input_move_left and input_move_right:
		# prioritize right over left on the same frame pressed
		input_direction.x = -1 if last_input_left > last_input_right else 1
	elif input_move_left:
		input_direction.x = -1
	elif input_move_right:
		input_direction.x = 1

	if input_move_up and input_move_down:
		# prioritize up over down on the same frame pressed
		input_direction.y = -1 if last_input_up >= last_input_down else 1
	elif input_move_up:
		input_direction.y = -1
	elif input_move_down:
		input_direction.y = 1
		
	facedir = input_direction.x if input_direction.x != 0 else facedir
	
	var pressed_interact = Input.is_action_just_pressed("interact")
	#endregion INPUT
	
	# try interact
	if pressed_interact and interact_target:
		if interact_target not in talked_to:
			talked_to.append(interact_target)
		interact_target.interact(self)
		return
	
	# move
	velocity = input_direction * speed
	move_and_slide()
	
	$AnimatedSprite2D.flip_h = facedir < 0
	if velocity.length() > 0:
		$AnimatedSprite2D.play("walk")
	else:
		$AnimatedSprite2D.play("idle")
