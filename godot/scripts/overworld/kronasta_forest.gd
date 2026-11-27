extends RefCounted
## Bioma "floresta" de Kronasta: prova das regras contra o mapa chapado
## (art/overworld/REGIOES-E-PARTES.md, seção 6, e as referências de Digimon World DS).
## Cada célula de chão é um nó ordenado por profundidade com o paredão da borda da frente,
## então um platô na frente cobre o que está atrás dele. O chão usa máscaras de trilha, mata,
## manchas e mato (bordas orgânicas, fora da grade). A moldura continua além do mapa com mata.
const KITS := "res://assets/overworld/kits/"
const Structures=preload("res://scripts/overworld/forest_structures.gd")
const RING := 9
const TREES := {"a":"comum/pecas/arvore-a.png","b":"comum/pecas/arvore-b.png","florida":"comum/pecas/arvore-florida.png","grande":"comum/pecas/arvore-tronco-largo.png"}

static func _hash(u:int,v:int,salt:int=0) -> float:
	var h:int=(u*374761393+v*668265263+salt*982451653)&0x7fffffff
	h=((h^(h>>13))*1274126177)&0x7fffffff
	return float(h%10000)/10000.0

static func build(view) -> void:
	if bool(view.model.data.get("forest",{}).get("mormacoV2",false)):
		preload("res://scripts/overworld/mormaco_region.gd").build(view)
		return
	var model = view.model
	var w:int=int(model.data.w)
	var h:int=int(model.data.h)
	var industrial:bool=bool(model.data.get("forest",{}).get("industrial",false))
	var mountain:bool=bool(model.data.get("forest",{}).get("mountain",false))
	var mine:bool=bool(model.data.get("forest",{}).get("mine",false))
	var submerged:bool=bool(model.data.get("forest",{}).get("submerged",false))
	var ice:bool=bool(model.data.get("forest",{}).get("ice",false)) or submerged
	var industrial_surface:=ShaderMaterial.new()
	if industrial:industrial_surface.shader=preload("res://shaders/industrial_surface.gdshader")
	var material:=ShaderMaterial.new()
	material.shader=load("res://shaders/kronasta_ground.gdshader")
	material.set_shader_parameter("masks",_masks(model))
	material.set_shader_parameter("grass_a",load(KITS+"terrenos-v1/superficies/grama-campo.png"))
	material.set_shader_parameter("grass_b",load(KITS+"terrenos-v1/superficies/grama-musgo.png"))
	material.set_shader_parameter("dirt",load(KITS+"terrenos-v1/superficies/terra-ocre.png"))
	material.set_shader_parameter("map_size",Vector2(w,h))
	material.set_shader_parameter("swamp",bool(model.data.get("forest",{}).get("swamp",false)))
	material.set_shader_parameter("boss_arena",model.data.get("forest",{}).has("arena"))
	if mountain:
		material.set_shader_parameter("mountain",true)
		material.set_shader_parameter("mountain_stage",int(model.data.forest.baseLevel)/2)
		material.set_shader_parameter("mountain_rock",preload("res://scripts/overworld/industrial_structures.gd").texture(KITS+"montanha-v1/superficies/rocha.png"))
		material.set_shader_parameter("terrain_mask",preload("res://scripts/overworld/mountain_structures.gd").mask(model))
	if mine:
		material.shader=preload("res://shaders/mural_ground.gdshader") if model.data.get("forest",{}).get("mural",false) else preload("res://shaders/mine_ground.gdshader")
		material.set_shader_parameter("masks",_masks(model))
		material.set_shader_parameter("map_size",Vector2(w,h))
		material.set_shader_parameter("stone",load(KITS+"cavernas-v3/surfaces/rocha-cinza.png"))
		material.set_shader_parameter("earth",load(KITS+"cavernas-v3/surfaces/terra-gruta.png"))
		material.set_shader_parameter("rock_mask",preload("res://scripts/overworld/mine_structures.gd").mask(model))
	if ice and not submerged:
		material.shader=preload("res://shaders/ice_ground.gdshader")
		material.set_shader_parameter("masks",_masks(model))
		material.set_shader_parameter("map_size",Vector2(w,h))
		material.set_shader_parameter("noise_texture",load(KITS+"cavernas-v3/surfaces/rocha-cinza.png"))
		material.set_shader_parameter("frozen_mask",preload("res://scripts/overworld/ice_structures.gd").mask(model))
	if submerged:
		material.shader=preload("res://shaders/submerged_ground.gdshader")
		if view.area_id=="abismo-d":material.set_shader_parameter("throne_center",Vector2(30.5,7.5))
		material.set_shader_parameter("masks",_masks(model))
		material.set_shader_parameter("map_size",Vector2(w,h))
		material.set_shader_parameter("noise_texture",load(KITS+"cavernas-v3/surfaces/rocha-cinza.png"))
		material.set_shader_parameter("sand_mask",preload("res://scripts/overworld/submerged_structures.gd").mask(model))
		material.set_shader_parameter("still",OS.get_environment("SUBMERSO_CAPTURE")=="1")
	if industrial:
		industrial_surface.set_shader_parameter("floor_mode",true)
		industrial_surface.set_shader_parameter("yard", 0 if model.data.forest.get("interior", false) else 1)
		industrial_surface.set_shader_parameter("masks",material.get_shader_parameter("masks"))
		industrial_surface.set_shader_parameter("map_size",Vector2(w,h))
	var blank:=Image.create(1,1,false,Image.FORMAT_RGBA8)
	blank.fill(Color.WHITE)
	var white:=ImageTexture.create_from_image(blank)
	var concrete:Texture2D=preload("res://scripts/overworld/industrial_structures.gd").texture(KITS+"industrial-v1/superficies/concreto.png") if industrial else null
	var wall_texture:Texture2D=concrete if industrial else load(KITS+"terrenos-v1/superficies/terra-barranco.png")
	if mountain:wall_texture=preload("res://scripts/overworld/industrial_structures.gd").texture(KITS+"montanha-v1/superficies/rocha.png")
	if mine:wall_texture=load(KITS+"cavernas-v3/surfaces/parede-calcario.png" if model.data.get("forest",{}).get("mural",false) else KITS+"cavernas-v3/surfaces/parede-basalto.png")
	if ice:
		var path:String=KITS+"gelo-v1/superficies/parede.png"
		wall_texture=preload("res://scripts/overworld/industrial_structures.gd").texture(path) if FileAccess.file_exists(path) else load(KITS+"cavernas-v3/surfaces/parede-basalto.png")
	if submerged:wall_texture=load(KITS+"cavernas-v3/surfaces/parede-basalto.png")
	if model.data.get("forest",{}).get("harbor",false):wall_texture=load(KITS+"industrial-v1/superficies/concreto.png")
	var chamber: bool = model.data.get("forest",{}).get("chamber",false)
	if chamber:wall_texture=load(KITS+"cavernas-v3/surfaces/parede-basalto.png")
	if model.data.get("forest",{}).get("lava",false):wall_texture=load(KITS+"cavernas-v3/surfaces/parede-basalto.png")
	var stadium: bool = model.data.get("id")=="kronasta-estadio-a"
	var aracati: bool = str(model.data.get("id","")).begins_with("kronasta-aracati-")
	var mirante := str(model.data.id).begins_with("kronasta-mirante-")
	var district_paving: ShaderMaterial
	var district_id := str(model.data.id).trim_prefix("kronasta-").get_slice("-", 0)
	var dock_texture:Texture2D
	if district_id in ["porto","palafitas"] and not Structures.geometry():
		dock_texture=load(KITS+"cais-v1/surfaces/madeira.png")
	# O Morro do Sol usa o calçamento de pedra clara do Centro.
	var district_index := ["centro", "lajes", "porto", "palafitas"].find("centro" if district_id=="morro" else district_id)
	if district_index >= 0 and not Structures.geometry():
		district_paving = ShaderMaterial.new()
		district_paving.shader = preload("res://shaders/district_paving.gdshader")
		district_paving.set_shader_parameter("district", district_index)
		district_paving.set_shader_parameter("rooftop", district_id=="lajes" and str(model.data.id).ends_with("-c"))
	var paving := {}
	if mirante and not Structures.geometry():
		for height_level in range(5):
			var surface := ShaderMaterial.new()
			surface.shader = preload("res://shaders/mirante_paving.gdshader")
			surface.set_shader_parameter("arena", str(model.data.id).ends_with("-c"))
			surface.set_shader_parameter("elevation", float(height_level) * 64.0)
			paving[height_level] = surface
	var coastal_tiles := {}
	if aracati and not Structures.geometry():
		var path_surface := ShaderMaterial.new()
		path_surface.shader = preload("res://shaders/aracati_path.gdshader")
		path_surface.set_shader_parameter("part", ["a","b","c"].find(str(model.data.id).right(1)))
		path_surface.set_shader_parameter("area_part",["a","b","c"].find(str(model.data.id).right(1)))
		coastal_tiles["path_surface"] = path_surface
		var terrace_surface := path_surface.duplicate() as ShaderMaterial
		terrace_surface.set_shader_parameter("elevation", 128.0)
		coastal_tiles["terrace_surface"] = terrace_surface
	if aracati and not Structures.geometry():
		for pair in [["agua","agua"],["piso","arenito"],["terra","grama"],["ponte","tablado"]]:
			coastal_tiles[pair[0]] = load(KITS+"aracati-v1/"+pair[1]+".png")
	if view.terrain.has_meta("regional_models") and (submerged or (mine and bool(model.data.forest.get("mural",false)))):
		material.set_shader_parameter("regional_finish",true)
	if view.terrain.has_meta("regional_models"):
		preload("res://scripts/overworld/kronasta_blender.gd").paint_ground(material)
	var exits:=_exit_columns(model)
	for v in range(-RING,h+RING):
		for u in range(-RING,w+RING):
			var inside:=u>=0 and v>=0 and u<w and v<h
			if stadium and (not inside or model.cell_at(Vector2i(u,v)).material!="piso"):continue
			if model.data.get("forest",{}).get("interior",false) and (not inside or model.cell_at(Vector2i(u,v)).get("material")=="rocha"):continue
			if (mountain or mine or ice or bool(model.data.get("forest",{}).get("bamboo",false)) or model.data.get("forest",{}).get("canal",false) or model.data.get("forest",{}).get("market",false) or model.data.get("forest",{}).get("harbor",false)) and not inside:continue
			# Mural chambers use the continuous short cut-border, without broad foreground roof tiles.
			# Galerias largas (Gruta do Moinho): a rocha recortada vira um tampo baixo, senão sobra buraco preto no chão.
			if inside and model.data.get("forest",{}).get("mural",false) and not model.data.get("forest",{}).get("cutFill",false) and Structures.mine_cutaway(model,u,v):continue
			var node:=Node2D.new()
			node.position=Vector2((u-v)*32,(u+v)*16+2)
			view.actors.add_child(node)
			var poly:=Polygon2D.new()
			var corners:=[Vector2(u,v),Vector2(u+1,v),Vector2(u+1,v+1),Vector2(u,v+1)]
			var points:=PackedVector2Array()
			var uvs:=PackedVector2Array()
			var colors:=PackedColorArray()
			var level:=int(model.cell_at(Vector2i(u,v)).get("level",0)) if inside else 0
			if mountain and not inside:level=int(model.cell_at(Vector2i(clampi(u,0,w-1),clampi(v,0,h-1))).get("level",0))
			# Platô um pouco mais claro que o chão de baixo; rampa sombreada pelo lado em que sobe
			# (subindo para +u/+v ela vira de costas para a câmera e escurece).
			var tone:=.88+.18*level
			if ice:tone=.86+.14*(level-int(model.data.forest.baseLevel))
			# Mapas de gelo altos (Serra Gelada, 7 andares): curva suave, sem fundo cinza.
			if ice and model.data.forest.get("softTone",false):tone=clampf(.97+.025*(level-int(model.data.forest.baseLevel)),.9,1.06)
			if mountain:tone=.96+.05*(level-int(model.data.forest.baseLevel))
			if inside and model.cell_at(Vector2i(u,v)).get("ramp")!=null:
				tone*=.80 if str(model.cell_at(Vector2i(u,v)).ramp) in ["u+","v+"] else 1.12
			for corner in corners:
				var height:=_corner_height(model,u,v,corner) if inside else float(level)
				points.append(_screen(corner,height)-node.position)
				uvs.append(corner)
				colors.append(Color(tone,tone,tone))
			poly.polygon=points
			poly.uv=uvs
			poly.vertex_colors=colors
			poly.texture=white
			poly.material=material
			if industrial and OS.get_environment("KRONASTA_GEOMETRIA")!="1":
				poly.material=industrial_surface
				poly.texture=concrete
				poly.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
				var concrete_uv:=PackedVector2Array()
				for corner in corners:concrete_uv.append(corner)
				poly.uv=concrete_uv
				poly.color=Color.WHITE
			if model.data.get("id")=="kronasta-estadio-a" and inside and model.cell_at(Vector2i(u,v)).material=="piso":
				poly.material=null
				var shade:=Color("253751") if u in [23,24,25] else Color("dfc7a2")
				shade=shade.lightened(.05*_hash(u,v,3))
				poly.vertex_colors=PackedColorArray([shade,shade,shade,shade])
			if OS.get_environment("KRONASTA_GEOMETRIA")=="1":
				# Conferência geométrica: cores chapadas por nível, rampa em vermelho.
				poly.material=null
				var c:Dictionary=model.cell_at(Vector2i(u,v)) if inside else {}
				var flat:=Color("6a8f4e") if c.is_empty() or int(c.level)==0 else Color("b9d77a") if int(c.level)==1 else Color("d9e9a8")
				if mine:flat=[Color("626b7b"),Color("8e9bb0"),Color("a9b3c0"),Color("bdc7ce"),Color("c7d0d3"),Color("d6d5c4"),Color("e0dfcf")][clampi(level,0,6)]
				if ice:flat=[Color("507da2"),Color("7ba5c5"),Color("add1e1"),Color("dbecf5"),Color("8dc4de"),Color("bce1ee"),Color("e1f5fa")][clampi(level,0,6)]
				if ice and c.get("material")=="piso":flat=Color("58badb")
				if mountain:flat=[Color("547c63"),Color("81a56f"),Color("b8c98e"),Color("70a5ab"),Color("a1b6d0"),Color("c9b4d4"),Color("e6d6b0")][clampi(level,0,6)]
				if (mountain or mine) and (c.is_empty() or c.get("material")=="rocha"):flat=flat.darkened(.55)
				if not c.is_empty() and c.material=="bosque":flat=flat.darkened(.28)
				if not c.is_empty() and c.material=="terra":flat=Color("cbac72")
				if not c.is_empty() and c.get("ramp")!=null:flat=Color("d0473b") if str(c.ramp) in ["u+","v+"] else Color("e0a03a")
				poly.vertex_colors=PackedColorArray([flat,flat,flat,flat])
			if chamber or str(model.data.id).begins_with("kronasta-mirante-"):poly.z_index=-1
			if chamber and OS.get_environment("KRONASTA_GEOMETRIA")!="1":
				poly.material=null
				var shade:=Color("#55596f") if u in range(22,26) else Color("#383b50")
				shade=shade.lightened(.035*_hash(u,v,2))
				poly.vertex_colors=PackedColorArray([shade,shade,shade,shade])
			var cell_material: String = model.cell_at(Vector2i(u,v)).get("material","") if inside else ""
			var at_landing:=false
			if district_paving and cell_material=="terra":
				for stair:Dictionary in model.data.forest.get("stairs",[]):
					var landing_start:=int(stair.v+stair.length)
					var landing_depth:=1 if district_id=="centro" else 2
					if v>=landing_start and v<landing_start+landing_depth and u>=int(stair.u) and u<int(stair.u+stair.width):
						at_landing=true
						break
			if mirante and inside and not Structures.geometry() and cell_material=="piso":
				poly.material = paving[level]
			Structures.floor_cut(model,node,poly,corners,u,v,coastal_tiles)
			if district_paving and (cell_material=="piso" or at_landing):
				poly.texture = white
				poly.uv = uvs
				poly.material = district_paving
			if dock_texture and inside and Structures.harbor_deck_at(model,u,v):
				poly.texture=dock_texture
				poly.material=null
				poly.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
				var wood_uv:=PackedVector2Array()
				for point in uvs:wood_uv.append(point*96)
				poly.uv=wood_uv

			if stadium and OS.get_environment("KRONASTA_GEOMETRIA")!="1":
				preload("res://scripts/overworld/stadium_structures.gd").trim_floor(node,points,u)
			if inside:
				if not mountain or level>=0:_walls(view,model,node,u,v,wall_texture)
				if bool(model.data.get("forest",{}).get("nativeProps",false)) and not mountain and not mine and not ice and not bool(model.data.get("forest",{}).get("swamp",false)) and model.cell_at(Vector2i(u,v)).material=="mato" and OS.get_environment("KRONASTA_GEOMETRIA")!="1":
					view._encounter_tufts(Vector2i(u,v),model.cell_at(Vector2i(u,v)))
			elif not industrial and not mountain and not mine and not ice and OS.get_environment("KRONASTA_GEOMETRIA")!="1" and _hash(u,v,7)<(.38 if mirante else .82) and not Structures.is_water(model,Vector2(u+.5,v+.5)) and not _near_exit(u,v,w,h,exits) and _hidden_behind(model,u,v)>4:
				_tree(view,model,Vector2(u+.5+(_hash(u,v,3)-.5)*.5,v+.5+(_hash(u,v,4)-.5)*.5),0,"a" if _hash(u,v,5)<.5 else "b",_hash(u,v,6),true)
	Structures.build(view)
	if model.data.get("id")=="kronasta-estadio-a":preload("res://scripts/overworld/stadium_structures.gd").build(view)
	if bool(model.data.get("forest",{}).get("bamboo",false)) or bool(model.data.get("forest",{}).get("canal",false)) or bool(model.data.get("forest",{}).get("market",false)):
		preload("res://scripts/overworld/bamboo_structures.gd").build(view)
	if model.data.get("forest",{}).get("market",false):preload("res://scripts/overworld/market_structures.gd").build(view)
	if model.data.get("forest",{}).get("canal",false):preload("res://scripts/overworld/canal_structures.gd").build(view)
	if model.data.get("forest",{}).get("harbor",false):preload("res://scripts/overworld/harbor_structures.gd").build(view)
	if str(model.data.id).begins_with("kronasta-mirante-") and not Structures.geometry(): preload("res://scripts/overworld/harbor_structures.gd").mirante_props(view)
	if aracati and not Structures.geometry(): preload("res://scripts/overworld/harbor_structures.gd").aracati_props(view)
	if bool(model.data.get("forest",{}).get("industrial",false)):
		preload("res://scripts/overworld/industrial_structures.gd").build(view)
	if bool(model.data.get("forest",{}).get("swamp",false)):
		preload("res://scripts/overworld/swamp_structures.gd").build(view)
	if mountain:preload("res://scripts/overworld/mountain_structures.gd").build(view)
	if mine:preload("res://scripts/overworld/mine_structures.gd").build(view)
	if model.data.get("forest",{}).get("mural",false):preload("res://scripts/overworld/mural_structures.gd").build(view)
	if submerged:preload("res://scripts/overworld/submerged_structures.gd").build(view)
	elif ice:preload("res://scripts/overworld/ice_structures.gd").build(view)
	if chamber:
		preload("res://scripts/overworld/elo_chamber.gd").build(view)
	elif stadium:
		pass
	elif bool(model.data.get("forest",{}).get("nativeProps",false)):
		var native_pieces: Array = []
		for piece in model.data.pieces:
			if piece.asset.begins_with("canal-") or piece.asset.begins_with("feira-") or piece.asset.begins_with("cais-"):continue
			if piece.asset.begins_with("centro-") or piece.asset.begins_with("lajes-"):continue
			if piece.asset.begins_with("porto-") or piece.asset.begins_with("palafitas-"):continue
			if piece.asset in ["bambuzal-touceira","bambuzal-casa","bambuzal-bancada"]:continue
			if piece.asset=="industrial-volume":continue
			if piece.asset in ["pantano-arvore","pantano-arvore-seca"]:continue
			if piece.asset in ["montanha-crista","mina-prop","mina-cave","mina-suporte","gelo-prop","gelo-marker","submerso-prop","submerso-marker"]:continue
			if piece.asset in ["arvore","arbusto","flores","pedra"]:_piece(view,model,piece)
			else:native_pieces.append(piece)
		if not native_pieces.is_empty():
			var preview: bool = view.art_preview
			if OS.get_environment("KRONASTA_GEOMETRIA")=="1":view.art_preview=false
			view._build_pieces(native_pieces)
			view.art_preview=preview
	else:
		for piece in model.data.pieces:_piece(view,model,piece)
	if not bool(model.data.get("forest",{}).get("industrial",false)) and not mountain and not mine and not ice:_tufts(view,model)
	for event in model.data.events:
		if view.campaign_mode: break # Campaign markers follow persistent collection receipts.
		if OS.get_environment("KRONASTA_GEOMETRIA")!="1" and event.type=="item" and str(event.props.get("visibilidade","")) in ["visivel","brilho"]:_glint(view,model,event)

