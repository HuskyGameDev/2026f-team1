extends PanelContainer
class_name BuildingDisplay

const scene_path : String = "res://Assets/Scenes/BuildingDisplay/building_display.tscn"
@export var buildingName: String
@export var cost: int
@export var quant: int
@export var rate: float
@onready var buildingLabel := $Contents/Header/Label
@onready var buildingCount := $Contents/Header/Quantity
@onready var progress := $Contents/Progress
@onready var inputs := $"Contents/Recipe/Inputs Wrapper/Inputs"
@onready var output := $"Contents/Recipe/Outputs Wrapper/Outputs"
@onready var button := $Contents/Build

static func addBuilding(building: String) -> BuildingDisplay:
	var new : BuildingDisplay = preload(scene_path).instantiate()
	new.buildingName = building
	return new

func _ready() -> void:
	setState()

func setState():
	var buildingData: Dictionary = GameManager.data[buildingName]
	var outputDict = buildingData["Output"]
	#print(buildingData)
	buildingLabel.text = buildingData["Name"]
	buildingLabel.add_theme_color_override("font_color", Color.from_string(buildingData["Color"], Color.WHITE))
	cost = buildingData["Cost"]
	rate = outputDict["rate"]
	button.text = "Build ($" + str(cost) + ")"
	for item in buildingData["Inputs"]:
		inputs.add_child(ResourceIndicator.addResource(item["name"], item["amt"]))
	output.add_child(ResourceIndicator.addResource(outputDict["name"], outputDict["amt"]))

func _on_build_pressed() -> void:
	EventBus.pushConsoleCommand.emit("build " + buildingName)

func _process(_delta: float) -> void:
	if(!is_visible_in_tree()): return
	var timefactor = GameManager.currentTimestamp * rate
	quant = GameManager.buildingTypeCounts[buildingName]
	if(quant > 0): progress.value = timefactor - floor(timefactor)
	buildingCount.text = "x" + str(quant)
