extends SceneTree
const State=preload("res://scripts/campaign/state.gd")
const Letter=preload("res://scripts/campaign/heleana_letter.gd")
const Trust=preload("res://scripts/campaign/retalho_trust.gd")
const Rules=preload("res://scripts/campaign/district_rules.gd")
var app:Control
var checks:=0
var failures:=0
class ChoiceRoom extends Node2D:
 var actor:Vector2=Trust.RESCUE
 var can_walk:=false
 func set_story_paused(_value:bool)->void:pass
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:failures+=1;printerr("FAIL "+label)
func _initialize()->void:run.call_deferred()
func run()->void:
 root.size=Vector2i(1280,720)
 app=load("res://scripts/campaign/front_end.gd").new()
 app.session._store=load("res://scripts/campaign/save_store.gd").new(ProjectSettings.globalize_path("res://../.local/qa/letter-ui-"+State.new_id()))
 root.add_child(app)
 app.preferences.reduced_motion=true
 check(app.session.start("slot-1").status=="ok","isolated slot")
 var p:Dictionary=app.session.snapshot().player
 p.flags.ancientTailAttached=true
 app.session.checkpoint({"kind":"opening","step":10},p)
 app.opening.name_partner("Brisa")
 for step in [11,12,13]:app.opening.advance(step)
 app.journey.enter_world("professor-home",Vector2(1152,960))
 app._show_bag()
 await process_frame
 var bag=app.page.get_child(0)
 bag.select_item(Letter.ID)
 check(bag.use_button.text=="Examinar registros","letter action in actual bag")
 check(not app.session.snapshot().player.flags.get("heleanaLetterRead",false),"selecting alone does not learn secret")
 bag.use_button.pressed.emit()
 await process_frame
 check(app.session.snapshot().player.flags.get("heleanaLetterRead",false),"reading via bag records secret")
 var dialog:Control=get_nodes_in_group("manga_dialogue")[0]
 check(dialog.dialog_text==Letter.TEXT and dialog.pages.size()>1,"entire letter is paginated without truncation")
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://../art/casa-kael-v2/interior/prologo/20-examinar-modulo.png")
 check(Letter.deliver(app.session).status=="ok","professor can receive opened letter")
 for knows:bool in [true,false]:
  app._clear("test:retalho-choice")
  p=app.session.snapshot().player
  p.flags.heleanaLetterRead=knows
  var district:=Rules.fresh("industrial");district.completed=true;district.rewardClaimed=true;Rules.store(p,"industrial",district)
  for f in ["pipaDragaoDesatadaVencida","assisReconheceuNoRetalho"]:p.flags[f]=true
  for i in 7:p.flags[Trust.FLAGS[i]]=true
  check(app.session.checkpoint(Trust.CP.make(Trust.C,Trust.RESCUE,Trust.CP.SPACE),p).status=="ok","Retalho fixture")
  var room:=ChoiceRoom.new();app.add_child(room);app.room=room
  app._show_retalho_trust()
  await process_frame
  dialog=app.get_node_or_null("RetalhoTrustDialogue")
  check(is_instance_valid(dialog),"real future choice dialogue opens")
  if is_instance_valid(dialog):
   check(dialog.option_buttons.size()==(2 if knows else 3),"correct number of actual option buttons")
   check(dialog.option_buttons.any(func(button):return button.text=="Acolher Retalho")==not knows,"recruitment visible only on unread route")
 app.session.close_session()
 print("LETTER UI: ",checks," checks; ",failures," failures")
 quit(1 if failures else 0)
