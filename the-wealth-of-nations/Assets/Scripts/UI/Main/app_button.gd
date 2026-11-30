extends Button
class_name AppButton
const scene_path : String = "res://Assets/Scenes/Windows/AppButton.tscn"

@export var applink : Control
@export var windowlink: WindowBase

@onready var onSound := $On
@onready var offSound := $Off

@warning_ignore("shadowed_variable")
static func newAppButton(appname : String, appwindow : WindowBase) -> Button: ## Creates a UI window, adds the passed control as a child, and returns the window
	var new : AppButton = preload(scene_path).instantiate()
	new.text = appname
	new.windowlink = appwindow
	appwindow.visible = false
	new.button_pressed = false
	return new

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(_on_pressed)
	windowlink.connect("closed", external_closed)

# Connected in ready, so this method calls every time the button is fully pressed (pressed down and released by default)
func _on_pressed() -> void:
	setState(!windowlink.is_open)

# Close menu if you press escape
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		setState(false)

func setState(state: bool):
	if(state): 
		if(windowlink.visible != state): onSound.play()
		windowlink.open()
	else: 
		if(windowlink.visible != state): offSound.play()
		windowlink.visible = false
	button_pressed = state
	
func external_closed() -> void:
	setState(false)
