"""Recorta poses de campanha pelo mesmo pivô durante o ciclo inteiro."""
from PIL import Image, ImageDraw
from math import sin, tau

# espécie, escala da silhueta, centro do território, ambiente
HABITATS=[
    ('mormaco',58,15.7,28.1,True),('capiboia-condutor',32,12.9,30.2,True),
    ('braseco',24,27.1,16.8,False),('alvaneve',26,24.8,3.4,False),
    ('caravento',29,19.1,7.4,False),('dirum',23,23.2,27.8,False),
    ('folhante',24,5.2,8.6,False),('brotim',22,4.2,22.7,False),
]

def build(out, campaign):
    for name,height,u,v,swims in HABITATS:
        source=Image.open(campaign/name/'idle.png').convert('RGBA')
        side=source.height//2;count=source.width//side
        raw=[source.crop((i*side,0,(i+1)*side,side)) for i in range(count)]
        boxes=[im.getbbox() for im in raw]
        box=(min(b[0] for b in boxes),min(b[1] for b in boxes),max(b[2] for b in boxes),max(b[3] for b in boxes))
        w=round(height*(box[2]-box[0])/(box[3]-box[1]))
        cut=round(height*.79) if swims else height
        fw=w+14;fh=cut+9;sheet=Image.new('RGBA',(fw*8,fh))
        for i in range(8):
            im=Image.new('RGBA',(fw,fh));d=ImageDraw.Draw(im)
            wave=round(sin(i*tau/8))
            if swims:
                d.ellipse((2-wave,cut-3,fw-3+wave,cut+4),fill='#42939d',outline='#8cc7c1')
            else:d.ellipse((w*.23+6,cut-2,w*.83+6,cut+2),fill=(56,62,55,90))
            frame=raw[i*count//8].crop(box).resize((w,height),Image.Resampling.NEAREST)
            im.alpha_composite(frame.crop((0,0,w,cut)),(7,1+wave if swims else 0))
            if swims:
                d.arc((4,cut-2,fw-5,cut+3),10,142,fill='#c0e4d6',width=2)
            sheet.paste(im,(fw*i,0))
        sheet.save(out/(name+'.png'))

