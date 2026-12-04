extends Submenu
class_name LogisticsScreen

var logistic_queries : Dictionary = {
	"DumpBiomes" : """
	SELECT *
	FROM Biome
	ORDER BY biome_key;
	"""
}

## All states of the sub menu
enum logistic_menu_states {
	BIOMES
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



""" Shorthand Methods """
## Display all the biome names in the item list window
func display_all_biomes(_conn : SQLite)->void:
	var biomes = retrieve_all_biomes(_conn)
	
	var biome_names : Array
	for tuple in biomes:
		biome_names.append(tuple["name"])
	
	list_items(biome_names)



""" Query Abstraction Methods """
## Return all the biome relation data
func retrieve_all_biomes(_conn : SQLite)->Array[Dictionary]:
	# Query can be here or just specified here like this
	# Currently keeping them all in a dictionary.
	return query_and_retrieve(_conn, logistic_queries["DumpBiomes"])




func _on_edit_text_text_set() -> void:
	match current_state:
		logistic_menu_states.BIOMES:
			display_all_biomes(sub_conn)
	
	

""" Submenu Button Callbacks """

func _on_b_biomes_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Set state to biome view
		current_state = logistic_menu_states.BIOMES
		# Set subtitle appropriately
		subtitle.text = "Biomes"
		# toggle all other buttons off
		for btn in get_submenu_buttons():
			(btn as Button).button_pressed = false
		# call display all biomes method
		display_all_biomes(sub_conn)
	else:
		# Otherwise clear the item lists for next thing
		itemList.clear()
		itemFocusedList.clear()


## When an item in the list is double clicked
func _on_item_list_item_activated(index: int) -> void:
	# clear the selected item attribute list for next thing
	itemFocusedList.clear()
	
	# Find what state the sub menu is in and do appropriate thing
	# upon an item being selected or "focused"
	match current_state:
		logistic_menu_states.BIOMES:
			var selected_row : Dictionary = latest_res[index]
			for i in range(selected_row.size()):
				itemFocusedList.add_item(selected_row.keys()[i] + " : " + str(selected_row.values()[i]))
