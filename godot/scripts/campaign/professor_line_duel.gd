extends RefCounted

const TITLES := {"cross":"Cruzar", "jump":"Pulo do Elo", "climb":"Ganhar altura", "pull":"Puxar", "give":"Ceder linha", "release":"Descruzar"}
const HINTS := {"cross":"Cruza as linhas mantendo a altura.", "jump":"Pega a rajada direita e cruza por baixo.", "climb":"Sobe para preparar a próxima disputa.", "pull":"Corta se Nozinho estiver exposto ou você estiver acima dele.", "give":"Deixa a puxada passar em falso.", "release":"Separa as linhas e recupera o voo livre."}
var round_no := 1
var crossed := false
var high := false
var exposed := false
var outcome := ""
var report := "Sr. Assis: Repare no vento. Por onde você entraria?"

func wind_right() -> bool:
	return round_no % 4 in [0,1]

func actions() -> Array:
	if not outcome.is_empty(): return []
	return ["pull","give","release"] if crossed else ["jump","cross","climb"]

func intent() -> String:
	if crossed: return "Nozinho perdeu altura. A linha está exposta." if exposed else "Assis estica a linha para puxar."
	return "Nozinho sobe e deixa espaço por baixo." if wind_right() else "Nozinho desce contra a rajada."

func resolve(action: String) -> bool:
	if action not in actions(): return false
	match action:
		"jump":
			crossed = wind_right()
			high = false
			report = "A rajada levou seu parceiro por baixo. As linhas se cruzaram!" if crossed else "O vento empurrou o salto para fora do alcance."
		"cross":
			crossed = true
			report = "As linhas se cruzaram. Assis firmou a pegada."
		"climb":
			high = true
			report = "Seu parceiro ganhou altura para disputar a linha."
		"give":
			exposed = not exposed
			high = false
			report = "Você deu folga. Assis puxou em falso e Nozinho caiu!" if exposed else "Com a folga, Nozinho recuperou altura."
		"release":
			crossed = false
			exposed = false
			report = "As pipas se separaram. Você voltou ao voo livre."
		"pull":
			outcome = "won" if exposed or high else "lost"
			report = "Você aproveitou a abertura e cortou a linha do Nozinho!" if exposed else ("A vantagem de altura decidiu o corte a seu favor!" if high else "As duas linhas estavam tensas. Assis puxou primeiro e cortou a sua.")
	if outcome.is_empty(): round_no += 1
	return true
