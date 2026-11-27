extends SceneTree
const State=preload("res://scripts/campaign/state.gd")
var app:Control
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:failures+=1;printerr("FAIL ",label)
func _initialize()->void:run.call_deferred()
func shot(name:String)->void:
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://../art/items/tv-canais-v1/"+name+".png")
func run()->void:
 root.size=Vector2i(1280,720)
 app=load("res://scripts/campaign/front_end.gd").new()
 var folder:=ProjectSettings.globalize_path("res://../.local/qa/tv-video-"+State.new_id())
 app.session._store=load("res://scripts/campaign/save_store.gd").new(folder)
 app.preferences.storage_path=folder+"/preferences.cfg"
 root.add_child(app);app.session.start("slot-1");app._show_opening()
 for i in 20:await process_frame
 var room:Node2D=app.room
 var tv:Node2D=room.opening_tv
 check(tv.playback_mode=="cinematic" and is_instance_valid(tv.movie),"new games begin with video")
 check(tv.movie.stream.resource_path.ends_with("pipa-tv-abertura-v4.ogv"),"opening loads the existing announcer-battle-bedroom film")
 check(tv.movie.is_playing() and tv.cinema.visible,"movie starts fullscreen")
 check(not app.room.can_walk and not app.opening_panel.visible,"game remains locked behind cinematic")
 tv.set_cinematic_paused(true)
 check(tv.movie.paused and not tv.controls.visible,"pause freezes video and hides cinematic input")
 tv.request_handoff()
 check(not tv.finish_requested and app.session.snapshot().checkpoint.step==0,"paused video cannot skip")
 tv.set_cinematic_paused(false)
 check(not tv.movie.paused and tv.cinema.visible,"resume restores the same video")
 await create_timer(.7).timeout
 await shot("video-locutor")
 var end:=Time.get_ticks_msec()+35000
 while Time.get_ticks_msec()<end and app.session.snapshot().checkpoint.get("step")==0:
  if tv.movie.get_stream_position()>20.8 and tv.movie.get_stream_position()<21.1:await shot("video-kael-quarto")
  await process_frame
 for i in 15:await process_frame
 check(app.session.snapshot().checkpoint.get("step")==2,"natural video end hands off directly to game")
 check(app.room==room,"same native room survives the movie")
 check(not tv.cinema.visible and not tv.controls.visible and tv.playback_mode=="ambient","movie and skip controls close without playing another intro")
 check(tv.channel=="campeonato" and tv.screen.powered,"sprite broadcast stays on the game TV")
 check(app.opening_panel.visible and not app.opening_busy,"Kael dialogue starts after the movie")
 var saved:Dictionary=app.session.snapshot()
 tv.request_handoff();check(app.session.snapshot()==saved,"movie cannot hand off twice")
 room.set_story_paused(true);room.set_story_paused(false)
 check(not tv.cinema.visible and not tv.controls.visible,"later pause does not reopen cinematic layers")
 await shot("video-para-jogo")
 app.session.close_session()
 print("TV VIDEO HANDOFF: ",checks," checks; ",failures," failures")
 quit(1 if failures else 0)
