#!/bin/bash
# =====================================================================
#  Simulador de examshell da Piscina (treino)
#  - um exercicio sorteado por nivel
#  - entrega via git (add / commit / push) na pasta rendu/
#  - errou: recebe OUTRO exercicio do mesmo nivel, valendo menos
#  - tempo limite (8h final, 4h semanal, 2h focado)
# =====================================================================
RAIZ="$(cd "$(dirname "$0")" && pwd)"
source "$RAIZ/.motor/corretor.sh"
EST="$RAIZ/.estado"
ESTADO="$EST/exame.sh"
MULT=(100 60 45 30 20 10)

# ----------------------------------------------------------------- estado
salvar() {
	cat > "$ESTADO" <<EOF
MODO=$MODO
NIVEL=$NIVEL
NIVEL_MAX=$NIVEL_MAX
NIVEL_INI=$NIVEL_INI
EXATUAL=$EXATUAL
PONTOS=$PONTOS
ERROS_NIVEL=$ERROS_NIVEL
ERROS_TOTAL=$ERROS_TOTAL
INICIO=$INICIO
DURACAO=$DURACAO
LIBERA=$LIBERA
REALISTA=$REALISTA
NGRADE=$NGRADE
REPETIR=$REPETIR
ULTIMO="$ULTIMO"
EOF
}

base_nivel() {
	if [ "$MODO" = "semanal" ]; then
		local b=(16 16 20 24 24); echo "${b[$1]}"
	else
		local b=(10 15 15 20 20 20); echo "${b[$1]}"
	fi
}

valor_atual() {
	local i=$ERROS_NIVEL
	[ $i -gt 5 ] && i=5
	echo $(( $(base_nivel "$NIVEL") * MULT[i] / 100 ))
}

restante() { echo $(( INICIO + DURACAO - $(date +%s) )); }

fmt_tempo() {
	local s=$1
	[ $s -lt 0 ] && s=0
	printf '%dhrs, %dmin and %dsec' $((s / 3600)) $(((s % 3600) / 60)) $((s % 60))
}

tempo_curto() { local s; s=$(restante); [ $s -lt 0 ] && s=0; printf '%dh%02d' $((s / 3600)) $(((s % 3600) / 60)); }

linha() { echo "================================================================================"; }

dar_exercicio() {
	EXATUAL=$(sortear "$NIVEL" "$1")
	rm -rf "$RAIZ/subjects"
	mkdir -p "$RAIZ/subjects/$EXATUAL"
	cp "$EXS/$EXATUAL/subject.txt" "$RAIZ/subjects/$EXATUAL/subject.en.txt"
	if [ -d "$EXS/$EXATUAL/fornecido" ]; then
		cp "$EXS/$EXATUAL/fornecido/"* "$RAIZ/subjects/$EXATUAL/"
	fi
}

status() {
	linha
	echo "You are currently at level ${NEGRITO}$NIVEL${RESET} (of $NIVEL_MAX)"
	echo "Your current grade is ${NEGRITO}$PONTOS${RESET}/100"
	[ "$MODO" = "focado" ] && echo "${CINZA}(treino focado: comecou no nivel $NIVEL_INI, a nota nao chega a 100)${RESET}"
	echo
	echo "Assignments:"
	echo "  Level $NIVEL:"
	echo "    ${AZUL}$EXATUAL${RESET} for $(valor_atual) potential points (Current)"
	echo
	echo "The subject is located at: subjects/$EXATUAL/subject.en.txt"
	echo "You must turn in your files in a ${NEGRITO}subdirectory${RESET} of your Git repository"
	echo "(rendu/) with the same name as the assignment (rendu/$EXATUAL/)."
	echo "Of course, you must still respect the file names specified in the subject."
	echo
	echo "The end date for this exam is in: $(fmt_tempo "$(restante)")"
	echo "${CINZA}$(modo_texto)${RESET}"
	if [ -n "$ULTIMO" ]; then
		echo
		echo "${CINZA}Ultima correcao: $ULTIMO${RESET}"
	fi
	linha
}

