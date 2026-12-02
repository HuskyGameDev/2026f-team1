extends Control

@onready var buildingList = $Divider/ColorRect/BuildingList
@onready var mapSpace := $Divider/MapBackground/MapSpace
@onready var mapPin := $Divider/MapBackground/MapSpace/Pin
@onready var pinTap := $Divider/MapBackground/MapSpace/PinTap

func _ready() -> void:
	GameManager.addBuildingLists.connect(loadBuildingDisplays)
	GameManager.builtBuilding.connect(placeBuilding)

func loadBuildingDisplays(dict: Dictionary[String, int]):
	#print(dict)
	for b in dict:
		buildingList.add_child(BuildingDisplay.addBuilding(b))

@export var pos := Vector2(0,0)
@export var lastPos := Vector2(0,0)
@export var draggable := false
@export var zoom := 2.0
func _on_map_background_gui_input(event: InputEvent) -> void:
	if(event.is_action_pressed("tree_node_click")):
		mapPin.position = (event.position - mapSpace.position) / zoom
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
