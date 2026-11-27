"""Bake battle sheets from approved directional art and authored combat poses."""
import json
from pathlib import Path
from PIL import Image, ImageOps, ImageFilter
from sprites.pilot_poses import battle_pose

ROOT = Path(__file__).resolve().parents[1] / "godot"
ART = ROOT / "assets/campaign"
OUT = ART / "turn-battlers"
CELL = 192
ALIASES = {"basica":"carcara", "mata":"mata-verde", "platyx-draft":"platyx"}
COMBAT = {"basica":"basic-carcara", "mata":"basic-mata-verde", "raio":"basic-raio-de-sol", "azulao":"basic-azulao"}
# One fixed palette keeps highlights, ink and shadow consistent across animation frames.
def battle_palette():
    from colorsys import hsv_to_rgb
    colors = [(24,34,54), (44,51,70), (72,77,94), (106,111,126),
              (149,155,167), (192,198,205), (224,227,226), (250,245,227)]
    for hue in range(24):
        for value, saturation in ((.30,.61),(.47,.67),(.65,.72),(.82,.74),(.95,.68),
                                  (.98,.44),(.99,.22),(.68,.31),(.48,.30),(.83,.24)):
            colors.append(tuple(round(c*255) for c in hsv_to_rgb(hue/24,saturation,value)))
    colors.extend([colors[0]]*(256-len(colors)))
    palette = Image.new("P",(1,1))
    palette.putpalette([channel for color in colors for channel in color])
    return palette

PALETTE = battle_palette()

def finish_frame(im, size):
    # Filter in premultiplied alpha so dark transparent borders cannot bleed.
    enlarged = im.convert("RGBa").resize(size,Image.Resampling.BICUBIC).convert("RGBA")
    alpha = enlarged.getchannel("A")
    color = enlarged.convert("RGB").filter(ImageFilter.MedianFilter(3))
    color = color.quantize(palette=PALETTE,dither=Image.Dither.NONE).convert("RGBA")
    color.putalpha(alpha)
    return color

def read(file):
    return json.loads((ART / file).read_text(encoding="utf-8-sig"))
def frames(path, boxes):
    with Image.open(path) as image:
        return [image.crop(box).convert("RGBA") for box in boxes]
def strip(path, rear):
    with Image.open(path) as image:
        size = image.height // 2
        return frames(path, [(x, rear*size, x+size, (rear+1)*size) for x in range(0,image.width,size)])
def combat_frames(entry, state):
    boxes = [(f["x"], f["y"], f["x"]+f["w"], f["y"]+f["h"]) for f in entry["animations"].get(state,entry["animations"]["idle"])]
    return frames(ART / entry["image"], boxes)
def bake_pilot(species, folder="duelo-piloto"):
    source = ROOT.parent / "art/creatures" / folder / (species+"-restaurado.png")
    sheet = Image.new("RGBA",(8*CELL,6*CELL))
    with Image.open(source) as atlas:
        for side in range(2):
            cell = atlas.crop((side*CELL,0,(side+1)*CELL,CELL)).convert("RGBA")
            for state in range(3):
                for i in range(8):
                    tile = battle_pose(cell,species,side,state,i)
                    sheet.paste(tile,(i*CELL,(side*3+state)*CELL))
    sheet.save(OUT/(species+".png"))

def special_back(id, state):
    kit = ROOT / "assets/overworld/kits"
    if id == "retalho-original":
        name = "walk" if state == "attack" else "idle"
        path = ART / f"retalho-v1/overworld-{name}-eight.png"
        boxes = [(64,96,128,192)]
        if name == "walk":
            boxes.append((64,288,128,384))
        return frames(path, boxes)
    if id == "eremor":
        folder = kit / "camara-do-elo-v1"
        info = json.loads((folder / "eremor-walk.json").read_text())["species"][id]
        indices = info["animations"]["move"][3]
        return frames(folder / "eremor-walk.png", [(f["x"],f["y"],f["x"]+f["w"],f["y"]+f["h"]) for f in (info["frames"][i] for i in indices)])
    path = kit / "guardioes-nordicos-v1" / (id+".png")
    with Image.open(path) as image:
        w, h = image.width//8, image.height//4
    row = 3 if state == "attack" else 2
    return frames(path,[(i*w,row*h,(i+1)*w,(row+1)*h) for i in range(8)])

