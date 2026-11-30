class_name Building
extends Resource

var maindatapath := "res://Misc/buildingdata.json"

@export var buildingType: String
@export var buildingName: String
@export var buildingColor: String
@export var dataset: Dictionary

func _init(type: String, indata: Dictionary):
	dataset = indata
	buildingType = type
	buildingName = indata.get("Name", "")
	buildingColor = indata.get("Color", "")
