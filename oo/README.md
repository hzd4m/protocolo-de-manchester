# Triagem Hospitalar — Paradigma Orientado a Objetos (Java)

## Versão utilizada
- JDK 17+ (qualquer JDK 8+ funciona; usa apenas lambdas e `java.util.function.Predicate`)

## Compilar
```bash
javac Triagem.java
```

## Executar
```bash
java Triagem
```

## Dependências externas
Nenhuma. Apenas a biblioteca padrão do Java.

## Arquitetura
Padrão **Strategy**: cada regra é um objeto `CriterioTriagem`. O `MotorTriagem` recebe a lista
de critérios injetada e não conhece nenhuma regra concreta. Prioridade no enum `NivelUrgencia`
(ordinal crescente = maior gravidade).

## Observação
Não foi possível executar no ambiente de geração (sem JDK). Rode `javac Triagem.java && java Triagem`
uma vez antes de entregar para confirmar a saída — ambos os casos devem retornar **LARANJA**.
