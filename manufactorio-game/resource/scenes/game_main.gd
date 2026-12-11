extends Node2D
class_name MainGame

"""
Core script for main UI layer.
Responsible for managing sub-layers and instantiating the database
connection.
"""

""" UI Members """
## Root of main game menu ui
@export var MainUI : Control
## The MainWindow or Submenu container parent
@export var MainWindow : Control
## The submenu button container
@export var SubmenuButtons : VBoxContainer
## Logistics Screen
@export var S_Logistics : Submenu
## Inventory Screen
@export var S_Inventory : Submenu
## Recipe Screen
@export var S_Recipe : Submenu
## Market Screen
@export var S_Market : Submenu

## etc.

""" Database Members """
## Path to the database in game-relative file system
var DatabasePath : String = "res://resource/database/"
## Name of the database file
var DatabaseName : String = "Manufactorio.sqlite"
## Current database connection
var _conn : SQLite


""" Methods """
func _ready() -> void:
	""" Database Preparation """
	## Get new connection to database
	_conn = PrepareDatabase()
	
	""" UI Preparation """
	## Ready the UI
	PrepareUI()
	


## Function prepares the main UI and does any startup visuals
func PrepareUI()->void:
	# Hide all Submenus before start
	S_Logistics.hide()



## Function opens the database at the path
func PrepareDatabase()->SQLite:
	# Instantiate new database medium
	var database : SQLite = SQLite.new()
	# Provide path
	database.path = DatabasePath + DatabaseName
	# Make a first backup of database
	database.backup_to(DatabasePath + "backups/")
	# Return database connection.
	return database
	
	
## Function closes all Submenus that are currently open.
## Optional exception submenu can be passed by name.
func close_all_open_submenus(except_for : String = "")->void:
	for submenu in MainWindow.get_children():
		if submenu is Submenu:
			if submenu.open and submenu.name != except_for:
				submenu._on_close(_conn)



## Function unpresses or toggles out all buttons except for an optional one
## specified by name.
func unpress_all_submemu_buttons(except_for : String = "")->void:
	for button in SubmenuButtons.get_children():
		if button is Button:
			if button.name.to_lower() != except_for.to_lower():
				button.button_pressed = false



## When the logistics button is pressed.
## Doesn't determine screen switches as they are toggled
## Just pressed listener can be used for sound effects etc. independent
## of state.
func _on_b_logistics_pressed() -> void:
	pass



## When the logistic submenu button is toggled (logistic submenu chosen)
func _on_b_logistics_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Close whatever other Submenu is open if any
		# We can do this with the helper method or by unpressing all the other buttons
		# since when toggled off they call their submenu's on_close method also.
		#close_all_open_submenus()
		unpress_all_submemu_buttons("B_Logistics")
		
		# open this one
		S_Logistics._on_open(_conn)
	else:
		S_Logistics._on_close(_conn)

## When the inventory submenu button is toggled (inventory submenu chosen)
func _on_b_inventory_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Close whatever other Submenu is open if any
		#close_all_open_submenus()
		unpress_all_submemu_buttons("B_Inventory")
		# open this one
		S_Inventory._on_open(_conn)
	else:
		S_Inventory._on_close(_conn)

## When the recipe submenu button is toggled (recipe submenu chosen)
func _on_b_recipes_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Close whatever other Submenu is open if any
		#close_all_open_submenus()
		unpress_all_submemu_buttons("B_Recipes")
		# open this one
		S_Recipe._on_open(_conn)
	else:
		S_Recipe._on_close(_conn)


func _on_b_market_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Close whatever other Submenu is open if any
		#close_all_open_submenus()
		unpress_all_submemu_buttons("B_Market")
		# open this one
		S_Market._on_open(_conn)
	else:
		S_Market._on_close(_conn)
