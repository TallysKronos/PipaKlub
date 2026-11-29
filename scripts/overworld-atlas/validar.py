"""Audita independentemente arquivos finais, cobertura no atlas e correspondência entre pose e animação."""
from PIL import Image
import numpy as np
from preparar import OUT,RUNTIME,ROOT,read
from produzir import write_json

def run():
    catalog=read(OUT/'inventario.json')
    produced=read(OUT/'producao.json')
    views=read(RUNTIME/'overworld-v2/manifest.json')
    anims=read(RUNTIME/'overworld-animations-v1/manifest.json')
    legacy=read(RUNTIME/'overworld-companions.json')
    def path(uri):return ROOT/'godot'/uri.removeprefix('res://')
    assert len(catalog)==len({r.get('reutilizar',r['sprite']) for r in catalog})
    assert len({r['family'] for r in catalog})==133
    new={r['sprite'] for r in catalog if not r['existente'] and not r.get('reutilizar')}
    assert new=={p['id'] for p in produced}
    checked=0
    for row in catalog:
        key=row.get('reutilizar',row['sprite'])
        assert (key in views and path(views[key]['image']).is_file()) or (key in legacy and (RUNTIME/'overworld-companions'/(key+'.png')).is_file()),key
        if key not in new:continue
        im=Image.open(path(views[key]['image'])).convert('RGBA')
        assert im.size==(224,112)
        rest=np.asarray(im)
        assert set(np.unique(rest[:,:,3]))=={0,255}
        assert len(np.unique(rest[rest[:,:,3]!=0,:3],axis=0))<=20
        assert not np.array_equal(rest[:,:112],rest[:,112:]),key
        for action,n in [('idle',4),('walk',6)]:
            sheet=Image.open(path(anims[key][action])).convert('RGBA')
            assert sheet.size==(112*n,224)
            for v in range(2):
                original=im.crop((112*v,0,112*v+112,112))
                assert original.getbbox()[3]==100
                cells=[sheet.crop((112*i,112*v,112*i+112,112*v+112)) for i in range(n)]
                assert cells[0].tobytes()==original.tobytes(),(key,v,action)
                assert len({c.tobytes() for c in cells})>=2
                for c in cells:
                    l,t,r,b=c.getbbox()
                    assert l>0 and r<112 and t>0 and b<112,key
                    checked+=1
    result=dict(familias=len({r['family'] for r in catalog}),formas=len(catalog),novas=len(new),reaproveitadas=len(catalog)-len(new),vistas_novas=2*len(new),quadros_de_animacao_verificados=checked)
    write_json(OUT/'validacao.json',result)
    print(result)
if __name__=='__main__':run()

