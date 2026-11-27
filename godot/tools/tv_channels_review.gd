extends SceneTree
const State=preload("res://scripts/campaign/state.gd")
const TV=preload("res://scripts/campaign/opening_tv.gd")
var app:Control
var checks:=0
var failures:=0
const OUT:="res://../art/items/tv-canais-v1/"
func check(ok:bool,message:String)->void:
 checks+=1
 if not ok:failures+=1;printerr("FAIL ",message)
func _initialize()->void:run.call_deferred()
func shot(name:String)->void:
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OUT+name+".png")
func run()->void:
 root.size=Vector2i(1280,720)
 app=load("res://scripts/campaign/front_end.gd").new()
 var folder:=ProjectSettings.globalize_path("res://../.local/qa/tv-channels-"+State.new_id())
 app.session._store=load("res://scripts/campaign/save_store.gd").new(folder)
 app.preferences.storage_path=folder+"/preferences.cfg"
 root.add_child(app)
 check(app.session.start("slot-1").status=="ok","isolated slot")
 app.opening_tv_mode="sprite_review"
 app._show_opening()
 for i in 20:await process_frame
 var room:Node2D=app.room
 var tv:Node2D=room.opening_tv
 tv.set_process(false)
 check(room.data.get("kaelHouseV2",false) and room.data.upperFloor,"opening now uses the real painted bedroom")
 check(is_instance_valid(tv.screen) and tv.screen.get_parent().name=="Painted_tv","programming attaches to the actual TV bezel")
 check(not app.opening_panel.visible,"opening has no dialogue covering the television")
 check(app.stage.scale.x>2.0,"opening camera frames Kael and television closely")
 check(not room.can_walk,"watching sequence locks exploration")
 for item in [[.5,"jornal",0,3],[3.3,"anime",4,9],[7.0,"campeonato",10,15],[2.5,"troca",16,19]]:
  tv.clock=item[0];tv._update_channel()
  check(tv.channel==item[1] and tv.screen.frame>=item[2] and tv.screen.frame<=item[3],"channel and atlas agree: "+item[1])
  await shot("ingame-"+item[1])
 tv.clock=.5
 tv.set_cinematic_paused(true)
 var before:float=tv.clock
 tv._process(2.0);tv.request_handoff()
 check(tv.clock==before and not tv.finish_requested,"pause freezes channels and blocks skip")
 tv.set_cinematic_paused(false)
 tv.reduced_motion=true;tv.clock=2.5;tv._update_channel()
 check(tv.screen.frame==19,"reduced motion replaces zap with a calm dark frame")
 tv.reduced_motion=false
 tv.clock=0.0;tv.finish_requested=false
 var recording:="--record" in OS.get_cmdline_user_args()
 var frames_folder:=folder.path_join("frames")
 if recording:DirAccess.make_dir_recursive_absolute(frames_folder)
 for i in 174:
  if app.session.snapshot().checkpoint.get("kind")=="opening" and app.session.snapshot().checkpoint.get("step")==2:break
  tv._process(1.0/12.0)
  if recording:
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(frames_folder.path_join("frame-%04d.png"%i))
  await create_timer(1.0/12.0).timeout
 for i in 30:await process_frame
 check(app.session.snapshot().checkpoint.get("step")==2,"automatic championship ending hands off to the prologue")
 check(app.room==room,"room and character survive handoff")
 check(tv.playback_mode=="ambient" and not tv.controls.visible and tv.screen.powered,"TV remains ambient after cinematic controls close")
 check(app.stage.scale.x<=1.0,"camera returns to native bedroom framing")
 check(app.session.snapshot().player.partners.is_empty(),"watching does not grant creatures or rewards")
 var saved:Dictionary=app.session.snapshot()
 tv.request_handoff()
 check(app.session.snapshot()==saved,"late skip cannot advance a second time")
 await shot("ingame-volta-quarto")
 if recording:
  var file:=FileAccess.open(ProjectSettings.globalize_path("res://../.local/qa/tv-channels-last.txt"),FileAccess.WRITE)
  file.store_string(frames_folder);file.close()
 print("TV CHANNELS: ",checks," checks; ",failures," failures")
 app.session.close_session()
 quit(1 if failures else 0)