static func _screen(point:Vector2,height:float) -> Vector2:
	return Vector2((point.x-point.y)*32.0,(point.x+point.y)*16.0-height*64.0)

static func _corner_height(model,u:int,v:int,corner:Vector2) -> float:
	var cell:Dictionary=model.cell_at(Vector2i(u,v))
	var cut:float=Structures.mine_cut_height(model,u,v)
	if cut>-999.0:return cut
	return model.surface_height(cell,corner-Vector2(u,v))

# Paredão de terra nas bordas da frente (+u e +v) onde o vizinho é mais baixo: textura com
# estratos, face sudeste média e sudoeste escura, sombra na base, borda de grama dobrando.
static func _walls(view,model,node:Node2D,u:int,v:int,texture:Texture2D) -> void:
	if bool(model.data.get("forest",{}).get("mine",false)):
		var near:=false
		for y in range(v-3,v+4):
			for x in range(u-3,u+4):
				if model.walkable(Vector2i(x,y)):near=true
		if not near:return
	for side in ["u","v"]:
		var n:=Vector2i(u+1,v) if side=="u" else Vector2i(u,v+1)
		var neighbour:Dictionary=model.cell_at(n)
		if not Structures.geometry() and str(model.data.id).begins_with("kronasta-palafitas-") and neighbour.get("material")=="agua" and Structures.harbor_deck_at(model,u,v):
			continue # The timber piles in HarborStructures support this span.
		var mountain:bool=bool(model.data.get("forest",{}).get("mountain",false))
		var ice:bool=bool(model.data.get("forest",{}).get("ice",false)) or bool(model.data.get("forest",{}).get("submerged",false))
		var mirante_exit:bool=side=="v" and neighbour.is_empty() and str(model.data.id).begins_with("kronasta-mirante-") and model.walkable(Vector2i(u,v))
		var seal_boundary:bool=bool(model.data.get("forest",{}).get("sealBoundary",false)) or mirante_exit
		if neighbour.is_empty() and not mountain and not ice and not seal_boundary:continue
		var a:=Vector2(u+1,v) if side=="u" else Vector2(u,v+1)
		var b:=Vector2(u+1,v+1)
		var top_a:=_corner_height(model,u,v,a)
		var top_b:=_corner_height(model,u,v,b)
		var low_a:float=-18 if neighbour.is_empty() else _corner_height(model,n.x,n.y,a)
		var low_b:float=-18 if neighbour.is_empty() else _corner_height(model,n.x,n.y,b)
		if view.area_id=="caverna-c" and model.cell_at(Vector2i(u,v)).get("material")=="ponte" and neighbour.get("material")=="agua":
			# Under the deck the stream continues at the neighbouring water level.
			var aperture:=PackedVector2Array([_screen(a,top_a),_screen(b,top_b),_screen(b,low_b),_screen(a,low_a)])
			var bed:=PackedVector2Array()
			var tile_uv:=PackedVector2Array()
			for screen in aperture:
				bed.append(screen-node.position)
				tile_uv.append(screen*.7)
			var water:Polygon2D=Structures.quad(node,bed,Color("487d90"),load(KITS+"aguas-v1/surfaces/rio-claro.png"))
			water.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
			water.uv=tile_uv
			continue
		if mountain and (neighbour.is_empty() or float(neighbour.get("level",0))<0):low_a=-18;low_b=-18
		if ice and neighbour.is_empty():low_a=-2;low_b=-2
		if seal_boundary and neighbour.is_empty():low_a=0;low_b=0
		if top_a<=low_a+.001 and top_b<=low_b+.001:continue
		low_a=minf(low_a,top_a);low_b=minf(low_b,top_b)
		var foot_a:Vector2=a
		var foot_b:Vector2=b
		var pts:=[_screen(a,top_a),_screen(b,top_b),_screen(foot_b,low_b),_screen(foot_a,low_a)]
		if preload("res://scripts/overworld/kronasta_blender.gd").cliff(view,node,u,v,side,pts):continue
		var wall:=Polygon2D.new()
		wall.polygon=PackedVector2Array(pts.map(func(p):return p-node.position))
		wall.texture=texture if OS.get_environment("KRONASTA_GEOMETRIA")!="1" else null
		wall.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
		if bool(model.data.get("forest",{}).get("industrial",false)) and OS.get_environment("KRONASTA_GEOMETRIA")!="1":
			var concrete_shader:=ShaderMaterial.new()
			concrete_shader.shader=preload("res://shaders/industrial_surface.gdshader")
			wall.material=concrete_shader
		var s0:=float(u+v)*44.0
		wall.uv=PackedVector2Array([Vector2(s0,-top_a*112),Vector2(s0+44,-top_b*112),Vector2(s0+44,-low_b*112),Vector2(s0,-low_a*112)])
		var lit:=Color(1.0,.97,.92) if side=="u" else Color(.70,.66,.64)
		if ice:lit=Color(.88,.97,1.0) if side=="u" else Color(.60,.76,.90)
		if bool(model.data.get("forest",{}).get("submerged",false)):lit=Color(.38,.69,.72) if side=="u" else Color(.25,.48,.62)
		if OS.get_environment("KRONASTA_GEOMETRIA")=="1":lit=Color("9a7652") if side=="u" else Color("775b46")
		var coastal := str(model.data.get("id","")).begins_with("kronasta-aracati-") and not Structures.geometry()
		if coastal:
			wall.texture=null
			lit=Color("b57c48") if side=="u" else Color("95603b")
			lit=lit.lightened(_hash(u,v,12)*.10)
		wall.vertex_colors=PackedColorArray([lit,lit,lit*Color(.62,.60,.62),lit*Color(.62,.60,.62)])
		# Vulcão: o pé da parede que encosta na lava recebe o brilho dela.
		if model.data.get("forest",{}).get("lava",false) and neighbour.get("material","")=="agua" and not Structures.geometry():
			wall.vertex_colors=PackedColorArray([lit,lit,Color(1.0,.52,.24),Color(1.0,.52,.24)])
		node.add_child(wall)
		if coastal:
			for band in [.30,.66]:
				var seam_a: Vector2 = pts[0].lerp(pts[3],band)-node.position
				var seam_b: Vector2 = pts[1].lerp(pts[2],band)-node.position
				var seam := Line2D.new()
				seam.width=1.5
				seam.default_color=lit.darkened(.25)
				seam.points=PackedVector2Array([seam_a,seam_a.lerp(seam_b,.42)+Vector2(0,3),seam_a.lerp(seam_b,.62)+Vector2(0,3),seam_b])
				node.add_child(seam)
		if model.data.get("forest",{}).get("chamber",false):continue
		# Borda de grama que dobra por cima do paredão, com recorte irregular.
		var lip:=Polygon2D.new()
		var lip_pts:=PackedVector2Array([pts[0]-node.position,pts[1]-node.position])
		for k in range(6,-1,-1):
			var t:=float(k)/6.0
			var drop:=4.0 if bool(model.data.get("forest",{}).get("industrial",false)) else 4.0+_hash(u*7+k,v*3,11 if side=="u" else 13)*7.0
			lip_pts.append(pts[0].lerp(pts[1],t)-node.position+Vector2(0,drop))
		lip.polygon=lip_pts
		lip.color=Color("4a7a2a") if side=="u" else Color("3d6824")
		if bool(model.data.get("forest",{}).get("industrial",false)) or model.data.get("forest",{}).get("harbor",false):lip.color=Color("7c8381")
		if bool(model.data.get("forest",{}).get("mountain",false)):lip.color=Color("666951")
		if bool(model.data.get("forest",{}).get("mine",false)):lip.color=Color("252a35")
		if ice:lip.color=Color("9dbed7")
		if bool(model.data.get("forest",{}).get("submerged",false)):lip.color=Color("376c72")
		if coastal:lip.color=Color("7b8841")
		node.add_child(lip)
		var rim:=Line2D.new()
		rim.points=PackedVector2Array([pts[0]-node.position+Vector2(0,1),pts[1]-node.position+Vector2(0,1)])
		rim.width=2.0
		rim.default_color=Color("d6cc9c") if bool(model.data.get("forest",{}).get("industrial",false)) else Color("a7d65e")
		if bool(model.data.get("forest",{}).get("mountain",false)):rim.default_color=Color("a8a27b")
		if bool(model.data.get("forest",{}).get("mine",false)):rim.default_color=Color("77766b")
		if ice:rim.default_color=Color("ecfaff")
		if bool(model.data.get("forest",{}).get("submerged",false)):rim.default_color=Color("5c9f9e")
		if bool(model.data.get("forest",{}).get("lava",false)):rim.default_color=Color("8f8799")
		node.add_child(rim)
		# Sombra de contato no chão de baixo, desenhada logo depois desse chão.
		var shade:=Node2D.new()
		shade.position=Vector2((n.x-n.y)*32,(n.x+n.y)*16+3)
		view.actors.add_child(shade)
		var inner_a:=foot_a+(Vector2(.5,0) if side=="u" else Vector2(0,.5))
		var inner_b:=foot_b+(Vector2(.5,0) if side=="u" else Vector2(0,.5))
		var shadow:=Polygon2D.new()
		shadow.polygon=PackedVector2Array([_screen(foot_a,low_a)-shade.position,_screen(foot_b,low_b)-shade.position,_screen(inner_b,low_b)-shade.position,_screen(inner_a,low_a)-shade.position])
		var dark:=Color(.04,.07,.02,.42)
		shadow.vertex_colors=PackedColorArray([dark,dark,Color(dark,0),Color(dark,0)])
		shade.add_child(shadow)

