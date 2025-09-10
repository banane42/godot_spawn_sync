class_name PlayerUI extends Control

@export var player_hud: Control
@export var pause_menu: Control
@export var interaction_label: Label

func _ready() -> void:
	ClientSignals.interact_ui.connect(_on_ui_text)

func _on_ui_text(text: String):
	interaction_label.text = text

func show_pause_menu():
	player_hud.visible = false
	pause_menu.visible = true

func show_player_hud():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player_hud.visible = true
	pause_menu.visible = false
