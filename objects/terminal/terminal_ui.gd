class_name TerminalUI extends Control

@export var terminal: Terminal

func _on_button_pressed() -> void:
	terminal.exit.rpc_id(1)
