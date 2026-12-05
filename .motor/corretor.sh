#!/bin/bash
# Motor de correcao no estilo da moulinette/examshell da 42.
# Nao contem nenhuma resposta: so os testes e as saidas esperadas.

RAIZ="${RAIZ:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
MOTOR="$RAIZ/.motor"
EXS="$MOTOR/exercicios"
FLAGS="-Wall -Wextra -Werror"
CC="${CC:-cc}"
LIMITE=200000   # bytes de saida aceitos por teste (evita encher o disco)

VERDE=$'\033[1;32m'; VERMELHO=$'\033[1;31m'; AMARELO=$'\033[1;33m'
AZUL=$'\033[1;36m'; NEGRITO=$'\033[1m'; CINZA=$'\033[0;37m'; RESET=$'\033[0m'

# ---------------------------------------------------------------- utilidades
_timeout() {
	if command -v timeout >/dev/null 2>&1; then timeout 5 "$@"
	elif command -v gtimeout >/dev/null 2>&1; then gtimeout 5 "$@"
	else perl -e 'alarm 5; exec @ARGV' "$@"; fi
}

_simbolos() { # T|U arquivo.o
	local pref=""
	[ "$(uname)" = "Darwin" ] && pref="_"
	if [ "$1" = "U" ]; then
		nm -u "$2" 2>/dev/null | awk '{print $NF}'
	else
		nm "$2" 2>/dev/null | awk '$2=="T"{print $3}'
	fi | sed "s/^$pref//"
}

_info() { # exercicio -> carrega NIVEL TIPO PERMITIDAS ARQUIVOS
	NIVEL=""; TIPO=""; PERMITIDAS=""; ARQUIVOS=""; EXTRA_FLAGS=""
	source "$EXS/$1/info"
}

_status_execucao() { # codigo de saida -> texto (vazio se normal)
	local rc=$1
	if [ "$rc" -eq 124 ] || [ "$rc" -eq 142 ]; then echo "[TIMEOUT: loop infinito ou muito lento]"
	elif [ "$rc" -eq 141 ]; then echo "[SAIDA GIGANTE: mostrou texto demais (loop infinito com write?)]"
	elif [ "$rc" -ge 128 ]; then
		case $((rc - 128)) in
			11) echo "[CRASH: SEGMENTATION FAULT]" ;;
			10|7) echo "[CRASH: BUS ERROR]" ;;
			6) echo "[CRASH: ABORT (free invalido? double free?)]" ;;
			8) echo "[CRASH: FLOATING POINT EXCEPTION (divisao por zero?)]" ;;
			*) echo "[CRASH: sinal $((rc - 128))]" ;;
		esac
	fi
}

# Roda os testes de um exercicio e grava cada resultado em DESTINO/NN.txt
# Usado tanto para gerar as saidas esperadas quanto para corrigir.
rodar_testes() { # exercicio binario destino
	local ex="$1" bin="$2" dest="$3" n=0 linha rc st
	mkdir -p "$dest"
	_info "$ex"
	if [ "$TIPO" = "prog" ]; then
		while IFS= read -r linha || [ -n "$linha" ]; do
			n=$((n + 1))
			eval "set -- $linha"
			_timeout "$bin" "$@" < /dev/null 2>/dev/null | head -c "$LIMITE" > "$dest/saida.raw"
			rc=${PIPESTATUS[0]}
			{
				cat -e "$dest/saida.raw"
				st="$(_status_execucao $rc)"
				[ -n "$st" ] && printf '\n%s\n' "$st"
			} > "$dest/$(printf '%02d' $n).txt"
			printf '%s\n' "./$ex $linha" > "$dest/$(printf '%02d' $n).cmd"
		done < "$EXS/$ex/args"
		rm -f "$dest/saida.raw"
	else
		_timeout "$bin" < /dev/null 2>/dev/null | head -c "$LIMITE" > "$dest/01.raw"
		rc=${PIPESTATUS[0]}
		{
			cat -e "$dest/01.raw"
			st="$(_status_execucao $rc)"
			[ -n "$st" ] && printf '\n%s\n' "$st"
		} > "$dest/01.txt"
		echo "(main de teste da moulinette)" > "$dest/01.cmd"
		rm -f "$dest/01.raw"
	fi
}