ajuda() {
	echo "Comandos do examshell:"
	echo "  status   - nivel, nota, exercicio atual e tempo"
	echo "  grademe  - manda corrigir o que esta no git (faca o push antes!)"
	echo "  subject  - mostra o enunciado do exercicio atual (extra do simulador)"
	echo "  modo     - muda a espera e o que acontece quando voce erra"
	echo "  finish   - encerra o exame"
	echo "  help     - esta ajuda"
	echo
	echo "Para entregar, em OUTRO terminal:"
	echo "  cd $RAIZ/rendu"
	echo "  mkdir -p $EXATUAL && vim $EXATUAL/$EXATUAL.c"
	echo "  git add $EXATUAL/   &&   git commit -m \"$EXATUAL\"   &&   git push"
}

fim_exame() {
	echo
	linha
	echo "Exam finished."
	if [ $NIVEL -gt $NIVEL_MAX ]; then
		echo "Nivel alcancado: ${NEGRITO}TODOS (${NIVEL_INI:-0} a $NIVEL_MAX)${RESET}   Nota: ${NEGRITO}$PONTOS/100${RESET}"
	else
		if [ "$NIVEL" -le "${NIVEL_INI:-0}" ]; then
			echo "Voce parou no nivel ${NEGRITO}$NIVEL${RESET} (nao passou nenhum nivel)   Nota: ${NEGRITO}$PONTOS/100${RESET}"
		else
			echo "Voce parou no nivel ${NEGRITO}$NIVEL${RESET} (passou dos niveis ${NIVEL_INI:-0} a $((NIVEL - 1)))   Nota: ${NEGRITO}$PONTOS/100${RESET}"
		fi
	fi
	echo "Exercicios errados: $ERROS_TOTAL   Tempo usado: $(fmt_tempo $(( $(date +%s) - INICIO )))"
	linha
	echo "$(date '+%d/%m %H:%M') EXAME $MODO: nota $PONTOS, nivel $NIVEL, erros $ERROS_TOTAL" >> "$RAIZ/progresso.txt"
	rm -f "$ESTADO"
	exit 0
}

# ----------------------------------------------------------- perguntas
# perguntar "texto" "respostas validas" -> repete ate a resposta ser valida
perguntar() {
	local r
	while true; do
		read -r -p "$1" r || exit 0
		r="$(printf '%s' "$r" | tr 'A-Z' 'a-z' | tr -d ' \t')"
		case " $2 " in *" $r "*) [ -n "$r" ] && { echo "$r"; return; } ;; esac
		echo "${AMARELO}Resposta invalida. Digite: $(echo $2 | sed 's/ / ou /g')${RESET}" >&2
	done
}
sim() { case "$1" in s|sim|y|yes) return 0 ;; *) return 1 ;; esac; }

modo_texto() {
	local e t
	if [ "$REALISTA" = "1" ]; then e="SIM"; else e="NAO"; fi
	if [ "$REPETIR" = "1" ]; then t="continua no MESMO exercicio"; else t="troca de exercicio (como no examshell)"; fi
	echo "Configuracao: exame $MODO | espera depois de erro: $e | ao errar: $t"
}

configurar_modo() {
	echo
	echo "Modo realista? Depois de cada erro voce ESPERA para poder corrigir de novo"
	echo "(30s, 1min, 2min, 4min... ate 5min), como acontece no examshell."
	sim "$(perguntar "(s/n) > " "s n sim nao y yes no")" && REALISTA=1 || REALISTA=0
	echo
	echo "Quando voce errar um exercicio:"
	echo "  1) recebe OUTRO exercicio do mesmo nivel, valendo menos"
	echo "     (e assim no examshell de verdade, no semanal E na final)"
	echo "  2) continua no MESMO exercicio ate acertar"
	echo "     (so existe no simulador: bom para aprender)"
	[ "$(perguntar "(1/2) > " "1 2")" = "2" ] && REPETIR=1 || REPETIR=0
	[ "$REALISTA" = "0" ] && LIBERA=0
	echo
	echo "${NEGRITO}$(modo_texto)${RESET}"
}

