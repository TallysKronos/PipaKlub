"""Perfis de escarpa. Coordenadas locais: extensão, saliência e fração da queda."""
import math
from forms import Form
BANDS={
 'planicie':('82944d','ad966c','93836a','786d5c','615f51'),
 'caverna':('777881','7f8191','68697d','585e71','41495e'),
 'vulcao':('85776f','736778','65586a','51485b','483f52'),
 'serra-gelada':('e2f4ec','abcdd6','85b3c3','749dad','597990'),
 'abismo':('79aba1','639896','528889','487880','396473')}

def profile(region,variant):
    f=Form()
    steps=(0,.17+.08*variant,.58+.07*variant,1)
    bands=(0,.085,.29,.57,.84,1)
    for j,t in enumerate(bands):
        for i,x in enumerate(steps):
            # Todas as extremidades de um painel têm exatamente a mesma seção.
            bend=math.sin(x*math.pi)
            f.points.append((x,(.09+.15*(variant+1))*math.sin(t*math.pi)*bend,
                         t+.038*bend*math.sin(j*2.1+variant) if 0<t<1 else t))
    for j,col in enumerate(BANDS[region]):
        for i in range(3):
            a=j*4+i
            f.face((a,a+1,a+5,a+4), col)
    return f
