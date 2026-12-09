extends Control

signal rowtoggle(id: int)

@onready var row := $Row

func _ready() -> void:
	rowtoggle.connect(rowToggleCall)
	row.add_child(SpeedButton.addButton(1, rowtoggle))
	row.add_child(SpeedButton.addButton(2, rowtoggle))
	row.add_child(SpeedButton.addButton(5, rowtoggle))
	row.add_child(SpeedButton.addButton(10, rowtoggle))
	row.add_child(SpeedButton.addButton(20, rowtoggle))
	row.get_children()[0].pressed.emit()

func rowToggleCall(id: int):
	var buttons := row.get_children()
	for i in range(buttons.size()):
		if(i == id): continue
		var button: SpeedButton = buttons[i]
		button.set_pressed_no_signal(false)
		button.disabled = false
