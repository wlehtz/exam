#!/bin/bash
# Motor de correcao no estilo da moulinette/examshell da 42.
# Nao contem nenhuma resposta: so os testes e as saidas esperadas.

RAIZ="${RAIZ:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
MOTOR="$RAIZ/.motor"
EXS="$MOTOR/exercicios"
FLAGS="-Wall -Wextra -Werror"
CC="${CC:-cc}"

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
	NIVEL=""; TIPO=""; PERMITIDAS=""; ARQUIVOS=""
	source "$EXS/$1/info"
}

_status_execucao() { # codigo de saida -> texto (vazio se normal)
	local rc=$1
	if [ "$rc" -eq 124 ] || [ "$rc" -eq 142 ]; then echo "[TIMEOUT: loop infinito ou muito lento]"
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
			_timeout "$bin" "$@" > "$dest/saida.raw" 2>/dev/null
			rc=$?
			{
				cat -e "$dest/saida.raw"
				st="$(_status_execucao $rc)"
				[ -n "$st" ] && echo "$st"
			} > "$dest/$(printf '%02d' $n).txt"
			printf '%s\n' "./$ex $linha" > "$dest/$(printf '%02d' $n).cmd"
		done < "$EXS/$ex/args"
		rm -f "$dest/saida.raw"
	else
		_timeout "$bin" > "$dest/01.raw" 2>/dev/null
		rc=$?
		{
			cat -e "$dest/01.raw"
			st="$(_status_execucao $rc)"
			[ -n "$st" ] && echo "$st"
		} > "$dest/01.txt"
		echo "(main de teste da moulinette)" > "$dest/01.cmd"
		rm -f "$dest/01.raw"
	fi
}

# --------------------------------------------------------------- correcao
# corrigir <exercicio> <pasta onde estao os arquivos do aluno> <arquivo trace>
# retorna 0 = OK, 1 = KO
corrigir() {
	local ex="$1" src="$2" trace="$3" tmp f perm proib fornecido inc
	tmp="$(mktemp -d)"
	_info "$ex"
	fornecido="$EXS/$ex/fornecido"
	inc="-I $src"
	[ -d "$fornecido" ] && inc="-I $fornecido -I $src"
	: > "$trace"

	_ko() {
		echo "${VERMELHO}>>>>>>>>>> FAILURE <<<<<<<<<<${RESET}"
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
(Confira o nome da pasta, o nome do arquivo e se voce fez git add/commit/push.)"
			return 1
		fi
	done

	# 2. compila o arquivo .c sozinho com as flags
	if ! $CC $FLAGS $inc -c "$src/$ex.c" -o "$tmp/aluno.o" 2> "$tmp/err"; then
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
		case "$perm" in *" $f "*) ;; *) proib="$proib $f" ;; esac
	done
	if [ -n "$proib" ]; then
		local dica=""
		case "$proib" in *puts*|*putchar*) dica="
(Se voce usou printf: o compilador troca printf(\"...\\n\") por puts/putchar,
 mas de qualquer forma printf NAO e permitido aqui.)" ;; esac
		_ko "Funcao proibida usada:$proib
Permitidas neste exercicio: ${PERMITIDAS:-nenhuma}$dica"; return 1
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
		if ! $CC $FLAGS -I "$MOTOR" $inc "$EXS/$ex/main.c" "$tmp/aluno.o" -o "$tmp/bin" 2> "$tmp/err"; then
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
				cat "$esp"
				echo "----------- SUA SAIDA ----------"
				cat "$tmp/saida/$nome"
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

	echo "${VERDE}>>>>>>>>>> SUCCESS <<<<<<<<<<${RESET}  ($total/$total testes)"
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
	echo "${l[$((RANDOM % ${#l[@]}))]}"
}
