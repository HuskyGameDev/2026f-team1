extends Node

signal reportDay(print: String)
signal addBuildingLists(buildingSet: Dictionary)
signal addResourceLists(resourceSet: Dictionary)
signal builtBuilding
signal newPricePush

@export var currentTimestamp := 0.0
@export var interval := 10.0 # seconds per interval
@export var stage := 0
@export var buildings: Array[Building] = []
@export var initstate := false
@export var processLock := false
@export var newBuildingPos := Vector2(0, 0)

@onready var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Misc/buildingdata.json"))
@onready var resdata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Misc/resdata.json"))
@onready var miscdata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Misc/miscdata.json"))
@export var resources: Dictionary[String, int] = {
	"Money": 250000
}
@export var worldsupply: Dictionary[String, int] = {
	"Money": 1
}
@export var worldprice: Dictionary[String, int] = {
	"Money": 1
}
@export var worldpriceYesterday: Dictionary[String, int] = {
	"Money": 1
}
@export var scheduledExecution: Dictionary[float, Array] = {}
@export var buildingTypeCounts: Dictionary[String, int] = {}
@export var resourceTextures: Dictionary[String, Texture2D] = {}
@export var mappoints: Array[MapPoint] = []
@export var buildingPositions: Array[Vector2] = []
@export var buildingBill := 0


func startup():
	currentTimestamp = 0.0
	interval = 10
	stage = 0
	buildings = []
	initstate = false
	processLock = false
	resources = {"Money": 250000}
	worldsupply = {"Money": 1}
	worldprice = {"Money": 1}
	worldpriceYesterday = {"Money": 1}
	scheduledExecution = {}
	buildingTypeCounts = {}
	resourceTextures = {}
	mappoints = []
	buildingPositions = []
	buildingBill = 0

	initiateStage()
	for p in miscdata["mapweights"]:
		mappoints.append(MapPoint.new(p[0], p[1], p[2]))
		
	initstate = true
	process_mode = Node.PROCESS_MODE_ALWAYS

func initiateStage():
	for r in resdata:
		if(!resdata[r]["Stage"] == stage): continue
		if(!resources.has(r)):
			resources.set(r, 0)
		if(!worldprice.has(r)):
			worldprice.set(r, resdata[r]["BaseValue"])
		if(!worldpriceYesterday.has(r)):
			worldpriceYesterday.set(r, resdata[r]["BaseValue"])
		if(!worldsupply.has(r)):
			worldsupply.set(r, resdata[r]["BaseQuantity"])
		if(!resourceTextures.has(r)):
			resourceTextures.set(r, load(
				resdata[r].get_or_add("File", "res://Assets/Textures/Resources/placeholder.png"))
			)
	for b in data:
		if(!data[b]["Stage"] == stage): continue
		if(!buildingTypeCounts.has(b)):
			buildingTypeCounts.set(b, 0)
	addBuildingLists.emit(buildingTypeCounts)
	addResourceLists.emit(resources)

func buyBuilding(type: String) -> int:
	if(!data.has(type)): return 2
	var cost: int = data[type]["Cost"]
	cost += getWeightValues(newBuildingPos)[0]
	if(resources["Money"] < cost): return 1
	buildings.append(Building.new(type, data))
	mappoints.append(MapPoint.new(int(newBuildingPos.x), int(newBuildingPos.y), 5))
	buildingPositions.append(newBuildingPos)
	resources["Money"] -= cost
	calculateBill()
	builtBuilding.emit()
	return 0

func _process(delta: float) -> void:
	if(resources["Money"] < 0): 
		get_tree().change_scene_to_file("res://Assets/Scenes/Lose.tscn")
		process_mode = Node.PROCESS_MODE_DISABLED
	if(!initstate || processLock): return
	processLock = true
	var passedTime = delta / interval 
	var oldTimestamp = currentTimestamp
	currentTimestamp += passedTime
	var passedDays = floor(currentTimestamp) - floor(oldTimestamp)
	# passed is number of intervals since last process loop.
	@warning_ignore("integer_division")
	for i in range(passedDays):
		resources["Money"] -= buildingBill
		for r in resdata:
			updateResourceValue(r)
		newPricePush.emit()
			#print(r + " = $" + str(worldprice[r]) + " : " + str(worldsupply[r]))
	if(passedDays > 0):
		submitReport()
	#print(accum_time)
	for b in buildings:
		b.queueActions(currentTimestamp)
	#print(scheduledExecution)
	processBuildingEvent()
	#print(scheduledExecution)
	processLock = false

