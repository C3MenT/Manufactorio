extends Submenu
class_name LogisticsScreen

## Dictionary of all logistics SQL queries.
var logistic_queries : Dictionary = {
	"DumpBiomes" : """
	SELECT *
	FROM Biome
	ORDER BY biome_key;
	""",
	
	"DumpDeposits" : """
	SELECT *
	FROM Deposit
	ORDER BY deposit_key;
	""",
	
	"BiomeDepositResources" : """
	-- Could easily be a view also
	SELECT 
	Biome.biome_key, 
	Biome.name AS biome_name, 
	Deposit.deposit_key, 
	Deposit.purity, 
	Item.item_id, 
	Item.name AS item_name, 
	Item.state,
	Item.tier,
	Item.description
	FROM Biome
	INNER JOIN Deposit ON Biome.biome_key = Deposit.biome_key
	INNER JOIN Item ON Deposit.item_id = Item.item_id;
	""",
	
	"AddBiome" : """
	WITH biome_count AS (
	SELECT COUNT(biome_key) AS val
	FROM Biome
	)
	INSERT INTO Biome
	VALUES (
	-- use actual count since 0-indexed
	 (SELECT biome_count.val FROM biome_count),
	 ?, -- biome type
	 ?, -- size
	 ? -- custom name
	 );
	""",
	"Extractor Overview" : """
	-- Query 4: Extractor Overview 
	-- Submenu: Logistics 
	-- Button: View Extractors 
	-- Input: None 
	-- Left Panel: Extractor Key 
	-- Right Panel: Biome Name, Item Name, Deposit Key, 
	--              Purity, Power Consumption, Efficiency 
	select E.extractor_key, 
	    B.name as biome_name, 
	    I.name as item_name, 
	    D.deposit_key, 
	    D.purity, 
	    E.power_consumption, 
	    E.efficiency 
	from Extractor E, Extractions X, Deposit D, Biome B, Item I 
	where E.extractor_key = X.extractor_key 
	    and X.deposit_key = D.deposit_key 
	    and D.biome_key = B.biome_key 
	    and D.item_id = I.item_id 
	order by E.extractor_key; 
	"""
}

## All states of the sub menu
enum logistic_menu_states {
	## Shows all biomes on left and clicking any lists attributes on right
	BIOMES,
	## Shows all biomes on left and clicking any lists all deposits it has on right
	DEPOSITS,
	## Waits for a biome to Add
	ADD_BIOME,
	## Lists Extractors on the left and their data on the right
	EXTRACTORS
} 
## The current state of the sub menu
var current_state : logistic_menu_states



func _ready() -> void:
	# Reassert the title text on scene ready
	title.text = "Logistics"
	# Call ancestor ready
	super._ready()


func _on_open(_conn : SQLite) -> void:
	super._on_open(_conn)
	# On open, logistics screen will just show all biomes.
	# So we get and auto-press the Biomes button
	(submenuButtons.find_child("B_Biomes") as Button).button_pressed = true
	
func _on_close(_conn : SQLite) -> void:
	super._on_close(_conn)




""" Shorthand Methods and Helpers """

## Display all the biome names in the item list window
func display_all_biomes(_conn : SQLite)->void:
	main_item_tuples = retrieve_all_biomes(_conn)
	var biome_names : Array
	for tuple in main_item_tuples:
		biome_names.append(tuple["name"])
	list_items(biome_names)
	



""" Query Abstraction Methods """

## Return all the biome relation data
func retrieve_all_biomes(_conn : SQLite)->Array[Dictionary]:
	# Query can be here or just specified here like this
	# Currently keeping them all in a dictionary.
	return query_and_retrieve(_conn, logistic_queries["DumpBiomes"])

## Return all deposit relation data
func retrieve_all_deposits(_conn : SQLite)->Array[Dictionary]:
	return query_and_retrieve(_conn, logistic_queries["DumpDeposits"])
	
## Return all biomes joined with their deposits
func retrieve_all_biome_deposit_items(_conn : SQLite)->Array[Dictionary]:
	return query_and_retrieve(_conn, logistic_queries["BiomeDepositResources"])

## Adds a biome of of the user specified type, size, and name while auto enumerating the key
func add_new_biome(_conn : SQLite, b_type : String, b_size : int, b_name : String)->void:
	# Arguments for the biome addition
	var args : Array = [b_type, b_size, b_name]
	# Execute query and "catch" error
	if !_conn.query_with_bindings(logistic_queries["AddBiome"], args):
		printerr("Could not execute query:\n" + logistic_queries["AddBiome"] + "\nwith args:\n" + str(args))
	print_debug("Query insert biome execution success.")

## Function gets all relevant extraction information
func get_extraction_overview(_conn : SQLite)->Array[Dictionary]:
	return query_and_retrieve(_conn, logistic_queries["Extractor Overview"])

""" Submenu Button Callbacks """

