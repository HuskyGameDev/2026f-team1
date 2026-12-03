extends PanelContainer

func _on_close_button_up() -> void:
	visible = false

func _on_new_game_pressed() -> void:
	visible = false

func _on_continue_pressed() -> void:
	visible = false

func _on_settings_button_up() -> void:
	visible = true

func _on_master_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))

func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))

func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