static func _tree(view,model,point:Vector2,level:int,variant:String,r:float,occluder:bool,shrink:float=1.0) -> void:
	if bool(model.data.get("forest",{}).get("bamboo",false)):
		if int(floor(point.x))%2!=0 or int(floor(point.y))%2!=0:return
		preload("res://scripts/overworld/bamboo_structures.gd").grove(view,point,level,"alto",.5+r*.12)
		return
	if bool(model.data.get("forest",{}).get("swamp",false)):
		var base:=_screen(point,float(level))
		for at:Array in model.data.forest.get("clearViews",[]):
			var access:Vector2=model.project(Vector2(at[0],at[1]))
			var delta:=base-access
			if absf(delta.x)<110 and delta.y>0 and delta.y<300:return
	var root:=Node2D.new()
	root.set_meta("scenery",true)
	root.position=model.project(point,false)
	var contact:=Sprite2D.new()
	contact.texture=load(KITS+"comum/sombras/contato.png")
	contact.scale=Vector2(1.9,1.0)
	contact.modulate=Color(1,1,1,.7)
	contact.position=Vector2(0,-level*64-2)
	root.add_child(contact)
	var art:=Sprite2D.new()
	art.name="Art"
	art.texture=load(KITS+TREES.get(variant,TREES.a))
	art.centered=false
	if view.terrain.has_meta("regional_models") and view.area_id.begins_with("planicie-"):
		var regional = preload("res://scripts/overworld/kronasta_blender.gd")
		var cache:Dictionary=view.terrain.get_meta("regional_views")
		var key:="tree:copa"
		if regional.forms.has(key):
			if not cache.has(key):cache[key]=regional.render_form(view.terrain,regional.forms[key],key)
			var frame:Dictionary=cache[key]
			var crown_scale:float=(.94+r*.36)*shrink
			art.centered=false
			art.texture=frame.texture
			art.scale=Vector2.ONE*crown_scale
			art.position=Vector2(frame.origin)*crown_scale-Vector2(0,level*64)
			art.modulate=Color(.80,.86,.86)
			root.add_child(art)
			view.actors.add_child(root)
			if occluder:view.occluders.append(root)
			return
	var size:=(.86+r*.30)*shrink
	art.scale=Vector2(size*(-1.0 if r>.5 else 1.0),size)
	art.position=Vector2(96*size*(1.0 if r>.5 else -1.0),-272*size-level*64)
	if bool(model.data.get("forest",{}).get("swamp",false)):
		var swamp_texture:=preload("res://scripts/overworld/industrial_structures.gd").texture(KITS+"pantano-v1/pecas/arvore-cipos-v2.png")
		if swamp_texture:
			art.texture=swamp_texture
			if model.data.forest.has("arena"):art.modulate=Color(.76,.83,.81)
			var swamp_scale:=.16*size
			art.scale=Vector2(swamp_scale*(-1.0 if r>.5 else 1.0),swamp_scale)
			art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			art.position=Vector2(swamp_texture.get_width()*.5*swamp_scale*(1.0 if r>.5 else -1.0),-swamp_texture.get_height()*.94*swamp_scale-level*64)
			var cutout:=ShaderMaterial.new();cutout.shader=preload("res://shaders/industrial_cutout.gdshader");art.material=cutout
	root.add_child(art)
	view.actors.add_child(root)
	if occluder:view.occluders.append(root)

