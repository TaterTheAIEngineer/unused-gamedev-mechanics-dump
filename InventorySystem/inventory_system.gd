extends CanvasLayer

#handling inventory creation
@onready var starting_point: Marker2D = $InvBlocks/StartingPoint
@onready var current_block_pos_h: Marker2D = $InvBlocks/CurrentBlockPosH
@onready var current_block_pos_v: Marker2D = $InvBlocks/CurrentBlockPosV
@onready var blocks: Node2D = $InvBlocks/Blocks
var inv_block = preload("res://Scenes/InventorySystem/inventory_block.tscn")
const BLOCK_DISTANCE = 24
var block_index:int=0


#making it dynamic
signal OpenInventoryTrigger
signal SetSize (col:int,row:int)


func _ready() -> void:
	inventory_create(3,5)

#generating dynamic inventory blocks
func inventory_create(col:int,row:int):
#making columns
	for column in col:
		var inv_block_instance = inv_block.instantiate()
		blocks.add_child(inv_block_instance)
		inv_block_instance.position=current_block_pos_h.position
		inv_block_instance.item_index = column+1
#making rows
		for ro in row-1:
			current_block_pos_v.position.y+= BLOCK_DISTANCE
			inv_block_instance = inv_block.instantiate()
			blocks.add_child(inv_block_instance)
			inv_block_instance.position=current_block_pos_v.position
			inv_block_instance.item_index = (ro + 1) * col + column +1
		current_block_pos_h.position.x+= BLOCK_DISTANCE
		current_block_pos_v.position=current_block_pos_h.position
		
