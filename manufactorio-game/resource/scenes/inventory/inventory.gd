extends Submenu
class_name InventoryScreen

## Dictionary of all inventory SQL queries.
var inventoryQueries : Dictionary = {
	"GetAllItems" : """
	SELECT *
	FROM Item
	ORDER BY name;
	""",
	"AddItem" : """
	INSERT INTO Item (item_id, name, state, description, tier, market_value)
	VALUES (
	 ?, -- item id
	 ?, -- name
	 ?, -- state (of matter)
	 ?, --  desc
	 ?, -- tier (1-5)
	 ? -- market value
	 );
	"""
}
## All submenu states
enum inventoryStates {
	## Shows all items currently owned and information about them.
	ITEMS,
	ADD_ITEMS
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
		# Extend the buttons again.
		raise_all_buttons("b_items")
		
		# Show the item display subwindow (and hide the data entry one)
		show_item_display()
		
		# Set state to items view
		current_state = inventoryStates.ITEMS
		# Set subtitle appropriately
		subtitle.text = "Items"
		# Populate the main item list with item names
		display_all_items(sub_conn)
	else:
		# Otherwise hide the item display
		hide_item_display()
		


func _on_b_add_item_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Extend the buttons again.
		raise_all_buttons("b_additem")
		
		# Show the item display subwindow (and hide the data entry one)
		show_entry_display()
		
		# Set state to items view
		current_state = inventoryStates.ADD_ITEMS
		# Set subtitle appropriately
		subtitle.text = "Add Items"
		
		# The actual button does not automatically, add any biome
		# We instead populate the data entry window with edit text lines
		# We want a field for the item id, name, state, desc, tier, market val.
		add_data_entry_field("id_field", "Enter Item ID [Text]")
		add_data_entry_field("name_field", "Enter Item Name [Text]")
		add_data_entry_field("state_field", "Enter Item State of Matter [solid/liquid/gas]")
		add_data_entry_field("desc_field", "Enter Item Description [Text]")
		add_data_entry_field("tier_field", "Enter Item Tier [1/2/3/4/5]")
		add_data_entry_field("market_val_field", "Enter Item Market Value $[#.##]")
		# We let the user enter the data we need for a item.
	else:
		# Otherwise hide the entry display
		hide_entry_display()



""" Other Callbacks """



## Data entry submenu confirmation button
func _on_b_conf_data_pressed() -> void:
	# Because of what was written in the button callback, we expect the fields to be 
	# named what is hardcoded here. If they change we change them here.
	
	# Only input accepting states should be checked, of course
	match current_state:
		inventoryStates.ADD_ITEMS:
			# All information to add a item has been input so get and sanitize it.
			var i_id : String = (data_entry_fields["id_field"] as LineEdit).text.to_lower()
			var i_name : String = (data_entry_fields["name_field"] as LineEdit).text
			var i_state : String = (data_entry_fields["state_field"] as LineEdit).text.to_lower()
			var i_desc : String = (data_entry_fields["desc_field"] as LineEdit).text
			var i_tier : int = (data_entry_fields["tier_field"] as LineEdit).text.to_int()
			var i_val : float = (data_entry_fields["market_val_field"] as LineEdit).text.to_float()
			
			if (i_id.is_empty() or i_name.is_empty() or i_val == 0):
				return # Don't add anything if we aren't given at least an id, name, and value
			# Add a new item with the given information through parameterized query
			var args = [i_id, i_name, i_state, i_desc, i_tier, i_val]
			# Attempt the add query with params
			if sub_conn.query_with_bindings(inventoryQueries["AddItem"], args):
				print_debug("Item added successfully.")
			else:
				printerr("Query failed, Item not added")
				
			


""" Other Submenu Callbacks """

## When an item in the list is double clicked
func _on_item_list_item_activated(index: int) -> void:
	# clear the selected item attribute list for next thing
	itemFocusedList.clear()
	
	## Selected row in the main item list UI.
	## This should follow the order of whatever query populated it
	var selected_row : Dictionary = main_item_tuples[index]
	#print_debug(selected_row)
	#print_debug(selected_row.size())
	
	## An array of what strings to display on the right list
	var item_details : Array[String]
	
	# Find what state the sub menu is in and do appropriate thing
	# upon an item being selected or "focused"
	match current_state:
		inventoryStates.ITEMS:
			for i in range(selected_row.size()):
				item_details.append(str(selected_row.keys()[i]) + " : " + str(selected_row.values()[i]))
	
	# use our helper to put all text into UI node
	list_item_details(item_details)


func _on_b_confirm_filter_pressed() -> void:
	var filter_token : String = searchBar.text.to_lower()
	if filter_token != "":
		match current_state:
			inventoryStates.ITEMS:
				# In case we have already filtered any out.
				if itemList.item_count < main_item_tuples.size():
					display_all_items(sub_conn)
				# The player is searching for (a) specific item(s)
				# All results are stored in main_item_tuples so we can remove all that do not
				# fit the filter from the item list without losing information.
				var valid_items : Array[String]
				for i in range(itemList.item_count):
					var item_text : String = itemList.get_item_text(i)
					# If the item's text contains the filter token
					if item_text.to_lower().contains(filter_token):
						# record it
						valid_items.append(item_text)
				# After which we remove all the items and repopulate with just the found ones
				itemList.clear()
				for item in valid_items:
					itemList.add_item(item)
