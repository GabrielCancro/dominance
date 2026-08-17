extends Control

var days = 0

func _ready():
	Effects.simple_hover_fx($btn_continue)
	Effects.simple_hover_fx($btn_quit)
	Effects.simple_hover_fx($btn_fullscreen)
	$btn_continue.connect("button_down",self,"on_back")
	$btn_quit.connect("button_down",self,"on_quit")
	$btn_fullscreen.connect("button_down",self,"on_fullscreen")
	$vol1/HSlider.connect("value_changed",self,"on_change_scroll",["sfx"])
	$vol1/HSlider.connect("drag_ended",self,"on_change_scroll_end",["sfx"])
	$vol1/HSlider.value = Saves.savedData.sfx_vol
	$vol2/HSlider.connect("value_changed",self,"on_change_scroll",["msc"])
	$vol2/HSlider.connect("drag_ended",self,"on_change_scroll_end",["msc"])
	$vol2/HSlider.value = Saves.savedData.msc_vol
	visible = false

func show_popup():
	Global.set_stop_mouse(false)
	$lb_title.text = Lang.get_string( "exit_battle_title" )
	$lb_desc.text = Lang.get_string( "exit_battle_text" )
	$btn_continue/Label.text = Lang.get_string( "exit_battle_continue" )
	$btn_quit/Label.text = Lang.get_string( "exit_battle_quit" )
	$btn_fullscreen/Label.text = Lang.get_string( "menu_fullscreen" )
	on_change_scroll($vol1/HSlider.value,"sfx")
	on_change_scroll($vol2/HSlider.value,"msc")
	Effects.to_alpha(self,1)
	visible = true

func on_back():
	Sounds.play_sound("button1")
	visible = false

func on_fullscreen():
	Sounds.play_sound("button1")
	OS.window_fullscreen = !OS.window_fullscreen
	Saves.savedData.fullscreen = OS.window_fullscreen
	Saves.save_store_data()

func on_quit():
	Sounds.play_sound("button1")
	if Global.demo: get_tree().change_scene("res://scenes/DemoMenu.tscn")
	else: get_tree().change_scene("res://scenes/SelectLevel.tscn")

func on_change_scroll(val,type):
	if type=="sfx": $vol1/HLabel.text = Lang.get_string("ui_sfx")+" "+str(val)+"%"
	elif type=="msc": $vol2/HLabel.text = Lang.get_string("ui_msc")+" "+str(val)+"%"

func on_change_scroll_end(val,type):
	if type=="sfx":
		Sounds.set_sfx_vol($vol1/HSlider.value)
		Sounds.play_sound("coin1")
		Saves.savedData.sfx_vol = $vol1/HSlider.value
	elif type=="msc":
		Sounds.set_music_vol($vol2/HSlider.value)
		Saves.savedData.msc_vol = $vol2/HSlider.value
	Saves.save_store_data()
