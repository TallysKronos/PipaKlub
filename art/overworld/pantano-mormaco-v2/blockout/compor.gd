extends SceneTree
const BASE="res://../art/overworld/pantano-mormaco-v2/"
class Board extends Node2D:
 var mode="montagem"
 var f=ThemeDB.fallback_font
 var cache={}
 func texture(p:String)->Texture2D:
  if not cache.has(p):cache[p]=ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(p)))
  return cache[p]
 func text(p:Vector2,s:String,size:int=22):draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e8eef2"))
 func _draw():
  draw_rect(Rect2(0,0,1920,1100),Color("101d29"))
  if mode=="montagem":
   text(Vector2(30,38),"PÂNTANO DO MORMAÇO / APROVAÇÃO DE VOLUMES",30)
   text(Vector2(30,72),"A posto e embarques  →  B canal e travessia  →  C lago e clareira",23)
   for i in range(3):
    var a=["a","b","c"][i]
    draw_texture_rect(texture(BASE+"blockout/"+a+"-geral.png"),Rect2(i*640,100,640,400),false)
    draw_texture_rect(texture(BASE+"blockout/"+a+"-chegada.png"),Rect2(i*640,520,640,400),false)
   text(Vector2(30,970),"Em cima: geometria completa. Embaixo: enquadramentos de aproximação. Capturas individuais incluem escala 1× e juntas 2×.",23)
   text(Vector2(30,1015),"Kael e Rabbito usam sprites existentes. Mormaço: envelope provisório de volume; vegetação final ainda não produzida.",22)
   text(Vector2(30,1060),"26 âncoras acessíveis • 0 erros na auditoria • 0 divergências com o modelo de movimento Godot • sem substituir a campanha",22)
  else:
   text(Vector2(30,40),"BLOCKOUT SOBRE CONCEPT / CORRESPONDÊNCIA DE MARCOS",29)
   text(Vector2(30,78),"O concept tem câmera livre; as linhas identificam volumes de origem, sem alegar coincidência de perspectiva.",22)
   var t=texture("res://../art/overworld/conceitos/pantano-mormaco-v1/vista-geral.png")
   draw_texture_rect(t,Rect2(0,105,1672,941),false)
   var outlines=[
    {"name":"C • lago do guardião", "points":[[365,176],[640,109],[1250,119],[1460,168],[1425,237],[1227,294],[900,315],[620,294],[420,246],[365,176]],"color":Color("86e4ed"),"at":Vector2(620,210)},
    {"name":"B • ponte e apoios", "points":[[1240,482],[1502,414],[1525,442],[1268,514],[1240,482]],"color":Color("ffcf76"),"at":Vector2(1170,405)},
    {"name":"A • posto compacto", "points":[[5,609],[270,589],[435,636],[429,775],[164,820],[5,763],[5,609]],"color":Color("ffb3aa"),"at":Vector2(35,590)},
    {"name":"Escada e patamares", "points":[[320,514],[448,475],[551,526],[403,576],[320,514]],"color":Color("d4cfb6"),"at":Vector2(350,461)}]
   for item in outlines:
    var ps=PackedVector2Array()
    for p in item.points:ps.append(Vector2(p[0],p[1])+Vector2(0,105))
    draw_polyline(ps,item.color,3)
    draw_string(f,item.at+Vector2(0,105),item.name,HORIZONTAL_ALIGNMENT_LEFT,-1,24,item.color)
   text(Vector2(30,1080),"Implantação traduzida para três mapas 48×40. Compare também as capturas isométricas; esta sobreposição é anotação de referência.",21)

func _initialize():run.call_deferred()
func run():
 var source=Image.load_from_file("res://../art/overworld/conceitos/pantano-mormaco-v1/vista-geral.png")
 var colors=[]
 for item in [["Água profunda",900,230],["Solo de margem",600,350],["Folhagem",1470,850],["Barro/raiz",1230,650],["Parede do posto",140,650],["Estrutura próxima à ponte",1295,492]]:
  var x=mini(item[1],source.get_width()-1);var y=mini(item[2],source.get_height()-1)
  colors.append({"material":item[0],"sourcePixel":[x,y],"hex":"#"+source.get_pixel(x,y).to_html(false)})
 var file=FileAccess.open(BASE+"amostras-concept.json",FileAccess.WRITE);file.store_string(JSON.stringify(colors,"  "))
 print(JSON.stringify(colors))
 var vp=SubViewport.new();vp.size=Vector2i(1920,1100);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
 var board=Board.new();vp.add_child(board)
 for mode in ["montagem","sobre-concept"]:
  board.mode=mode;board.queue_redraw()
  await process_frame;await process_frame;await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png(BASE+"blockout/"+("prancha-blockout.png" if mode=="montagem" else "blockout-sobre-concept.png"))
 quit()
