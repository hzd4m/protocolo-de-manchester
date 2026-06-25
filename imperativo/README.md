# Triagem Hospitalar — Paradigma Imperativo (C)

## Versão utilizada
- GCC 11+ (testado com `gcc -std=c11`)

## Compilar
```bash
gcc -o triagem triagem.c -std=c11 -Wall
```

## Executar
```bash
./triagem
```

## Dependências externas
Nenhuma. Apenas a biblioteca padrão (`stdio.h`, `string.h`).

## Saída esperada
Dois casos de teste (seções 3 e 8 do enunciado), ambos classificados como **LARANJA**.
As justificativas são rotuladas pela cor a que cada regra pertence; a cor final é a de maior gravidade.
