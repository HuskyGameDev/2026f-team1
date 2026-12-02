extends TextureRect
class_name BuildPlace

var argPos: Vector2
const scene_path : String = "res://Assets/Scenes/BuildingDisplay/buildplace.tscn"

static func addBuilding(inputPos: Vector2) -> BuildPlace:
	var new : BuildPlace = preload(scene_path).instantiate()
	new.argPos = inputPos
	return new
	
func _ready() -> void:
	position = argPos
