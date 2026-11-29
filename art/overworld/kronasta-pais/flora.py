"""Sprites de chão e instrumentos de campo de Kronasta, na resolução nativa."""
from PIL import Image, ImageDraw
from territorio import OUT

DEST = OUT / 'vida'

def canvas():
    im = Image.new('RGBA', (28, 24))
    d = ImageDraw.Draw(im)
    d.ellipse((5, 19, 22, 22), fill='#213d4480')
    return im, d

def leaf(d, root, tip, shade, light):
    x, y = root
    u, v = tip
    mx, my = (x + u) // 2, (y + v) // 2
    d.polygon([root, (mx-2, my+1), tip, (mx+2, my-1)], fill=shade)
    d.line((x, y, u, v), fill=light)

def grass(d, ends, shade, light, head=None):
    for i, (u, v) in enumerate(ends):
        root = (9 + i * 2, 20 - i % 2)
        d.line([root, ((root[0] + u)//2, v+4), (u, v)], fill=shade, width=2)
        d.line((root[0], root[1]-1, u, v), fill=light)
        if head:
            d.line((u-1, v+1, u+1, v-3), fill=head, width=2)
            d.point((u, v-3), fill='#f7e2a8')

def rosette(d, ends, shade, light, flower):
    for tip in ends:
        leaf(d, (14, 20), tip, shade, light)
    for x, y in [(10, 14), (17, 11), (21, 15)]:
        d.line((14, 20, x, y), fill=shade)
        d.rectangle((x-1, y-1, x+1, y+1), fill=flower)
        d.point((x, y), fill='#ffe9be')

def build():
    DEST.mkdir(exist_ok=True)
    im, d = canvas()
    for u, v in [(4,14),(8,7),(14,4),(20,8),(24,14)]:
        d.line((14,21,u,v), fill='#628947')
        for k in range(2, 6):
            x, y = u+(14-u)*k//7, v+(21-v)*k//7
            leaf(d, (x,y), (x-4,y-2), '#346951', '#7db164')
            leaf(d, (x,y), (x+3,y-4), '#46774d', '#a0bb6c')
    im.save(DEST / 'samambaia.png')
    im, d = canvas()
    grass(d, [(4,12),(8,7),(12,9),(15,5),(19,8),(24,12)],
          '#69784d', '#a2aa62', '#dcb765')
    im.save(DEST / 'capim-dourado.png')
    im, d = canvas()
    rosette(d, [(3,17),(6,12),(12,12),(15,15),(24,14),(25,18)],
            '#49706f', '#80a5a0', '#f1e5df')
    im.save(DEST / 'saxifraga.png')
    im, d = canvas()
    d.polygon([(5,21),(8,15),(13,14),(20,17),(24,21),(14,23)],fill='#3e454e')
    d.line([(8,17),(13,15),(20,17)],fill='#786e7c',width=2)
    for tip in [(4,14),(9,7),(14,9),(19,6),(24,13)]:
        leaf(d, (14,19), tip, '#765252', '#b98266')
    im.save(DEST / 'broto-escoria.png')
    im, d = canvas()
    grass(d, [(5,12),(10,6),(12,10),(17,4),(21,8),(23,13)],
          '#405f51', '#79a16c')
    for x, y in [(9, 7), (16, 4), (20, 8)]:
        d.line((x, y, x+1, y+2), fill='#c39462', width=2)
    im.save(DEST / 'junco-florido.png')
    im, d = canvas()
    rosette(d, [(5,18),(8,12),(11,14),(14,13),(20,14),(24,15),(25,19)],
            '#497349', '#82aa5d', '#dcad54')
    im.save(DEST / 'canteiro-ipe.png')
    im, d = canvas()
    rosette(d, [(1,19),(4,14),(9,14),(10,17),(18,14),(23,16),(27,19)],
            '#4c7966', '#87ad88', '#bf85b5')
    d.line([(2,20),(8,18),(14,19),(21,18),(26,20)],fill='#618d62')
    im.save(DEST / 'salsa-praia.png')
    im, d = canvas()
    d.polygon([(8,20),(13,17),(20,19),(15,22)], fill='#647278')
    d.rectangle((12,8,15,19),fill='#314f5a')
    d.polygon([(7,6),(11,2),(20,4),(21,10),(16,13),(7,11)],fill='#243f52')
    d.polygon([(9,6),(12,4),(18,5),(18,9),(15,11),(9,10)],fill='#458293')
    d.line((10,8,16,7),fill='#a7e3d1',width=2)
    im.save(DEST / 'sinal.png')

if __name__ == '__main__':
    build()