novo_exame() {
	echo
	echo "Que tipo de exame?"
	echo "  1) Prova FINAL da Piscina  (8 horas, niveis 0 a 5)"
	echo "  2) Exame semanal           (4 horas, niveis 0 a 4)"
	echo "  3) Treino FOCADO           (2 horas, comeca no nivel que voce escolher)"
	r="$(perguntar "(1/2/3) > " "1 2 3")"
	NIVEL_INI=0
	if [ "$r" = "2" ]; then MODO=semanal; NIVEL_MAX=4; DURACAO=$((4 * 3600))
	elif [ "$r" = "3" ]; then
		MODO=focado; NIVEL_MAX=5; DURACAO=$((2 * 3600))
		echo
		echo "Comecar em qual nivel? (0 a 5)  Ex: 3 para treinar o nivel 3 em diante."
		NIVEL_INI="$(perguntar "> " "0 1 2 3 4 5")"
	else MODO=final; NIVEL_MAX=5; DURACAO=$((8 * 3600)); fi
	LIBERA=0
	configurar_modo

	if [ -d "$RAIZ/rendu" ] && [ -n "$(ls -A "$RAIZ/rendu" | grep -v '^.git$')" ]; then
		mkdir -p "$RAIZ/.backup"
		mv "$RAIZ/rendu" "$RAIZ/.backup/rendu_$(date +%Y%m%d_%H%M%S)"
		echo "(O rendu/ do exame anterior foi guardado em .backup/)"
	fi
	rm -rf "$RAIZ/rendu" "$RAIZ/subjects" "$RAIZ/traces" "$EST"
	mkdir -p "$EST" "$RAIZ/traces"
	echo $$ > "$EST/pid"
	git init -q --bare "$EST/rendu.git" 2>/dev/null
	git clone -q "$EST/rendu.git" "$RAIZ/rendu" 2>/dev/null
	git -C "$RAIZ/rendu" config user.name "exam" >/dev/null
	git -C "$RAIZ/rendu" config user.email "exam@localhost" >/dev/null
	NIVEL=$NIVEL_INI; PONTOS=0; ERROS_NIVEL=0; ERROS_TOTAL=0; LIBERA=0; NGRADE=0; ULTIMO=""
	INICIO=$(date +%s)
	dar_exercicio ""
	salvar
}

# avisa (antes de corrigir) se tem coisa que nao foi enviada pelo git
avisar_nao_enviado() {
	local r="$RAIZ/rendu" pend br loc rem
	[ -d "$r/.git" ] || return 0
	pend="$(git -C "$r" status --porcelain -- "$EXATUAL" 2>/dev/null)"
	br="$(git -C "$r" symbolic-ref --short HEAD 2>/dev/null)"
	loc="$(git -C "$r" rev-parse -q --verify HEAD 2>/dev/null)"
	rem="$(git --git-dir="$EST/rendu.git" rev-parse -q --verify "refs/heads/$br" 2>/dev/null)"
	if [ -n "$pend" ]; then
		echo "${AMARELO}ATENCAO: estas mudancas em rendu/$EXATUAL/ NAO foram commitadas:${RESET}"
		echo "$pend" | sed 's/^/    /'
		echo "${AMARELO}  -> elas NAO serao corrigidas. Falta: git add + git commit + git push${RESET}"
	fi
	if [ -n "$loc" ] && [ "$loc" != "$rem" ]; then
		echo "${AMARELO}ATENCAO: voce tem commit que NAO foi enviado (falta o git push).${RESET}"
		echo "${AMARELO}  -> o corretor so ve o que foi enviado com push.${RESET}"
	fi
}

