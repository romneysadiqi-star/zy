extends Node2D

@export var scene_1:Node
@export var scene_2:Node
@export var scene_3:Node

@export var maxRandomItemNum: int
@export var minRandomItemNum: int

@export var siteItems:Dictionary

func add_new_card(cardName,cardDeck,caller=scene_1)->Node:
	print("开始创建新卡牌：" + str(cardName))
	var cardClass = CardInfos.infosDic[cardName]["base_cardClass"]
	print("添加的卡牌类型为：" + cardClass)
	var cardToAdd
	cardToAdd = preload("res://scenes/Card/Card.tscn").instantiate() as card
	cardToAdd.initCard(cardName)
	cardToAdd.global_position = caller.global_position
	cardToAdd.z_index=100
	cardDeck.add_card(cardToAdd)
	return cardToAdd


func get_some_card():
	var num_cards = randi() % (maxRandomItemNum - minRandomItemNum + 1) + minRandomItemNum
	var total_weight = get_total_weight(siteItems)
	var selected_cards = []
	
	for i in range(num_cards):
		var random_num = randi() % total_weight
		var cumulative_weight = 0
		for c in siteItems.keys():
			cumulative_weight += siteItems[c]
			if random_num < cumulative_weight:
				selected_cards.append(c)
				break

	var deck_nodes = get_tree().get_nodes_in_group("CardDropable")
	if deck_nodes.is_empty():
		push_error("未找到任何处于 'CardDropable' 分组的节点！")
		return

	for c in selected_cards:
		# 使用 .pick_random() 安全随机选取一个卡堆节点
		var randomDeck = deck_nodes.pick_random()
		await get_tree().create_timer(0.1).timeout
		add_new_card(c, randomDeck, $Button)

# 计算权重总和
func get_total_weight(card_dict):
	var total_weight = 0
	for weight in card_dict.values():
		total_weight += weight
	return total_weight