func updateResourceValue(res: String):
	if(!resdata.has(res) || !worldsupply.has(res)): return
	var currentQuant = worldsupply[res]
	var baseQuant = resdata[res]["BaseQuantity"]
	var flux: int = resdata[res]["Flux"]
	var snapExp: float = pow(resdata[res]["Snap"], 1 - (baseQuant / float(currentQuant)))
	var newVal: int = floori(currentQuant + flux * normalizedRandom(snapExp))
	worldsupply[res] = newVal
	worldpriceYesterday[res] = worldprice[res]
	updateWorldPrice(res)

func updateWorldPrice(res: String):
	worldprice[res] = floori(
		resdata[res]["BaseValue"] * pow(pow(2, resdata[res]["Elasticity"]), 
			(resdata[res]["BaseQuantity"] / worldsupply[res]) - 1)
		)

func normalizedRandom(j: float):
	return (pow(randf_range(-1.0, 1.0) + 1, j) / pow(2, j - 1)) - 1

func resourceSell(res: String, amt: int) -> Array:
	if(!resdata.has(res) || res == "Money"): return []
	var price := worldprice[res] * 0.95
	var quant := resources[res]
	amt = min(quant, amt, 10000)
	worldsupply[res] += amt
	resources[res] -= amt
	resources["Money"] += floori(price * amt)
	updateWorldPrice(res)
	return [price, amt] # price sold, amt sold

func resourceBuy(res: String, amt: int) -> Array:
	if(!resdata.has(res) || res == "Money"): return []
	var wallet := resources["Money"]
	var price := worldprice[res] * 1.05
	var quant := worldsupply[res]
	amt = min(quant, amt, wallet / price, 10000)
	worldsupply[res] -= amt
	resources[res] += amt
	resources["Money"] -= floori(price * amt)
	updateWorldPrice(res)
	return [price, amt] # price bought, amt bought

func submitReport():
	var text := ""
	text += "[b]Today's Report[/b] : \n"
	for r in resources:
		text += "  "
		text += "[color=" + resdata[r]["Color"] + "]" + resdata[r]["Name"] + "[/color]"
		text += " : Quant = "
		text += str(resources[r])
		text += " , Value = $"
		text += str(worldprice[r])
		text += "\n"
	reportDay.emit(text)

func processBuildingEvent():
	# If its very large, just focus on wiping the backlog
	if(scheduledExecution.size() < 1000): scheduledExecution.sort()
	for event in scheduledExecution.keys():
		var arr = scheduledExecution[event]
		scheduledExecution.erase(event)
		for eventname in arr:
			var out = data[eventname]
			if(!out is Dictionary): continue
			var escape := false
			for item in out["Inputs"]:
				if(!resources.has(item["name"]) || resources[item["name"]] < item["amt"]):
					escape = true
					break
			if(escape): continue
			for item in out["Inputs"]:
				resources[item["name"]] -= item["amt"]
			resources[out["Output"]["name"]] += out["Output"]["amt"]

func getWeightValues(from: Vector2, offset := 0) -> Array:
	var count: float = mappoints.reduce(func(accum: float, elem: MapPoint):
		return accum + elem.getWeightFactor(from), 0.0)
	count -= offset
	return [floori(1000 * count), floori(5000 / count) + 25]

func calculateBill():
	buildingBill = buildingPositions.reduce(func(accum: int, elem: Vector2):
		return accum + getWeightValues(elem, 5)[1], 0)

func upgrade():
	resources["Money"] -= 10000000
	stage += 1
	initiateStage()