# A copa sobe ~4 fileiras de tela acima do tronco e cobre o que fica atrás (u-k, v-k).
# Devolve a distância até o primeiro chão caminhável coberto; 99 quando só cobre mata.
static func _hidden_behind(model,u:int,v:int) -> int:
	for k in range(1,6):
		for d in [Vector2i(k,k),Vector2i(k,k-1),Vector2i(k-1,k)]:
			if model.walkable(Vector2i(u,v)-d):return k
	return 99

static func _sprite(view,model,point:Vector2,level:int,file:String,anchor:Vector2,scale:float=1.0,shadow:float=0.0) -> Node2D:
	var root:=Node2D.new()
	root.set_meta("scenery",true)
	root.position=model.project(point,false)
	if shadow>0:
		var contact:=Sprite2D.new()
		contact.texture=load(KITS+"comum/sombras/contato.png")
		contact.scale=Vector2(shadow,shadow*.55)
		contact.modulate=Color(1,1,1,.6)
		contact.position=Vector2(0,-level*64-1)
		root.add_child(contact)
	var art:=Sprite2D.new()
	art.name="Art"
	art.texture=load(KITS+file)
	art.centered=false
	art.scale=Vector2.ONE*scale
	art.position=-anchor*scale-Vector2(0,level*64)
	root.add_child(art)
	view.actors.add_child(root)
	return root

