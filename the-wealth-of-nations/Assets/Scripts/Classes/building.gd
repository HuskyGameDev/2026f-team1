class_name Building
extends Resource

var maindatapath := "res://Misc/buildingdata.json"

@export var buildingType: String
@export var buildingName: String
@export var buildingColor: String
@export var dataset: Dictionary
@export var startingTick: int
@export var lastRefreshTick: int

func _init(type: String, indata: Dictionary):
	dataset = indata[type]
	buildingType = type
	buildingName = dataset.get("Name", "")
	buildingColor = dataset.get("Color", "")
	startingTick = GameManager.accum_time
	lastRefreshTick = startingTick

func queueActions(inputTime: int):
	var currentTick := inputTime
	var schedule := GameManager.scheduledExecution
	var inputData: Array = dataset["Inputs"]
	var outputData: Dictionary = dataset["Output"]
	var outputRate: float = outputData["rate"]
	var factor := GameManager.interval / outputRate
	var step := findStep(lastRefreshTick - startingTick, factor) + startingTick
	var baseStep := step
	lastRefreshTick = currentTick
	var counter := 0
	#var text := "> "
	while(step <= currentTick):
		#text += str(step) + " , "
		# AddOutput
		if(!schedule.has(step)): schedule[step] = []
		var submit := {}
		submit.merge(outputData)
		submit["Inputs"] = inputData
		schedule[step].append(submit)
		counter += 1
		step = int(baseStep + (factor * counter))
	#text += " | " + str(step) + " && " + str(inputTime) + " () " + str(startingTick)
	#print(text)

func findStep(diff: int, factor: float) -> int:
	return ceili(factor * ceil(diff / factor))

func _to_string() -> String:
	return "[b][color=" + buildingColor + "]" + buildingName + "[/color][/b]"
