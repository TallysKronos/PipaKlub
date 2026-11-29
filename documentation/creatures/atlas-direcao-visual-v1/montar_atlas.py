"""Monta as pranchas a partir dos concepts existentes. Requer Pillow."""
from pathlib import Path
from html import escape
import json
import re
from PIL import Image, ImageDraw, ImageFont, ImageChops

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
ART = REPO / "art/creatures"
ALIASES = {
    "@carcara": REPO / "art/soulgen/keys/carcara/pose.png",
    "@flautrevo": REPO / "art/soulgen/keys/flautrevo/color-rig-v2/preview.png",
    "@hiponilo": ART / "laboratorio-1000/redesign/hiponilo-estilo.png",
    "@jubanevoa": ART / "laboratorio-1000/redesign/SM-0002.png",
}
FONT = Path("C:/Windows/Fonts")
PAGES = json.loads((HERE / "atlas.json").read_text(encoding="utf8"))
DETAILS = [
    ("Vareta e membrana", "A vareta sustenta a vela. A membrana acompanha o arco da estrutura sob carga.", "flautrevo/color-rig-v2/wingNear.png"),
    ("Rabiola e nó", "A linha recebe tensão do corpo. Nós e terminais indicam para onde ela puxa.", "hiponilo/color-rig-v2/tail.png"),
    ("Armação e encaixe", "A borda da vela recebe travessas e se conecta a uma massa maior, deixando espaço para dobrar.", "hiponilo/color-rig-v2/sail.png"),
]
def font(size, bold=False):
    return ImageFont.truetype(str(FONT / ("segoeuib.ttf" if bold else "segoeui.ttf")), size)
def wrap(draw, text, xy, width, size, color="#243444"):
    x, y = xy
    face = font(size)
    line = ""
    for word in text.split():
        candidate = (line + " " + word).strip()
        if draw.textlength(candidate,font=face)>width and line:
            draw.text((x,y),line,font=face,fill=color)
            line = word
            y += size+7
        else:
            line = candidate
    draw.text((x,y),line,font=face,fill=color)
    return y + size + 7
def asset(key):
    return ALIASES[key] if key.startswith("@") else ART / key
def art_layer(path, size):
    im = Image.open(path).convert("RGBA")
    alpha = im.getchannel("A")
    box = alpha.getbbox()
    if alpha.getextrema()[0]==255:
        rgb = im.convert("RGB")
        delta = ImageChops.difference(rgb, Image.new("RGB", rgb.size, rgb.getpixel((0,0))))
        box = delta.convert("L").point(lambda p:255 if p>28 else 0).getbbox() or box
    im = im.crop(box)
    if path.name=="pose.png":
        im = im.resize((im.width*5,im.height*5),Image.Resampling.NEAREST)
    im.thumbnail(size, Image.Resampling.LANCZOS)
    return im