static func _piece(view,model,piece:Dictionary) -> void:
	if preload("res://scripts/overworld/kronasta_blender.gd").place(view,piece):return
	if OS.get_environment("KRONASTA_GEOMETRIA")=="1":return
	if piece.interact!=null:view.interaction_events.append({"id":"piece-"+str(piece.id),"type":"piece","name":piece.name,"asset":piece.asset,"piece_id":piece.id,"u":piece.u,"v":piece.v,"props":piece.props})
	var cell:Dictionary=model.cell_at(Vector2i(piece.u,piece.v))
	var level:=int(cell.get("level",0))
	var r:=_hash(int(piece.u),int(piece.v),21)
	var variant:=str(piece.props.get("variante",""))
	var at:=Vector2(piece.u+.5,piece.v+.5)
	match str(piece.asset):
		"arvore":
			# Copa alta na frente de chão caminhável vira arbusto ou árvore baixa: a mata
			# emoldura a trilha pelos lados e por trás, sem tampar o caminho.
			var cover:=_hidden_behind(model,int(piece.u),int(piece.v))
			if model.data.get("forest",{}).get("water")!=null and at.x>30 and at.x<47 and at.y>8 and at.y<25:return
			if cover<=2:
				return
			else:
				_tree(view,model,at+Vector2(r-.5,_hash(int(piece.u),int(piece.v),22)-.5)*.36,level,variant,r,true,.62 if cover<=3 else .8 if cover<=4 else 1.0)
		"arbusto":
			if _hidden_behind(model,int(piece.u),int(piece.v))<=2:return
			var bush:=_sprite(view,model,at,level,"parque/decalques/arbusto-baixo-"+("a" if variant=="a" else "b")+".png",Vector2(48,45),1.15+r*.3,1.5)
			view.occluders.append(bush)
		"banco":_sprite(view,model,at,level,"comum/pecas/banco-madeira.png",Vector2(48,120),1.4,1.4)
		"pedra":_sprite(view,model,at,level,"comum/pecas/pedra-"+variant+".png",Vector2(32,80),1.0,.9)
		"flores":_sprite(view,model,at,level,"comum/pecas/flores-"+variant+".png",Vector2(32,80),1.0,0.0)
		"placa-mapa":_sprite(view,model,at,level,"comum/pecas/placa-mapa-parque.png",Vector2(64,160),.9,1.2)

