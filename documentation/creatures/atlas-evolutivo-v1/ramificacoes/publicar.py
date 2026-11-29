"""Publica as pranchas do atlas em PDF e um índice com os PNGs originais."""
import io
from pathlib import Path
from html import escape
from urllib.parse import quote
from PIL import Image
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen.canvas import Canvas
from montar import ATLAS,DEST,read,slug

def main():
    placas=[]
    for g in read(ATLAS/'rotas.json')[:7]:
        placas.append((g['familia'],ATLAS/(slug(g['familia'])+'.png')))
    for g in ('Trovareta','Rabiolava','Glacerol','Tufanocorte'):
        placas.append((g,ATLAS/'guardioes'/(slug(g)+'-chart.png')))
    for g in ('Aurorastro','Brancofaro','Marfenda','Singravel'):
        placas.append((g,ATLAS/'glaciais'/(slug(g)+'.png')))
    placas.extend((row['familia'],DEST/row['arquivo']) for row in read(DEST/'charts.json'))
    placas.sort(key=lambda e:slug(e[0]))
    assert len(placas)==len(set(p for _,p in placas))==133
    target=ATLAS/'Atlas ramificado.pdf'
    pdf=Canvas(str(target),pageCompression=1)
    pdf.setTitle('Soulmonsters · Atlas ramificado')
    links=[]
    for i,(name,path) in enumerate(placas):
        with Image.open(path) as im:
            im=im.convert('RGB');w,h=im.size
            jpg=io.BytesIO();im.save(jpg,'JPEG',quality=91,subsampling=0);jpg.seek(0)
            pdf.setPageSize((w/2,h/2))
            key=f'familia-{i}'
            pdf.bookmarkPage(key)
            pdf.addOutlineEntry(name,key)
            pdf.drawImage(ImageReader(jpg),0,0,w/2,h/2)
            pdf.showPage()
        links.append(f'<li><a href="{quote(path.relative_to(ATLAS).as_posix())}">{escape(name)}</a> <small>p. {i+1}</small></li>')
    pdf.save()
    (ATLAS/'Indice ramificado.html').write_text("""<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Atlas ramificado · Soulmonsters</title><style>body{font:18px/1.6 system-ui;color:#263c36;background:#f8f9f5;max-width:1040px;margin:48px auto;padding:0 26px}h1{line-height:1.1}ol{columns:3 260px;column-gap:52px}li{break-inside:avoid;padding:3px 0}a{color:#1c6256}small{color:#666;white-space:nowrap}</style><h1>Atlas ramificado dos Soulmonsters</h1><p>133 famílias · <a href="Atlas%20ramificado.pdf">Abrir atlas em PDF</a></p><p>Escolha uma família para abrir sua prancha em resolução original. As novas rotas são propostas de design.</p><ol>"""+''.join(links)+'</ol></html>',encoding='utf8')
    import pypdfium2 as pdfium
    doc=pdfium.PdfDocument(target)
    assert len(doc)==len(placas)
    doc.close()
    print(len(placas),'páginas', target.stat().st_size,'bytes')

if __name__=='__main__':main()

