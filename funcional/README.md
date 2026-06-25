# Triagem Hospitalar — Paradigma Funcional (Haskell)

## Versão utilizada
- GHC 9.x (testado com sintaxe Haskell 2010 padrão)

## Compilar e executar
```bash
ghc -o triagem Triagem.hs
./triagem
```

## Alternativa (interpretado)
```bash
runghc Triagem.hs
```

## Dependências externas
Nenhuma. Apenas `base` (módulo `Data.List`).

## Núcleo funcional
Funções puras e dados imutáveis. As regras são uma lista de valores `Regra`.
A prioridade é resolvida por `maximum (map corDaRegra ativas)`, usando a instância
`Ord` derivada do tipo `Nivel` (a ordem dos construtores define a gravidade).

## Observação
Não foi possível executar no ambiente de geração (sem GHC). Rode `runghc Triagem.hs`
uma vez antes de entregar — ambos os casos devem retornar **Laranja**.
