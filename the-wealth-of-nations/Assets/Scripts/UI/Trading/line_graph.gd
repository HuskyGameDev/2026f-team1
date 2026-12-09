extends Control

@onready var graphArea := $Divider/GraphArea
@onready var resourceList := $Divider/ColorRect/Scrollable/ResList
@export var updateState: bool
@export var lineArr: Array[ResLine]
@export var resArr: Array[ResourceDisplay]
@export var zoom := 1.0
@export var existingList: Array[String] = []

func _ready() -> void:
	GameManager.addResourceLists.connect(loadResourceDisplays)
	GameManager.newPricePush.connect(setStateOn)
	updateState = false

func loadResourceDisplays(dict: Dictionary[String, int]):
	var longest: int = lineArr.reduce(func(accum: int, elem: ResLine):
		return maxi(accum, elem.priceHistory.size())
	, 2)
	for r in dict:
		if(existingList.has(r)): continue
		existingList.append(r)
		var line := ResLine.addResPlot(r, longest)
		lineArr.append(line)
		graphArea.add_child(line)
		var resIndicator := ResourceDisplay.addResourceDisplay(r)
		resArr.append(resIndicator)
		resourceList.add_child(resIndicator)

func setStateOn():
	updateState = true

func _process(_delta: float) -> void:
	if(!is_visible_in_tree()): return
	updateDisplays()
	if(updateState):
		if(lineArr.all(func(elem: ResLine): return elem.updateState)):
			updateState = false
			drawAllGraphs()

func updateDisplays():
	for r in resArr:
		r.updateAmt()

func drawAllGraphs():
	for l in lineArr:
		l.drawBoundedGraph(
			lineArr.map(func(elem: ResLine): return elem.minPrice).min() / zoom,
			lineArr.map(func(elem: ResLine): return elem.maxPrice).max() / zoom,
			graphArea.size
		)

func _on_graph_area_gui_input(event: InputEvent) -> void:
	if(event.is_action_pressed("tree_scroll_in")): changeZoom(zoom * 1.1)
	if(event.is_action_pressed("tree_scroll_out")): changeZoom(zoom / 1.1)

func changeZoom(newZoom: float):
	zoom = newZoom
	drawAllGraphs()
