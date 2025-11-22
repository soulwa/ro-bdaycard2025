extends PointLight2D

@export var BASE_ENERGY := 1.3
@export var AMP := 0.4
@export var SPEED := 6.0
@export var COLOR_WOBBLE := 0.05

@export var BASE_SCALE := 1.0
@export var SCALE_AMP := 0.08

var NOISE := FastNoiseLite.new()
var T := 0.0
var BASE_COLOR: Color

func _ready() -> void:
	BASE_COLOR = color
	NOISE.noise_type = FastNoiseLite.TYPE_SIMPLEX
	NOISE.frequency = 1.5

func _process(DELTA: float) -> void:
	if SaveData.wish_made:
		queue_free()
	T += DELTA * SPEED
	var N := NOISE.get_noise_1d(T) # -1..1
	energy = max(0.0, BASE_ENERGY + N * AMP)
	texture_scale = BASE_SCALE + N * SCALE_AMP

	if COLOR_WOBBLE > 0.0:
		var W := (N * COLOR_WOBBLE)
		color = BASE_COLOR.lerp(Color(1.0, 0.85, 0.6), 0.5 + W)
