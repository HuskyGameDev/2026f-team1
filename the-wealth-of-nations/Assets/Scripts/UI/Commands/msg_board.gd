extends Control

@onready var console := $ColorRect/VBoxContainer/console
@onready var input := $ColorRect/VBoxContainer/input
@onready var typingSound := $Typing
@onready var submitSound := $Submit
@onready var purchaseSound := $Purchase

var logs: Array[String] = []

func _ready() -> void:
	GameManager.reportDay.connect(printReport)
	EventBus.pushConsoleCommand.connect(execute)

func _on_input_text_changed(_new_text: String) -> void:
	typingSound.play()

func _on_input_text_submitted(new_text: String) -> void:
	if(new_text.is_empty()): return
	submitSound.play()
	execute(new_text)
	input.text = ""

func addLine(s: String):
	logs.append(s)

func refresh():
	console.text = "\n".join(logs.slice(max(logs.size() - 50,0), logs.size()))

func execute(command: String):
	var args := command.split(" ", false)
	match(args[0]):
		"pds": 
			argPrint(args, "ffff50", "ffffff")
			printDataset(args)
		"ptt": 
			argPrint(args, "ffff50", "ffffff")
			printTechTree(args)
		"pb": 
			argPrint(args, "ffff50", "ffffff")
			printBuildings(args)
		"pbn": 
			argPrint(args, "ffff50", "ffffff")
			printBuildingNames(args)
		"money": 
			argPrint(args, "ffff50", "50ff50")
			operateMoney(args)
		"tick": 
			argPrint(args, "ffff50", "50ffff")
			operateTick(args)
		"res": 
			argPrint(args, "ffff50", "8050ff", "50ffff")
			operateResource(args)
		"rp": 
			argPrint(args, "ffff50")
			resourcePrices(args)
		"buy": 
			argPrint(args, "ffff50", "8050ff", "50ffff")
			resBuy(args)
		"sell": 
			argPrint(args, "ffff50", "8050ff", "50ffff")
			resSell(args)
		"build": 
			argPrint(args, "ffff50", "ff8050")
			build(args)
		"speed": 
			argPrint(args, "ffff50", "50ffff")
			gameSpeed(args)
		"help": 
			argPrint(args, "ffff50", "ffffff")
			help(args)
		_: failedCommand(args)
	refresh()

func printDataset(_args: Array[String]):
	addLine(JSON.stringify(GameManager.data, "    ", false))

func printTechTree(_args: Array[String]):
	addLine("Not implemented yet... oops!")

func printBuildings(_args: Array[String]):
	addLine("\n".join(GameManager.buildings))
	
func printBuildingNames(_args: Array[String]):
	addLine("\n".join(GameManager.data.keys()))

func operateMoney(args: Array[String]):
	if(args.size() >= 2 && args[1].is_valid_int()):
		GameManager.resources["Money"] += int(args[1])
	addLine("Current Account Balance is : " + 
		addColor("$" + str(GameManager.resources["Money"]), "50cc50")
		)

func operateTick(args: Array[String]):
	if(args.size() >= 2 && args[1].is_valid_int()):
		GameManager.init_time += int(args[1])
	addLine("Current Game Tick is : " + 
		addColor(str(GameManager.accum_time), "50cccc")
		)

func operateResource(args: Array[String]):
	var dict := GameManager.resources
	var attr := GameManager.resdata
	if(args.size() >= 3 && args[2].is_valid_int() && dict.has(args[1])):
		GameManager.resources[args[1]] += int(args[2])
	addLine("Current Stockpile is :")
	addLine("  " + addColor(addBold("Money : ") + 
		"$" + str(GameManager.resources["Money"]), "50cc50"))
	for r in dict:
		if(r == "Money"): continue
		addLine("  " + addColor(addBold(attr[r]["Name"] + " : ") + 
			"x" + str(GameManager.resources[r]), attr[r]["Color"]))

func resourcePrices(_args: Array[String]):
	var attr := GameManager.resdata
	var wp := GameManager.worldprice
	var wpy := GameManager.worldpriceYesterday
	addLine("Current Prices are :")
	for r in attr:
		if(r == "Money"): continue
		var diff := wp[r] - wpy[r]
		var change := diff >= 0
		addLine("  " + addBold(addColor(attr[r]["Name"], attr[r]["Color"]) + " : ") +
			addColor("$" + str(wp[r]), "50cc50") + " , " +
			addColor("( " + ("+" if(change)else "-") + "$" + str(abs(diff)) + " )", 
				"50ff50" if(change)else "ff5050")
		)

func resBuy(args: Array[String]):
	var attr := GameManager.resdata
	if(args.size() < 3 || !args[2].is_valid_int() || !attr.has(args[1])):
		addLine(addColor("Failed! Inproper args!", "ff5050"))
		return
	var r := args[1]
	var retArr := GameManager.resourceBuy(r, int(args[2]))
	if(retArr.is_empty()):
		addLine(addColor("Failed! Not a resource on sale!", "ff5050"))
		return
	addLine(addBold(addColor("Success!", "ffcc50")) + " Purchased " + str(retArr[1]) + " " +
		addBold(addColor(attr[r]["Name"], attr[r]["Color"])) + " for $" + str(retArr[0]) + "!")
	addLine(" Final Sale Price : " + addBold(addColor("$" + str(retArr[1] * retArr[0]), "50ff50")))
	purchaseSound.play()

