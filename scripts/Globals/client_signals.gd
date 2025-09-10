extends Node

@warning_ignore("unused_signal") # Singleton, used through code
signal interact_ui(text: String)

@rpc("authority", "call_local", "unreliable")
func send_ui_text(text: String):
	ClientSignals.interact_ui.emit(text)