# Tufos de capim concentrados nas bordas (mata e trilha), raros no meio da grama.
static func _tufts(view,model) -> void:
	if OS.get_environment("KRONASTA_GEOMETRIA")=="1":return
	for v in int(model.data.h):
		for u in int(model.data.w):
			var cell:Dictionary=model.cell_at(Vector2i(u,v))
			if cell.material!="grama" or cell.get("ramp")!=null:continue
			var edge:=false
			for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				var n:Dictionary=model.cell_at(Vector2i(u,v)+d)
				if not n.is_empty() and n.material in ["bosque","terra","mato"]:edge=true
			var density:=.55 if edge else .07
			if view.area_id.begins_with("planicie-"):
				density*=.24+.76*_hash(u/3,v/3,47)
			if _hash(u,v,31)>density:continue
			var at:=Vector2(u+.2+_hash(u,v,32)*.6,v+.2+_hash(u,v,33)*.6)
			if bool(model.data.get("forest",{}).get("swamp",false)):
				if _hash(u,v,31)>(.30 if edge else .02):continue
				preload("res://scripts/overworld/swamp_structures.gd").grass(view,at,float(cell.level)*64,48+_hash(u,v,35)*12)
				continue
			_sprite(view,model,at,int(cell.level),"parque/decalques/capim-"+("a" if _hash(u,v,34)<.5 else "b")+".png",Vector2(26,44),.75+_hash(u,v,35)*.35)

