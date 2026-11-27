extends SceneTree
## Capture the real campaign in an isolated slot, with readable dialogue and continuous movement.
const State=preload("res://scripts/campaign/state.gd")
const House=preload("res://scripts/campaign/kael_house_interior.gd")
const Stage=preload("res://scripts/campaign/opening_staging.gd")
const Story=preload("res://scripts/campaign/opening_bedroom.gd")
var app:Control
var recording:=false
var last_capture:=-1000
var captures:Array[Dictionary]=[]
var folder:String
var begun:int
func _initialize()->void:run.call_deferred()
func capture()->void:
 if not recording:return
 var now:=Time.get_ticks_msec()
 if now-last_capture<125:return
 last_capture=now
 var frame:=root.get_texture().get_image()
 if frame==null:return
 frame.resize(960,540,Image.INTERPOLATE_NEAREST)
 var filename:="frame-%05d.png"%captures.size()
 if frame.save_png(folder.path_join(filename))!=OK:
  printerr("Capture failed");quit(1);return
 captures.append({"file":filename,"time":now-begun})
func ready_step(step:int)->bool:
 var end:=Time.get_ticks_msec()+40000
 while Time.get_ticks_msec()<end:
  if app.current_step==step and not app.opening_busy:return true
  await process_frame
 printerr("Step did not settle: ",step);quit(1);return false
func read_step(step:int)->void:
 print("RECORD opening ",step)
 if not await ready_step(step):return
 while app.session.snapshot().checkpoint.get("step",-1)==step:
  if not await ready_step(step):return
  var copy:String=app.speech.text
  await create_timer(clampf(copy.length()/24.0,1.7,5.5)).timeout
  if not is_instance_valid(app.next):printerr("Missing next at ",step);quit(1);return
  app.next.pressed.emit()
  await process_frame
  while app.opening_busy:await process_frame
func clear_segment(room:Node2D,a:Vector2,b:Vector2)->bool:
 for i in 9:
  if not room._safe(a.lerp(b,float(i)/8.0)):return false
 return true
func go_to(cell:Vector2,id:String)->void:
 var room:Node2D=app.room
 var target:=House.point(cell)
 var graph:=AStar2D.new();var cells:Dictionary={}
 for rect in room.data.walkable:
  for y in range(int(rect[1]),int(rect[1]+rect[3])+1,32):
   for x in range(int(rect[0]),int(rect[0]+rect[2])+1,32):
    var point:=Vector2(roundf(x/32.0)*32,roundf(y/32.0)*32)
    if cells.has(point) or not room._safe(point):continue
    cells[point]=graph.get_available_point_id();graph.add_point(cells[point],point)
 for point:Vector2 in cells:
  for offset in [Vector2(32,0),Vector2(0,32),Vector2(32,32),Vector2(-32,32)]:
   if cells.has(point+offset) and clear_segment(room,point,point+offset):graph.connect_points(cells[point],cells[point+offset])
 var path:=graph.get_point_path(graph.get_closest_point(room.actor),graph.get_closest_point(target))
 if path.is_empty():printerr("No route ",id);quit(1);return
 room.can_walk=false
 var points:Array=[]
 for point:Vector2 in path:points.append(point)
 await Stage.walk(room,"kael",points,300)
 room.can_walk=true
 await process_frame
 if room.near!=id:printerr("Wrong hotspot ",room.near," instead of ",id);quit(1);return
 await create_timer(.4).timeout
 var event:=InputEventKey.new();event.physical_keycode=KEY_E;event.pressed=true
 room._unhandled_input(event)
func run()->void:
 root.size=Vector2i(1280,720)
 folder=ProjectSettings.globalize_path("res://../.local/qa/prologo-completo-"+State.new_id())
 DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://scripts/campaign/front_end.gd").new()
 app.session._store=load("res://scripts/campaign/save_store.gd").new(folder.path_join("save"))
 app.preferences.storage_path=folder.path_join("preferences.cfg")
 root.add_child(app)
 if app.session.start("slot-1").status!="ok":quit(1);return
 app.opening.finish_broadcast(0)
 app._show_opening()
 if not await ready_step(2):return
 begun=Time.get_ticks_msec();recording=true
 RenderingServer.frame_post_draw.connect(capture)
 await read_step(2)
 if not await ready_step(3):return
 await create_timer(.8).timeout
 await go_to(Story.DESK,"desk")
 for step in range(4,10):await read_step(step)
 if not await ready_step(10):return
 print("RECORD naming")
 await create_timer(2.2).timeout
 for letter in "Brisa":
  app.name_input.text+=letter
  app.name_input.text_changed.emit(app.name_input.text)
  await create_timer(.18).timeout
 await create_timer(1.2).timeout
 app.next.pressed.emit()
 await read_step(11)
 if not await ready_step(12):return
 print("RECORD morning")
 await create_timer(2.0).timeout
 await go_to(House.STAIR_END,"stairs")
 await read_step(13)
 if not await ready_step(14):return
 await create_timer(1.0).timeout
 app._show_bag()
 await process_frame
 app.page.get_child(0).select_item("modulo-registro-almatico")
 await create_timer(3.5).timeout
 app._show_saved()
 if not await ready_step(14):return
 await go_to(House.ENTRY,"exit")
 var end:=Time.get_ticks_msec()+30000
 while Time.get_ticks_msec()<end and (not is_instance_valid(app.park) or is_instance_valid(app.scene_loading)):await process_frame
 await create_timer(2.0).timeout
 recording=false
 var list:="ffconcat version 1.0\n"
 for i in captures.size():
  var duration:=float(captures[i+1].time-captures[i].time)/1000.0 if i+1<captures.size() else .125
  list+="file '%s'\nduration %.3f\n"%[captures[i].file,duration]
 var file:=FileAccess.open(folder.path_join("frames.ffconcat"),FileAccess.WRITE);file.store_string(list);file.close()
 file=FileAccess.open(ProjectSettings.globalize_path("res://../.local/qa/prologo-completo-ultima-gravacao.txt"),FileAccess.WRITE);file.store_string(folder);file.close()
 print("FULL PROLOGUE CAPTURE: ",folder," · ",captures.size()," frames · ",(Time.get_ticks_msec()-begun)/1000.0," seconds")
 app.session.close_session()
 quit(0)
