extends Node2D

@export var on_energy := 0.9
@export var off_energy := 0.1
@export var period := 1.2 # seconds for a full swap
@export var fade_sharpness := 6.0 # higher = snappier

var lights: Array[PointLight2D] = []
var time := 0.0

func _ready() -> void:
	for child in get_children():
		if child is PointLight2D:
			lights.append(child)

func _process(delta: float) -> void:
	time += delta
	var s := sin(time * TAU / period) # -1..1
	var a := 0.5 + 0.5 * tanh(s * fade_sharpness) # 0..1 smooth step

	for idx in lights.size():
		var light := lights[idx]
		var even := (idx % 2 == 0)
		var target := a if even else (1.0 - a)
		light.energy = lerp(off_energy, on_energy, target)