# ------------------------------------------------- diagnostico da entrega
# Explica POR QUE a entrega nao foi encontrada e o que mover para onde.
# diagnosticar <raiz da entrega (rendu ou treino)> <exercicio>
diagnosticar() {
	local raiz="$1" ex="$2" f d nome achou=0 esperado label
	label="${3:-$(basename "$raiz")}"
	[ "$label" = "repo" ] && label="rendu"
	_info "$ex"
	esperado="$(echo "$ARQUIVOS" | sed "s#\([^ ]*\)#$ex/\1#g")"
	echo
	echo "O corretor procura exatamente:  $esperado"
	echo "O que encontrei:"
	if [ -d "$raiz/$ex" ]; then
		echo "  - a pasta $ex/ existe e tem: $(ls -A "$raiz/$ex" | tr '\n' ' ')"
		for f in "$raiz/$ex"/*.c; do
			[ -f "$f" ] || continue
			nome="$(basename "$f")"
			[ "$nome" != "$ex.c" ] && echo "    -> '$nome' esta com o nome errado: renomeie para '$ex.c'"
		done
		for f in $ARQUIVOS; do
			[ -f "$raiz/$ex/$f" ] || echo "    -> falta o arquivo '$f'"
		done
		achou=1
	fi
	for d in "$raiz"/*/; do
		[ -d "$d" ] || continue
		nome="$(basename "$d")"
		[ "$nome" = "$ex" ] && continue
		if [ "$(echo "$nome" | tr 'A-Z' 'a-z')" = "$ex" ]; then
			echo "  - a pasta '$nome/' tem maiuscula: o nome certo e '$ex/' (tudo minusculo)"
			achou=1
		elif [ -f "$d/$ex.c" ]; then
			echo "  - '$nome/$ex.c' esta na pasta errada: mova para '$ex/$ex.c'"
			achou=1
		fi
	done
	for f in "$raiz"/*; do
		[ -f "$f" ] || continue
		nome="$(basename "$f")"
		case "$nome" in
			"$ex.c") echo "  - '$nome' esta SOLTO, fora da pasta: mova para '$ex/$nome'"; achou=1 ;;
			*.c|*.h)
				if [ -d "$EXS/${nome%.*}" ] && [ "${nome%.*}" != "$ex" ]; then
					echo "  - '$nome' esta solto e tem o nome de OUTRO exercicio (${nome%.*})."
					echo "    O exercicio atual e '$ex': o arquivo tem que ser '$ex/$ex.c'"
				else
					echo "  - '$nome' esta solto, fora de qualquer pasta"
				fi
				achou=1 ;;
			a.out|*.o) echo "  - '$nome' e um arquivo compilado: apague (nao entregue a.out nem .o)"; achou=1 ;;
		esac
	done
	[ $achou -eq 0 ] && echo "  - nada relacionado a '$ex' (voce fez git add + commit + push?)"
	echo
	echo "Como deve ficar:   $label/"
	for f in $ARQUIVOS; do echo "                     └── $ex/$f"; done
}

# Avisos (nao reprovam): arquivos que nao deviam estar na pasta do exercicio
avisos_extras() { # pasta exercicio
	local f nome lista=""
	_info "$2"
	for f in "$1"/* "$1"/.[!.]*; do
		[ -e "$f" ] || continue
		nome="$(basename "$f")"
		case " $ARQUIVOS " in *" $nome "*) continue ;; esac
		case "$nome" in subject.en.txt|.DS_Store) continue ;; esac
		[ -d "$EXS/$2/fornecido" ] && [ -f "$EXS/$2/fornecido/$nome" ] && continue
		lista="$lista $nome"
	done
	[ -n "$lista" ] && echo "${AMARELO}Aviso:${RESET} arquivos a mais em $2/:$lista
       (entregue so o pedido; a.out, .o e main de teste nao vao no git)"
}

# o compilador aceita esta flag? (clang antigo da erro com flag desconhecida)
_flag_ok() {
	local t
	t="$(mktemp -d)"
	echo 'int x;' > "$t/t.c"
	$CC -Werror "$1" -c "$t/t.c" -o "$t/t.o" >/dev/null 2>&1
	local r=$?
	rm -rf "$t"
	return $r
}

# norminette (so aviso, nunca reprova): usada no modo treino
aviso_norma() { # pasta exercicio
	command -v norminette >/dev/null 2>&1 || return 0
	local f arqs="" saida
	_info "$2"
	for f in $ARQUIVOS; do [ -f "$1/$f" ] && arqs="$arqs $1/$f"; done
	[ -z "$arqs" ] && return 0
	saida="$(norminette $arqs 2>&1)"
	if echo "$saida" | grep -q "Error"; then
		echo "${AMARELO}Aviso da norminette (no exame nao conta; nos projetos C00, C01... reprova):${RESET}"
		echo "$saida" | grep -v ": OK!" | head -n 15
	else
		echo "${CINZA}norminette: OK${RESET}"
	fi
}

# mostra no maximo 40 linhas de 300 caracteres (saida gigante nao trava a tela)
_mostrar() {
	local l c
	l=$(wc -l < "$1"); c=$(awk 'length > 300' "$1" | wc -l)
	head -n 40 "$1" | cut -c1-300
	if [ "$l" -gt 40 ] || [ "$c" -gt 0 ]; then
		echo "[... cortado: a saida tem $l linhas e $(wc -c < "$1") caracteres]"
		[ "$l" -gt 40 ] && grep -E '^\[(CRASH|TIMEOUT|SAIDA GIGANTE)' "$1" | tail -1
	fi
}

# --------------------------------------------------------------- correcao
# corrigir <exercicio> <pasta onde estao os arquivos do aluno> <arquivo trace>
# retorna 0 = OK, 1 = KO
corrigir() {
	local ex="$1" src="$2" trace="$3" tmp f perm proib fornecido
	local -a inc
	tmp="$(mktemp -d)"
	_info "$ex"
	fornecido="$EXS/$ex/fornecido"
	inc=(-I "$src")
	[ -d "$fornecido" ] && inc=(-I "$fornecido" -I "$src")
	for f in $EXTRA_FLAGS; do
		_flag_ok "$f" && inc+=("$f")
	done
	: > "$trace"

	_ko() {
		echo "${VERMELHO}>>>>>>>>>> $ex: FAILURE <<<<<<<<<<${RESET}"
		echo "$1"
		{
			echo "= Host-specific information ======================================="
			echo "$(date)  exercicio: $ex"
			echo "= Resultado ======================================================="
			echo "$1"
			[ -n "$2" ] && [ -f "$2" ] && { echo; cat "$2"; }
		} >> "$trace"
		rm -rf "$tmp"
		return 1
	}

	# 1. arquivos esperados
	for f in $ARQUIVOS; do
		if [ ! -f "$src/$f" ]; then
			_ko "Arquivo esperado nao encontrado: $ex/$f
$(diagnosticar "$(dirname "$src")" "$ex")"
			return 1
		fi
	done
	f="$(avisos_extras "$src" "$ex")"
	[ -n "$f" ] && echo "$f"

	# 2. compila o arquivo .c sozinho com as flags
	if ! $CC $FLAGS "${inc[@]}" -c "$src/$ex.c" -o "$tmp/aluno.o" 2> "$tmp/err"; then
		_ko "Erro de compilacao com: $CC $FLAGS" "$tmp/err"; return 1
	fi

	# 3. main: programa precisa ter, funcao nao pode ter
	if [ "$TIPO" = "prog" ]; then
		if ! _simbolos T "$tmp/aluno.o" | grep -qx main; then
			_ko "Este exercicio e um PROGRAMA: precisa ter int main(int argc, char **argv)."; return 1
		fi
	else
		if _simbolos T "$tmp/aluno.o" | grep -qx main; then
			_ko "Este exercicio e uma FUNCAO: o arquivo entregue NAO pode ter main().
A moulinette usa o main dela e da erro de 'multiple definition of main'."; return 1
		fi
	fi

	# 4. funcoes proibidas (o compilador troca printf por puts/putchar sozinho)
	perm=" $PERMITIDAS "
	case "$perm" in *" printf "*) perm="$perm puts putchar " ;; esac
	proib=""
	for f in $(_simbolos U "$tmp/aluno.o"); do
		case "$f" in __*|_GLOBAL_OFFSET_TABLE_|dyld_stub_binder) continue ;; esac
		case "$perm" in *" $f "*) continue ;; esac
		# chamadas que o COMPILADOR cria sozinho (ex: int t[256] = {0} vira
		# memset no clang): so contam se voce escreveu a chamada no codigo
		case "$f" in
			memset|memcpy|memmove|bzero)
				grep -q "\<$f[[:space:]]*(" "$src"/*.c || continue ;;
			puts|putchar)
				if ! grep -q "\<$f[[:space:]]*(" "$src"/*.c; then
					grep -q "\<printf[[:space:]]*(" "$src"/*.c && f="printf"
				fi ;;
		esac
		case "$proib " in *" $f "*) ;; *) proib="$proib $f" ;; esac
	done
	if [ -n "$proib" ]; then
		_ko "Funcao proibida usada:$proib
Permitidas neste exercicio: ${PERMITIDAS:-nenhuma}"; return 1
	fi

	# 5. monta o executavel de teste
	if [ "$TIPO" = "prog" ]; then
		if ! $CC $FLAGS "$tmp/aluno.o" -o "$tmp/bin" 2> "$tmp/err"; then
			_ko "Erro ao gerar o executavel" "$tmp/err"; return 1
		fi
	else
		if ! _simbolos T "$tmp/aluno.o" | grep -qx "$ex"; then
			_ko "Nao encontrei a funcao '$ex' (nome diferente do enunciado? static?)."; return 1
		fi
		if ! $CC $FLAGS -I "$MOTOR" "${inc[@]}" "$EXS/$ex/main.c" "$tmp/aluno.o" -o "$tmp/bin" 2> "$tmp/err"; then
			_ko "Nao compilou com o main de teste (o prototipo esta EXATAMENTE igual ao do enunciado?)" "$tmp/err"; return 1
		fi
	fi

	# 6. roda e compara teste por teste
	rodar_testes "$ex" "$tmp/bin" "$tmp/saida"
	local esp ok=1 total=0 passou=0 nome
	for esp in "$EXS/$ex/esperado"/*.txt; do
		total=$((total + 1))
		nome="$(basename "$esp")"
		if cmp -s "$esp" "$tmp/saida/$nome"; then
			passou=$((passou + 1))
		elif [ $ok -eq 1 ]; then
			ok=0
			{
				echo "Teste que falhou: $(cat "$tmp/saida/${nome%.txt}.cmd")"
				echo "(o \$ marca o fim de cada linha, como no cat -e)"
				echo
				echo "----------- ESPERADO -----------"
				_mostrar "$esp"
				echo "----------- SUA SAIDA ----------"
				_mostrar "$tmp/saida/$nome"
				echo "--------------------------------"
			} > "$tmp/diff"
		fi
	done
	if [ $ok -eq 0 ]; then
		echo "Testes OK: $passou de $total" >> "$tmp/diff"
		cp "$tmp/diff" "$tmp.diff"
		_ko "A saida esta diferente da esperada." "$tmp.diff"
		echo
		sed -n '1,45p' "$tmp.diff"
		[ "$(wc -l < "$tmp.diff")" -gt 45 ] && echo "${CINZA}(... trace completo no arquivo de trace)${RESET}"
		rm -f "$tmp.diff"
		return 1
	fi

	echo "${VERDE}>>>>>>>>>> $ex: SUCCESS <<<<<<<<<<${RESET}  ($total/$total testes)"
	{ echo "$(date)  exercicio: $ex"; echo "SUCCESS ($total testes)"; } >> "$trace"
	rm -rf "$tmp"
	return 0
}

listar_nivel() { # nivel -> exercicios
	local d
	for d in "$EXS"/*/; do
		grep -qx "NIVEL=$1" "$d/info" && basename "$d"
	done
}

sortear() { # nivel [excluir] -> exercicio aleatorio
	local l=() e
	for e in $(listar_nivel "$1"); do
		[ "$e" != "$2" ] && l+=("$e")
	done
	[ ${#l[@]} -eq 0 ] && l=($(listar_nivel "$1"))
	[ ${#l[@]} -eq 0 ] && return 1
	echo "${l[$((RANDOM % ${#l[@]}))]}"
}
