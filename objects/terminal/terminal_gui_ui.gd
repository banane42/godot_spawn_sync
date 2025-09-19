class_name TerminalGuiUI extends Control

@export var progress_bar: TextureProgressBar

var _progress_texture: GradientTexture2D

func _ready() -> void:
	_progress_texture = progress_bar.texture_progress as GradientTexture2D

func update_progress_bar(current_val: float, max_val: float):
	var current_value = roundf((current_val / max_val) * 100)
	progress_bar.value = current_value

	if current_value < progress_bar.max_value * 0.65:
		_progress_texture.gradient.colors[0] = Color.RED
	elif current_value < progress_bar.max_value:
		_progress_texture.gradient.colors[0] = Color.YELLOW
	else:
		_progress_texture.gradient.colors[0] = Color.GREEN
