# Simulador de examshell da Piscina 42

Treino para a prova da Piscina 42. O simulador funciona como o examshell: sorteia um exercício por nível, a entrega é feita pelo git e um corretor no estilo da moulinette avalia o código.

- 72 exercícios do banco do exame (níveis 0 a 5) + 20 exercícios extras no estilo C00/C01
- Programas (argc/argv) e funções, com testes de casos de borda
- Compila com `cc -Wall -Wextra -Werror`, verifica as funções proibidas, main e nomes de arquivo
- **Não contém respostas**, só os enunciados, os testes e as saídas esperadas

## Como usar

```bash
git clone https://github.com/wlehtz/exam.git
cd exam
./treino.sh   # treino livre por nível
./exame.sh    # prova completa (4h ou 8h), entrega por git
```

Instruções completas em [LEIA-ME.txt](LEIA-ME.txt).