## Show all biomes button
func _on_b_biomes_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Extend the buttons again, except this one.
		raise_all_buttons("b_biomes")
		
		# Show the item display subwindow (and hide the data entry one)
		show_item_display()
		
		# Set state to biome view
		current_state = logistic_menu_states.BIOMES
		# Set subtitle appropriately
		subtitle.text = "Biomes"
		"""
		# toggle all other buttons off
		for btn in get_submenu_buttons():
			if (btn.name as String).to_lower() != 'b_biomes':
				(btn as Button).set_pressed(false)
		"""
		# call display all biomes method
		display_all_biomes(sub_conn)
	else:
		hide_item_display()


## Show all deposit information button
func _on_b_deposits_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Extend the buttons again, except this one.
		raise_all_buttons("b_deposits")
		
		# Show the item display subwindow (and hide the data entry one)
		show_item_display()
		
		# Set state to biome view
		current_state = logistic_menu_states.DEPOSITS
		# Set subtitle appropriately
		subtitle.text = "Deposits"
		
		# toggle all other buttons off
		for btn in get_submenu_buttons():
			if (btn.name as String).to_lower() != 'b_deposits':
				(btn as Button).set_pressed(false)
		
		# call display all biomes method to list biomes on left
		display_all_biomes(sub_conn)
		# latest res is already assigned this in parent script
		# we record a list of the tuples used for the focused item list 
		focused_item_tuples = retrieve_all_biome_deposit_items(sub_conn)
	else:
		hide_item_display()
	
	
## Add a biome button
func _on_b_add_biome_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Extend the buttons again, except this one.
		raise_all_buttons("b_addbiome")
		
		# Show the data entry subwindow (and hide the display one)
		show_entry_display()
		
		# Set state to biome view
		current_state = logistic_menu_states.ADD_BIOME
		# Set subtitle appropriately
		subtitle.text = "Add Biome"
		
		# The actual button does not automatically, add any biome
		# We instead populate the data entry window with edit text lines
		# We want a field for the biome type, size, and a custom name
		add_data_entry_field("type_field", "Enter Biome Type [Text]")
		add_data_entry_field("size_field", "Enter Biome Size [Number]")
		add_data_entry_field("name_field", "Enter Biome Name [Text]")
		# We let the user enter the data we need for a biome.
	else:
		hide_entry_display()



func _on_b_extractors_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Extend the buttons again, except this one.
		raise_all_buttons("b_extractors")
		
		# Show the item display subwindow (and hide the data entry one)
		show_item_display()
		
		# Set state to biome view
		current_state = logistic_menu_states.EXTRACTORS
		# Set subtitle appropriately
		subtitle.text = "Extractor Overview"
		
		# Get extraction overview relation return
		main_item_tuples = get_extraction_overview(sub_conn)
		# Strip extractor names
		var ext_names : Array
		for tup in main_item_tuples:
			ext_names.append(tup["extractor_key"])
		list_items(ext_names)
	else:
		hide_item_display()

""" Other Submenu Callbacks """



## Data entry submenu confirmation button. 
func _on_b_conf_data_pressed() -> void:
	# Because of what was written in the button callback, we expect the fields to be 
	# named what is hardcoded here. If they change we change them here.
	
	# Only input accepting states should be checked, of course
	match current_state:
		logistic_menu_states.ADD_BIOME:
			# All information to add a biome has been input so get and sanitize it.
			var b_type : String = (data_entry_fields["type_field"] as LineEdit).text.to_lower()
			var b_size : int = (data_entry_fields["size_field"] as LineEdit).text.to_int()
			var b_name : String = (data_entry_fields["name_field"] as LineEdit).text
			print_debug(b_type)
			print_debug(b_size)
			print_debug(b_name)
			if (b_type.is_empty() or b_size < 1):
				return # Don't add anything if we aren't given at least a size and type
			# Add a new biome with the given information through parameterized query
			add_new_biome(sub_conn, b_type, b_size, b_name)
			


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
		logistic_menu_states.BIOMES:
			for i in range(selected_row.size()):
				itemFocusedList.add_item(selected_row.keys()[i] + " : " + str(selected_row.values()[i]))
				
		logistic_menu_states.DEPOSITS:
			# We want to list all of the deposit-resource data for the biome
			# selected from the main item list.
			# We find a match between the selected biome and every biome key in
			# the biome-deposit-item relation return
			for tup in focused_item_tuples:
				if tup["biome_key"] == selected_row["biome_key"]:
					itemFocusedList.add_item(str(tup["deposit_key"]) + " - Holds: " + tup["item_name"] + " Purity: " + str(tup["purity"]))
			
		logistic_menu_states.EXTRACTORS:
			# We list the chosen extractor's relevant data\
			var what_to_list : Array
			what_to_list.append("In Biome: " + selected_row["biome_name"])
			what_to_list.append("Extracting: " + selected_row["item_name"])
			what_to_list.append("Deposit Key: " + str(selected_row["deposit_key"]))
			what_to_list.append("Purity: " + str(selected_row["purity"]))
			what_to_list.append("Power Consumption: " + str(selected_row["power_consumption"]))
			what_to_list.append("Efficiency: " + str(selected_row["efficiency"]))
			list_item_details(what_to_list)
		
