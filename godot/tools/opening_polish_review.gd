extends SceneTree
const State=preload("res://scripts/campaign/state.gd")
const House=preload("res://scripts/campaign/kael_house_interior.gd")
const Story=preload("res://scripts/campaign/opening_bedroom.gd")
const Letter=preload("res://scripts/campaign/heleana_letter.gd")
var app:Control
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:failures+=1;printerr("FAIL "+label)
func _initialize()->void:run.call_deferred()
func settled(step:int)->void:
 var end:=Time.get_ticks_msec()+15000
 while Time.get_ticks_msec()<end:
  if app.current_step==step and not app.opening_busy:return
  await process_frame
 check(false,"settled opening "+str(step))
func shot(name:String)->void:
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://../art/casa-kael-v2/interior/prologo/"+name+".png")
func glass(amount:float)->bool:
 for name in Story.GLASS_NIGHT:
  var layer=app.room.get_node_or_null("KaelHouseInteriorFloor/"+name+"/NightGlass")
  if layer==null or layer.visible!=(amount>0.0) or not is_equal_approx(layer.modulate.a,amount):return false
 return true
func run()->void:
 root.size=Vector2i(1280,720)
 app=load("res://scripts/campaign/front_end.gd").new()
 var folder:=ProjectSettings.globalize_path("res://../.local/qa/opening-polish-"+State.new_id())
 app.session._store=load("res://scripts/campaign/save_store.gd").new(folder)
 app.preferences.storage_path=folder+"/preferences.cfg"
 root.add_child(app)
 app.session.start("slot-1")
 app.opening.finish_broadcast(0);app._show_opening()
 await settled(2)
 check(glass(1.0),"window and balcony show night from the first bedroom dialogue")
 check(app.room.modulate==Color.WHITE,"bedroom lights are still on before Larixa command")
 await shot("16-janelas-noturnas-inicio")
 var p:Dictionary=app.session.snapshot().player;p.flags.ancientTailAttached=true
 app.session.checkpoint({"kind":"opening","step":10},p)
 app.opening.name_partner("Brisa")
 var closing:String=app.content.opening[11].lines[-1].text
 check(closing.begins_with("Por hoje já chega de correria."),"mother closes the night without answering the private thought")
 app.room.actor=Story.at(Story.BED_EXIT)
 check(app.opening.advance(11).status=="ok","chapter closes")
 app._show_opening();await settled(12)
 check(glass(0.0),"day art returns only in the morning")
 check(app.room.companion_follow and not app.room.mother_sprite.visible,"partner follows immediately with mother absent")
 check(app.room._companion_segment(app.room.companion_point,app.room.actor),"initial follower trail clears the bed")
 var before:Vector2=app.room.companion_point
 var start:Vector2=app.room.actor
 var target:Vector2=start+Vector2(210,0)
 check(app.room._companion_segment(start,target),"morning movement test stays on clear floor")
 app.room.can_walk=false
 await preload("res://scripts/campaign/opening_staging.gd").walk(app.room,"kael",[target],210)
 await create_timer(.4).timeout
 app.room.can_walk=true
 check(app.room.companion_point.distance_to(before)>100,"partner actually follows Kael, rather than just enabling a flag")
 check(app.room.companion_point.distance_to(app.room.actor)<100,"partner remains close after walking")
 check(app.room._safe(app.room.companion_point),"follower remains on walkable floor")
 await shot("17-brisa-seguindo-amanhecer")
 app.opening.advance(12);app._show_opening();await settled(13)
 app.opening_line=3;app._opening_line_show()
 app.opening_page_index=maxi(0,app.opening_pages.size()-1)
 app.next.pressed.emit()
 var banner:Control
 for i in 200:
  await process_frame
  for child in app.get_children():
   if child.has_meta("key_item_banner"):banner=child
  if is_instance_valid(banner):break
 check(is_instance_valid(banner),"actual letter handoff opens the key-item banner")
 if is_instance_valid(banner):
  check(app.session.snapshot().player.inventory.get(Letter.ID,0)==1,"item is saved before presentation")
  check(not app.room.can_walk and app.opening_busy,"banner locks movement and dialogue advancement")
  check(banner.item_texture.resource_path.ends_with("modulo-registro-almatico.png"),"banner uses the new letter icon")
  while is_instance_valid(banner) and banner.elapsed<.8:await process_frame
  await shot("19-modulo-banner-recebido")
 await settled(13)
 check(app.opening_line==4,"conversation resumes with Kael after receiving the letter")
 check(app.opening.receive_letter().status=="already_applied","handoff cannot duplicate the letter or banner")
 check(app.opening.advance(13).status=="ok","morning conversation finishes")
 check(app.session.snapshot().player.inventory.get(Letter.ID,0)==1,"finishing conversation keeps exactly one letter")
 app.session.close_session()
 print("OPENING POLISH: ",checks," checks; ",failures," failures")
 quit(1 if failures else 0)
