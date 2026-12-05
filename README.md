# Simulador de examshell da Piscina

> ⭐ **Este simulador te ajudou? Dê uma estrela no repositório!**
> Clique em **Star** no canto superior direito desta página. É rápido, ajuda o projeto a chegar em mais gente da Piscina e me motiva a continuar melhorando.

Treino para a prova da Piscina. O simulador funciona como o examshell: sorteia um exercício por nível, a entrega é feita pelo git e um corretor no estilo da moulinette avalia o código.

- 72 exercícios do banco do exame (níveis 0 a 5) + 20 exercícios extras no estilo C00/C01
- Programas (argc/argv) e funções, com testes de casos de borda
- Compila com `cc -Wall -Wextra -Werror`, verifica as funções proibidas, o `main` e os nomes de arquivo
- Funciona com **gcc** e **clang**
- **Não contém respostas**, só os enunciados, os testes e as saídas esperadas

**Versão atual: v9 (05/12/2026).** A versão aparece no topo da tela quando você abre o `./exame.sh` ou o `./treino.sh`.

---

## Instalar

No computador da escola (só precisa de bash, cc e git, que já vêm instalados):

```bash
cd ~
git clone https://github.com/wlehtz/exam.git
cd exam
./exame.sh    # prova completa (4h ou 8h), entrega por git
./treino.sh   # treino livre por nível, sem tempo
```

## Atualizar

Dentro da pasta `exam`, rode:

```bash
cd ~/exam
git pull
```

