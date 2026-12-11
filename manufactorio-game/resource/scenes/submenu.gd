extends Control
class_name Submenu

""" References """
## The title label
@export var title : Label
## The subtitle label
@export var subtitle : Label
## Edit text box
@export var searchBar : LineEdit
## The item list node for query content displays
@export var itemList : ItemList
## The item list node for any selected item's attributes in the main item list
@export var itemFocusedList : ItemList
## The item tree node for item data that benefits from a tree display structure
@export var itemFocusedTree : Tree
## Submenu buttons
@export var submenuButtons : VBoxContainer
## Item display Sub Window, should be shown by default
@export var itemDisplaySubwindow : HBoxContainer
## Data Entry Sub Window, should start off hidden
@export var dataEntrySubwindow : MarginContainer
## Data Entry Field Container that holds all potential text line entry boxes for parameter inserts
@export var dataEntryFieldContainer : VBoxContainer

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
## List of active data entry fields added after calls to add_data_entry_field mapped to a name.
## Should be populated after each add_data_entry_call.
var data_entry_fields : Dictionary



"""====================== Methods ======================"""

func _ready() -> void:
	for button in submenuButtons.get_children():
		if button is Button:
			button.toggle_mode = true



## When the submenu opens
func _on_open(_conn : SQLite) -> void:
	# Show the submenu in scene tree
	show()
	if !open:
		# Open connection to database
		if !_conn.open_db():
			printerr("Could not open the database.")
		# Get copy of the connection object to our scene
		sub_conn = _conn
		# Set our personal flag to track set to true
		open = true
		
		print_debug("Successfully opened submenu " + str(self) + ".")
	else:
		print_debug("Submenu " + str(self) + " is already open...")

## When the submenu closes
func _on_close(_conn : SQLite) -> void:
	# hide ourself in the scene tree
	hide()
	if open:
		# try to close the database
		if !_conn.close_db():
			printerr("Couldn't close database.")
	
		# Clear the item list and the selected item list and any data entry
		itemList.clear()
		itemFocusedList.clear()
		clear_data_entry_fields()
		
		print_debug("Successfully closed submenu " + str(self) + ".")
		open = false
		raise_all_buttons()
	else:
		print_debug("Submenu " + str(self) + " is already closed...")




## Show the Item Display Subwindow. For Use with most display functions.
func show_item_display()->void:
	# Hide the entry display in case it's shown
	hide_entry_display()
	# Show the item display window
	itemDisplaySubwindow.show()
	
## Hide the Item Display Subwindow.
func hide_item_display()->void:
	# Hide entry fields window
	itemDisplaySubwindow.hide()
	# Clear the item lists for next things to show
	itemList.clear()
	itemFocusedList.clear()
	
## Show the Data Entry Subwindow. For use with input requiring functions.
func show_entry_display()->void:
	# Hide the item display in case it's shown
	hide_item_display()
	# Show entry fields window
	dataEntrySubwindow.show()
	
## Hide the entry display Subwindow and drop entry fields
func hide_entry_display()->void:
	# Hide the item display window
	dataEntrySubwindow.hide()
	# Remove all the text entry fields
	clear_data_entry_fields()
	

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



## Populate the main item list (left list) with a list of items
func list_items(items : Array) -> void:
	# We then populate the ItemList node with a specific list of attributes
	for item in items:
		itemList.add_item(str(item))

## Populate the focused item list (right list) with a list of item details
func list_item_details(items : Array) -> void:
	# We then populate the focusedItemList node with a specific list of attributes
	for item in items:
		itemFocusedList.add_item(item)
		
		
		
""" Additional Helpers """


## Get submenu buttons
func get_submenu_buttons()->Array:
	return submenuButtons.get_children()



## When text is confirmed in the top filter edit text line by the user.
func _on_edit_text_text_set() -> void:
	pass # Replace with function body.



## Add an edit text line box to the field entry window and return a reference to it.
## A name identifier must be provided and an optional display hint for the empty box.
func add_data_entry_field(f_name : String, f_hint : String = "")->LineEdit:
	# Instantiate new text entry line
	var new_text_field : LineEdit = LineEdit.new()
	# Add a displayed hint if provided
	if f_hint != "":
		new_text_field.placeholder_text = f_hint
	# Set node name to provided name for debug mostly
	new_text_field.name = f_name
	# Add field node to the scene tree
	dataEntryFieldContainer.add_child(new_text_field)
	# Add field to our dictionary of active fields
	data_entry_fields.get_or_add(f_name, new_text_field)
	# Additionally return a reference to the new field in case it is needed by caller
	return new_text_field
	
	
	
## Clear all edit line boxes from the data entry field container in the data entry subwindow
func clear_data_entry_fields()->void:
	# Find all line entry field nodes in the UI container
	for field in dataEntryFieldContainer.get_children():
		if field is LineEdit:
			field.queue_free()
	# Clear our dictionary record
	data_entry_fields.clear()



## Function "un-presses" all submenu buttons except for an optional named one
func raise_all_buttons(except_for : String = "")->void:
	for button in submenuButtons.get_children():
		if button is Button and button.name.to_lower() != except_for.to_lower():
			button.button_pressed = false


""" Shared Callbacks """

## Confimation button callback for data entry subwindow.
## Should be overloaded per submenu descendent script.
func _on_b_conf_data_pressed() -> void:
	printerr("Entry confirmation button not implemented for this Submenu.")

## Confirmation button callback for search and filter.
## Should be overloaded per submenu descendent script.
func _on_b_confirm_filter_pressed() -> void:
	printerr("Search/Filter confirmation button not implemented for this Submenu.")

## When items in the item list are double clicked or pressed enter on while highlighted
func _on_item_list_item_activated(index: int) -> void:
	pass # Replace with function body.