static func _glint(view,model,event:Dictionary) -> void:
	var cell:Dictionary=model.cell_at(Vector2i(event.u,event.v))
	var root:=Node2D.new()
	root.position=model.project(Vector2(event.u+.5,event.v+.5),false)
	var star:=Polygon2D.new()
	var pts:=PackedVector2Array()
	for k in 8:
		var radius:=9.0 if k%2==0 else 3.0
		pts.append(Vector2.from_angle(TAU*k/8.0-PI/2)*radius+Vector2(0,-14-int(cell.get("level",0))*64))
	star.polygon=pts
	star.color=Color("ffe07a")
	root.add_child(star)
	view.actors.add_child(root)

static func _exit_columns(model) -> Array:
	var out:=[]
	for e in model.data.events:
		if e.type in ["saida","entrada"]:out.append(Vector2i(e.u,e.v))
	return out

static func _near_exit(u:int,v:int,w:int,h:int,exits:Array) -> bool:
	for e in exits:
		var inline:bool=(v<0 or v>=h) and absi(u-e.x)<=3 and ((v<0 and e.y<4) or (v>=h and e.y>h-5))
		var inrow:bool=(u<0 or u>=w) and absi(v-e.y)<=3 and ((u<0 and e.x<4) or (u>=w and e.x>w-5))
		if inline or inrow:return true
	return false