def bake(id):
    if id == "azulao":
        source = ROOT.parent / "art/creatures/duelo-reservas/azulao-estudo/rasante-batalha.png"
        with Image.open(source) as sheet:
            if sheet.size != (8 * CELL, 6 * CELL):
                raise ValueError("O Rasante de Anil exige oito colunas e seis linhas")
            sheet.save(OUT / "azulao.png")
        return
    if id in ("mata","lacertubo","trinca-brasas"):
        return bake_pilot(id, "duelo-reservas")
    if id == "dobracula":
        return bake_pilot(id, "duelo-dober/dobracula-v3")
    if id in ("dobrinco","dobrim","doberman-c"):
        return bake_pilot(id, "duelo-dober/remake-v2")
    if id in ("rabbito","nozinho"):
        return bake_pilot(id)
    key = ALIASES.get(id,id)
    entry = combat.get(COMBAT.get(id,id))
    ow = animations.get(key)
    sheet = Image.new("RGBA",(CELL*4,CELL*6))
    for rear in (0,1):
        directional = ow and (rear or not entry or len(entry["animations"]["idle"]) < 2)
        poses = []
        for state in ("idle","attack","hurt"):
            if rear and not ow:
                seq = special_back(id,state)
                flip = id not in {"retalho-original","eremor"}
            elif directional:
                path = ow["walk" if state=="attack" else "idle"]
                seq = strip(ROOT/path.removeprefix("res://"),rear)
                flip = rear or reviewed.get(key,{}).get("front_faces_east",False)
            else:
                seq = combat_frames(entry,state)
                left = id in {"freyalince","juramentauro","trovabode","runalce","marenove","eremor","pipa-dragao-desatada"} or id.startswith(("mormaco-","rascunho-"))
                flip = bool(rear)==left
            line=[]
            for i in range(4):
                frame=seq[i*len(seq)//4]
                frame=frame.crop(frame.getbbox())
                line.append(ImageOps.mirror(frame) if flip else frame)
            poses.append(line)
        scale=min(166/max(im.width for line in poses for im in line),168/max(im.height for line in poses for im in line))
        for state,line in enumerate(poses):
            for i,im in enumerate(line):
                stretch=((1,.99,1.015,1),(.94,.88,1.06,1),(.93,.89,.96,1))[state][i]
                lean=((0,1,0,-1),(-5,-9,12,2),(-9,-6,-2,0))[state][i] * (1 if rear else -1)
                w,h=max(1,round(im.width*scale/stretch)),max(1,round(im.height*scale*stretch))
                im=finish_frame(im,(w,h))
                tile=Image.new("RGBA",(CELL,CELL))
                tile.paste(im,((CELL-w)//2,181-h))
                shear=lean/max(h,1)
                tile=tile.transform(tile.size,Image.Transform.AFFINE,(1,shear,-181*shear,0,1,0),Image.Resampling.NEAREST)
                sheet.paste(tile,(i*CELL,(rear*3+state)*CELL))
    sheet.save(OUT/(id+".png"))
if __name__=="__main__":
    combat=read("content.json")["combat"]
    animations=read("overworld-animations-v1/manifest.json")
    reviewed=read("overworld-v2/manifest.json")
    OUT.mkdir(exist_ok=True)
    for species in read("turn-species.json"):
        bake(species)
    import subprocess
    subprocess.run(["node",str(ROOT.parent / "tools/sprites/limpar-batalha.mjs")],check=True)