# ------------------------------------------------------------- grademe
grademe() {
	local agora src tmp trace v espera ok
	agora=$(date +%s)
	if [ $agora -lt $LIBERA ]; then
		echo
		echo "${AMARELO}================================================================${RESET}"
		echo "${AMARELO}  NAO CORRIGI: voce precisa esperar mais $((LIBERA - agora)) segundos${RESET}"
		echo "${AMARELO}  (modo realista: depois de um erro tem espera, como no examshell)${RESET}"
		echo "${AMARELO}  Para desligar a espera, digite:  modo${RESET}"
		echo "${AMARELO}================================================================${RESET}"
		return
	fi
	avisar_nao_enviado
	echo "Before continuing, please make ABSOLUTELY SURE that you are in the right"
	echo "directory, that you didn't forget anything, etc..."
	sim "$(perguntar "Are you sure you want to be graded for $EXATUAL? (y/n) " "y n yes no s sim nao")" || return

	NGRADE=$((NGRADE + 1))
	local corrigido=$EXATUAL
	echo
	linha
	echo "  CORRIGINDO: ${NEGRITO}$corrigido${RESET}  (nivel $NIVEL)"
	echo "  O corretor procura: rendu/$corrigido/  no seu git"
	linha
	tmp="$(mktemp -d)"
	printf "Fetching your repository"
	git clone -q "$EST/rendu.git" "$tmp/repo" 2>/dev/null
	if [ $REALISTA -eq 1 ]; then
		for v in 1 2 3 4 5 6; do sleep 1; printf "."; done
	fi
	echo
	echo "Waiting for the correction..."
	trace="$RAIZ/traces/$(printf '%02d' $NGRADE)-$EXATUAL.trace"
	src="$tmp/repo/$EXATUAL"

	if [ ! -d "$src" ] || [ -z "$(ls -A "$src" 2>/dev/null)" ]; then
		echo "${VERMELHO}>>>>>>>>>> $EXATUAL: FAILURE <<<<<<<<<<${RESET}"
		{
			echo "Nothing turned in: nao existe a pasta '$EXATUAL/' no seu repositorio (git)."
			if [ -d "$RAIZ/rendu/$EXATUAL" ] && [ -n "$(ls -A "$RAIZ/rendu/$EXATUAL" 2>/dev/null)" ]; then
				echo
				echo "A pasta rendu/$EXATUAL/ existe no SEU computador, mas NAO foi enviada."
				echo "Faltou:  git add $EXATUAL/  &&  git commit -m \"$EXATUAL\"  &&  git push"
			else
				diagnosticar "$tmp/repo" "$EXATUAL" rendu
				if [ "$REPETIR" = "1" ]; then
					echo "Depois de arrumar: git add -A  &&  git commit -m \"$EXATUAL\"  &&  git push"
				else
					echo "Da proxima vez: cada exercicio vai numa pasta com o nome dele."
				fi
			fi
		} > "$trace"
		cat "$trace"
		ok=1
	else
		corrigir "$EXATUAL" "$src" "$trace"
		ok=$?
	fi
	rm -rf "$tmp"

	if [ $ok -eq 0 ]; then
		v=$(valor_atual)
		PONTOS=$((PONTOS + v))
		echo "${VERDE}You passed $corrigido! +$v points.  Grade: $PONTOS/100${RESET}"
		ULTIMO="$corrigido -> SUCCESS"
		echo "$(date '+%d/%m %H:%M') exame OK $EXATUAL (nivel $NIVEL)" >> "$RAIZ/progresso.txt"
		if [ $NIVEL -ge $NIVEL_MAX ]; then
			echo "${VERDE}Voce completou TODOS os niveis!${RESET}"
			NIVEL=$((NIVEL + 1))
			salvar
			fim_exame
		fi
		NIVEL=$((NIVEL + 1)); ERROS_NIVEL=0; LIBERA=0
		dar_exercicio ""
	else
		echo "$(date '+%d/%m %H:%M') exame KO $EXATUAL (nivel $NIVEL)" >> "$RAIZ/progresso.txt"
		echo "Trace: ${trace#$RAIZ/}"
		ERROS_NIVEL=$((ERROS_NIVEL + 1)); ERROS_TOTAL=$((ERROS_TOTAL + 1))
		if [ $REALISTA -eq 1 ]; then
			if [ $ERROS_TOTAL -gt 5 ]; then espera=300
			else espera=$(( 30 * (1 << (ERROS_TOTAL - 1)) )); fi
			[ $espera -gt 300 ] && espera=300
			LIBERA=$(( $(date +%s) + espera ))
			echo "${AMARELO}Proximo grademe liberado em ${espera}s.${RESET}"
		fi
		ULTIMO="$corrigido -> FAILURE  (trace: ${trace#$RAIZ/})"
		echo
		linha
		if [ "$REPETIR" = "1" ]; then
			echo "  ${VERMELHO}$corrigido: FAILURE${RESET}"
			echo "  Voce continua no MESMO exercicio: ${AZUL}${NEGRITO}$corrigido${RESET}"
			echo "  Arrume, faca git add/commit/push e rode grademe de novo."
		else
			dar_exercicio "$corrigido"
			echo "  ${VERMELHO}$corrigido: FAILURE${RESET}  (esse exercicio acabou)"
			echo
			echo "  Como na prova, voce recebeu OUTRO exercicio do mesmo nivel:"
			echo "  >>> SEU EXERCICIO AGORA E: ${AZUL}${NEGRITO}$EXATUAL${RESET} <<<"
			echo
			echo "  Enunciado : subjects/$EXATUAL/subject.en.txt"
			echo "  Entregar em: rendu/$EXATUAL/$EXATUAL.c"
			echo "  (o que voce fez para $corrigido nao vale mais)"
		fi
		linha
	fi
	salvar
	echo
	status
}

