extends HBoxContainer
class_name ResourceIndicator

const scene_path : String = "res://Assets/Scenes/BuildingDisplay/resource_indicator.tscn"
@onready var icon := $Icon
@onready var count := $Count
var item: String
var amt: int

static func addResource(itemName: String, itemAmt := INT32_MIN) -> ResourceIndicator:
	var new : ResourceIndicator = preload(scene_path).instantiate()
	new.item = itemName
	new.amt = itemAmt
	return new

func _ready() -> void:
	setState()

func setState():
	if(item.is_empty()): return
	icon.texture = GameManager.resourceTextures[item]
	if(amt == INT32_MIN): updateAmt()
	else: count.text = str(amt)

func updateAmt():
	count.text = str(GameManager.resources[item])
