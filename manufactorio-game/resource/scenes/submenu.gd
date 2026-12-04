extends Control
class_name Submenu

""" References """
## The title label
@export var title : Label
## The subtitle label
@export var subtitle : Label
## Edit text box
@export var editText : LineEdit
## The item list node for query content displays
@export var itemList : ItemList
## The item list node for any selected item's attributes in the main item list
@export var itemFocusedList : ItemList
## Submenu buttons
@export var submenuButtons : VBoxContainer

""" Members """
## Current connection object copy
var sub_conn : SQLite
## Latest query return
var latest_res : Array[Dictionary]
## list of tuples used for main item list
var main_item_tuples : Array[Dictionary]
## list of tuples used for foucused item list
var focused_item_tuples : Array[Dictionary]
## Is this submenu open?
var open : bool = false


""" Methods """
## When the submenu opens
func _on_open(_conn : SQLite) -> void:
	# Show the submenu in scene tree
	show()
	# Open connection to database
	if !_conn.open_db():
		printerr("Could not open the database.")
	print_debug("Database opened successfully.")
	# Get copy of the connection object to our scene
	sub_conn = _conn
	# Set our personal flag to track set to true
	open = true
	# Clear the item list and the selected item list
	itemList.clear()
	itemFocusedList.clear()

## When the submenu closes
func _on_close(_conn : SQLite) -> void:
	# hide ourself in the scene tree
	hide()
	# try to close the database
	if !_conn.close_db():
		printerr("Couldn't close database.")
	print_debug("Successfully closed database in " + str(self) + ".")
	open = false



## Query and retrieve result as a list of dictionaries.
## All shorthand functions that get the result of subqueries
## in GDScript will be called "retrieve" (something) instead of
## get or acquire for example: retrieve_all_biomes would call this
## with an sql query string passed that does that and return what
## this returns.
func query_and_retrieve(_conn : SQLite, sql : String)->Array[Dictionary]:
	if !_conn.query(sql):
		# Otherwise Error
		printerr("Query: " + sql + "\nUnsuccessful...")
		return [{}]
	# If successful
	print_debug("Query execution success.")
	latest_res = _conn.get_query_result()
	return latest_res



## Populate the item list with a list of items
func list_items(items : Array) -> void:
	# We then populate the ItemList node with a specific list of attributes
	for item in items:
		itemList.add_item(item)
		
		
		
""" Helper Methods """
## Get submenu buttons
func get_submenu_buttons()->Array:
	return submenuButtons.get_children()


func _on_edit_text_text_set() -> void:
	pass # Replace with function body.
