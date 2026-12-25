extends Node2D

var item_check:bool = false
var item_name:String
var item_desc:String
@export var item_index:int



#signals
signal has_item(item_name)




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

#item assginment WIP
func item_assginment():
	pass
