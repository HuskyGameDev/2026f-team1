class_name Building
extends Resource

var maindatapath := "res://Misc/buildingdata.json"

@export var buildingType: String
@export var buildingName: String
@export var buildingColor: String
@export var dataset: Dictionary
@export var lastTimeStamp: float

func _init(type: String, indata: Dictionary):
	dataset = indata[type]
	buildingType = type
	buildingName = dataset.get("Name", "")
	buildingColor = dataset.get("Color", "")
	lastTimeStamp = GameManager.currentTimestamp
	GameManager.buildingTypeCounts[type] += 1

func queueActions(inputTime: float):
	var currentTimestamp := inputTime
	var schedule: Dictionary[float, Array] = GameManager.scheduledExecution
	var outputRate: float = dataset["Output"]["rate"]
	var iterations := floori(currentTimestamp * outputRate) - floori(lastTimeStamp * outputRate)
	for i in range(iterations):
		var tempstep = lastTimeStamp + ((i + 1) * outputRate)
		if(!schedule.has(tempstep)): schedule[tempstep] = []
		schedule[tempstep].append(buildingType)
	lastTimeStamp = currentTimestamp

func findStep(diff: int, factor: float) -> int:
	return ceili(factor * ceil(diff / factor))

func _to_string() -> String:
	return "[b][color=" + buildingColor + "]" + buildingName + "[/color][/b]"
