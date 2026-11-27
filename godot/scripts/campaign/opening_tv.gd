extends Node2D
## Sprite-based television: native bedroom, channel changes and final championship.
const Hud=preload("res://scripts/campaign/hud.gd")
const Surface=preload("res://scripts/campaign/tv_screen_surface.gd")
const ATLAS_PATH:="res://assets/campaign/tv-canais-v1/canais.json"
const LENGTH:=14.0
const MOVIE_PATH:="res://assets/campaign/cinematics/pipa-tv-abertura-v4.ogv"
signal handoff_requested
signal channel_changed(channel:String)
var content:Dictionary
var clock:=0.0
var cinematic_handoff:=true
var finish_requested:=false
var cinematic_paused:=false
var reduced_motion:=false
var stopped:=false
var playback_mode:="cinematic"
var movie:VideoStreamPlayer
var cinema:CanvasLayer
var screen:Node2D
var controls:CanvasLayer
var skip_button:Button
var error_label:Label
var channel:=""
var atlas:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ATLAS_PATH))
var ranges:Dictionary={}
var frames:Array=[]
func _ready()->void:
 for entry:Dictionary in atlas.frames:frames.append(entry)
 for tag:Dictionary in atlas.meta.frameTags:ranges[tag.name]=[int(tag.from),int(tag.to)]
 var room:=get_parent()
 var television:=room.find_child("Painted_tv",true,false)
 if television==null:
  push_error("Opening TV requires the painted bedroom television")
  return
 screen=Surface.new();screen.name="BroadcastSurface";television.add_child(screen)
 controls=CanvasLayer.new();controls.layer=101;add_child(controls)
 skip_button=Button.new();skip_button.text="Pular abertura"
 Hud.navigation_button(skip_button,true,"back")
 controls.add_child(skip_button);skip_button.pressed.connect(request_handoff)
 error_label=Label.new();error_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 error_label.add_theme_font_size_override("font_size",18)
 error_label.add_theme_color_override("font_color",Hud.PAPER)
 error_label.add_theme_color_override("font_outline_color",Hud.INK)
 error_label.add_theme_constant_override("outline_size",4)
 controls.add_child(error_label)
 get_viewport().size_changed.connect(_layout)
 _layout();Hud.focus_later(skip_button)
 _update_channel()
 if playback_mode=="cinematic":_start_movie()
func _layout()->void:
 var extent:=get_viewport_rect().size
 skip_button.size=Vector2(minf(240,extent.x-48),48)
 skip_button.position=extent-skip_button.size-Vector2(24,24)
 error_label.position=Vector2(24,extent.y-78)
 error_label.size=Vector2(maxf(80,extent.x-330),54)
func _start_movie()->void:
 cinema=CanvasLayer.new();cinema.layer=100;add_child(cinema)
 var background:=ColorRect.new();background.color=Color.BLACK
 background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 background.mouse_filter=Control.MOUSE_FILTER_IGNORE;cinema.add_child(background)
 movie=VideoStreamPlayer.new();movie.expand=true
 movie.stream=load(MOVIE_PATH);movie.volume_db=-9
 movie.mouse_filter=Control.MOUSE_FILTER_IGNORE;cinema.add_child(movie)
 movie.finished.connect(request_handoff)
 get_viewport().size_changed.connect(_layout_movie)
 _layout_movie();movie.play()
func _layout_movie()->void:
 if not is_instance_valid(movie):return
 var extent:=get_viewport_rect().size
 var width:=minf(extent.x,extent.y*16.0/9.0)
 movie.size=Vector2(width,width*9.0/16.0)
 movie.position=(extent-movie.size)*.5
func finish_cinematic()->void:
 # Enter the game directly. The room TV remains an ambient broadcast,
 # never a second mandatory channel-surfing cinematic.
 if is_instance_valid(movie):movie.stop()
 if is_instance_valid(cinema):cinema.hide()
 if is_instance_valid(controls):controls.hide()
 playback_mode="ambient";cinematic_handoff=false;clock=5.3
 if is_instance_valid(screen):screen.powered=true
 _update_channel()

static func program_at(time:float)->Dictionary:
 if time<2.4:return {"name":"jornal","time":time}
 if time<2.65:return {"name":"troca","time":time-2.4}
 if time<5.05:return {"name":"anime","time":time-2.65}
 if time<5.3:return {"name":"troca","time":time-5.05}
 return {"name":"campeonato","time":time-5.3}
func frame_at(name:String,time:float)->int:
 var limits:Array=ranges[name]
 var total:=0.0
 for i in range(limits[0],limits[1]+1):total+=float(frames[i].duration)/1000.0
 var remaining:=fmod(maxf(0,time),total)
 for i in range(limits[0],limits[1]+1):
  remaining-=float(frames[i].duration)/1000.0
  if remaining<0:return i
 return limits[1]
func _update_channel()->void:
 var program:Dictionary={"name":"campeonato","time":maxf(0,clock-5.3)} if playback_mode=="ambient" else program_at(clock)
 if channel!=program.name:
  channel=program.name;channel_changed.emit(channel)
  if channel=="troca" and is_instance_valid(get_parent().avatar):get_parent().avatar.item_pose(.25,get_parent().avatar.facing)
 if is_instance_valid(screen):
  screen.frame=19 if reduced_motion and channel=="troca" else frame_at(channel,program.time)
  screen.queue_redraw()
func _process(delta:float)->void:
 if cinematic_paused or stopped:return
 if playback_mode=="cinematic" or (finish_requested and playback_mode!="ambient"):return
 clock+=maxf(0,delta)
 _update_channel()
 if playback_mode=="sprite_review" and clock>=LENGTH:request_handoff()
func request_handoff()->void:
 if not cinematic_handoff or finish_requested or cinematic_paused or stopped:return
 finish_requested=true
 if is_instance_valid(movie):movie.paused=true
 if is_instance_valid(skip_button):skip_button.disabled=true
 handoff_requested.emit()
func handoff_failed(message:String)->void:
 finish_requested=false
 error_label.text=message;skip_button.text="Tentar continuar";skip_button.disabled=false
 Hud.focus_later(skip_button)
func set_cinematic_paused(value:bool)->void:
 cinematic_paused=value
 if is_instance_valid(movie):movie.paused=value or finish_requested
 if is_instance_valid(cinema):cinema.visible=not value and playback_mode=="cinematic" and not stopped
 if is_instance_valid(controls):controls.visible=not value and not stopped and playback_mode!="ambient"
 if is_instance_valid(skip_button):
  skip_button.disabled=value or finish_requested
  if not skip_button.disabled and not stopped:Hud.focus_later(skip_button)
func stop_broadcast()->void:
 stopped=true
 if is_instance_valid(movie):movie.stop()
 if is_instance_valid(cinema):cinema.hide()
 if is_instance_valid(controls):controls.hide()
 if is_instance_valid(screen):screen.powered=false;screen.queue_redraw()
 if is_instance_valid(get_parent().avatar):get_parent().avatar.stop_item()
