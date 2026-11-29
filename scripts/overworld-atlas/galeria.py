"""Galeria local com comparação por estágio e reprodução das animações do runtime."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from preparar import ROOT, OUT, RUNTIME, STAGES, read

def main():
    data=[]
    views=read(RUNTIME/'overworld-v2/manifest.json')
    motion=read(RUNTIME/'overworld-animations-v1/manifest.json')
    for row in read(OUT/'inventario.json'):
        key=row.get('reutilizar',row['sprite'])
        asset=views.get(key)
        if asset:
            base=ROOT/'godot'/asset['image'].removeprefix('res://')
            cell=112
        else:
            base=RUNTIME/'overworld-companions'/(key+'.png')
            cell=80
        assert base.exists(),key
        def link(path):return '../../../'+path.relative_to(ROOT).as_posix()
        n=dict(id=key,n=row['name'],f=row['family'],s=STAGES[row['stage']],base=link(base),cell=cell)
        for action in ('idle','walk'):
            if key in motion:
                path=ROOT/'godot'/motion[key][action].removeprefix('res://')
                assert path.exists(),path
                with Image.open(path) as im: count=im.width//112
                n[action]=[link(path),count]
        data.append(n)
    template="""<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Soulmonsters · Sprites de overworld</title><style>*{box-sizing:border-box}body{margin:0 auto;padding:32px 5%;max-width:1480px;background:#edf2ed;color:#233b39;font:16px/1.5 system-ui}h1{font-size:2rem;margin:0 0 1rem}nav{display:flex;gap:.8rem;flex-wrap:wrap;align-items:end}label{display:grid;gap:.3rem}select,input,button{font:inherit;border:1px solid #6c817b;background:#fff;color:inherit;border-radius:5px;padding:.4rem .6rem}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:1rem}article{background:white;border-radius:8px;padding:.75rem}h2{font-size:1.05rem;margin:.3rem 0}.field{display:flex;background:#cedbcc;border-radius:5px;justify-content:center}.pose{width:112px;height:112px;image-rendering:pixelated;background-repeat:no-repeat}.meta{font-size:.85rem;color:#45635a}</style><h1>Sprites de overworld</h1><nav><label>Família<select id="family"></select></label><label>Forma<input id="search" type="search"></label><label>Movimento<select id="state"><option value="walk">Deslocamento</option><option value="idle">Repouso</option><option value="base">Pose-base</option></select></label><button id="pause">Pausar</button></nav><p id="count"></p><main></main><script>
const rows=__DATA__,q=s=>document.querySelector(s),family=q('#family'),search=q('#search'),state=q('#state'),main=q('main');
const opt=(s,v)=>new Option(s,v);family.add(opt('Todas as famílias',''));[...new Set(rows.map(r=>r.f))].sort((a,b)=>a.localeCompare(b,'pt')).forEach(f=>family.add(opt(f,f)));
const norm=s=>s.normalize('NFD').replace(/[\\u0300-\\u036f]/g,'').toLowerCase();let frames=[],active=true,t=0;
function render(){main.replaceChildren();frames=[];let list=rows.filter(r=>(!family.value||r.f===family.value)&&norm(r.n+' '+r.id).includes(norm(search.value)));q('#count').textContent=list.length+' formas · frente e costas';for(const r of list){let a=document.createElement('article'),h=document.createElement('h2'),m=document.createElement('div'),field=document.createElement('div');field.className='field';h.textContent=r.n;m.textContent=r.s+' · '+r.f;m.className='meta';const ani=r[state.value],animated=Array.isArray(ani);for(let i=0;i<2;i++){let s=document.createElement('div');s.className='pose';s.style.backgroundImage='url('+encodeURI(animated?ani[0]:r.base)+')';s.style.backgroundSize=animated?(ani[1]*112)+'px 224px':'224px 112px';s.style.backgroundPosition=animated?'0px '+(-112*i)+'px':(-112*i)+'px 0px';if(animated)frames.push([s,i,ani[1]]);field.append(s)}a.append(field,h,m);main.append(a)}}
family.value=rows[0].f;family.onchange=search.oninput=state.onchange=render;q('#pause').onclick=()=>{active=!active;q('#pause').textContent=active?'Pausar':'Reproduzir'};setInterval(()=>{if(active){t++;for(const [s,i,n] of frames)s.style.backgroundPosition=(-112*(t%n))+'px '+(-112*i)+'px'}},145);render();</script></html>"""
    (OUT/'index.html').write_text(template.replace('__DATA__',json.dumps(data,ensure_ascii=False).replace('<','\\u003c')),encoding='utf8')
    keys=['lince-de-cerco-ramo-surdilince','arriavela','salvamarra','nóino','torvolta','pontebrasa','abrineve','tesoural']
    pics=[next((r for r in data if r['id']==key or r['n'].casefold()==key),None) for key in keys]
    pics=[p for p in pics if p]
    gif=[];font=ImageFont.truetype('arial.ttf',18)
    for j in range(6):
        im=Image.new('RGB',(4*235,((len(pics)+3)//4)*148),'#cedbcc');d=ImageDraw.Draw(im)
        for i,r in enumerate(pics):
            path=OUT/r['walk'][0];x=i%4*235;y=i//4*148
            with Image.open(path) as sheet:
                for v in range(2):
                    b=(j*112,v*112,(j+1)*112,(v+1)*112)
                    crop=sheet.crop(b).convert('RGBA');im.paste(crop,(x+v*112,y),crop)
            d.text((x+115,y+119),r['n'],font=font,fill='#19372e',anchor='mt')
        gif.append(im)
    gif[0].save(OUT/'previa.gif',save_all=True,append_images=gif[1:],loop=0,duration=135)
if __name__=='__main__':main()

