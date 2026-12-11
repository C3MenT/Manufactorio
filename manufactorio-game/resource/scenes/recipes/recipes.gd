extends Submenu
class_name RecipesScreen

## Dictionary of all inventory SQL queries.
var recipeQueries : Dictionary = {
	"GetAllRecipes" : """
	SELECT Item.item_id AS item_id, Recipe.recipe_key AS recipe_key, Item.name AS item_name, Recipe.name AS recipe_name, Product.base_yield as yield
	FROM Recipe
	INNER JOIN Product ON Recipe.product_key = Product.product_key
	INNER JOIN Item ON Item.item_id = Product.item_id
	ORDER BY item_id;
	"""
}
## All submenu states
enum recipeStates {
	## Shows all items currently owned and information about them.
	RECIPES,
	RECIPE_TREES
}
## Current state of the inventory Submenu
var current_state : recipeStates


""" Methods """


func _ready() -> void:
	# Reassert the title text on scene ready
	title.text = "Recipes"
	# Call ancestor ready
	super._ready()

func _on_open(_conn : SQLite) -> void:
	super._on_open(_conn)
	# On open, recipe screen will just show all recipes.
	# So we get and auto-press the Recipes button
	(submenuButtons.find_child("B_Recipes") as Button).button_pressed = true
	
func _on_close(_conn : SQLite) -> void:
	super._on_close(_conn)
	
	
	
""" Shorthand Methods and Helpers """

func display_all_recipes()->void:
	main_item_tuples = get_all_recipes(sub_conn)
	var recipe_product_names : Array
	for tup in main_item_tuples:
		recipe_product_names.append(tup["recipe_name"])
	list_items(recipe_product_names)



""" Query Abstraction Methods """

func get_all_recipes(_conn : SQLite)->Array[Dictionary]:
	return query_and_retrieve(_conn, recipeQueries["GetAllRecipes"])
	


""" Submenu Button Callbacks """

func _on_b_recipes_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Show item display subwindow
		show_item_display()
		
		# Set state to items view
		current_state = recipeStates.RECIPES
		# Set subtitle appropriately
		subtitle.text = "Recipes"
		
		# Display all recipe data
		display_all_recipes()
		
	else:
		hide_item_display()



func _on_b_recipe_tree_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# Show item display subwindow
		show_item_display()
		
		# Set state to items view
		current_state = recipeStates.RECIPE_TREES
		# Set subtitle appropriately
		subtitle.text = "Recipe Trees"
		
		# Display all recipe data
		display_all_recipes()
		
	else:
		hide_item_display()



""" Other Callbacks """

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
		recipeStates.RECIPES:
			item_details = ["Creates x" + str(selected_row["yield"]) + " " + str(selected_row["item_name"])]
		recipeStates.RECIPE_TREES:
			return # early return to prevent using item list
	
		
	print_debug(item_details)
	# use our helper to put all text into UI node
	list_item_details(item_details)


func _on_b_confirm_filter_pressed() -> void:
	var filter_token : String = searchBar.text.to_lower()
	if filter_token != "":
		match current_state:
			pass
