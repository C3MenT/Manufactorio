extends Submenu
class_name LogisticsScreen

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
	"""
}

## All states of the sub menu
enum logistic_menu_states {
	# Shows all biomes on left and clicking any lists attributes on right
	BIOMES,
	# Shows all biomes on left and clicking any lists all deposits it has on right
	DEPOSITS
	
} 
## The current state of the sub menu
var current_state : logistic_menu_states

func _ready() -> void:
	# Reassert the title text on scene ready
	title.text = "Logistics"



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
	
## 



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



""" Submenu Button Callbacks """

func _on_b_biomes_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Clear the item lists for next thing
		itemList.clear()
		itemFocusedList.clear()
		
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



func _on_b_deposits_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Clear the item lists for next thing
		itemList.clear()
		itemFocusedList.clear()
		
		# Set state to biome view
		current_state = logistic_menu_states.DEPOSITS
		# Set subtitle appropriately
		subtitle.text = "Deposits"
		"""
		# toggle all other buttons off
		for btn in get_submenu_buttons():
			if (btn.name as String).to_lower() != 'b_deposits':
				(btn as Button).set_pressed(false)
		"""
		# call display all biomes method to list biomes on left
		display_all_biomes(sub_conn)
		# latest res is already assigned this in parent script
		# we record a list of the tuples used for the focused item list 
		focused_item_tuples = retrieve_all_biome_deposit_items(sub_conn)
	
		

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
			
		
		
