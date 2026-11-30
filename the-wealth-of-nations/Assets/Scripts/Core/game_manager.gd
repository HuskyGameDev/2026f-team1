extends Node

signal reportDay(print: String)

@export var init_time := 0 # milliseconds
@export var accum_time := 0 # milliseconds
@export var interval := 1000 # milliseconds per interval
@export var buildings: Array[Building] = []
@export var initstate := false

@onready var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Misc/buildingdata.json"))
@onready var resdata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Misc/resdata.json"))
@onready var resources: Dictionary[String, int] = {
	"Money": 400000
}
@onready var worldsupply: Dictionary[String, int] = {
	"Money": 1
}
@onready var worldprice: Dictionary[String, int] = {
	"Money": 1
}
@onready var worldpriceYesterday: Dictionary[String, int] = {
	"Money": 1
}
@onready var scheduledExecution: Dictionary[int, Array] = {}

func startup():
	init_time = Time.get_ticks_msec()
	for r in resdata:
		if(!resources.has(r)):
			resources.set(r, 0)
		if(!worldprice.has(r)):
			worldprice.set(r, resdata[r]["BaseValue"])
		if(!worldpriceYesterday.has(r)):
			worldpriceYesterday.set(r, resdata[r]["BaseValue"])
		if(!worldsupply.has(r)):
			worldsupply.set(r, resdata[r]["BaseQuantity"])
	initstate = true

func buyBuilding(type: String) -> int:
	if(!data.has(type)): return 2
	var cost: int = data[type]["Cost"]
	if(resources["Money"] < cost): return 1
	buildings.append(Building.new(type, data))
	resources["Money"] -= cost
	return 0

func _process(_delta: float) -> void:
	if(!initstate): return
	var oldtime := accum_time
	accum_time = Time.get_ticks_msec() - init_time;
	# passed is number of intervals since last process loop.
	@warning_ignore("integer_division")
	var passed = floor(accum_time / interval) - floor(oldtime / interval)
	for i in range(passed):
		for r in resdata:
			updateResourceValue(r)
			print(r + " = $" + str(worldprice[r]) + " : " + str(worldsupply[r]))
	if(passed > 0):
		submitReport()
	scheduledExecution.clear()
	for b in buildings:
		b.queueActions(accum_time)
	scheduledExecution.sort()
	for arr in scheduledExecution.values():
		for out in arr:
			if(!out is Dictionary): continue
			var escape := false
			for item in out["Inputs"]:
				if(!resources.has(item["name"]) || resources[item["name"]] < item["amt"]):
					escape = true
					break
			if(escape): continue
			for item in out["Inputs"]:
				resources[item["name"]] -= item["amt"]
			resources[out["name"]] += out["amt"]

func updateResourceValue(res: String):
	if(!resdata.has(res)): return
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
	var price := worldprice[res] * 0.9
	var quant := resources[res]
	amt = min(quant, amt, 100)
	worldsupply[res] += amt
	resources[res] -= amt
	resources["Money"] += floori(price * amt)
	updateWorldPrice(res)
	return [price, amt] # price sold, amt sold

func resourceBuy(res: String, amt: int) -> Array:
	if(!resdata.has(res) || res == "Money"): return []
	var wallet := resources["Money"]
	var price := worldprice[res] * 1.1
	var quant := worldsupply[res]
	amt = min(quant, amt, wallet / price, 100)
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
