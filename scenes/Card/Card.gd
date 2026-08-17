extends Control
class_name card
#弹簧函数相关参数
var velocity = Vector2.ZERO
var stiffness = 500
var damping = 0.35

var preDeck


@export var cardClass:String
@export var cardName:String
@export var cardWeight:float
@export var maxStackNum:int
@export var cardInfo:Dictionary

var pickButton:Node

#设置状态机,卡牌状态： following(附着状态)，dargging(拖动状态)
enum cardState{following,dargging}
#卡牌当前状态
@export var currentCardState = cardState.following
@export var follow_target:Node

var whichDeckMouseIn

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match currentCardState:
		cardState.dargging:
			var target_position = get_global_mouse_position() - size/2
			global_position = global_position.lerp(target_position, 0.4)
			
			var mouse_position = get_global_mouse_position()
			var nodes = get_tree().get_nodes_in_group("CardDropable")
			for node in nodes:
				if node.get_global_rect().has_point(mouse_position) && node.visible==true:
					whichDeckMouseIn=node
			
		cardState.following:
			if follow_target != null:
				var target_position = follow_target.global_position
				var displacement = target_position - global_position
				var force = displacement * stiffness
				velocity += force * delta
				velocity *= (1.0 - damping)
				global_position += velocity * delta


func _on_button_button_down() -> void:
	currentCardState = cardState.dargging
	if follow_target != null:
		follow_target.queue_free()
	pass


func _on_button_button_up() -> void:
	if whichDeckMouseIn != null:
		whichDeckMouseIn.add_card(self)
	else:
		preDeck.add_card(self)
	currentCardState = cardState.following
	pass
	
func initCard(Nm)->void:
	cardInfo =  CardInfos.infosDic[Nm]
	cardWeight = float(cardInfo["base_cardWeight"])
	cardClass = cardInfo["base_cardClass"]
	cardName = cardInfo["base_cardName"]
	maxStackNum = int(cardInfo["base_maxStack"])
	currentCardState = cardState.following
	drawCard()

func drawCard()->void:
	pickButton = $Control/Button
	var imgPath = "res://assets/cardImg/" + str(cardName) + '.png'
	$Control/ColorRect/ItemImg.texture = load(imgPath)
	$Control/ColorRect/Name.text = cardInfo["base_displayName"]
