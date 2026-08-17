extends Control

# Called when the node enters the scene tree for the first time.
func _ready():
	Effects.simple_hover_fx($VBox/btn_lang)
	Effects.simple_hover_fx($VBox/btn_fullscreen)
	Effects.simple_hover_fx($VBox/btn_cleardata)
	Effects.simple_hover_fx($VBox/btn_back)
	Effects.simple_hover_fx($VBox/vol1/HSlider)
	Effects.simple_hover_fx($VBox/vol2/HSlider)
	$VBox/btn_lang.connect("button_down",self,"on_click_button",["lang"])
	$VBox/btn_fullscreen.connect("button_down",self,"on_click_button",["fullscreen"])
	$VBox/btn_cleardata.connect("button_down",self,"on_click_button",["clear"])
	$VBox/btn_back.connect("button_down",self,"on_click_button",["back"])
	$VBox/vol1/HSlider.connect("value_changed",self,"on_change_scroll",["sfx"])
	$VBox/vol1/HSlider.connect("drag_ended",self,"on_change_scroll_end",["sfx"])
	$VBox/vol1/HSlider.value = Saves.savedData.sfx_vol
	$VBox/vol2/HSlider.connect("value_changed",self,"on_change_scroll",["msc"])
	$VBox/vol2/HSlider.connect("drag_ended",self,"on_change_scroll_end",["msc"])
	$VBox/vol2/HSlider.value = Saves.savedData.msc_vol
	localizate()
	if Global.mobile:
		$VBox/btn_fullscreen.visible = false
		$VBox/vol1.visible = false
		$VBox/vol2.visible = false

func localizate():
	#$VBox/btn1/Label.text = Lang.get_string("menu_start_game")
	$lbl_title.text = Lang.get_string("menu_options")
	$VBox/btn_lang/Label.text = Lang.get_string("menu_lang")
	$VBox/btn_fullscreen/Label.text = Lang.get_string("menu_fullscreen")
	$VBox/btn_cleardata/Label.text = Lang.get_string("title_clear_data")
	$VBox/btn_back/Label.text = Lang.get_string("back_to_main")
	on_change_scroll($VBox/vol1/HSlider.value,"sfx")
	on_change_scroll($VBox/vol2/HSlider.value,"msc")

func on_click_button(code):
	Sounds.play_sound("button1")
	if code=="start":
		get_tree().change_scene("res://scenes/Game.tscn")
	elif code=="lang":
		if Saves.savedData.language=="es": Saves.savedData.language = "en"
		elif Saves.savedData.language=="en": Saves.savedData.language = "es"
		Saves.save_store_data()
		localizate()
	elif code=="fullscreen":
		OS.window_fullscreen = !OS.window_fullscreen
		Saves.savedData.fullscreen = OS.window_fullscreen
		Saves.save_store_data()
	elif code=="back":
		get_tree().change_scene("res://scenes/Menu.tscn")
	elif code=="clear":
		get_tree().change_scene("res://scenes/ClearData.tscn")

func on_change_scroll(val,type):
	if type=="sfx": $VBox/vol1/HLabel.text = Lang.get_string("ui_sfx")+" "+str(val)+"%"
	elif type=="msc": $VBox/vol2/HLabel.text = Lang.get_string("ui_msc")+" "+str(val)+"%"

func on_change_scroll_end(val,type):
	if type=="sfx":
		Sounds.set_sfx_vol($VBox/vol1/HSlider.value)
		Sounds.play_sound("coin1")
		Saves.savedData.sfx_vol = $VBox/vol1/HSlider.value
	elif type=="msc":
		Sounds.set_music_vol($VBox/vol2/HSlider.value)
		Saves.savedData.msc_vol = $VBox/vol2/HSlider.value
	Saves.save_store_data()
