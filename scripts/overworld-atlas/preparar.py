"""Prepara a fila de arte a partir das 133 pranchas, mantendo identidades por família."""
import json
import sys
from collections import Counter
from pathlib import Path
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
ATLAS = ROOT / 'documentation/creatures/atlas-evolutivo-v1'
TMP = ROOT / 'tmp/overworld-atlas'
OUT = ROOT / 'art/creatures/overworld-atlas-ramificado'
RUNTIME = ROOT / 'godot/assets/campaign'
sys.path.insert(0,str(ATLAS/'ramificacoes'))
from montar import slug, hero, clean, STAGES, read, trim

def add(rows,family,ident,name,stage,im,source):
    rows.append(dict(family=family,id=ident,name=name,stage=stage,art=im,source=source.relative_to(ROOT).as_posix()))

def collect():
    rows=[]
    for family in read(ATLAS/'ramificacoes/charts.json'):
        path=ATLAS/'ramificacoes'/family['arquivo']
        with Image.open(path) as page:
            for s in range(4):
                col=[n for n in family['formas'] if n['stage']==s]
                step=min(460,910/max(len(col),1))
                h=int(min(390,step-20));x=60+s*516
                for i,n in enumerate(col):
                    y=int(744+(i-(len(col)-1)/2)*step)-h//2
                    art=trim(page.crop((x+5,y+8,x+414,y+h-72)))
                    add(rows,family['familia'],n['id'],n['name'],s,art,path)
    for g in read(ATLAS/'rotas.json')[:7]:
        for n in g['formas']:
            path=ROOT/n['imagem']
            add(rows,g['familia'],n['id'],n['nome'],STAGES.index(n['estagio']),hero(path),path)
    for key,main in read(ATLAS/'guardioes/linhagens.json').items():
        extra=read(ATLAS/'guardioes/ramos.json')[key]['names']
        names=[main['names'][0],main['names'][1],extra[0],main['names'][2],*extra[1:3],main['names'][3],*extra[3:]]
        path=ATLAS/'guardioes'/(key+'-chart.png')
        with Image.open(path) as im:
            for name,stage,cy in zip(names,[0,1,1,2,2,2,3,3,3],[693,488,852,370,693,1016,370,693,1016]):
                x=[58,516,974,1432][stage]
                add(rows,main['title'],slug(name),name,stage,trim(im.crop((x+7,cy-137,x+396,cy+95))),path)
    glacials={
        'aurorastro':'Lumim Guiavela Breuvela aurorastro-jovem Vultocauda Toldalva aurorastro-guardia-das-rotas-da-aurora Penumbrel Clarabrigo',
        'brancofaro':'Nivim Faronó Sondurso brancofaro-jovem Farejaneve Cavabruma Brancofaro Escuturso Portaneve',
        'marfenda':'Borbulim Presilha Lastroca marfenda-jovem Rentefole Farolmar Marfenda Ancoroca Sinalmar',
        'singravel':'Quilim Talhonda Velequim singravel-jovem Rasamar Contravela singravel-cavaleiro-da-alvorada-austral Tesoural Guardaeste'}
    # Centers and safe illustration windows, in a normalized 500 x 325 view.
    layouts=[
      [(49,168,39,50),(153,119,44,37),(154,225,44,33),(276,116,51,37),(276,186,53,30),(276,263,53,36),(410,112,64,41),(410,187,63,30),(411,262,64,37)],
      [(47,177,34,30),(143,125,45,29),(143,220,45,32),(265,99,52,32),(265,174,52,30),(265,249,52,30),(399,99,57,32),(399,174,57,30),(399,249,57,30)],
      [(49,182,35,23),(149,122,39,31),(149,230,39,28),(263,96,48,32),(263,178,48,27),(263,254,49,33),(403,93,60,34),(403,178,60,28),(403,252,60,36)],
      [(49,180,36,30),(143,132,41,28),(143,230,42,31),(263,95,51,31),(263,174,51,27),(263,254,50,29),(405,97,58,34),(405,170,58,30),(405,250,58,36)]]
    for (key,names),layout in zip(glacials.items(),layouts):
        path=ATLAS/'glaciais'/(key+'.png')
        with Image.open(path) as im:
            for name,s,(x,y,w,h) in zip(names.split(),[0,1,1,2,2,2,3,3,3],layout):
                box=tuple(round(v*k) for v,k in zip((x-w,y-h,x+w,y+h),(im.width/500,im.height/325)*2))
                add(rows,key.capitalize(),slug(name),name,s,trim(im.crop(box)),path)
    return rows

def main():
    TMP.mkdir(parents=True,exist_ok=True);OUT.mkdir(parents=True,exist_ok=True)
    runtime=read(RUNTIME/'overworld-v2/manifest.json')
    legacy=read(RUNTIME/'overworld-companions.json')
    baseline=read(OUT/'inventario.json') if (OUT/'inventario.json').exists() else None
    existing={r['sprite'] for r in baseline if r['existente']} if baseline else set(runtime)|set(legacy)
    rows=collect()
    duplicates=Counter(r['id'] for r in rows)
    aliases={'basica':'carcara','mata':'mata-verde','platyx-draft':'platyx'}
    queue=[];records=[]
    for row in rows:
        art=row.pop('art');key=row['id']
        if duplicates[key]>1:
            if key=='dobramare' and row['family'].startswith('Boto'): pass
            else:key=slug(row['family'])+'--'+key
        key=aliases.get(key,key)
        row.update(sprite=key,existente=key in existing)
        if not row['existente']:
            row.update(lote=len(queue)//8,slot=len(queue)%8)
            queue.append(art)
            historical={'araruna':'araruna-memoria','caimbira':'caimbira-memoria','tamoata':'tamoata-memoria','javali-de-biscoito':'javali-biscoito'}
            if key in historical and historical[key] in runtime:
                row['reutilizar']=historical[key]
        records.append(row)
    assert len({r['sprite'] for r in records})==len(records)
    for start in range(0,len(queue),8):
        sheet=Image.new('RGB',(1280,640),'white')
        for j,art in enumerate(queue[start:start+8]):
            ob=ImageOps.contain(art.convert('RGB'),(300,296))
            sheet.paste(ob,(j%4*320+(320-ob.width)//2,j//4*320+(320-ob.height)//2))
        sheet.save(TMP/f'ref-{start//8:03}.jpg',quality=96)
    (OUT/'inventario.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf8')
    print(len(records),'formas',len(queue),'novas',len(set(r['family'] for r in records)),'famílias')
if __name__=='__main__':main()

