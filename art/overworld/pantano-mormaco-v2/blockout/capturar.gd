extends SceneTree

const BASE="res://../art/overworld/pantano-mormaco-v2/blockout/"
const Model=preload("res://scripts/overworld/map_model.gd")

class Stage extends Node2D:
 var data: Dictionary
 var model: RefCounted
 var target=Vector2(24,20)
 var zoom=0.4
 var diagnostic=false
 var actors=true
 var focus_label=""
 var kael: Texture2D
 var rabbito: Texture2D
 var f=ThemeDB.fallback_font

 func tex(p:String)->Texture2D:
  return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(p)))

 func _ready():
  texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
  kael=tex("res://assets/kael-video/iso-v2/idle.png")
  rabbito=tex("res://assets/campaign/overworld-v2/rabbito/duas-vistas.png")

 func iso(p:Vector2,h:float)->Vector2:
  return Vector2((p.x-p.y)*32,(p.x+p.y)*16-h)

 func screen(p:Vector2,h:float)->Vector2:
  return Vector2(640,390)+(iso(p,h)-iso(target,0))*zoom

 func polygon(ps:Array,color:Color):
  var pts=PackedVector2Array()
  for p in ps:pts.append(screen(p[0],p[1]))
  draw_colored_polygon(pts,color)

 func height(p:Vector2)->float:
  var c:Dictionary=model.cell_at(Vector2i(floori(p.x),floori(p.y)))
  if c.is_empty():return 0
  if c.material=="agua":return float(data.blockout.waterElevation)
  return model.height_at(p)*64

 func box(p:Vector2,size:Vector2,h:float):
  var a=p;var b=p+Vector2(size.x,0);var c=p+size;var d=p+Vector2(0,size.y)
  polygon([[b,0],[c,0],[c,h],[b,h]],Color("777f85"))
  polygon([[c,0],[d,0],[d,h],[c,h]],Color("626c76"))
  polygon([[a,h],[b,h],[c,h],[d,h]],Color("c4c8c9"))
  var pts=PackedVector2Array([screen(a,h),screen(b,h),screen(c,h),screen(d,h),screen(a,h)])
  draw_polyline(pts,Color("444e58"),maxf(.6,zoom))

 func character(p:Vector2,t:Texture2D,rect:Rect2,pivot:Vector2):
  var at=screen(p,model.height_at(p)*64)
  draw_texture_rect_region(t,Rect2(at-pivot*zoom,rect.size*zoom),rect)

 func text(p:Vector2,s:String,size:int=18,color:Color=Color("e8edf0")):
  draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

 func _draw():
  draw_rect(Rect2(0,0,1280,800),Color("18232e"))
  for diagonal in range(87):
   for v in range(40):
    var u=diagonal-v
    if u<0 or u>=48:continue
    var c:Dictionary=model.cell_at(Vector2i(u,v))
    var a=Vector2(u,v);var b=a+Vector2(1,0);var cc=a+Vector2.ONE;var d=a+Vector2(0,1)
    var hs=[]
    for p in [a,b,cc,d]:
     hs.append(float(data.blockout.waterElevation) if c.material=="agua" else model.surface_height(c,p-a)*64)
    var col=Color("a5aaad")
    if c.level==1:col=Color("c0c4c5")
    if c.material=="bosque":col=Color("5a656b")
    if c.level==2:col=Color("79858b")
    if c.level==3:col=Color("9aa5a9")
    if c.material=="terra":col=Color("c4c6c3")
    if c.material=="ponte":col=Color("d6dce0")
    if c.material=="agua":col=Color("3d505e")
    if c.get("ramp")!=null:col=Color("d1d5d5")
    if diagnostic:
     if c.material=="agua":col=Color("285d80")
     elif c.get("ramp")!=null:col=Color("d18a52")
     elif c.material=="terra":col=Color("d1bc89")
     elif c.level==1:col=Color("7b957a")
     elif c.level==2:col=Color("608c8e")
     elif c.level==3:col=Color("9496b0")
    # Exposed walls match their actual neighbours, including ramp endpoints.
    for edge in [[b,cc,1,2,Vector2i(1,0)],[cc,d,2,3,Vector2i(0,1)]]:
     var nb:Dictionary=model.cell_at(Vector2i(u,v)+edge[4])
     var lo=[]
     for p in [edge[0],edge[1]]:
      lo.append(-40.0 if nb.is_empty() else float(data.blockout.waterElevation) if nb.material=="agua" else model.surface_height(nb,p-Vector2(Vector2i(u,v)+edge[4]))*64)
     var h0:float=hs[edge[2]];var h1:float=hs[edge[3]]
     if h0>lo[0]+.01 or h1>lo[1]+.01:
      polygon([[edge[0],h0],[edge[1],h1],[edge[1],minf(h1,lo[1])],[edge[0],minf(h0,lo[0])]],col.darkened(.32 if edge[4].x==1 else .46))
    polygon([[a,hs[0]],[b,hs[1]],[cc,hs[2]],[d,hs[3]]],col)
    if zoom>=.8:
     var top=PackedVector2Array([screen(a,hs[0]),screen(b,hs[1]),screen(cc,hs[2]),screen(d,hs[3]),screen(a,hs[0])])
     draw_polyline(top,Color(0,0,0,.10),.7)
    if c.material=="ponte":
     for side in [33,36]:
      var start=screen(Vector2(side,v),35);var end=screen(Vector2(side,v+1),35)
      draw_line(start,end,Color("626f7a"),maxf(1,zoom*3))
      if v in [18,22,26]:draw_line(start,screen(Vector2(side,v),0),Color("4b5762"),maxf(1,zoom*3))
    if data.blockout.area=="a" and u==13 and v==33:
     box(Vector2(8,29),Vector2(6,5),130)
     polygon([[Vector2(9,29.5),133],[Vector2(12,29.5),133],[Vector2(12,31),155],[Vector2(9,31),155]],Color("7d8790"))
     polygon([[Vector2(12,34),0],[Vector2(13,34),0],[Vector2(13,34),83],[Vector2(12,34),83]],Color("48545f"))
    if data.blockout.area=="a" and u==17 and v in [18,25]:
     var dock=PackedVector2Array([screen(Vector2(15,v),1),screen(Vector2(18,v),1),screen(Vector2(18,v+1),1),screen(Vector2(15,v+1),1),screen(Vector2(15,v),1)])
     draw_polyline(dock,Color("e7e9eb"),maxf(1,zoom*2))
    if actors:
     var pos=Vector2(24.5,31.5) if data.blockout.area!="c" else Vector2(24.5,28.5)
     if Vector2i(pos)==Vector2i(u,v):character(pos,kael,Rect2(0,96,64,96),Vector2(32,94))
     var follow=pos+Vector2(1.5,.8)
     if Vector2i(follow)==Vector2i(u,v):character(follow,rabbito,Rect2(0,0,112,112),Vector2(56,100))
    for e in data.events:
     if e.type=="item" and e.u==u and e.v==v:
      draw_circle(screen(Vector2(u+.5,v+.5),hs[0]+6),maxf(2,zoom*4),Color("eee0ad"))
  if data.blockout.area=="c":
   # Explicit grey silhouette envelope, not replacement art or a new design.
   var at=screen(Vector2(24,17),float(data.blockout.waterElevation))
   ellipse_shape(at-Vector2(0,38)*zoom,Vector2(112,64)*zoom,Color("aab2b8"))
   for dx in [-42,42]:
    draw_rect(Rect2(at+Vector2(dx-13,-118)*zoom,Vector2(26,62)*zoom),Color("8998a3"))
   text(at+Vector2(-52,-80)*zoom,"MORMAÇO / VOLUME",maxi(12,int(18*zoom)))
  draw_rect(Rect2(0,0,1280,73),Color("101d29"))
  text(Vector2(28,31),"MORMAÇO V2  /  "+str(data.blockout.area).to_upper()+"  /  BLOCKOUT",24)
  text(Vector2(28,58),focus_label+"   •   iso 64×32   •   zoom "+str(zoom)+"   •   sem arte final",17,Color("a8c6cd"))
  draw_rect(Rect2(0,749,1280,51),Color("101d29"))
  text(Vector2(28,780),"Kael e Rabbito: sprites de referência. Cinza: volumes. Pontos claros: itens existentes. Cotas e acessos: auditoria.json.",16)

 func ellipse_shape(p:Vector2,r:Vector2,c:Color):
  var points=PackedVector2Array()
  for i in range(32):points.append(p+Vector2(cos(i*TAU/32),sin(i*TAU/32))*r)
  draw_colored_polygon(points,c)

