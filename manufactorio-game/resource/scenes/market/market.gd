extends Submenu
class_name MarketScreen

## Dictionary of all inventory SQL queries.
var marketQueries : Dictionary = {
	"ListManufacturers" : """
	SELECT * FROM Manufacturer;
	""",
	"ListTransactions" : """
	SELECT transaction_key, Item.item_id AS item_id, Item.name AS item_name, Buyer.name AS buyer_name, Manufacturer.name AS manuf_name, Market.value AS price, Market.amnt_bought AS quantity
	FROM Market
	INNER JOIN Item ON Item.item_id = Market.item_id
	INNER JOIN Manufacturer ON Manufacturer.manufacturer_key = Market.manufacturer_key
	INNER JOIN Buyer ON Buyer.buyer_key = Market.buyer_key
	WHERE manuf_name = ?
	ORDER BY manuf_name, buyer_name;
	"""
}
## All submenu states
enum marketStates {
	## Shows all items currently owned and information about them.
	TRANSACTIONS
}
## Current state of the inventory Submenu
var current_state : marketStates



""" Methods """



func _ready() -> void:
	# Reassert the title text on scene ready
	title.text = "Market"
	# Call ancestor ready
	super._ready()

func _on_open(_conn : SQLite) -> void:
	super._on_open(_conn)
	# On open, recipe screen will just show all recipes.
	# So we get and auto-press the Recipes button
	(submenuButtons.find_child("B_Transactions") as Button).button_pressed = true
	
func _on_close(_conn : SQLite) -> void:
	super._on_close(_conn)
	
	
	
""" Shorthand Methods and Helpers """


## Function will display manufacturers on the left list and when one is clicked
## all transactions involved with them will be displayed on the right
func display_all_transactions()->void:
	# Get all manufacturers
	var manufacturers : Array = get_all_manufacturers(sub_conn)
	# We want to track what tuples we are aligning to the item list
	main_item_tuples = manufacturers
	# Strip Manufacturer Names
	var manuf_names : Array
	for tup in manufacturers:
		manuf_names.append(tup["name"])
	# populate the main item list (left) with the names
	list_items(manuf_names)



""" Query Abstraction Methods """

func get_all_manufacturers(_conn : SQLite)->Array[Dictionary]:
	return query_and_retrieve(_conn, marketQueries["ListManufacturers"])

func get_all_transactions(_conn : SQLite, args : Array)->Array[Dictionary]:
	if _conn.query_with_bindings(marketQueries["ListTransactions"], args):
		return _conn.get_query_result()
	else:
		return [{}]


""" Submenu Button Callbacks """

func _on_b_transactions_toggled(toggled_on: bool) -> void:
	if toggled_on:
		raise_all_buttons("b_transactions")
		
		# Show item display subwindow
		show_item_display()
		# Set state to items view
		current_state = marketStates.TRANSACTIONS
		# Set subtitle appropriately
		subtitle.text = "Transactions"
		
		# Display the manufacturers so that they can be clicked on later
		# eg. prime the submenu
		display_all_transactions()
		


""" Other Callbacks """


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
		marketStates.TRANSACTIONS:
			# we get which manufacturer was chosen from the selected row
			var chosen_name : String = selected_row["name"]
			# we get all transactions involved with them
			var manuf_transactions : Array[Dictionary] = get_all_transactions(sub_conn, [chosen_name])
			for trans in manuf_transactions:
				item_details.append("Selling x" + str(trans["quantity"]) + " " + (trans["item_name"]) + " to " + (trans["buyer_name"]) + " for $" + str(trans["price"]))
			
	#print_debug(item_details)
	# use our helper to put all text into UI node
	list_item_details(item_details)
