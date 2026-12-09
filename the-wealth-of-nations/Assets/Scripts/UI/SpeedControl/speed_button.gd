extends Button
class_name SpeedButton

static var counter := 0
const scene_path : String = "res://Assets/Scenes/SpeedControl/SpeedButton.tscn"
var factor: int
var id: int
var toggleCall: Signal

static func addButton(amt: int, alert: Signal) -> SpeedButton:
	var new : SpeedButton = preload(scene_path).instantiate()
	new.factor = amt
	new.id = counter
	new.toggleCall = alert
	counter += 1
	return new

func _ready() -> void:
	text = str(factor) + "x"

func _on_pressed() -> void:
	EventBus.pushConsoleCommand.emit("speed " + str(10.0 / factor))
	toggleCall.emit(id)
	disabled = true
