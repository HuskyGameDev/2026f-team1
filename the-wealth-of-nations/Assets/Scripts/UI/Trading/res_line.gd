extends Line2D
class_name ResLine

const scene_path : String = "res://Assets/Scenes/Trading/ResLine.tscn"
@export var resource: String
@export var resName: String
@export var resColor: String
@export var maxPrice: int
@export var minPrice: int
@export var startLen: int
@export var updateState: bool
@export var priceHistory := []

static func addResPlot(res: String, length := 2) -> ResLine:
	var new : ResLine = preload(scene_path).instantiate()
	new.resource = res
	new.startLen = length
	return new

func _ready() -> void:
	GameManager.newPricePush.connect(updateData)
	var resDict: Dictionary = GameManager.resdata[resource]
	resName = resDict["Name"]
	resColor = resDict["Color"]
	default_color = Color.from_string(resColor, Color.WHITE)
	updateState = false
	for i in range(startLen): priceHistory.append(GameManager.worldprice[resource])

func updateData():
	priceHistory.append(GameManager.worldprice[resource])
	if(priceHistory.size() > 365): priceHistory.pop_front()
	maxPrice = priceHistory.max()
	minPrice = priceHistory.max()
	updateState = true

func drawBoundedGraph(lowerBound: int, upperBound: int, dimensions: Vector2):
	updateState = false
	var pointset := []
	var step: float = dimensions.x / (priceHistory.size() - 1)
	var span = upperBound - lowerBound
	var vertFactor = dimensions.y / span
	for i in priceHistory.size():
		var price = priceHistory[i]
		pointset.append(Vector2(step * i, (span - price) * vertFactor))
	points = pointset
