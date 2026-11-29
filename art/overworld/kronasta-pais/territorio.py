"""Malha nacional e desenho autoral dos núcleos habitados de Kronasta."""
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
OUT=ROOT/'godot/assets/overworld/kronasta-pais'
BASE=ROOT/'godot/assets/overworld/bacia-2d'
W,H=48,36
PROVINCES={
    'campina':('Planícies de Campina','#a5ba69','Moinhos, lavoura e cooperativas'),
    'serra':('Serra do Minuano','#b0d5d8','Divisor de águas e estações de altitude'),
    'ferro':('Cinturão do Ferro','#a98475','Minas, fornos e linhas de carga'),
    'bacia':('Bacia do Primeiro Vento','#72af91','Nascente, bosque e lago das caldeiras'),
    'veredas':('Baixo Veredas','#7cb4a7','Várzeas, canais e palafitas'),
    'matriz':('Distrito da Matriz','#b7adb2','Capital, comércio e cartografia'),
    'costa':('Costa do Aracati','#dec094','Enseadas, navegação e porto marítimo'),
}
LAYOUT=[
    ['campina-a','serra-a','serra-b','serra-c','ferro-a'],
    ['campina-b','campina-c','bacia','ferro-c','ferro-b'],
    ['veredas-a','veredas-b','matriz-a','matriz-b','matriz-c'],
    [None,'veredas-c','costa-a','costa-b','costa-c'],
]
# Praça, mirante e povoado de cada trecho. Os edifícios marcam sua função.
SITES={
'campina-a':('Colinas do Feno',(17,16),(33,8),(35,25),'Moinho da Colheita','moinho','Os sacos seguem de carroça elétrica até a cooperativa.'),
'campina-b':('Estrada das Cooperativas',(30,21),(9,9),(12,26),'Pátio dos Grãos','cooperativa','Os secadores separam o grão antes do embarque para a Matriz.'),
'campina-c':('Vila Campina',(19,21),(35,7),(11,25),'Praça do Mercado','mercado','Famílias do planalto trocam sementes e peças de pipa na feira.'),
'serra-a':('Passo das Araucárias',(18,21),(33,10),(9,12),'Abrigo dos Guias','abrigo','As flâmulas indicam o corredor de vento entre as cristas.'),
'serra-b':('Altos da Geada',(27,15),(12,8),(32,27),'Régua do Degelo','meteo','O posto mede a água que desce em direção às terras baixas.'),
'serra-c':('Observatório Boreal',(20,18),(35,9),(11,25),'Cúpula do Minuano','observatorio','As lentes acompanham as correntes acima da linha das neves.'),
'ferro-a':('Escarpas da Hematita',(20,16),(34,8),(32,26),'Oficina dos Cabos','oficina','Os cabos trazem amostras das bancadas da mina.'),
'ferro-b':('Bairro das Caldeiras',(31,21),(12,8),(17,26),'Central Térmica','fornos','Tubulações levam calor dos fornos às oficinas do distrito.'),
'ferro-c':('Entreposto do Trilho',(22,19),(35,10),(10,25),'Armazém de Carga','armazem','Aqui o minério troca os vagões pelos caminhões do planalto.'),
'veredas-a':('Várzea dos Buritis',(24,20),(9,8),(35,26),'Casa das Comportas','posto','As marcas no pilar registram as cheias do Veredas.'),
'veredas-b':('Beira-Canal',(18,15),(34,9),(31,25),'Mercado dos Canoeiros','mercado','Barcos rasos abastecem a feira quando a várzea enche.'),
'veredas-c':('Ilhas das Palafitas',(28,20),(11,8),(12,26),'Estaleiro da Várzea','oficina','Os cascos são montados quando as ilhas de lama emergem.'),
'matriz-a':('Portas da Capital',(21,20),(34,9),(10,26),'Terminal do Interior','armazem','Os carregamentos de Campina e do Cinturão se encontram aqui.'),
'matriz-b':('Praça da Matriz',(25,21),(12,8),(36,26),'Torre dos Elos','torre','O relógio da torre acerta os horários de todas as estações do país.'),
'matriz-c':('Distrito dos Ateliês',(19,21),(35,8),(34,26),'Casa da Cartografia','cartografia','Os cartógrafos atualizam as cartas das estradas e dos canais.'),
'costa-a':('Dunas do Aracati',(19,17),(33,8),(12,25),'Estação das Dunas','meteo','A biruta registra a brisa que empurra as dunas para o interior.'),
'costa-b':('Enseada dos Mastros',(26,14),(11,8),(32,24),'Clube da Enseada','clube','As regatas começam onde a água abrigada encontra o vento do mar.'),
'costa-c':('Porto Novo',(25,27),(34,8),(12,24),'Alfândega do Porto','armazem','As cargas da serra e da capital chegam aos navios de Kronasta.'),
}
VEGETATION={
    'campina':['angico','ipe','feno','flores'], 'serra':['pinheiro','neve','crista','cristal-gelo'],
    'ferro':['cinza','basalto','espigao','quartzo'], 'veredas':['buriti','junco','moita','gameleira'],
    'matriz':['ipe','florida','flores','poste'], 'costa':['costeira','buriti','rochedo','junco'],
}
TOWNS={
 'campina':['casa','cooperativa','mercado','moinho'], 'serra':['abrigo','meteo','casa'],
 'ferro':['armazem','oficina','fornos'], 'veredas':['casa','mercado','oficina'],
 'matriz':['torre','cartografia','cafe','clube','sobrado','mercado','clinica'],
 'costa':['cafe','clube','armazem','sobrado'],
}
def geography():
    sectors={}
    for j,row in enumerate(LAYOUT):
        for i,key in enumerate(row):
            if not key:continue
            prov=key.split('-')[0]
            sectors[key]=dict(name=SITES[key][0] if key!='bacia' else PROVINCES['bacia'][0],
                province=prov,col=i,row=j,w=W if key!='bacia' else 40,h=H if key!='bacia' else 39,exits=[])
    # Divisores naturais: o glaciar e a caldeira da Bacia barram duas fronteiras.
    closed=[{'bacia','serra-b'},{'bacia','ferro-c'},{'serra-b','matriz-a'}]
    for key,s in sectors.items():
        for dx,dy,side,opposite in [(1,0,'leste','oeste'),(0,1,'sul','norte')]:
            i=s['col']+dx;j=s['row']+dy
            if j>=len(LAYOUT) or i>=len(LAYOUT[j]):continue
            dest=LAYOUT[j][i]
            if not dest or {key,dest} in closed:continue
            n=sectors[dest]
            ratio=(10.5/39 if dx else 14.5/40) if 'bacia' in (key,dest) else [.33,.52,.68][(i+j)%3]
            for a,b,d in [(s,dest,side),(n,key,opposite)]:
                x=(.5 if d=='oeste' else a['w']-.5) if dx else int(a['w']*ratio)+.5
                y=int(a['h']*ratio)+.5 if dx else (.5 if d=='norte' else a['h']-.5)
                a['exits'].append(dict(to=b,side=d,x=x,y=y))
    return sectors

