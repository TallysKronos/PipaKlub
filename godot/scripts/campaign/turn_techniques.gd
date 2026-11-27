extends RefCounted

# Each row follows the same progression: quick strike, setup, follow-up,
# utility, heavy strike, and a two-point finisher.
const ELEMENTS := {
	"Fogo":["Faísca de Pavio","Brasa no Papel","Estalo de Fornalha","Cortina de Cinzas","Cometa Carmesim","Forno Celeste"],
	"Água":["Gota de Impacto","Maré de Enlace","Ressaca de Fita","Orvalho Vivo","Onda de Proa","Dilúvio de Linha"],
	"Vento":["Talho de Brisa","Corrente de Cauda","Corte de Contravento","Passo na Rajada","Turbilhão de Fitas","Vendaval de Altitude"],
	"Elétrico":["Contato Estático","Fio Condutor","Arco de Bobina","Pulso de Guarda","Queda de Tensão","Raio em Cadeia"],
	"Terra":["Cascalho Veloz","Pó de Pedreira","Ruptura de Placa","Muro de Barro","Martelo de Basalto","Falha Profunda"],
	"Gelo":["Agulha de Geada","Névoa Fria","Estilhaço Branco","Casca de Neve","Lança de Granizo","Inverno Súbito"],
	"Natureza":["Folha de Corte","Laço de Cipó","Espinho de Retorno","Seiva de Broto","Tronco em Queda","Floresta Desperta"],
	"Sombra":["Fio de Penumbra","Selo de Eclipse","Garra do Ocaso","Manto Noturno","Queda do Véu","Noite sem Lua"],
	"Luz":["Raio de Alvorada","Sinal Prismático","Corte de Aurora","Luz de Amparo","Coluna Solar","Coroa do Meio-Dia"]
}
const LINEAGE := {
	"Bestial":["Bote Rasteiro","Instinto de Guarda","Presa de Retorno"],
	"Celestial":["Mergulho de Nuvem","Asa de Amparo","Queda do Zênite"],
	"Ancestral":["Investida Fóssil","Casca Estratificada","Retorno das Eras"],
	"Draconídea":["Cauda de Bronze","Escama Reativa","Revanche Dracônica"],
	"Insectoide":["Picada Veloz","Casulo de Guarda","Ferrão de Retorno"],
	"Abissal":["Bote de Fosso","Manto de Pressão","Refluxo do Abismo"],
	"Espectral":["Passagem do Véu","Eco Protetor","Rebote Espectral"],
	"Humanoide":["Finta de Rua","Postura de Guarda","Resposta Calculada"],
	"Desconhecida":["Pulso Errante","Barreira Incógnita","Eco Imprevisto"]
}
const SETUP := {"Fogo":"burn","Água":"soak","Vento":"lift","Elétrico":"drain","Terra":"mark","Gelo":"weaken","Natureza":"mark","Sombra":"mark","Luz":"mark"}
const UTILITY := {"Fogo":"counter","Água":"restore","Vento":"counter","Elétrico":"shield","Terra":"ally_shield","Gelo":"shield","Natureza":"regen","Sombra":"counter","Luz":"cleanse"}
const FINISH := {"Fogo":"burn","Água":"soak","Vento":"lift","Elétrico":"drain","Terra":"shield","Gelo":"weaken","Natureza":"heal","Sombra":"mark","Luz":"heal"}
const DESCRIPTIONS := {
	"burn":"Queima por dois turnos.", "soak":"Encharca o alvo. O próximo golpe de Gelo ganha 12 de poder.",
	"lift":"Fortalece seu próximo golpe.", "drain":"O alvo começa o próximo turno com 1 PA a menos.",
	"mark":"Marca o alvo para receber mais dano.", "weaken":"Enfraquece o próximo golpe do alvo.",
	"counter":"Revida com 10 de dano ao receber um golpe.", "restore":"Cura até 26 PV.",
	"shield":"Reduz pela metade o próximo golpe recebido.", "ally_shield":"Protege a reserva viva com menos PV. Sem reserva, protege o usuário.",
	"regen":"Regenera 10 PV por dois turnos.", "cleanse":"Cura até 14 PV e remove efeitos negativos.",
	"heal":"Cura até 12 PV."
}