Depois confira no topo da tela se a versão é a mais nova (veja o [histórico](#histórico-de-atualizações)).

> **Atenção:** se você ainda usa a pasta antiga que veio do arquivo `.tar.gz`, ela é a versão antiga e **não atualiza**. Use a pasta `exam` clonada do GitHub.

**Exame aberto na hora de atualizar:** digite `finish` (ou feche o terminal), rode `git pull` e abra o `./exame.sh` de novo. Ele pergunta se você quer continuar o exame que estava em andamento.

**Se o `git pull` der erro** porque você mexeu em algum arquivo do simulador, rode:
```bash
git stash
git pull
```
Seus exercícios (`rendu/` e `treino/`) não são afetados, porque o git ignora essas pastas.

---

## Como entregar no modo prova

Cada exercício vai numa **pasta com o nome dele**, dentro de `rendu/`:

```
rendu/
└── only_z/
    └── only_z.c
```

```bash
cd ~/exam/rendu
mkdir only_z
vim only_z/only_z.c
git add only_z/
git commit -m "only_z"
git push
```

Só depois disso digite `grademe` no examshell. O corretor só enxerga o que foi enviado com `git push`.

Comandos do examshell: `status`, `grademe`, `subject`, `modo`, `finish`, `help`.

---

## Histórico de atualizações

### v9 (05/12/2026): texto da opção "quando errar"
- Deixa claro que receber OUTRO exercício ao errar é o comportamento do examshell de verdade **tanto no exame semanal quanto na final**, e que continuar no mesmo exercício só existe no simulador.

### v8 (05/12/2026): auditoria e avisos antes de corrigir
- **Aviso antes do `grademe`:** se você tem arquivo alterado e **não commitado**, ou commit **sem `git push`**, o simulador avisa antes de corrigir (o corretor só vê o que foi enviado).
- **Um examshell por vez:** abrir o `./exame.sh` em duas janelas fazia uma apagar o progresso da outra. Agora a segunda janela avisa que já tem um aberto.
- **Corrigido:** no treino focado, a mensagem final dizia "TODOS (0 a 5)" mesmo começando em outro nível.
- **Auditoria:** os 149 exemplos dos enunciados conferem com o corretor, e 17 soluções erradas de propósito (esquecer `\n`, esquecer tab, não tratar INT_MIN, etc.) foram todas reprovadas, como deveriam.

### v7 (05/12/2026): sem o nome da instituição
- Removido o nome da instituição dos textos, scripts, enunciados e frases de teste.
- Corrigido no LEIA-ME: o exemplo de entrega usava a pasta antiga (`treino_exame_...`); agora usa `~/exam/rendu`.

### v6 (05/12/2026): treino focado, progresso e correção para clang antigo
- **Corrigido:** em computadores com clang mais antigo, o `ft_list_remove_if` dava erro de compilação para qualquer código (a correção da v2 usava uma opção que o clang antigo não conhece). Agora o simulador testa antes se o compilador aceita a opção.
- **Treino FOCADO** no `./exame.sh` (opção 3): prova de 2 horas que começa no nível que você escolher. Por exemplo, comece no nível 3 para treinar só os níveis mais difíceis.
- **Tempo restante no prompt:** `examshell [2h31]>`.
- **Comando `subject`** no exame: mostra o enunciado sem sair do examshell. (Na prova real ele não existe: lá você usa `cat`.)
- **Progresso no treino:** o menu mostra quantos você já passou em cada nível (`N0: 5/11  N1: 2/12 ...`) e sugere o próximo. Digite `p` para ir direto nele.
- **Norminette no treino:** depois de um SUCCESS, se a norminette estiver instalada, mostra os avisos de norma. Não reprova, porque no exame não tem norma, mas ajuda nos projetos C00, C01...
- Os comandos do treino aceitam letra maiúscula e espaço a mais.

### v5 (05/12/2026): revisão geral e mais proteções
- **Loop infinito que imprime sem parar:** antes podia encher o disco e travar a tela. Agora a saída é cortada e aparece `[SAIDA GIGANTE: ...]`.
- **Saída muito longa no trace:** mostra no máximo 40 linhas, com aviso de que foi cortada.
- **Programa que lê o teclado:** não trava mais o corretor esperando digitação.
- **Pasta `subjects/`:** agora só tem o enunciado do exercício atual. Antes os antigos continuavam lá e confundiam.
- **Pasta `rendu/` ou `subjects/` apagada sem querer:** ao continuar o exame, ele baixa de novo o que você já tinha enviado e recria o enunciado.
- **Exame salvo com arquivos faltando:** começa um exame novo em vez de dar erro.
- **Tempo acabou enquanto você digitava:** o comando não é mais aceito depois do fim da prova.
- **Muitos erros seguidos:** o cálculo da espera não estoura mais (máximo de 5 min).
- **Caminho com espaço** (por exemplo `/home/x/minha pasta/exam`): agora funciona.
- **Treino:** `s 9` (nível que não existe) mostra aviso em vez de dar erro.
- Crash e timeout aparecem numa linha separada na saída do trace.

### v4 (05/12/2026): perguntas validadas e aviso de espera
- **Corrigido:** digitar uma resposta inválida (por exemplo `n]` em vez de `n`) ligava o modo com espera sem avisar. Agora ele avisa "Resposta invalida" e pergunta de novo.
- A configuração escolhida aparece na tela e no `status`:
  `Configuracao: exame semanal | espera depois de erro: NAO | ao errar: troca de exercicio`
- Quando o `grademe` está bloqueado pela espera, aparece um aviso grande: **"NAO CORRIGI: voce precisa esperar mais X segundos"**.
- Comando novo **`modo`**: muda a espera e o que acontece quando você erra, no meio do exame, sem perder o progresso.
- Os comandos aceitam letra maiúscula e espaço a mais (`GradeMe` funciona).

### v3 (05/12/2026): fica claro qual exercício foi corrigido
- Antes de cada correção aparece **`CORRIGINDO: <exercício>`** e a pasta que o corretor vai procurar.
- O resultado mostra o nome do exercício: `only_a: FAILURE`, `only_z: SUCCESS`.
- Quando o exercício troca depois de um erro, aparece o bloco **`SEU EXERCICIO AGORA E: <novo>`**.
- O `status` mostra a **última correção**.
- Opção nova no começo do exame. Quando errar, você escolhe entre:
  1. receber outro exercício do mesmo nível (como na prova);
  2. continuar no mesmo exercício até acertar (melhor para aprender).
- A versão aparece no topo da tela.

### v2 (05/12/2026): explica quando a entrega está no lugar errado
- Quando não acha o arquivo, o corretor mostra **o que encontrou e para onde mover**. Exemplo:
  ```
  O corretor procura exatamente:  only_z/only_z.c
  O que encontrei:
    - 'a.out' e um arquivo compilado: apague
    - 'aff_z.c' esta solto e tem o nome de OUTRO exercicio (aff_z).
  ```
- Avisa quando a pasta existe no seu computador, mas **faltou o `git push`**.
- Avisa sobre nome errado, letra maiúscula na pasta e arquivos a mais (como `a.out`).
- **Corrigido no clang:** `int t[256] = {0};` vira um `memset` escondido e era acusado como função proibida. Agora não é mais.
- **Corrigido:** o protótipo do `ft_list_remove_if` (`int (*cmp)()`) dava erro no clang novo.
- Usar `printf` onde não pode agora aparece como `printf` na mensagem (antes aparecia `puts`).
- Os enunciados do `only_a` e do `only_z` agora têm exemplo com `cat -e`, mostrando que não tem `\n`.
- Começar um exame novo guarda o `rendu/` anterior em `.backup/`, em vez de apagar.

### v1 (04/12/2026): primeira versão
- Banco de exercícios do exame, níveis 0 a 5, mais os extras C00/C01.
- Entrega por git, tempo de prova, troca de exercício ao errar e espera entre correções.

---

Instruções completas em [LEIA-ME.txt](LEIA-ME.txt).

---

⭐ Gostou? **Deixe uma estrela** no repositório: https://github.com/wlehtz/exam
