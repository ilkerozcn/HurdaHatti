extends "res://kod/cizim_ekran.gd"
# =====================================================================
#  HURDA HATTI — GİRDİ
#  Fare/klavye ve buton işleme.
# =====================================================================

# ================================================================ INPUT
func _input(event: InputEvent) -> void:
	if autotest:
		return
	if event is InputEventMouseButton:
		var p := get_global_mouse_position()
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				for i in range(hits.size() - 1, -1, -1):
					var h = hits[i]
					if h.r.has_point(p):
						if h.en:
							on_button(h.id)
						return
				if modal != "":
					return
				if state == "prep" and applying != null:
					var ar = robot_under(p)
					if ar != null:
						apply_item(ar)
					return
				if state == "prep":
					if reel == "pending" and press_left > 0:
						var rc := reel_cell_at(p)
						if rc.x >= 0 and sym_count(grid[rc.x][rc.y]) >= 2:
							press(grid[rc.x][rc.y])
							return
					var r = robot_under(p)
					if r != null:
						finish_absorbs()
						if not robots.has(r):
							return
						drag = r
						drag_from = p
						dragging = false
						return
					selected = null
				elif state == "battle":
					if aiming >= 0:
						if FIELD.has_point(p):
							use_ability(aiming, p)
						return
					var r2 = robot_under(p)
					selected = r2
			else:
				if drag != null:
					if dragging:
						drop(drag, p)
					else:
						selected = drag
						sfx("click")
					drag = null
					dragging = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and state == "battle" and aiming >= 0:
			aiming = -1
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and state == "prep" and modal == "":
			if applying != null:
				cancel_apply()
				return
			var r = robot_under(p)
			if r != null:
				if r.loc == "field":
					var sl := first_free_slot()
					if sl >= 0:
						to_bench(r, sl)
					else:
						show_banner("Raf dolu.", C_RED)
				else:
					var c := free_cell_for(r)
					if c.x >= 0:
						deploy(r, c)
	elif event is InputEventMouseMotion:
		if drag != null and not dragging and get_global_mouse_position().distance_to(drag_from) > 6.0:
			dragging = true
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				if aiming >= 0:
					aiming = -1
				elif applying != null:
					cancel_apply()
				elif modal == "settings":
					modal = settings_back
					settings_back = ""
				elif modal == "pause" or modal == "help" or modal == "market":
					modal = ""
				elif modal == "" and (state == "prep" or state == "battle" or state == "map"):
					modal = "pause"
				elif state == "shop" or state == "select" or state == "codex":
					state = "menu"
			KEY_SPACE:
				if state == "prep" and modal == "":
					if reel == "pending":
						collect()
					elif reel == "spinning":
						quick_stop()
					else:
						spin()
			KEY_E:
				if state == "prep" and modal == "":
					absorb_mode = not absorb_mode
					sfx("click")
			KEY_ENTER, KEY_KP_ENTER:
				if state == "prep" and modal == "":
					if node_is_battle(stop_kind):
						start_wave()
					else:
						leave_stop()
			KEY_1, KEY_2, KEY_3:
				if state == "prep" and modal == "":
					kick(event.keycode - KEY_1)
				elif state == "battle" and modal == "":
					ab_press(event.keycode - KEY_1)
			KEY_F:
				speed = speed % 3 + 1
			KEY_M:
				muted = not muted
				show_banner("Ses kapalı (M)" if muted else "Ses açık", C_DIM)
			KEY_F11:
				settings.full = not settings.full
				apply_settings()


func on_button(id: String) -> void:
	sfx("click")
	if id.begins_with("chip:"):
		take_chip(modal_data[int(id.substr(5))])
		return
	if id.begins_with("wag:"):
		take_wagon(modal_data[int(id.substr(4))])
		return
	if id.begins_with("ab:"):
		ab_press(int(id.substr(3)))
		return
	if id.begins_with("node:"):
		enter_node(int(id.substr(5)))
		return
	if id.begins_with("mine:"):
		mine_take(int(id.substr(5)))
		return
	if id.begins_with("rest:"):
		rest_take(int(id.substr(5)))
		return
	if id.begins_with("modrep:"):
		mod_choose(int(id.substr(7)))
		return
	if id.begins_with("branch:"):
		pick_branch(int(id.substr(7)))
		return
	if id.begins_with("kick:"):
		kick(int(id.substr(5)))
		return
	if id.begins_with("buy_item:"):
		buy_item(int(id.substr(9)))
		return
	if id.begins_with("ev:"):
		do_event(modal_data.opts[int(id.substr(3))][1])
		return
	if id.begins_with("ros:"):
		var ci := int(id.substr(4))
		if sel_roster.has(ci):
			sel_roster.erase(ci)
		elif sel_roster.size() < 6 and class_unlocked(ci):
			sel_roster.append(ci)
		sel_roster.sort()
		return
	if id.begins_with("sec:"):
		sector = int(id.substr(4))
		return
	if id.begins_with("buy:"):
		var mid := id.substr(4)
		for m in META:
			if m.id == mid:
				var lv := up(mid)
				if lv < m.max and int(save_data.cores) >= m.cost[lv]:
					save_data.cores = int(save_data.cores) - m.cost[lv]
					save_data.up[mid] = lv + 1
					write_save()
					sfx("level")
		return
	match id:
		"spin":
			if reel == "pending":
				collect()
			elif reel == "spinning":
				quick_stop()
			else:
				spin()
		"lever":
			spin()
		"market":
			modal = "market"
			shop_seen = true
			if tut_step == 5:
				tut_step = -1
				save_data.tut_done = true
				write_save()
		"reroll":
			reroll_shop()
		"absorb_mode":
			absorb_mode = not absorb_mode
		"lock":
			if selected != null:
				selected.lock = not selected.get("lock", false)
		"absorb_all":
			if selected != null:
				absorb_all(selected)
		"modconv":
			mod_choose(-1)
		"dng-":
			danger = maxi(0, danger - 1)
		"dng+":
			danger = mini(int(save_data.get("danger_max", 0)), danger + 1)
		"go":
			if sector_unlocked(sector) and sel_roster.size() == 6:
				save_data.roster = sel_roster.duplicate()
				write_save()
				new_run()
		"again":
			new_run()
		"settings":
			settings_back = "pause" if modal == "pause" else ""
			modal = "settings"
		"set_music":
			settings.music = (int(settings.music) + 1) % 3
			apply_settings()
		"set_sfx":
			settings.sfx = (int(settings.sfx) + 1) % 3
			apply_settings()
		"set_shake":
			settings.shake = not settings.shake
			apply_settings()
		"set_full":
			settings.full = not settings.full
			apply_settings()
		"tut_off":
			tut_step = -1
			save_data.tut_done = true
			write_save()
		"start":
			if node_is_battle(stop_kind):
				start_wave()
			else:
				leave_stop()
		"speed":
			speed = speed % 3 + 1
		"mute":
			muted = not muted
		"pause":
			modal = "pause"
		"resume":
			modal = ""
		"abandon":
			modal = ""
			end_run(false)
		"new":
			state = "select"
			fade = 0.6
			if not sector_unlocked(sector):
				sector = 0
		"shop":
			state = "shop"
			modal = ""
			fade = 0.6
		"menu":
			state = "menu"
			modal = ""
			fade = 0.6
		"help":
			modal = "help"
		"codex":
			state = "codex"
			fade = 0.6
		"cdx0":
			codex_tab = 0
		"cdx1":
			codex_tab = 1
		"close":
			modal = settings_back if modal == "settings" else ""
			settings_back = ""
		"quit":
			get_tree().quit()
