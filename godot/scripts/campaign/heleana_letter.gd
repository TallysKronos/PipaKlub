extends RefCounted
## Physical archive. Legacy receipt/flag names preserve decisions in existing saves.
const ID := "modulo-registro-almatico"
const TEXT := """ARQUIVO PESSOAL · HELEANA

REGISTRO DE VÍNCULO
Retalho · vínculo registrado com Heleana.
Situação de campo · desaparecida.

Guardei a rabiola de Retalho depois que a perdi. Conheço cada nó, cada reparo. Não consegui me desfazer dela. Era o que ainda podia segurar quando já não sabia onde procurar.

ATUALIZAÇÃO DESTA MANHÃ
Kael encontrou a rabiola nas minhas caixas. Prendeu-a numa pipa que montou sozinho e foi dormir, achando que não tinha funcionado. Durante a noite nasceu um Soulmon que nenhum de nós reconheceu. Vi a linha da alma ligar os dois.

Como uma rabiola que esteve ligada a Retalho pôde despertar outra vida? Será que ainda existe algo dela por aí?

Já avisei o Assis que Kael vai ao laboratório. Vou mandar este módulo com ele: os registros antigos podem ajudar na comparação. Quero que o professor examine a rabiola e ensine meu filho a cuidar desse pequeno. Eu ainda não sei como contar a Kael de quem ela era.

Ouço os dois correndo pelo quarto enquanto gravo isto. Fazia tempo que a casa não tinha esse som. Estou feliz. Só não quero que a minha saudade pese no primeiro voo deles.

Heleana"""

static func inside_home(checkpoint: Dictionary) -> bool:
 return checkpoint.get("kind")=="opening" or checkpoint.get("scene","") in ["kael-home","kael-bedroom"]

static func read_letter(session: Node) -> Dictionary:
 return read_records(session)

static func read_records(session: Node) -> Dictionary:
 var saved: Dictionary=session.snapshot()
 if saved.is_empty() or saved.player.get("inventory",{}).get(ID,0)<1:return {"status":"missing_item"}
 if inside_home(saved.checkpoint):return {"status":"mother_stopped"}
 if saved.checkpoint.get("kind")!="world":return {"status":"wrong_step"}
 if saved.player.flags.get("heleanaLetterRead",false):return {"status":"already_applied"}
 saved.player.flags.heleanaLetterRead=true
 return session.commit_operation("heleana-letter-read-v1",saved.checkpoint,saved.player)

static func deliver(session: Node) -> Dictionary:
 var saved: Dictionary=session.snapshot()
 if saved.player.flags.get("heleanaLetterDelivered",false):return {"status":"already_applied"}
 if saved.checkpoint.get("kind")!="world" or saved.checkpoint.get("scene")!="professor-home" or saved.player.inventory.get(ID,0)<1:return {"status":"wrong_step"}
 saved.player.inventory.erase(ID)
 saved.player.flags.heleanaLetterDelivered=true
 return session.commit_operation("heleana-letter-delivered-v1",saved.checkpoint,saved.player)
