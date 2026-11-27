extends SceneTree
const View=preload("res://scripts/overworld/view.gd")
const Story=preload("res://scripts/campaign/mormaco_story.gd")
const Row=preload("res://scripts/campaign/marisol_row_trip.gd")
const OUT="res://../art/overworld/pantano-mormaco-v2/integracao/"
func _initialize():run.call_deferred()

func traverse(view, destination: Vector2) -> bool:
 if view.player.distance_to(destination)<.05:return true
 if not view.walk_to(destination):return false
 for tick in 3600:
  view._physics_process(1.0/60.0)
  if not view.model.point_walkable(view.player) or not view.model.point_walkable(view.follower):return false
  if view.player.distance_to(destination)<.05:
   for settle_tick in 120:view._physics_process(1.0/60.0)
   return view.follower.distance_to(view.player)<1.5 and view.model.point_walkable(view.follower)
  if view.path.is_empty():return false
 return false

func mark_terrain(view)->void:
 for item:Node2D in view.actors.get_children():
  if item.has_meta("lake_sort_bank"):
   for part in item.get_children():
    if part is Polygon2D:
     part.material=null
     part.texture=null
    elif part is Sprite2D:
     part.hide()
  if not item.has_meta("lake_sort_tree"):continue
  for part in item.get_children():part.hide()
  var pin:=Polygon2D.new()
  pin.z_index=5
  pin.position.y=-float(item.get_meta("lake_sort_tree"))
  pin.polygon=PackedVector2Array([Vector2(0,-5),Vector2(7,0),Vector2(0,5),Vector2(-7,0)])
  pin.color=Color("#fff196")
  item.add_child(pin)

