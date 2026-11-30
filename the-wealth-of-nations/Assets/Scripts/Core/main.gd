extends CanvasLayer
class_name Main

static var inst : Main

@export var msg_board : Control
@export var hr_menu : Control
@export var rnd_menu : Control
@export var plot_menu : Control
var msg_window : WindowBase
var hr_window : WindowBase
var rnd_window : WindowBase
var plot_window : WindowBase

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
	GameManager.startup()

func push_window(window: String, menu: String, windowName: String) :
	set(window, WindowBase.wrap_in_window(windowName, get(menu)))
	add_child(get(window))

func addButton(appname : String, window : WindowBase):
	menutabs.add_child(AppButton.newAppButton(appname, window))
