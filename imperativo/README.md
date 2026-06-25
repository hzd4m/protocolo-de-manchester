# 🏥 Classificador de Triagem Hospitalar — 4 Paradigmas

Um mesmo problema — classificar a urgência de um paciente segundo o **protocolo de Manchester simplificado** — resolvido em **quatro paradigmas de programação** diferentes:

| Paradigma | Linguagem | Pasta |
|---|---|---|
| Imperativo | C | [`imperativo/`](imperativo/) |
| Orientado a Objetos | Java | [`oo/`](oo/) |
| Funcional | Haskell | [`funcional/`](funcional/) |
| Lógico | Prolog | [`logico/`](logico/) |

Trabalho da disciplina de **Paradigmas de Linguagens de Programação** — UESPI.

---

## 🎯 O problema

A partir de cinco dados de um paciente — temperatura, pressão sistólica, frequência cardíaca, lista de sintomas e idade — o sistema atribui um **nível de urgência** (vermelho, laranja, amarelo, verde ou azul) e lista as **regras que justificaram** a classificação.

A regra central é a **prioridade**: quando várias regras de gravidades diferentes são satisfeitas ao mesmo tempo, a cor final é a mais grave — mas todas as regras verdadeiras aparecem como justificativa.

### Tabela de regras

| Cor | Critério (qualquer condição ativa a cor) |
|---|---|
| 🔴 Vermelho | dor_peito **OU** falta_ar **OU** frequência cardíaca > 150 |
| 🟠 Laranja | temperatura > 39,5 **OU** pressão > 180 **OU** frequência cardíaca > 120 |
| 🟡 Amarelo | temperatura > 38 **OU** pressão > 140 **OU** idade > 70 |
| 🟢 Verde | temperatura entre 37,5 e 38 **OU** pressão entre 130 e 140 |
| 🔵 Azul | nenhuma regra anterior ativada |

Prioridade: **vermelho > laranja > amarelo > verde > azul**

---

## 💡 A ideia comum às quatro implementações

Para garantir resultados idênticos entre as linguagens, todas seguem a mesma estratégia:

1. Cada cor tem um **peso de gravidade** (azul=0 … vermelho=4).
2. Todas as regras são avaliadas; cada regra verdadeira gera uma justificativa **rotulada com a sua cor** (ex.: `[AMARELO] idade > 70`).
3. A cor final é o **maior peso** entre as regras satisfeitas.
4. Todas as justificativas verdadeiras são exibidas — só a *cor final* segue a maior gravidade.

O interessante é como cada paradigma **expressa** essa mesma lógica:

- **C** mantém um nível na memória e o **atualiza** a cada regra (cadeia de `if`).
- **Java** transforma cada regra num **objeto** (padrão Strategy); o motor não conhece as regras.
- **Haskell** **calcula** a cor como `maximum` das regras ativas, sem estado.
- **Prolog** **declara** as regras como fatos e usa `findall` para coletar tudo.

---

## ▶️ Como rodar

Cada pasta tem um `README.md` com instruções detalhadas. Resumo:

```bash
# Imperativo (C)
cd imperativo && gcc -o triagem triagem.c -std=c11 -Wall && ./triagem

# Orientado a Objetos (Java)
cd oo && javac Triagem.java && java Triagem

# Funcional (Haskell)
cd funcional && runghc Triagem.hs

# Lógico (Prolog)
cd logico && swipl -g principal -t halt triagem.pl
```

---

## ✅ Saída esperada

As quatro implementações produzem saída equivalente. Exemplo (paciente com temperatura 39.8, pressão 135, idade 72):

```
Nivel de urgencia: LARANJA
Justificativas:
  - [LARANJA] temperatura > 39.5
  - [AMARELO] temperatura > 38
  - [AMARELO] idade > 70
  - [VERDE]   pressao_sistolica entre 130 e 140
```

---

## 📂 Estrutura

```
.
├── imperativo/    # C
│   ├── triagem.c
│   └── README.md
├── oo/            # Java
│   ├── Triagem.java
│   └── README.md
├── funcional/     # Haskell
│   ├── Triagem.hs
│   └── README.md
├── logico/        # Prolog
│   ├── triagem.pl
│   └── README.md
└── README.md
```