var vp:SubViewport
func _initialize():run.call_deferred()

func run():
 vp=SubViewport.new();vp.size=Vector2i(1280,800);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
 var summaries=[]
 for area in ["a","b","c"]:
  var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+area+".json"))
  var model=Model.new();model.setup(data)
  var mismatches=0
  var expected={}
  for edge in data.oracle.edges:expected[str(int(edge[0]))+":"+str(int(edge[1]))]=true
  for v in range(40):
   for u in range(48):
    for delta in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
     var a=Vector2i(u,v);var b=a+delta
     var key=str(v*48+u)+":"+str(b.y*48+b.x)
     if model.can_step(a,b)!=expected.has(key):mismatches+=1
  summaries.append({"area":area,"oracle_edges":data.oracle.edges.size(),"mismatches":mismatches,"compared_steps":48*40*4})
  var s=Stage.new();s.data=data;s.model=model;vp.add_child(s)
  var frames=[{"name":"geral","at":Vector2(24,19),"zoom":.39,"label":"Estrutura completa / escala regional"},
   {"name":"chegada","at":Vector2(24,31),"zoom":1.0,"label":"Chegada e zona livre para personagens"},
   {"name":"travessia","at":Vector2(34,22) if area!="c" else Vector2(24,25),"zoom":1.0,"label":"Travessia / margem próxima"},
   {"name":"terraco","at":Vector2(11,15) if area!="c" else Vector2(7,24),"zoom":1.0,"label":"Terraço e acesso do ramal"},
   {"name":"saida","at":Vector2(24,6),"zoom":1.0,"label":"Chegada ao fundo / conexão de saída"},
   {"name":"junta","at":Vector2(34,18) if area!="c" else Vector2(24,26),"zoom":2.0,"label":"Junta ampliada / sem atores","actors":false},
   {"name":"junta-rampa-oeste","at":Vector2(11,17) if area=="a" else Vector2(11,15) if area=="b" else Vector2(7,25),"zoom":2.0,"label":"Rampa oeste / pé, laterais e topo","actors":false},
   {"name":"junta-rampa-leste","at":Vector2(39,13) if area!="c" else Vector2(41,25),"zoom":2.0,"label":"Rampa leste / pé, laterais e topo","actors":false},
   {"name":"junta-margem","at":Vector2(34,27) if area!="c" else Vector2(15,19),"zoom":2.0,"label":"Cabeceira sul / margem lateral","actors":false}]
  for frame in frames:
   s.target=frame.at;s.zoom=frame.zoom;s.actors=frame.get("actors",true);s.focus_label=frame.label;s.queue_redraw()
   for n in range(4):await process_frame
   await RenderingServer.frame_post_draw
   vp.get_texture().get_image().save_png(BASE+area+"-"+frame.name+".png")
  s.target=Vector2(24,19);s.zoom=.39;s.diagnostic=true;s.actors=false;s.focus_label="Cores por material e cota";s.queue_redraw()
  await process_frame;await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png(BASE+area+"-diagnostico.png")
  s.free()
 var file=FileAccess.open(BASE+"conferencia-godot.json",FileAccess.WRITE);file.store_string(JSON.stringify(summaries,"  "))
 print(JSON.stringify(summaries));quit()

