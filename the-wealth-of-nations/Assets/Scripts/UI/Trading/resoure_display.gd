extends Panel
class_name ResourceDisplay

const scene_path : String = "res://Assets/Scenes/Trading/ResoureDisplay.tscn"

@export var resource: String
@export var resourceName: String
@export var indicatorActual: TradeResourceIndicator

@onready var resourceLabel := $Container/Contents/Name
@onready var indicator := $Container/Contents/IconBox
@onready var buyButton := $Container/Contents/Buttons/Buy
@onready var sellButton := $Container/Contents/Buttons/Sell
@onready var tradeAmt := $Container/Contents/Buttons/Amount

static func addResourceDisplay(resourceStr: String) -> ResourceDisplay:
	var new : ResourceDisplay = preload(scene_path).instantiate()
	new.resource = resourceStr
	return new

func _ready() -> void:
	pass
	setState()

func setState():
	var resourceData: Dictionary = GameManager.resdata[resource]
	resourceName = resourceData["Name"]
	resourceLabel.text = "[color=" + resourceData["Color"] + "]" + resourceName + "[/color]"
	indicatorActual = TradeResourceIndicator.addTradeResource(resource)
	indicator.add_child(indicatorActual)

func updateAmt():
	indicatorActual.updateAmt()

func _on_buy_pressed() -> void:
	var amt: String = "" if(!tradeAmt.text.is_valid_int())else tradeAmt.text
	EventBus.pushConsoleCommand.emit("buy " + resource + " " + amt)

func _on_sell_pressed() -> void:
	var amt: String = "" if(!tradeAmt.text.is_valid_int())else tradeAmt.text
	EventBus.pushConsoleCommand.emit("sell " + resource + " " + amt)

func _on_amount_text_submitted(new_text: String) -> void:
	print(new_text)
