extends Node3D

var card_opened := false
var default_text := true

var interaction_text_last_from: Node2D = null

func _ready() -> void:
	await get_tree().process_frame
	pause_inner_scene(true)
	for child in %Apartment.get_children():
		if child is NPC:
			child.update_interact_text.connect(_update_interaction_text)
			child.clear_interact_text.connect(_clear_interaction_text)

func pause_inner_scene(should_pause: bool) -> void:
	# TODO: this should also dim the lighting in the scene, or something, to indicate it's interactable.
	if should_pause:
		%Apartment.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		%Apartment.process_mode = Node.PROCESS_MODE_INHERIT

func _process(delta: float) -> void:
	# TODO: adjust these.
	if not card_opened and Input.is_anything_pressed():
		card_opened = true
		AudioManager.play_happy_birthday()
		$AnimationPlayer.play("open_card")
		await $AnimationPlayer.animation_finished
		await AudioManager.happy_birthday_finished
		# TODO: need to have instructions appear on the card after this point.
		$SubViewportContainer/TextViewport/Textbox.visible = true
		AudioManager.play_home_ut()
		pause_inner_scene(false)
	
	# WARNING: REMOVE THIS
	if Input.is_action_just_pressed("debug_exit"):
		_on_game_finished()

func _on_game_finished() -> void:
	pause_inner_scene(true)
	$AnimationPlayer.play("close_card")
	AudioManager.fade_out_ut()
	await $AnimationPlayer.animation_finished
	$AnimationPlayer.play("end_scene")
	await $AnimationPlayer.animation_finished
	$CanvasLayer/End.visible = true
	var tween = create_tween()
	tween.tween_property($CanvasLayer/End, 'modulate:a', 1.0, 5.0)

func _update_interaction_text(from: Node2D, text: String):
	interaction_text_last_from = from
	$InteractionTextViewport/InteractionText.text = text

func _clear_interaction_text(from: Node2D):
	if from == interaction_text_last_from:
		interaction_text_last_from = null
		$InteractionTextViewport/InteractionText.text = ""

func start_dialogue() -> DialogueLabel:
	if $SubViewportContainer/TextViewport.has_node("Textbox"):
		$SubViewportContainer/TextViewport.get_node("Textbox").free()
	var dialog_box: Control = preload("res://dialogue_box.tscn").instantiate()
	$SubViewportContainer/TextViewport.add_child(dialog_box)
	var label: DialogueLabel = dialog_box.get_node("DialogueLabel")
	label.done_with_game.connect(_on_game_finished)
	return label
