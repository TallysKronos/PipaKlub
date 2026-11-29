extends RefCounted

const PALETTE := {
	"planicie": Color("#9cb967"), "bosque": Color("#537850"),
	"montanha": Color("#89936c"), "geleira": Color("#bddce0"),
	"vulcao": Color("#65575b"), "caverna": Color("#727675"), "lago": Color("#668a64")
}
const WATER := Color("#3a9ba7")
const LAVA := Color("#ee7d45")

const GROVE := "res://assets/overworld/bacia-do-primeiro-vento/copas/"
const KITS := "res://assets/overworld/kits/"
# Height in world units, occupied image height, foot row (normalized).
const PIECES := {
	"oak":[GROVE+"copa-0",3.6,.94,.945],
	"oak_b":[GROVE+"copa-1",3.3,.94,.94],
	"old":[GROVE+"copa-2",4.3,.94,.95],
	"pine":["gelo-v1/pecas/pinheiro",3.6,.94,.97],
	"reed":["veredas/pecas/capim-margem",.73,.79,.925],
	"flower":["comum/pecas/flores-azul",.45,.25,.82],
	"crystal":["cavernas-cristal-v1/pecas/cristal-pequeno",1.1,.93,.95],
	"windsock":["planicies-v1/pecas/biruta",3.2,.95,.965]
}

static func shade(cell: Dictionary, u: int, v: int) -> Color:
	var patch := sin(u*.22+cos(v*.21)*2.6)*.04+sin(v*.28-u*.15)*.03
	var base: Color = PALETTE[cell.biome]
	if cell.biome=="geleira":
		base = Color("#82b8ca").lerp(Color("#d5e3e6"),smoothstep(-.6,.48,sin(v*.42+u*.26)+cos(v*.23-u*.47)*.5))
	if cell.biome=="vulcao": base=Color("#513e4c").lerp(Color("#a27063"),smoothstep(-.5,.75,sin(u*.25+v*.4)))
	var trail := Color("#d3ae78")
	if cell.biome in ["geleira","montanha","caverna"]: trail=base.lerp(Color("#93948c"),.55)
	if cell.biome=="vulcao": trail=Color("#8a665d")
	return base.lerp(trail,smoothstep(.12,.82,float(cell.path))*.97).lightened(patch)

static func add_flora(parent: Node3D, props: Array, height_at: Callable) -> void:
	var groups := {}
	var all_props := props.duplicate()
	all_props.append({"type":"biruta","u":25.4,"v":76.2,"biome":"planicie","scale":1.,"r":0.})
	for p: Dictionary in all_props:
		var kind: String
		match p.type:
			"arvore": kind=["oak","old","oak_b"][int(p.r*5)%3]
			"pinheiro": kind="pine" if p.biome=="geleira" else "old"
			"cristal":
				if p.biome=="vulcao": continue
				kind="crystal"
			"rocha","fumaca": continue
			"flor": kind="flower"
			"biruta": kind="windsock"
			_: kind="reed"
		if not groups.has(kind): groups[kind]=[]
		groups[kind].append(p)
	for kind: String in groups:
		var piece: Array=PIECES[kind]
		var tex: Texture2D=load(("" if str(piece[0]).begins_with("res://") else KITS)+str(piece[0])+".png")
		var height: float=piece[1]/piece[2]
		var quad := QuadMesh.new()
		quad.size=Vector2(height*tex.get_width()/tex.get_height(),height)
		quad.center_offset.y=height*(float(piece[3])-.5)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture=tex
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold=.47
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		quad.material=mat
		var batch := MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=quad
		batch.instance_count=groups[kind].size()
		var orientation := Basis.looking_at(-Vector3(24,29,24).normalized(),Vector3.UP)
		for i in batch.instance_count:
			var p: Dictionary=groups[kind][i]
			var basis := orientation.scaled_local(Vector3.ONE*float(p.scale))
			var at := Vector3(p.u,height_at.call(p.u,p.v)+.045,p.v)
			batch.set_instance_transform(i,Transform3D(basis,at))
		var instance := MultiMeshInstance3D.new()
		instance.multimesh=batch
		parent.add_child(instance)
