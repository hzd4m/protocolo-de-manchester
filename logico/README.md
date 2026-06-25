# Triagem Hospitalar — Paradigma Lógico (Prolog)

## Versão utilizada
- SWI-Prolog 9.x

## Executar (modo script)
```bash
swipl -g principal -t halt triagem.pl
```

## Executar (REPL)
```bash
swipl
?- [triagem].
?- principal.
```

## Consulta isolada (exemplo do enunciado)
```prolog
?- triagem(paciente(39.8, 135, 110, [febre], 72), Nivel, Justs).
```

## Dependências externas
Nenhuma. Apenas predicados nativos do SWI-Prolog.

## Modelagem
Fatos e regras, **sem** `assertz`/`retract`. A prioridade é modelada por `peso/2`
(inteiro de gravidade por cor); a cor final é a de maior peso entre as regras satisfeitas,
coletadas via `findall`.

## Observação
Não foi possível executar no ambiente de geração (sem SWI-Prolog). Rode uma vez antes de entregar
— ambos os casos devem retornar **laranja**.