# Máscaras em baixa resolução, suavizadas: R terra (e rampas), G mata, B manchas, A mato.
static func _masks(model) -> ImageTexture:
	var w:int=int(model.data.w)
	var h:int=int(model.data.h)
	var grids:=[PackedFloat32Array(),PackedFloat32Array(),PackedFloat32Array()]
	for g in grids:g.resize(w*h)
	for i in w*h:
		var c:Dictionary=model.data.cells[i]
		grids[0][i]=1.0 if c.material=="terra" or c.get("ramp")!=null else 0.0
		grids[1][i]=1.0 if c.material=="bosque" else 0.0
		grids[2][i]=1.0 if c.material=="mato" else 0.0
	for g in grids:
		var copy:PackedFloat32Array=g.duplicate()
		for v in h:
			for u in w:
				var total:=0.0
				var weight:=0.0
				for dv in [-1,0,1]:
					for du in [-1,0,1]:
						var x:int=clampi(u+du,0,w-1)
						var y:int=clampi(v+dv,0,h-1)
						var k:=2.0 if du==0 and dv==0 else 1.0
						total+=copy[y*w+x]*k;weight+=k
				g[v*w+u]=total/weight
	# Rampa é terra inteira, sem o desfoque da borda: a subida precisa ler como caminho.
	for i in w*h:
		if model.data.cells[i].get("ramp")!=null:grids[0][i]=1.0
	var scale:=4
	var image:=Image.create(w*scale,h*scale,false,Image.FORMAT_RGBA8)
	var noise:=FastNoiseLite.new()
	noise.seed=int(model.data.w)*7+int(model.data.h)
	noise.frequency=.045
	noise.fractal_octaves=3
	for y in h*scale:
		for x in w*scale:
			var fu:=float(x)/scale-.5+.125
			var fv:=float(y)/scale-.5+.125
			var sample:=func(g:PackedFloat32Array) -> float:
				var u0:int=clampi(floori(fu),0,w-1);var v0:int=clampi(floori(fv),0,h-1)
				var u1:int=clampi(u0+1,0,w-1);var v1:int=clampi(v0+1,0,h-1)
				var tx:=clampf(fu-floorf(fu),0,1);var ty:=clampf(fv-floorf(fv),0,1)
				return lerpf(lerpf(g[v0*w+u0],g[v0*w+u1],tx),lerpf(g[v1*w+u0],g[v1*w+u1],tx),ty)
			image.set_pixel(x,y,Color(sample.call(grids[0]),sample.call(grids[1]),noise.get_noise_2d(x*.25,y*.25)*.5+.5,sample.call(grids[2])))
	return ImageTexture.create_from_image(image)
