extends CanvasLayer
class_name Main

static var inst : Main

@export var msg_board : Control
@export var hr_menu : Control
@export var rnd_menu : Control
@export var plot_menu : Control
@export var map_menu : Control
@export var tips_menu : Control
@export var speed_menu : Control
var msg_window : WindowBase
var hr_window : WindowBase
var rnd_window : WindowBase
var plot_window : WindowBase
var map_window : WindowBase
var tips_window : WindowBase
var speed_window : WindowBase

@onready var menutabs := $"Menu Tabs"

func _ready() -> void:
	inst = self
	push_window("msg_window", "msg_board", "Command Console")
	addButton("Command", msg_window)
	push_window("hr_window", "hr_menu", "Human Resources")
	addButton("HR Dept", hr_window)
	push_window("rnd_window", "rnd_menu", "Research Tree")
	addButton("RnD Dept", rnd_window)
	push_window("plot_window", "plot_menu", "Trade Monitor")
	addButton("Trade", plot_window)
	push_window("map_window", "map_menu", "Global Holdings")
	addButton("Holdings", map_window)
	push_window("tips_window", "tips_menu", "Demo Tips")
	addButton("Demo Tips", tips_window)
	push_window("speed_window", "speed_menu", "Speed Deck")
	addButton("Speed Deck", speed_window)
	tips_window.show()
	tips_window.position = Vector2(725,75)
	GameManager.startup()

func push_window(window: String, menu: String, windowName: String) :
	set(window, WindowBase.wrap_in_window(windowName, get(menu)))
	add_child(get(window))

func addButton(appname : String, window : WindowBase):
	menutabs.add_child(AppButton.newAppButton(appname, window))
