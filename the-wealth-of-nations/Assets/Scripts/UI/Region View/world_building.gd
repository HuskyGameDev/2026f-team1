extends Control

@onready var buildingList = $Divider/ColorRect/Scrollable/BuildingList
@onready var mapSpace := $Divider/MapBackground/MapSpace
@onready var mapPin := $Divider/MapBackground/MapSpace/Pin
@onready var pinTap := $Divider/MapBackground/MapSpace/PinTap
@onready var cost := $Divider/MapBackground/PanelContainer/CostText
@onready var bill := $Divider/MapBackground/Electric/CostText
@onready var upgrade := $Divider/ColorRect/Scrollable/BuildingList/UpgradeButton

@export var existingList: Array[String] = []

func _ready() -> void:
	GameManager.addBuildingLists.connect(loadBuildingDisplays)
	GameManager.builtBuilding.connect(placeBuilding)
	GameManager.newBuildingPos = mapPin.position

func loadBuildingDisplays(dict: Dictionary[String, int]):
	#print(dict)
	for b in dict:
		if(existingList.has(b)): continue
		existingList.append(b)
		buildingList.add_child(BuildingDisplay.addBuilding(b))

@export var pos := Vector2(-600,-160)
@export var lastPos := Vector2(-600,-160)
@export var draggable := false
@export var zoom := 2.0
func _on_map_background_gui_input(event: InputEvent) -> void:
	if(event.is_action_pressed("tree_node_click")):
		mapPin.position = (event.position - mapSpace.position) / zoom
		GameManager.newBuildingPos = mapPin.position
		updatePinCost()
		pinTap.play()
	if(event.is_action_pressed("tree_draggable")): draggable = true
	if(event.is_action_released("tree_draggable")): 
		draggable = false
	if(event.is_action_pressed("tree_scroll_in")): changeZoom(zoom * 1.1)
	if(event.is_action_pressed("tree_scroll_out")): changeZoom(zoom / 1.1)
	if(event is InputEventMouseMotion): 
		if(draggable): pos += event.position - lastPos
		lastPos = event.position
	refreshViewport()

func changeZoom(newZoom: float):
	var oldZoom := zoom
	zoom = clamp(newZoom, 0.1, 5)
	var zoomRatio := zoom / oldZoom
	var viewPos = lastPos - pos
	var diff = viewPos * zoomRatio - viewPos
	pos -= diff

func refreshViewport():
	mapSpace.position = pos
	mapSpace.scale = Vector2(zoom,zoom)

func placeBuilding():
	mapSpace.add_child(BuildPlace.addBuilding(mapPin.position))
	mapPin.move_to_front()
	updatePinCost()
	updateBill()

func updatePinCost():
	var arr: Array = GameManager.getWeightValues(mapPin.position)
	var text := "[font_size=16]" 
	text += "[color=ff5080]Initial Property Fee[/color] = [color=50cc50]$"
	text += str(arr[0])
	text += "[/color] | [color=ffcc50]Daily Utilities Bill[/color] = [color=50cc50]$"
	text += str(arr[1])
	text += "[/color][/font_size]"
	cost.text = text

func updateBill():
	bill.text = "[color=ffff50]Electrical Bill[/color] : [color=50cc50] $" + str(
		GameManager.buildingBill) + "[/color]"

func _on_upgrade_button_pressed() -> void:
	if(GameManager.resources["Money"] < 10000000): return
	GameManager.upgrade()
	upgrade.disabled = true