func resSell(args: Array[String]):
	var attr := GameManager.resdata
	if(args.size() < 3 || !args[2].is_valid_int() || !attr.has(args[1])):
		addLine(addColor("Failed! Inproper args!", "ff5050"))
		return
	var r := args[1]
	var retArr := GameManager.resourceSell(r, int(args[2]))
	if(retArr.is_empty()):
		addLine(addColor("Failed! Not a resource to sell!", "ff5050"))
		return
	addLine(addBold(addColor("Success!", "ffcc50")) + " Sold " + str(retArr[1]) + " " +
		addBold(addColor(attr[r]["Name"], attr[r]["Color"])) + " for $" + str(retArr[0]) + "!")
	addLine(" Final Sale Price : " + addBold(addColor("$" + str(retArr[1] * retArr[0]), "50ff50")))
	purchaseSound.play()

func build(args: Array[String]):
	if(args.size() < 2 || !GameManager.data.has(args[1])):
		addLine(addColor("Failed! Inproper args!", "ff5050"))
		return
	var result := GameManager.buyBuilding(args[1])
	match(result):
		0: 
			addLine(addColor("Built!", "50cc50"))
			purchaseSound.play()
		1: addLine(addColor("Insufficent Funds!", "cc5050"))
		2: addLine(addColor("Bad Args!", "cc5050"))
		_: addLine("Wildcard Result -> " + str(result))

func gameSpeed(args: Array[String]):
	if(args.size() < 2 || !args[1].is_valid_float()):
		addLine(addColor("Failed! Inproper args!", "ff5050"))
		return
	addLine(addColor("Game Speed Changed : ", "50ffff") + addColor(str(GameManager.interval), "ffff50")
		+ " -> " + addColor(args[1], "ff50ff"))
	GameManager.interval = float(args[1])

func help(_args: Array[String]):
	addLine(addColor("pds", "ffff50") + " : Prints the dataset for buildings")
	addLine(addColor("ptt", "ffff50") + " : Prints the dataset for tech tree")
	addLine(addColor("pb", "ffff50") + " : Prints all buildings which exist")
	addLine(addColor("pbn", "ffff50") + " : Prints building names for building")
	addLine(addColor("money", "ffff50") + 
		addColor(" {amt}", "50ff50") + " : Prints money , if {amt} is provided, adds it first.")
	addLine(addColor("tick", "ffff50") + 
		addColor(" {amt}", "50ffff") + " : Prints tick state , if {amt} is provided, adds it first.")
	addLine(addColor("res", "ffff50") + 
		addColor(" {type}", "8050ff") + 
		addColor(" {amt}", "50ffff") + 
		" : Prints resource dictionary , if {type} and {amt} are provided, adds to that value first.")
	addLine(addColor("rp", "ffff50") + 
		" : Prints resource prices and the change since yesterday.")
	addLine(addColor("buy", "ffff50") + 
		addColor(" {type}", "8050ff") + 
		addColor(" {amt}", "50ffff") + 
		" : Buys up to 100 of the resource {type} with 5% tax. {amt} will be adjusted based on total available world stock and company funds.")
	addLine(addColor("sell", "ffff50") + 
		addColor(" {type}", "8050ff") + 
		addColor(" {amt}", "50ffff") + 
		" : Sells up to 100 the resource {type} with 5% tax. {amt} will be adjusted based on current company stockpile.")
	addLine(addColor("build", "ffff50") + 
		addColor(" {type}", "ff8050") +
		" : Builds the provided building, assuming you have the funds.")
	addLine(addColor("speed", "ffff50") + 
		addColor(" {rate}", "50ffff") +
		" : Sets the interval or duration (in seconds) for each day. Lower = Faster.")
	addLine(addColor("help", "ffff50") + 
		" : Prints this menu.")

func argPrint(args: PackedStringArray, ...colors: Array) -> void:
	var text := ""
	for i in args.size():
		var a := args[i]
		var c = colors[i] if(i < colors.size() && colors[i] is String) else "aaaaaa"
		text += addBold(addColor(a, c), i == 0)
		if(i + 1 < args.size()): text += " "
	addLine(text)

func failedCommand(args: Array[String]):
	addLine(addColor("Failed Command!", "ff5050"))
	addLine(addColor(" ".join(args), "aaaaaa"))

func addColor(text: String, color: String) -> String:
	return "[color=" + color + "]" + text + "[/color]"

func addBold(text: String, condition := true) -> String:
	if(!condition): return text
	return "[b]" + text + "[/b]"

func printReport(text: String):
	addLine("[url=\"" + text + "\"]Today's report is ready. Click here to view![/url]")
	refresh()

func _on_console_meta_clicked(meta: Variant) -> void:
	addLine(str(meta))
	refresh()
