"""Gera o atlas a partir da raiz do projeto. Requer Pillow, NumPy, ReportLab e PDFium."""

import json
import io
import re
import unicodedata
from collections import defaultdict
from pathlib import Path
from PIL import Image, ImageDraw
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.utils import ImageReader
from reportlab.lib.colors import HexColor
from reportlab.pdfbase.pdfmetrics import stringWidth
import pypdfium2 as pdfium

out=Path('documentation/creatures/atlas-evolutivo-v1')
art=out/'concepts'
dex=json.loads(Path('godot/assets/campaign/soul-dex.json').read_text(encoding='utf8'))
groups=defaultdict(dict)
stages=['Bebê','Criança','Jovem','Adulto']
for n in dex['entries']:
    g=n['family'] or ('Raio de Sol' if n['id']=='raio' else '')
    if n['stage'] in stages and n['id'] not in {'azulfazo-possuido','azulao-alisio','azulao-moncao'}:
        groups[g][n['id']]=(n['name'],stages.index(n['stage']))
families=['Rai / Saber','Rabbito','Azulão','Carcará','Mata Verde','Raio de Sol','Capivara aquática / Capiboia']
routes=[
 [('Rai Sombra de Asa',1,'raibroto','raivela Raipêndulo'),('Raipêndulo',2,'','raiatar Raiquadrante'),('Raiquadrante',3,'','')],
 [('Rabinó',0,'','rabbito Rabifirme'),('Rabifirme',1,'','Rabiguarda mestre-dos-fios'),('Rabiguarda',2,'','rabbito-conde-da-ultima-hora')],
 [('Azulquilha',1,'azulim','azulineo azulume')],
 [('Cararente',1,'carquim','Carafoice Caravigia'),('Carafoice',2,'basica','Caraquilha'),('Caravigia',2,'','Caratoldo'),('Caraquilha',3,'',''),('Caratoldo',3,'','')],
 [('Pegabroto',1,'brotim','Nervalume Umbrofolha'),('Nervalume',2,'mata','verdestrama'),('Umbrofolha',2,'','Copabrigo'),('Copabrigo',3,'','')],
 [('Soldebrisa',1,'solim','Solreflexo Solbaixo'),('Solmeia',2,'raio','solguarda'),('Solreflexo',2,'raio','solguarda'),('Solbaixo',2,'','Solescolta'),('Solescolta',3,'','')],
 [('Dobramaré',1,'gotim','capiboia-condutor capiboia-contensor')]
]
def slug(s):
    return re.sub('[^a-z0-9]+','-',unicodedata.normalize('NFKD',s).encode('ascii','ignore').decode().lower()).strip('-')
notes=[
 'Entrelaço em separado: Raiatar e Arauto da Tempestade, da família Rabbito, dão origem a Entreflor.',
 'Adotado o estágio jovem do chart para Mestre dos Fios. A campanha também o registra como adulto. Rabbitknight é uma configuração.',
 'Alísio, Monção e a via do Chifre de Zokk são especiais. A possessão de Azulfazo pertence à história de Gollia.',
 'Cararente abre duas rotas: mergulho com quilha peitoral ou vigia com asas de toldo.',
 'Verdestrama já é a adulta inseto-fada rapieira. O novo ramo de abrigo termina em Copabrigo.',
 'Solbaixo protege parceiros pequenos. Solescolta amadurece essa guarda com dois escudos de tamanhos diferentes.',
 'Dobramaré explora travessia e controle. Capibaluarte e o Herdeiro de Ghinues têm condições especiais em estudo.'
]
edges=defaultdict(list)
for e in dex['edges']:
    if e['kind'] not in ('reweaving','campaign'):continue
    a,b=e['from'],e['to']
    if b=='raio-de-sol-crianca':b='raio'
    if a=='raio-de-sol-crianca':a='raio'
    for g,nodes in groups.items():
        if a in nodes and b in nodes and (a,b,False) not in edges[g]: edges[g].append((a,b,False))
groups[families[1]]['mestre-dos-fios']=('Mestre dos Fios',2)
groups[families[0]]['rai']=('Rai',1)
for g,items in zip(families,routes):
    for name,stage,parents,children in items:
        key=slug(name)
        groups[g][key]=(name,stage)
        for a in parents.split(): edges[g].append((a,key,True))
        for b in children.split():edges[g].append((key,slug(b),True))
