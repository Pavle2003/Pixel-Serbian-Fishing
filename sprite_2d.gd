extends Sprite2D

@export var fps: float = 8.0
var total_frames: int = 24
var timer: float = 0.0

func _ready() -> void:
	total_frames = hframes * vframes

func _process(delta: float) -> void:
	if total_frames <= 1:
		return
	timer += delta
	var frame_duration := 1.5 / fps
	while timer >= frame_duration:
		timer -= frame_duration
		frame = (frame + 1) % total_frames
