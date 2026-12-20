extends RefCounted

const BOSS_SCRIPT := preload("res://scripts/boss.gd")


class DummyTarget extends Node2D:
	var damage_taken := 0
	var hits := 0

	func take_damage(amount: int) -> void:
		damage_taken += amount
		hits += 1


func test_charge_dash_contact_deals_two_damage() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	var target := DummyTarget.new()
	boss.target = target
	boss.state = "charge_dash"
	boss._on_body_contact(target)
	var ok: bool = target.damage_taken == 2 and target.hits == 1
	boss.free()
	target.free()
	return ok


func test_charge_dash_second_contact_deals_no_damage() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	var target := DummyTarget.new()
	boss.target = target
	boss.state = "charge_dash"
	boss._on_body_contact(target)
	boss._on_body_contact(target)
	var ok: bool = target.damage_taken == 2 and target.hits == 1
	boss.free()
	target.free()
	return ok


func test_normal_contact_cooldown() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	var target := DummyTarget.new()
	boss.target = target
	boss.state = "rest"
	boss._state_timer = 10.0
	boss._on_body_contact(target)
	var after_first: int = target.damage_taken
	boss._on_body_contact(target)
	boss._update_state(0.79)
	boss._on_body_contact(target)
	var during_cooldown: int = target.damage_taken
	boss._update_state(0.02)
	boss._on_body_contact(target)
	var after_cooldown: int = target.damage_taken
	boss.free()
	target.free()
	return after_first == 1 and during_cooldown == 1 and after_cooldown == 2
