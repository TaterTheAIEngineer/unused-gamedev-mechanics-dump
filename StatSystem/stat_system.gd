extends Control

#--------------------------------------------------
# **** health stuff start
#--------------------------------------------------

@export var health_target:Node2D
var max_health:float = 20.0
var health_amount:float = max_health
var health_depleted_bool:bool = false
var health_modifier:float=1.0
var health_modifier_default:float=1.0

#handling health changes
signal set_health(amount:int)
signal health_change(amount:float)
signal health_depleted

#main func in charge of changing health
func health_changed(amount:float):
	health_amount+= amount * health_modifier
	if health_amount <=0:
		health_amount=0
		health_depleted.emit()

func _on_health_depleted() -> void:
	health_depleted_bool=true

func _on_set_health(amount: float) -> void:
	max_health=amount
	health_amount=amount

func _on_health_change(amount: float) -> void:
	health_changed(amount)


#--------------------------------------------------
# stat card given stuff start
#--------------------------------------------------
# variable area
var all_damage_modifier: int = 0
var all_damage_modifier_default: int= 0

var aoe_damage_modifer: int = 0
var aoe_damage_modifer_default: int = 0

var ranged_damage_modifier :int = 0
var ranged_damage_modifier_default :int = 0

var luck: float = 0.0
var luck_default:float = 0.0

var movement_speed_modifier:float = 1.0
var movement_speed_modifier_default:float = 1.0

var dosh:int=0

#signal area
signal all_damage_modifer_change(amount: int)
signal aoe_damage_change(amount:int)
signal ranged_damage_change(amount:int)
signal luck_change(amount:float)
signal movement_speed_modifier_change(amount:int)
signal reset_all_signal
signal increas_dosh(amount:int)
signal decrease_dosh(amount:int)

#function area
func _on_reset_all_signal() -> void:
	all_damage_modifier=all_damage_modifier_default
	aoe_damage_modifer=aoe_damage_modifer_default
	ranged_damage_modifier=ranged_damage_modifier_default
	movement_speed_modifier = movement_speed_modifier_default
	luck=luck_default

func _on_all_damage_modifer_change(amount: int) -> void:
	all_damage_modifier += amount

func _on_aoe_damage_change(amount: int) -> void:
	aoe_damage_modifer += amount

func _on_ranged_damage_change(amount: int) -> void:
	ranged_damage_modifier += amount

func _on_luck_change(amount: float) -> void:
	luck+= amount

func _on_movement_speed_modifier_change(amount: int) -> void:
	movement_speed_modifier+=amount # Replace with function body.
