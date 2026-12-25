extends PanelContainer


# -----------------------------------------------------------------------------
# Inventory size settings
# -----------------------------------------------------------------------------

# Minimum and maximum values allowed for Inventory_Size in the Inspector.
const Minimum_Inventory_Size : int = 1
const Maximum_Inventory_Size : int = 100

# The number of slots to create. The Inspector limits this value to 1–100.
@export_range(Minimum_Inventory_Size,Maximum_Inventory_Size) var Inventory_Size : int = 28

# A pre-existing slot in the scene, used as a template for new slots.
@onready var Empty_Slot := %SlotContainer

# The container that will hold the inventory rows.
@onready var Row_List : VBoxContainer = $TitleVBox/InventoryContentsContainer/InventoryContentsVBox

# Maximum number of slots in each row.
@export var Slots_Per_Row : int = 5

# Keeps references to the inventory rows. The scene must already contain the first row.
@onready var Inventory_Rows : Array[HBoxContainer] = [%RowHBox]


# -----------------------------------------------------------------------------
# Signals
# -----------------------------------------------------------------------------

signal set_size (inv_size: int)
signal set_slots_per_row(slots: int)
signal create_inventory

# -----------------------------------------------------------------------------
# Setup
# -----------------------------------------------------------------------------

func _ready():
	# Build the inventory when this node enters the scene.
	Create_Slots(self.Inventory_Size)


# -----------------------------------------------------------------------------
# Slot and row creation
# -----------------------------------------------------------------------------

func Create_Slots(Slot_Number):
	# One slot is already present in the scene, so subtract it from the amount to add.
	Slot_Number -= 1 ## Adjust for the row already placed by default.

	# Calculate how many additional rows are needed for the remaining slots.
	var Rows_Needed = ceili(Slot_Number / Slots_Per_Row) 
	for Row_Index in Rows_Needed:
		Create_New_Row()

	# Start adding slots to the first row in Inventory_Rows.
	var Current_Row_Index : int = 0
	
	for Slot_Index in Slot_Number:
		Create_New_Slot(Inventory_Rows[Current_Row_Index])

		# Once a row reaches its slot limit, move on to the next row.
		if Inventory_Rows[Current_Row_Index].get_child_count() == Slots_Per_Row:
			Current_Row_Index += 1


func Create_New_Slot(Row_Inserting_Into : HBoxContainer):
	# Duplicate the template slot and add the copy to the requested row.
	var New_Slot : PanelContainer = Empty_Slot.duplicate()
	Row_Inserting_Into.add_child(New_Slot)


func Create_New_Row():
	# Make a new horizontal row, add it to the vertical row container,
	# and save a reference to it in Inventory_Rows.
	var New_Row = HBoxContainer.new()
	Row_List.add_child(New_Row)
	Inventory_Rows.append(New_Row)
