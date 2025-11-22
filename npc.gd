class_name NPC extends Sprite2D

@onready var talk_radius = $TalkRadius
@export var interact_text: String
@export var cake_alt_interact_text: String = ""

@export_multiline var dialogue_lines: Array[String]

@export var is_cake: bool
@export var cake_not_ready_dialogue: Array[String]

@export var already_made_wish_and_cake_not_ready_dialogue: Array[String]
@export var already_made_wish_dialogue: Array[String]

const TOTAL_PEOPLE_TO_TALK_TO = 10

signal update_interact_text(from: Node2D, text: String)
signal clear_interact_text(from: Node2D)

func get_interact_text() -> String:
	if is_cake and SaveData.wish_made:
		return cake_alt_interact_text
	return interact_text

func _on_talk_radius_entered(body: Node2D) -> void:
	if body is Player:
		update_interact_text.emit(self, get_interact_text())
		body.update_interact_target(self)

func _on_talk_radius_exited(body: Node2D) -> void:
	if body is Player:
		clear_interact_text.emit(self)
		body.clear_interact_target(self)

func interact(other: Node2D) -> void:
	other.pause()
	clear_interact_text.emit(self)
	var label: DialogueLabel = get_parent().get_parent().get_parent().start_dialogue()
	label.done.connect(
		func(): 
			other.active = true
			update_interact_text.emit(self, get_interact_text())
	)
	
	if is_cake:
		var talked_to: Array[Node2D] = other.talked_to
		var talked_to_excluding_self = talked_to.filter(func(node: Node2D): return node != self)
		print("talked to %d people" % talked_to_excluding_self.size())
		if talked_to_excluding_self.size() < TOTAL_PEOPLE_TO_TALK_TO:
			if SaveData.wish_made:
				label.start(already_made_wish_and_cake_not_ready_dialogue, false)
			else:
				label.start(cake_not_ready_dialogue, false)
		else:
			if SaveData.wish_made:
				label.start(already_made_wish_dialogue, is_cake)
			else:
				label.start(dialogue_lines, is_cake)
	else:
			label.start(dialogue_lines, is_cake)
