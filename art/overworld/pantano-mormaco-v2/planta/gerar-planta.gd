extends SceneTree

const OUT = "res://../art/overworld/pantano-mormaco-v2/planta/"

class Prancha extends Node2D:
 var f = ThemeDB.fallback_font
 var scale_cell = 12.0
 var origin = Vector2.ZERO
 var colors = {"mata":Color("334b42"), "solo":Color("a5ad86"), "alto":Color("697e57"), "agua":Color("164d59"), "trilha":Color("e3cf9f"), "linha":Color("f7ba67")}

 func txt(p:Vector2, s:String, size:int=21, c:Color=Color("e8f2ed")):
  draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

 func pt(p:Array) -> Vector2:
  return origin+Vector2(p[0],p[1])*scale_cell

 func poly(points:Array, color:Color):
  var ps = PackedVector2Array()
  for p in points: ps.append(pt(p))
  draw_colored_polygon(ps,color)

 func path(points:Array, color:Color, width:float):
  var ps = PackedVector2Array()
  for p in points: ps.append(pt(p))
  draw_polyline(ps,color,width,false)

 func zone(rect:Rect2, color:Color):
  draw_rect(Rect2(origin+rect.position*scale_cell,rect.size*scale_cell),color)

 func badge(p:Array, s:String, color:Color=Color("142a35")):
  draw_circle(pt(p),15,color)
  draw_arc(pt(p),15,0,TAU,24,Color("e9f3ea"),1.5)
  txt(pt(p)+Vector2(-6,6),s,17)

 func _draw():
  draw_rect(Rect2(0,0,1920,1130),Color("0d1c28"))
  txt(Vector2(42,51),"PÂNTANO DO MORMAÇO  /  PLANTA DE INTENÇÃO",33)
  txt(Vector2(42,84),"A chegada  →  B travessia  →  C lago do guardião     •     retorno C → A",21,Color("7ed5d2"))
  txt(Vector2(42,115),"VISTA SUPERIOR • cada painel: 48 × 40 células • u → / v ↓ • proposta anterior ao blockout isométrico",19)
  for i in range(3):
   var x = 42+i*630
   txt(Vector2(x,161),["A  /  POSTO E EMBARQUES","B  /  CANAL E TERRAÇOS","C  /  CLAREIRA DO LAGO"][i],24)
   origin=Vector2(x,185)
   zone(Rect2(0,0,48,40),colors.mata)
   poly([[4,4],[19,4],[24,0],[28,4],[43,4],[44,16],[42,25],[44,34],[29,36],[27,40],[21,40],[20,36],[4,35],[5,25],[3,16]],colors.solo)
   if i<2:
    zone(Rect2(5,5,13,10),colors.alto)
    zone(Rect2(36,5,7,10),colors.alto)
    if i==0:
     poly([[3,20],[10,19],[16,19],[22,18],[28,19],[35,19],[44,21],[44,26],[35,25],[28,25],[22,26],[16,25],[9,25],[3,27]],colors.agua)
    else:
     poly([[3,19],[9,17],[17,18],[24,21],[29,20],[35,19],[44,20],[44,26],[35,25],[29,27],[22,27],[16,24],[9,24],[3,26]],colors.agua)
    path([[24,40],[24,31],[34,29],[34,25]],colors.trilha,40)
    path([[34,19],[34,16],[26,12],[24,6],[24,0]],colors.trilha,40)
    zone(Rect2(32.5,18,3,8),Color("a9bab9"))
    path([[33,19],[35,19]],Color("203942"),3)
    path([[33,25],[35,25]],Color("203942"),3)
    badge([34,22],"3" if i==0 else "6")
    if i==0:
     path([[24,31],[16.5,28],[16.5,25.5]],colors.trilha,32)
     path([[16.5,18.5],[19,15],[26,12]],colors.trilha,32)
     path([[16.5,25.5],[16.5,18.5]],Color("72e5ec"),5)
     zone(Rect2(8,29,6,5),Color("d0ded7"))
     badge([11,31],"1")
     badge([16.5,22],"2")
     badge([24.5,31.5],"4")
     txt(pt([11,34])+Vector2(0,21),"POSTO / COTA 0",14)
    else:
     path([[34,16],[39,16],[39,12],[39,9]],colors.trilha,28)
     zone(Rect2(38,12,2,4),Color("d89767"))
     for n in range(4): path([[38,12+n],[40,12+n]],Color("694d3c"),2)
     badge([39,9],"7")
     path([[24,31],[14,30],[10,27]],colors.trilha,25)
     badge([10,27],"8")
   else:
    zone(Rect2(4,4,9,23),colors.alto)
    zone(Rect2(36,5,8,21),colors.alto)
    path([[24,40],[24,29],[12,29],[10,22],[11,11],[17,6],[24,5],[24,0]],colors.trilha,40)
    path([[24,29],[35,29],[38,23],[38,12],[33,6],[24,5]],colors.trilha,40)
    poly([[16,11],[20,8],[27,8],[32,10],[34,15],[33,21],[29,25],[23,26],[17,24],[14,20],[14,15]],Color("367775"))
    poly([[17,12],[21,9],[27,9],[31,11],[33,15],[32,21],[28,24],[23,25],[18,23],[15,19],[15,15]],colors.agua)
    draw_circle(pt([24,17]),29,Color("7e6398"))
    badge([24,17],"9")
    badge([24.5,28.5],"10")
    badge([35,27],"11")
    badge([24,3],"12")
   # Optional resources retained from the live map; paths follow in blockout.
   var items = [[15,30],[5,15],[32,8]] if i<2 else [[7,16],[5,8],[41,18]]
   for p in items:
    draw_circle(pt(p),5,Color("ffdc7c"))
   # Quiet encounter pockets stay away from mandatory route and story clearing.
   zone(Rect2(7,32,3,2),Color("72954f"))
   zone(Rect2(40,28,3,4),Color("72954f"))
   for gx in range(0,49,4):
    draw_line(pt([gx,0]),pt([gx,40]),Color(1,1,1,.07))
   for gy in range(0,41,4):
    draw_line(pt([0,gy]),pt([48,gy]),Color(1,1,1,.07))
   draw_rect(Rect2(origin,Vector2(576,480)),Color("6c918d"),false,2)
   for gx in [0,12,24,36,48]: txt(pt([gx,40])+Vector2(-8,24),str(gx),14)
   for gy in [0,10,20,30,40]: txt(pt([0,gy])+Vector2(-24,5),str(gy),14)
   txt(Vector2(x,708),["Chegada aberta → escolha de travessia → B","Canal estreito → ponte → margem aberta → C","Chegada ampla → encontro → volta pelo perímetro"][i],18,Color("7ed5d2"))
  var labels = [
   "1  Posto ambiental compacto • porta voltada à chegada",
   "2  Remar opcional • margens (16,5; 25,5) / (16,5; 18,5)",
   "3  Ponte a pé • ambas as cabeceiras em terra firme",
   "4  Ar parado + descanso • âncoras atuais preservadas",
   "5  Recursos existentes • pontos amarelos nos três painéis",
   "6  Ponte deslocada à direita • vão livre sobre o canal",
   "7  Escada v− • terraço +1 com vista e exploração",
   "8  Desvio da margem • encontros opcionais fora da trilha",
   "9  Reserva visual do Mormaço • água livre de árvores",
   "10  Clareira seca • diálogo e seguidor com espaço",
   "11  Fragmento antigo + sensor discreto na margem",
   "12  Caminho de retorno para A • saída atual mantida"]
  for i in range(labels.size()): txt(Vector2(42+floori(i/4.0)*630,763+(i%4)*32),labels[i],18)
  var names=["Mata / limite","Solo seco 0","Terraço +1","Água / canal","Trilha 3 células","Escada / rampa"]
  var cols=[colors.mata,colors.solo,colors.alto,colors.agua,colors.trilha,Color("d89767")]
  for i in range(6):
   draw_rect(Rect2(42+i*310,925,24,24),cols[i])
   txt(Vector2(76+i*310,945),names[i],19)
  txt(Vector2(42,994),"COTAS: solo 0 • terraço +1 = 64 px • lago C = −24 px (proposta) • Remar A mantém o contrato de água/cota 0.",20)
  txt(Vector2(42,1029),"ESCALA: célula 64 × 32 px no jogo; Kael ≈70 px visíveis. Trilhas 3 células; pontes ≥2; chegadas livres ≥2.",20)
  txt(Vector2(42,1064),"APROVAÇÃO DE PLANTA → blockout isométrico → conferência de juntas e percurso → arte. Parte D permanece fora deste lote.",19,Color("7ed5d2"))
  txt(Vector2(42,1100),"Diagrama de planejamento: ainda não comprova colisões, oclusão, navegação ou arte final no jogo.",18,Color("a4bab9"))

var sheet: SubViewport

func _initialize():
 sheet=SubViewport.new()
 sheet.size=Vector2i(1920,1130)
 sheet.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(sheet)
 sheet.add_child(Prancha.new())
 capture.call_deferred()

func capture():
 await process_frame
 await process_frame
 await RenderingServer.frame_post_draw
 var im = sheet.get_texture().get_image()
 var err = im.save_png(OUT+"planta-geral.png")
 print("Planta: ",err," / ",ProjectSettings.globalize_path(OUT))
 quit(err)