func run():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
 root.size=Vector2i(1280,720)
 RenderingServer.set_default_clear_color(Color("152c2b"))
 var evidence=[]
 var failures: Array[String]=[]
 for a in ["a","b","c"]:
  var view=View.new();view.area_id="kronasta-pantano-"+a;view.art_preview=true;root.add_child(view)
  if view.camera==null:push_error("Cena não montou: "+a);quit(1);return
  view.set_physics_process(false);view.interface.visible=false;view.camera.position_smoothing_enabled=false
  var spawn:Vector2=view.player
  var goals: Array[Vector2]=[]
  for event in view.model.data.events:
   if event.type!="entrada":goals.append(Vector2(event.u+.5,event.v+.5))
  if a=="a":
   goals.append(Story.SIGNAL)
   goals.append(Vector2(9.5,36.5))
   goals.append(Vector2(15.5,32.5))
   for link_entry in Row.data().links:
    if not Row.valid_link(link_entry):failures.append("Embarque inválido: "+str(link_entry.id))
    var bank:=Row.point(link_entry.from)
    if not goals.has(bank):goals.append(bank)
  if a=="c":
   if not view.actors.has_node("PlataformaMormaco"):failures.append("Plataforma da emboscada ausente")
   for bed in view.model.data.blockout.treeBeds:
    var at:=Vector2(bed[0]+.5,bed[1]+.5)
    if view.model.point_walkable(at) or view.model.cell_at(Vector2i(at)).material!="bosque":
     failures.append("Apoio de árvore sobre passagem: %s" % at)
   goals.append(Story.AT)
   if not goals.has(Story.REST):goals.append(Story.REST)
  var passed=0
  for goal in goals:
   if traverse(view,goal) and traverse(view,spawn):passed+=1
   else:
    failures.append("%s: falha de ida ou volta em %s" % [a,goal])
    view.player=spawn;view.follower=spawn;view.path.clear();view.follower_trail.clear()
  if a=="c":
   var west:=Vector2(16.5,7.5)
   var east:=Vector2(37.5,7.5)
   var back_path:PackedVector2Array=view.model.path_to(west,east)
   var along_rim:=not back_path.is_empty() and Array(back_path).all(func(p:Vector2):return p.y<13.0)
   if not along_rim or not (traverse(view,west) and traverse(view,east) and traverse(view,west) and traverse(view,spawn)):
    failures.append("Trilha traseira da escarpa falhou em um sentido")
   else:passed+=1
  var frames=[{"name":"geral","at":Vector2(24,19),"zoom":.36,"actor":Vector2(24.5,31.5) if a!="c" else Vector2(24.5,28.5)},
   {"name":"chegada","at":Vector2(23,31),"zoom":1.0,"actor":Vector2(24.5,31.5) if a!="c" else Vector2(24.5,28.5)},
   {"name":"travessia","at":Vector2(34,22) if a!="c" else Vector2(24,25),"zoom":1.0,"actor":Vector2(34.5,23.5) if a!="c" else Vector2(24.5,28.5)},
   {"name":"terracos","at":Vector2(12,9),"zoom":.8,"actor":Vector2(11.5,15.5) if a!="c" else Vector2(7.5,16.5)},
   {"name":"junta","at":Vector2(34,18) if a!="c" else Vector2(24,26),"zoom":2.0,"actor":Vector2(24.5,31.5),"hide":true}]
  if a=="a":
   frames.append({"name":"posto","at":Vector2(13,32),"zoom":1.0,"actor":Vector2(15.5,35.5)})
   frames.append({"name":"bancada-2x","at":Vector2(16.8,32.4),"zoom":2.0,"actor":Vector2(15.7,32.6)})
  if a=="c":
   frames.append({"name":"lago","at":Vector2(24.8,20.5),"zoom":.78,"actor":Story.AT})
   frames.append({"name":"margem-2x","at":Vector2(31.5,22.0),"zoom":2.0,"actor":spawn,"hide":true})
   frames.append({"name":"plataforma-2x","at":Vector2(31.9,9.5),"zoom":2.0,"actor":Story.AT,"hide":true})
   frames.append({"name":"escarpa-oeste-2x","at":Vector2(20.15,8.65),"zoom":2.0,"actor":Story.AT,"hide":true})
   frames.append({"name":"escarpa-leste-2x","at":Vector2(26.25,8.5),"zoom":2.0,"actor":Story.AT,"hide":true})
   frames.append({"name":"apoios-escarpa","at":Vector2(25.0,10.35),"zoom":1.1,"actor":Story.AT,"hide":true,"supports":true})
  if a=="b":
   frames.append({"name":"escada-2x","at":Vector2(39.4,13.25),"zoom":2.0,"actor":spawn,"hide":true})
   frames.append({"name":"cabeceira-sul-2x","at":Vector2(34.7,26.6),"zoom":2.0,"actor":spawn,"hide":true})
  var rendered=0
  for shot in frames if DisplayServer.get_name()!="headless" else []:
   view.player=shot.actor;view.follower=shot.actor+Vector2(1.5,.7);view._refresh_positions()
   view.player_root.visible=not shot.get("hide",false);view.follower_root.visible=not shot.get("hide",false)
   view.camera.zoom=Vector2.ONE*float(shot.zoom);view.camera.position=view.model.project(shot.at,false)-Vector2(0,55)
   if shot.get("supports",false):mark_terrain(view)
   for i in 5:await process_frame
   await RenderingServer.frame_post_draw
   if root.get_texture().get_image().save_png(OUT+a+"-"+shot.name+".png")==OK:rendered+=1
   else:failures.append("Falha ao salvar captura: %s %s" % [a,shot.name])
  evidence.append({"area":a,"nodes":view.actors.get_child_count(),"shots":rendered,"roundTrips":passed,"targets":goals.size()+(1 if a=="c" else 0),"kit":"pantano-v2"})
  view.free();await process_frame
 var report={"areas":evidence,"failures":failures}
 var file=FileAccess.open(OUT+"capturas.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  "))
 print(JSON.stringify(report));quit(0 if failures.is_empty() else 1)