def paste(canvas,path,rect):
    x,y,w,h=rect
    im=art_layer(path,(w,h))
    canvas.paste(im,(x+(w-im.width)//2,y+(h-im.height)//2),im)
def board(page):
    png = Image.new("RGB",(1440,1130),"#f3f0e7")
    draw = ImageDraw.Draw(png)
    draw.rectangle((0,0,1440,132),fill="#14232e")
    draw.text((35,16),"SOULMONSTERS  /  "+page["kind"].upper(),font=font(19,True),fill="#9cdfcf")
    draw.text((34,45),page["title"],font=font(49,True),fill="white")
    draw.text((36,143),page["examples"],font=font(23,True),fill="#354e53")
    clean=Image.new("RGB",(1536,1024),"white")
    for i,key in enumerate(page["arts"]):
        x=28+i*466
        draw.rounded_rectangle((x,192,x+452,546),radius=12,fill="white")
        paste(png,asset(key),(x+10,198,432,341))
        paste(clean,asset(key),(i*512+18,44,476,570))
    for i,(label,note) in enumerate(zip(["Corpo e expressão","Estrutura de pipa","Placas e articulações","Ação e maturidade"],page["notes"])):
        x=36+(i%2)*700;y=567+(i//2)*142
        draw.text((x,y),label,font=font(26,True),fill="#14232e")
        wrap(draw,note,(x,y+38),655,22)
    draw.rectangle((0,867,1440,1130),fill="#dfeae1")
    draw.text((36,881),"BENCHMARK DIGIMON",font=font(20,True),fill="#203d3b")
    for i,(label,slug,note) in enumerate(page["refs"]):
        x=36+i*700
        draw.text((x,920),label,font=font(26,True),fill="#14232e")
        wrap(draw,note,(x,961),654,22)
    draw.text((36,1083),"45% criatura  ·  45% pipa viva  ·  10% acabamento pixel e mangá",font=font(21,True),fill="#263a40")
    # Three shared examples of materials, separated from the complete characters.
    for i,(_,_,path) in enumerate(DETAILS):
        paste(clean,REPO/"art/soulgen/keys"/path,(i*512+58,651,396,317))
    png.save(HERE/(page["id"]+".png"),optimize=True)
    clean.save(HERE/(page["id"]+"-comfy.png"),optimize=True)
def components():
    armor=art_layer(ART/"coruja-balanca/concept-v1/concept.png",(1024,1024))
    def crop(im,box):
        return im.crop(tuple(round(n*(im.width if i%2==0 else im.height)) for i,n in enumerate(box)))
    pieces=[
        ("Capacete e face","A testa e os sulcos do visor seguem a forma da cabeça.",crop(armor,(.47,.21,.70,.43))),
        ("Peitoral e ombreira","As placas se sobrepõem sem ocupar a junta do braço.",crop(armor,(.40,.32,.91,.63))),
        ("Greva e apoio","A abertura abaixo da greva deixa o pé flexionar.",crop(armor,(.55,.74,.90,1))),
    ]
    pieces += [(name,note,art_layer(REPO/"art/soulgen/keys"/path,(540,500))) for name,note,path in DETAILS]
    annotated=Image.new("RGB",(1440,1024),"#f3f0e7")
    clean=Image.new("RGB",(1440,1024),"white")
    d=ImageDraw.Draw(annotated)
    d.rectangle((0,0,1440,105),fill="#14232e")
    d.text((32,22),"Peças e encaixes",font=font(48,True),fill="white")
    for i,(name,note,im) in enumerate(pieces):
        x=i%3*480;y=i//3*450+109
        d.rounded_rectangle((x+15,y+10,x+465,y+432),radius=10,fill="white")
        im.thumbnail((424,300))
        annotated.paste(im,(x+(480-im.width)//2,y+21+(300-im.height)//2),im)
        clean.paste(im,(x+(480-im.width)//2,i//3*512+(512-im.height)//2),im)
        d.text((x+30,y+330),name,font=font(23,True),fill="#14232e")
        wrap(d,note,(x+30,y+366),408,19)
    annotated.save(HERE/"pecas.png",optimize=True)
    clean.save(HERE/"pecas-comfy.png",optimize=True)
def index():
    links="".join(f'<a href="#{p["id"]}">{escape(p["title"])}</a>' for p in PAGES)
    parts="".join(f'<li><strong>{escape(name)}</strong> · {escape(note)}</li>' for name,note,_ in DETAILS)
    cards=[]
    for page in PAGES:
        id=page['id']
        refs="".join(f'<li>{escape(note)} <a href="https://digimon.net/reference_en/detail.php?directory_name={slug}">{escape(name)} · Digimon Encyclopedia ↗</a></li>' for name,slug,note in page['refs'])
        checks="".join(f'<li>{escape(n)}</li>' for n in page['notes'])
        cards.append(f'<article id="{id}"><small>{escape(page["kind"])}</small><h2>{escape(page["title"])}</h2><img src="{id}.png" loading="lazy" alt="Prancha {escape(page["title"])}"><div class="downloads"><a href="{id}.png" download>Prancha PNG ↓</a><a href="{id}-comfy.png" download>Referência para ComfyUI ↓</a></div><details><summary>Construção e referências</summary><ol>{checks}</ol><ul>{refs}</ul></details></article>')
    html='''<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Atlas visual dos Soulmonsters</title><style>
    *{box-sizing:border-box}body{margin:0;background:#131e26;color:#eeeae0;font:17px/1.55 system-ui}main{max-width:1200px;margin:auto;padding:clamp(16px,4vw,48px)}h1{font:700 clamp(40px,6vw,78px)/1 Georgia;margin:.45em 0}p{max-width:75ch}nav,.downloads{display:flex;flex-wrap:wrap;gap:9px}a{color:#bef6e2}nav a,.downloads a{padding:.48rem .75rem;border:1px solid #637d7b;border-radius:5px;text-decoration:none}a:hover,a:focus-visible{background:#32565b}article{margin:38px 0;padding-top:16px;border-top:1px solid #698180}h2{margin:0 0 14px;font:700 34px Georgia}small{color:#b9c5b8}img{display:block;width:100%;border-radius:6px;margin:0 0 14px}summary{cursor:pointer}details{margin-top:13px}li{margin:.48em 0}
    </style><main><h1>Atlas visual dos Soulmonsters</h1><p>Compare famílias e estágios. Cada prancha reúne arte do projeto, construção, comportamento e leitura de casos da Digimon Encyclopedia. O PNG para o ComfyUI reúne somente as amostras do projeto, sem letras.</p>'''
    html+=f'<nav>{links}</nav><h2 style="margin-top:32px">Como usar</h2><p>Escolha uma prancha por anatomia e use a de estágio para escrever a maturidade. Para o ComfyUI, comece com uma prancha visual, um brief anatômico e a mesma seed num teste sem imagem. Use a prancha como guia de acabamento. Se a saída repetir peças ou a composição da folha, volte ao brief sem imagem e use a folha na revisão visual. As peças da faixa inferior são exemplos de construção compartilhados.</p><ul>{parts}</ul>'
    html+='<article id="pecas"><small>Construção</small><h2>Peças e encaixes</h2><img src="pecas.png" alt="Capacete, peitoral, greva, vareta, rabiola e armação ampliados"><div class="downloads"><a href="pecas.png" download>Prancha PNG ↓</a><a href="pecas-comfy.png" download>Referência só de peças para ComfyUI ↓</a></div></article>'
    html+="".join(cards)+"</main></html>"
    (HERE/"index.html").write_text(html,encoding="utf8")
for page in PAGES:
    board(page)
components()
index()
print(f"{len(PAGES)+1} pranchas anotadas e {len(PAGES)+1} referências para ComfyUI.")