newids={(g,slug(n)) for g,rows in zip(families,routes) for n,*_ in rows}
pages=families+sorted(g for g,ns in groups.items() if g and g not in families and edges[g] and len(ns)>1)
W,H=1260,870
pdf_data=io.BytesIO()
pdf=Canvas(pdf_data,pagesize=(W,H))
pdf.setTitle('Soulmonsters | Atlas das famílias')
def ink(color):pdf.setFillColor(HexColor(color))
def label(x,y,t,size=15,bold=False,color='#23352f',align='left'):
    ink(color);font='Helvetica-Bold' if bold else 'Helvetica';pdf.setFont(font,size)
    getattr(pdf,{'left':'drawString','center':'drawCentredString','right':'drawRightString'}[align])(x,y,t)
concept_library = Path('art/creatures/soulsmonsters concept art')
concept_aliases = {
    'basica': 'carcara',
    'mata': 'mata-verde',
    'raio': 'raio-de-sol-crianca',
    'marivela-alvorraia': 'alvorraia--raivela',
    'caramastro-bisao': 'caramastro--caramastro',
    'brotim-cervarco': 'cervarco-family-v1--brotim',
    'lequeiro': 'lequeiro-v2',
    'doberman-c': 'dober',
    'vespergume': 'vespergume-folha-concept-v2',
}
art_sources = {}
# Algumas pranchas têm várias poses coloridas próximas à arte principal.
hero_regions = {
    'fiapim': [(20,109),(577,109),(577,752),(20,752)],
    'cacaulento': [(0,0),(923,0),(923,201),(645,213),(645,565),(0,565)],
    'cacaurama': [(0,0),(805,0),(805,113),(736,127),(701,390),(665,515),(0,515)],
    'preguicau-adult': [(0,0),(704,0),(704,129),(620,209),(601,528),(528,646),(0,646)],
}

