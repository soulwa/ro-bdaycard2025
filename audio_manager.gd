extends Node

signal happy_birthday_finished

func _ready() -> void:
	var sound: AudioStreamPlayer = $HappyBirthday
	sound.finished.connect(happy_birthday_finished.emit)

func play_happy_birthday() -> void:
	$HappyBirthday.play()

func play_home_ut() -> void:
	var tween = create_tween()
	$HomeUT.volume_linear = 0.0
	tween.tween_property($HomeUT, "volume_linear", 1.0, 10.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	$HomeUT.play()

func fade_out_ut() -> void:
	if $HomeUT.playing:
		var tween = create_tween()
		tween.tween_property($HomeUT, "volume_linear", 0.0, 8.0)
		await tween.finished
		$HomeUT.stop()

func play_footstep() -> void:
	$Footstep.play()

func play_voice_1() -> void:
	$Voice1.play()

func already_playing_voice() -> bool:
	var sound: AudioStreamPlayer = $Voice1
	return sound.playing
