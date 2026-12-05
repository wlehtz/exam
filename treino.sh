#!/bin/bash
# Treino livre: escolha qualquer exercicio (ou sorteie por nivel) e corrija
# quantas vezes quiser, sem git e sem tempo.
#   ./treino.sh              -> menu
#   ./treino.sh inter        -> vai direto no exercicio "inter"
RAIZ="$(cd "$(dirname "$0")" && pwd)"
source "$RAIZ/.motor/corretor.sh"
PASTA="$RAIZ/treino"
NIVEIS="0 1 2 3 4 5 extra"

passou() { grep -q "treino OK $1\$\|exame OK $1 " "$RAIZ/progresso.txt" 2>/dev/null; }
feito() { passou "$1" && echo "${VERDE}[ok]${RESET}" || echo "    "; }

# resumo: quantos ja passou em cada nivel + sugestao do proximo
resumo() {
	local n ex tot ok linha="" sug=""
	for n in $NIVEIS; do
		tot=0; ok=0
		for ex in $(listar_nivel "$n"); do
			tot=$((tot + 1))
			if passou "$ex"; then ok=$((ok + 1)); elif [ -z "$sug" ] && [ "$n" != "extra" ]; then sug="$ex"; fi
		done
		linha="$linha  N$n: $ok/$tot"
	done
	echo "${NEGRITO}Seu progresso:${RESET}$linha" | sed 's/Nextra/extra/'
	[ -n "$sug" ] && echo "Sugestao: o proximo que voce ainda nao passou e ${AZUL}$sug${RESET}  (digite: p)"
	SUGESTAO="$sug"
}

nome_nivel() {
	case "$1" in
		extra) echo "Extra: exercicios novos estilo C00/C01 (funcoes)" ;;
		5) echo "Nivel 5 (so na prova final)" ;;
		*) echo "Nivel $1" ;;
	esac
}

menu() {
	local i=1 n ex
	TODOS=()
	for n in $NIVEIS; do
		echo "${NEGRITO}--- $(nome_nivel $n) ---${RESET}"
		for ex in $(listar_nivel "$n"); do
			TODOS+=("$ex")
			_info "$ex"
			printf ' %s %2d) %-22s %s\n' "$(feito "$ex")" "$i" "$ex" "${CINZA}$([ "$TIPO" = prog ] && echo programa || echo funcao)${RESET}"
			i=$((i + 1))
		done
	done
	echo
	resumo
	echo
	echo "Digite o NUMERO do exercicio, ou  s N  para sortear um do nivel N"
	echo "(ex: s 3), p para a sugestao, ou  q  para sair."
}

trabalhar() {
	local ex="$1" trace
	[ -d "$EXS/$ex" ] || { echo "Exercicio desconhecido: $ex"; return; }
	mkdir -p "$PASTA/$ex" "$RAIZ/traces"
	cp "$EXS/$ex/subject.txt" "$PASTA/$ex/subject.en.txt"
	[ -d "$EXS/$ex/fornecido" ] && cp "$EXS/$ex/fornecido/"* "$PASTA/$ex/"
	echo
	cat "$EXS/$ex/subject.txt"
	echo
	_info "$ex"
	echo "Escreva em: ${AZUL}treino/$ex/${RESET}  (arquivos: $ARQUIVOS)"
	echo "Comandos: grademe | subject | voltar"
	while true; do
		read -r -p "treino($ex)> " c || exit 0
		c="$(printf '%s' "$c" | tr 'A-Z' 'a-z' | tr -d ' \t')"
		case "$c" in
			grademe)
				trace="$RAIZ/traces/treino-$ex.trace"
				if corrigir "$ex" "$PASTA/$ex" "$trace"; then
					echo "$(date '+%d/%m %H:%M') treino OK $ex" >> "$RAIZ/progresso.txt"
					aviso_norma "$PASTA/$ex" "$ex"
				else
					echo "$(date '+%d/%m %H:%M') treino KO $ex" >> "$RAIZ/progresso.txt"
					echo "Trace completo: traces/treino-$ex.trace"
				fi ;;
			subject) cat "$EXS/$ex/subject.txt" ;;
			voltar|q|exit) return ;;
			*) echo "Comandos: grademe | subject | voltar" ;;
		esac
	done
}

echo "${NEGRITO}Treino livre${RESET} - versao $(cat "$MOTOR/VERSAO" 2>/dev/null)  (para atualizar: git pull)"
if [ -n "$1" ]; then trabalhar "$1"; exit 0; fi

while true; do
	echo
	menu
	read -r -p "> " r || exit 0
	case "$r" in
		q|sair) exit 0 ;;
		p)
			if [ -n "$SUGESTAO" ]; then trabalhar "$SUGESTAO"
			else echo "Voce ja passou em todos os niveis 0 a 5!"; fi ;;
		s\ *)
			ex="$(sortear "${r#s }" "")"
			if [ -n "$ex" ]; then trabalhar "$ex"
			else echo "Nivel invalido. Use: s 0, s 1, s 2, s 3, s 4, s 5 ou s extra"; fi ;;
		*)
			if [[ "$r" =~ ^[0-9]+$ ]] && [ "$r" -ge 1 ] && [ "$r" -le ${#TODOS[@]} ]; then
				trabalhar "${TODOS[$((r - 1))]}"
			else
				echo "Opcao invalida."
			fi ;;
	esac
done
