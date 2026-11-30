extends Label

func _process(_delta: float) -> void:
	@warning_ignore("integer_division")
	text = timeToText(GameManager.accum_time + 10000000, 86400 / GameManager.interval) # 86400 : 1s = 1d, 8640 : 10s = 1d

func timeToText(accum: int, factor: int): # factor is "how many seconds on clock per millisecond"
	return Time.get_datetime_string_from_unix_time(floori(accum * factor / 1000.0)).replace("T", " ")
