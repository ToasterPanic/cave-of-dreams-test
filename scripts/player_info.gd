extends Node

var hotbar = [
	GameItem.new({
		"id": "basic_sword",
		"cooldown": 0,
		"stickers": []
	}),
	GameItem.new({
		"id": "basic_handcannon",
		"cooldown": 0,
	}),
	GameItem.new({
		"id": "health_stim",
		"cooldown": 0,
	}),
]
var inventory = []
var currency = 0
