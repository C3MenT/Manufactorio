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
## Logistics Screen
@export var S_Logistics : Submenu
## Inventory Screen
@export var S_Inventory : Submenu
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
	
	
	

## When the logistics button is pressed.
## Doesn't determine screen switches as they are toggled
## Just pressed listener can be used for sound effects etc. independent
## of state.
func _on_b_logistics_pressed() -> void:
	pass



## When the logistic submenu button is toggled (logistic submenu chosen)
func _on_b_logistics_toggled(toggled_on: bool) -> void:
	if toggled_on:
		S_Logistics._on_open(_conn)
	else:
		S_Logistics._on_close(_conn)


func _on_b_inventory_toggled(toggled_on: bool) -> void:
	if toggled_on:
		S_Inventory._on_open(_conn)
	else:
		S_Inventory._on_close(_conn)
