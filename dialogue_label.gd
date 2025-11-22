class_name DialogueLabel extends RichTextLabel

signal done
signal done_with_game

@export var time_between_characters: float
var wait_timer := 0
var wait_time := 0
var startup_timer := 0.1

var lines: Array[String]
var current_line := 0
var completed := false
var current_line_has_prompt := false
var waiting_for_prompt := false

var is_final_dialog: bool = false

var wishbox: LineEdit

func _ready() -> void:
	wishbox = %WishBox
	wishbox.visible = false
	wishbox.editable = false

func start(lines: Array[String], final_dialog: bool = false) -> void:
	self.lines = lines
	text = self.lines[current_line]
	visible_characters = 0
	wait_time = time_between_characters
	wait_timer = time_between_characters
	AudioManager.play_voice_1()
	
	is_final_dialog = final_dialog

func next_line() -> void:
	current_line += 1
	if current_line >= lines.size():
		done.emit()
		if is_final_dialog:
			done_with_game.emit()
		get_parent().queue_free()
		completed = true
	else:
		var line: String = lines[current_line]
		current_line_has_prompt = line.begins_with("[prompt]")
		if current_line_has_prompt:
			line = line.trim_prefix("[prompt]").strip_edges()
			wait_time = time_between_characters * 5
		else:
			wait_time = time_between_characters
		text = line
		wait_timer = wait_time
		visible_characters = 0

func _process(delta: float) -> void:
	# safety measure...
	if completed:
		return
	
	if startup_timer > 0:
		startup_timer -= delta
		return
	
	if current_line_has_prompt and waiting_for_prompt:
		return
	
	var interact_pressed = Input.is_action_just_pressed("interact")
	
	if interact_pressed and not current_line_has_prompt:
		# either jump to the end of the line, or go to the next line
		# but, can't do this when we're prompting.
		if visible_ratio < 1:
			visible_ratio = 1
			wait_timer = 0
		else:
			next_line()
	
	if visible_ratio < 1:
		if wait_timer > 0:
			wait_timer -= delta
		if wait_timer <= 0:
			visible_characters += 1
			if not AudioManager.already_playing_voice():
				AudioManager.play_voice_1()
			wait_timer = wait_time
	
	# check if the line is complete, and if we need to, make a prompt appear.
	if visible_ratio >= 1 and current_line_has_prompt:
		wishbox.editable = true
		wishbox.visible = true
		wishbox.grab_focus()
		waiting_for_prompt = true

func _on_wish_submitted(wish: String) -> void:
	SaveData.save_game(wish)
	wishbox.release_focus()
	wishbox.editable = false
	wishbox.visible = false
	next_line()