def concept_crop(im):
    from PIL import ImageFilter
    import numpy as np

    rgb = im.convert('RGB').resize((384, 256), Image.Resampling.LANCZOS)
    pixels = np.asarray(rgb)
    light = pixels.max(axis=2)
    colored = (light - pixels.min(axis=2)) >= 24
    ink = pixels.min(axis=2) < 183
    mask = Image.fromarray(((colored & (light < 252)) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(13))
    best_score, best_box = 0, None
    while (bounds := mask.getbbox()):
        left, top, right, bottom = bounds
        segment = np.asarray(mask)[top:bottom]
        y, x = np.argwhere(segment == 255)[0]
        ImageDraw.floodfill(mask, (int(x), int(y + top)), 128)
        region = mask.point(lambda v: 255 if v == 128 else 0)
        mask.paste(0, mask=region)
        box = region.getbbox()
        w, h = box[2]-box[0], box[3]-box[1]
        if w < 22 or h < 22:
            continue
        marked = np.asarray(region) > 0
        score = np.count_nonzero(colored & marked) + .22 * np.count_nonzero(ink & marked)
        if score > best_score:
            best_score, best_box = score, box
    if best_box is None:
        raise ValueError('No hero art on concept sheet')
    x0,y0,x1,y1 = best_box
    return im.crop((max(0,x0*4-12),max(0,y0*4-12),min(im.width,x1*4+12),min(im.height,y1*4+12)))

def picture(k,g):
    fresh = (g,k) in newids
    path = (art if fresh else concept_library) / (concept_aliases.get(k,k)+'.png')
    with Image.open(path) as source:
        im = source.convert('RGBA')
    art_sources[g,k] = path.as_posix()
    if not fresh and k in hero_regions:
        mask = Image.new('L',im.size)
        ImageDraw.Draw(mask).polygon(hero_regions[k],fill=255)
        im = Image.composite(im,Image.new('RGBA',im.size,'white'),mask).crop(mask.getbbox())
    elif not fresh:
        im = concept_crop(im)
    elif box := im.getbbox():
        im = im.crop(box)
    return im

for page,g in enumerate(pages):
    ns=groups[g];cols=[[k for k in ns if ns[k][1]==i] for i in range(4)]
    pdf.bookmarkPage('page'+str(page));pdf.addOutlineEntry(g,'page'+str(page))
    label(44,827,'SOULMONSTERS     /     ATLAS DE REMONTAS',13,True,'#297364')
    label(44,773,g,38,True)
    label(1215,818,f'{page+1:03}   /   {len(pages):03}',14,False,'#526963','right')
    pdf.setStrokeColor(HexColor('#b8c6c0'));pdf.line(44,752,1216,752)
    coords={}; cw=221
    for j,col in enumerate(cols):
        x=51+j*311
        label(x,721,['I   CAFIFA','II   PIPA','III   ARRAIA','IV   PANDORGA'][j],17,True)
        label(x,699,stages[j],13,False,'#63736d')
        h=min(211,590/max(1,len(col))-12)
        for i,k in enumerate(col):
            y=386+(len(col)/2-i-.5)*(h+13)
            coords[k]=(x,y,h)
    valid=[(a,b,n) for a,b,n in edges[g] if a in ns and b in ns and ns[b][1]==ns[a][1]+1]
    for a,b,n in valid:
        x,y,h=coords[a];xx,yy,_=coords[b]
        idx=cols[ns[a][1]].index(a);lane=x+cw+16+idx*10
        pdf.setStrokeColor(HexColor('#168678' if n else ['#414f51','#6c6681','#73654c','#435d71'][idx%4]));pdf.setLineWidth(1.8);pdf.setDash([4,3] if n else [])
        p=pdf.beginPath();p.moveTo(x+cw,y);p.lineTo(lane,y);p.lineTo(lane,yy);p.lineTo(xx,yy);pdf.drawPath(p)
    pdf.setDash([])
    for k,(x,y,h) in coords.items():
        name,stage=ns[k];fresh=(g,k) in newids
        pdf.setStrokeColor(HexColor('#168678' if fresh else '#465550'));pdf.setLineWidth(1.3);ink('#ffffff')
        pdf.roundRect(x,y-h/2,cw,h,5,fill=1,stroke=1)
        im=picture(k,g);iw,ih=im.size;scale=min((cw-20)/iw,(h-39)/ih)
        # Preserve full crop resolution for PDF zoom with compact compression for opaque art.
        source = im
        if not fresh:
            source = io.BytesIO()
            white = Image.new('RGB',im.size,'white')
            white.paste(im,mask=im.getchannel('A'))
            white.save(source,format='JPEG',quality=94,subsampling=0)
            source.seek(0)
        pdf.drawImage(ImageReader(source),x+(cw-iw*scale)/2,y-h/2+32+(h-39-ih*scale)/2,iw*scale,ih*scale,mask='auto')
        name=re.sub(r'^(Adulto de [BC]|[BC]) — ','',name);size=14
        while stringWidth(name,'Helvetica-Bold',size)>cw-10:size-=.5
        label(x+cw/2,y-h/2+11,name,size,True,align='center')
    small='Linha contínua: rota registrada     ·     Linha tracejada e moldura verde: proposta de design'
    label(44,52,small,13,True,'#297364')
    extra=notes[page] if page<len(notes) else 'Estágios com arte e ligações entre estágios consecutivos, conforme os registros da Dex.'
    label(44,30,extra,13)
    pdf.showPage()
pdf.save()
doc=pdfium.PdfDocument(pdf_data.getvalue())
assert len(doc)==len(pages)
for i,g in enumerate(pages):
    folder=out if i<len(families) else out/'acervo'
    folder.mkdir(exist_ok=True)
    page = doc[i]
    bitmap = page.render(scale=2)
    bitmap.to_pil().save(folder/(slug(g)+'.png'))
    bitmap.close()
    page.close()
doc.close()
(out/'Atlas das familias.pdf').write_bytes(pdf_data.getvalue())
manifest=[]
for g in pages:
    ns=groups[g]
    links=[dict(origem=a,destino=b,proposta=p) for a,b,p in edges[g] if a in ns and b in ns and ns[b][1]==ns[a][1]+1]
    manifest.append(dict(familia=g,formas=[dict(id=k,nome=v[0],estagio=stages[v[1]],arte_nova=(g,k) in newids, imagem=art_sources[g,k]) for k,v in ns.items()],ligacoes_ilustradas=links))
(out/'rotas.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf8')
print(len(pages),'folhas;',len(newids),'novos concepts')