# ------------------------------------------------------------------ main
clear 2>/dev/null
linha
echo "  ${NEGRITO}examshell (treino)${RESET} - simulador da prova da Piscina"
echo "  versao $(cat "$MOTOR/VERSAO" 2>/dev/null)   |   para atualizar: git pull"
linha
if ! command -v git >/dev/null 2>&1; then echo "Precisa do git instalado."; exit 1; fi
mkdir -p "$EST"
if [ -f "$EST/pid" ] && kill -0 "$(cat "$EST/pid" 2>/dev/null)" 2>/dev/null; then
	echo "${VERMELHO}O examshell ja esta aberto em outro terminal.${RESET}"
	echo "Use a janela que ja esta aberta (ou feche ela antes de abrir de novo)."
	exit 1
fi
echo $$ > "$EST/pid"
trap 'rm -f "$EST/pid"' EXIT
if [ -f "$ESTADO" ]; then
	source "$ESTADO"
	if ! sim "$(perguntar "Ha um exame em andamento (nivel $NIVEL, $EXATUAL). Continuar? (s/n) " "s n sim nao y yes no")"; then
		novo_exame
	elif [ ! -d "$EST/rendu.git" ] || [ ! -d "$EXS/$EXATUAL" ]; then
		echo "${AMARELO}O exame salvo esta incompleto (arquivos apagados?). Comecando um novo.${RESET}"
		novo_exame
	else
		# conserta pastas apagadas sem querer
		if [ ! -d "$RAIZ/rendu/.git" ]; then
			[ -d "$RAIZ/rendu" ] && mv "$RAIZ/rendu" "$RAIZ/rendu_sem_git_$(date +%H%M%S)"
			git clone -q "$EST/rendu.git" "$RAIZ/rendu" 2>/dev/null
			git -C "$RAIZ/rendu" config user.name "exam" >/dev/null
			git -C "$RAIZ/rendu" config user.email "exam@localhost" >/dev/null
			echo "${AMARELO}A pasta rendu/ tinha sumido: baixei de novo o que voce ja tinha enviado.${RESET}"
		fi
		if [ ! -f "$RAIZ/subjects/$EXATUAL/subject.en.txt" ]; then
			rm -rf "$RAIZ/subjects"; mkdir -p "$RAIZ/subjects/$EXATUAL"
			cp "$EXS/$EXATUAL/subject.txt" "$RAIZ/subjects/$EXATUAL/subject.en.txt"
			[ -d "$EXS/$EXATUAL/fornecido" ] && cp "$EXS/$EXATUAL/fornecido/"* "$RAIZ/subjects/$EXATUAL/"
		fi
		mkdir -p "$RAIZ/traces"
	fi
else
	novo_exame
fi

echo
status
echo
ajuda
echo
while true; do
	if [ "$(restante)" -le 0 ]; then echo "${VERMELHO}Time's up!${RESET}"; fim_exame; fi
	read -r -p "examshell [$(tempo_curto)]> " cmd || break
	if [ "$(restante)" -le 0 ]; then echo "${VERMELHO}Time's up!${RESET}"; fim_exame; fi
	cmd="$(printf '%s' "$cmd" | tr 'A-Z' 'a-z' | tr -d ' \t')"
	case "$cmd" in
		status) status ;;
		grademe) grademe ;;
		modo) configurar_modo; salvar ;;
		subject) cat "$RAIZ/subjects/$EXATUAL/subject.en.txt"; echo ;;
		finish)
			sim "$(perguntar "Tem certeza que quer encerrar o exame? (y/n) " "y n yes no s sim nao")" && fim_exame ;;
		help|"") ajuda ;;
		*) echo "Unknown command: $cmd  (status, grademe, subject, modo, finish, help)" ;;
	esac
done
