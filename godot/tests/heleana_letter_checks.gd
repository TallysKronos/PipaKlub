extends SceneTree
const Session=preload("res://scripts/campaign/session.gd")
const Store=preload("res://scripts/campaign/save_store.gd")
const State=preload("res://scripts/campaign/state.gd")
const Opening=preload("res://scripts/campaign/opening.gd")
const Letter=preload("res://scripts/campaign/heleana_letter.gd")
const Trust=preload("res://scripts/campaign/retalho_trust.gd")
const Rules=preload("res://scripts/campaign/district_rules.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:failures+=1;printerr("FAIL "+label)
func _initialize()->void:
 # Upgrade existing physical letters without resetting durable knowledge or delivery.
 for known:bool in [false,true]:
  var old:=State.fresh("slot-1")
  old.player.inventory["carta-heleana-assis"]=1
  old.player.flags.heleanaLetterRead=known
  old.player.flags.heleanaLetterReceived=true
  var migrated:=State.migrate_progression(old)
  check(migrated.player.inventory.get(Letter.ID,0)==1 and not migrated.player.inventory.has("carta-heleana-assis"),"old letter becomes exactly one module")
  check(migrated.player.flags.heleanaLetterRead==known,"migration preserves knowledge")
  check(old.player.inventory.has("carta-heleana-assis"),"migration does not mutate input")
  check(State.migrate_progression(migrated)==migrated,"module migration is idempotent")
 var delivered:=State.fresh("slot-1")
 delivered.player.inventory["carta-heleana-assis"]=1
 delivered.player.flags.heleanaLetterDelivered=true
 var migrated:=State.migrate_progression(delivered)
 check(not migrated.player.inventory.has(Letter.ID) and not migrated.player.inventory.has("carta-heleana-assis"),"delivered item is not recreated")
 var folder:=ProjectSettings.globalize_path("res://../.local/qa/heleana-letter-"+State.new_id())
 for read_secret:bool in [false,true]:
  var session:=Session.new()
  session._store=Store.new(folder+str(read_secret))
  check(session.start("slot-1").status=="ok","isolated save")
  var p:Dictionary=session.snapshot().player
  p.flags.ancientTailAttached=true
  check(session.checkpoint({"kind":"opening","step":10},p).status=="ok","seed naming")
  var opening:=Opening.new(session)
  check(opening.name_partner("Brisa").status=="ok","named partner")
  for step in [11,12,13]:check(opening.advance(step).status=="ok","advance chapter "+str(step))
  check(session.snapshot().player.flags.openingNightEnded,"chapter end persisted")
  check(session.snapshot().player.inventory.get(Letter.ID,0)==1,"single letter granted")
  check(opening.advance(13).status=="wrong_step","cannot replay letter grant")
  check(Letter.read_letter(session).status=="mother_stopped","blocked during home opening")
  for scene:String in ["kael-home","kael-bedroom"]:
   check(session.checkpoint({"kind":"world","scene":scene,"position":[900,900]},session.snapshot().player).status=="ok","enter house "+scene)
   check(Letter.read_letter(session).status=="mother_stopped","mother blocks secret "+scene)
   check(not session.snapshot().player.flags.get("heleanaLetterRead",false),"attempt does not count")
  check(session.checkpoint({"kind":"world","scene":"professor-home","position":[1152,960]},session.snapshot().player).status=="ok","outside house")
  if read_secret:
   check(Letter.read_letter(session).status=="ok","outside reading commits")
   check(Letter.read_letter(session).status=="already_applied","rereading idempotent")
  check(Letter.deliver(session).status=="ok","professor receives letter")
  check(Letter.deliver(session).status=="already_applied","delivery idempotent")
  check(session.snapshot().player.inventory.get(Letter.ID,0)==0,"delivery removes letter")
  check(Letter.read_letter(session).status=="missing_item","cannot read after delivery")
  session.close_session()
  check(session.resume_slot("slot-1").status=="ok","reload save")
  check(session.snapshot().player.flags.get("heleanaLetterRead",false)==read_secret,"knowledge survives delivery and reload")
  p=session.snapshot().player
  var district:=Rules.fresh("industrial");district.completed=true;district.rewardClaimed=true;Rules.store(p,"industrial",district)
  for f in ["pipaDragaoDesatadaVencida","assisReconheceuNoRetalho"]:p.flags[f]=true
  for i in 7:p.flags[Trust.FLAGS[i]]=true
  check(session.checkpoint(Trust.CP.make(Trust.C,Trust.RESCUE,Trust.CP.SPACE),p).status=="ok","future Retalho choice fixture")
  var trust:=Trust.new(session)
  check(Trust.can_recruit(p)==not read_secret,"eligibility follows actual knowledge")
  if read_secret:
   check(trust.claim(Trust.RESCUE).status=="knows_retalho_origin","domain rejects recruitment even if UI bypassed")
   check(not session.snapshot().player.flags.get("retalhoAceitoKael",false),"blocked claim changes nothing")
   check(trust.refuse(Trust.RESCUE).status=="ok","reader can send Retalho home")
  else:
   check(trust.claim(Trust.RESCUE).status=="ok","unread route can recruit")
  session.close_session();session.free()
 # Unread players also retain the original refusal route.
 var session:=Session.new();session._store=Store.new(folder+"refuse");session.start("slot-1")
 var p:Dictionary=session.snapshot().player
 p.flags.ancientTailAttached=true
 session.checkpoint({"kind":"opening","step":10},p)
 Opening.new(session).name_partner("Brisa")
 p=session.snapshot().player
 var district:=Rules.fresh("industrial");district.completed=true;district.rewardClaimed=true;Rules.store(p,"industrial",district)
 for f in ["pipaDragaoDesatadaVencida","assisReconheceuNoRetalho"]:p.flags[f]=true
 for i in 7:p.flags[Trust.FLAGS[i]]=true
 check(session.checkpoint(Trust.CP.make(Trust.C,Trust.RESCUE,Trust.CP.SPACE),p).status=="ok","unread refusal fixture")
 check(Trust.new(session).refuse(Trust.RESCUE).status=="ok","unread route can also refuse")
 session.close_session();session.free()
 print("HELEANA LETTER: ",checks," checks; ",failures," failures")
 quit(1 if failures else 0)
