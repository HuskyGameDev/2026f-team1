extends HBoxContainer
class_name TradeResourceIndicator

const scene_path : String = "res://Assets/Scenes/Trading/trade_resource_indicator.tscn"
@onready var icon := $Icon
@onready var count := $Count
@onready var price := $Price
var item: String
var amt: int

static func addTradeResource(itemName: String) -> TradeResourceIndicator:
	var new : TradeResourceIndicator = preload(scene_path).instantiate()
	new.item = itemName
	new.amt = 0
	return new

func _ready() -> void:
	setState()

func setState():
	if(item.is_empty()): return
	icon.texture = GameManager.resourceTextures[item]
	updateAmt()

func updateAmt():
	count.text = str(GameManager.resources[item])
	price.text = "$" + str(GameManager.worldprice[item])
