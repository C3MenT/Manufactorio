extends Submenu
class_name InventoryScreen

## Dictionary of all inventory SQL queries.
var inventoryQueries : Dictionary = {
	"GetAllItems" : """
	SELECT *
	FROM Item
	ORDER BY name;
	"""
}
## All submenu states
enum inventoryStates {
	## Shows all items currently owned and information about them.
	ITEMS
}
## Current state of the inventory Submenu
var current_state : inventoryStates



func _ready() -> void:
	# Reassert the title text on scene ready
	title.text = "Inventory"
	# Call ancestor ready
	super._ready()



func _on_open(_conn : SQLite) -> void:
	super._on_open(_conn)
	# On open, inventory screen will just show all item information.
	# So we get and auto-press the Items button
	(submenuButtons.find_child("B_Items") as Button).button_pressed = true
	
func _on_close(_conn : SQLite) -> void:
	super._on_close(_conn)



""" Shorthand Methods and Helpers """

## Display all the item names in the item list window
func display_all_items(_conn : SQLite)->void:
	# Get all item tuples ordered by name
	main_item_tuples = retrieve_all_items(_conn)
	# Strip names from each item
	var item_names : Array
	for tuple in main_item_tuples:
		item_names.append(tuple["name"])
	# Populate the main item UI list with the names
	list_items(item_names)



""" Query Abstraction Methods """

## Get all item relation tuples through an SQL query.
func retrieve_all_items(_conn : SQLite)->Array[Dictionary]:
	return query_and_retrieve(_conn, inventoryQueries["GetAllItems"])



""" Submenu Button Callbacks """

## Show Items Button pressed
func _on_b_items_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Clear the item lists for next thing
		itemList.clear()
		itemFocusedList.clear()
		
		# Show the item display subwindow (and hide the data entry one)
		show_item_display()
		
		# Set state to items view
		current_state = inventoryStates.ITEMS
		# Set subtitle appropriately
		subtitle.text = "Items"
		# Populate the main item list with item names
		display_all_items(sub_conn)
		
	
	
""" Other Submenu Callbacks """

## When an item in the list is double clicked
func _on_item_list_item_activated(index: int) -> void:
	# clear the selected item attribute list for next thing
	itemFocusedList.clear()
	
	## Selected row in the main item list UI.
	## This should follow the order of whatever query populated it
	var selected_row : Dictionary = main_item_tuples[index]
	
	# Find what state the sub menu is in and do appropriate thing
	# upon an item being selected or "focused"
	match current_state:
		inventoryStates.ITEMS:
			for i in range(selected_row.size()):
				itemFocusedList.add_item(selected_row.keys()[i] + " : " + str(selected_row.values()[i]))
		
