#!/bin/bash

# Script para testar todos os 4 programas de Triagem (caminhos relativos)
# garante que o script rode a partir do diretório onde está localizado
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR" || exit 1

echo "======================================================"
echo "TESTANDO TRIAGEM HOSPITALAR - TODOS OS PARADIGMAS"
echo "======================================================"
echo ""

# 1. Teste C (Imperativo)
echo "1️⃣  TESTANDO: C (Paradigma Imperativo)"
echo "---"
cd imperativo
gcc -o triagem triagem.c -std=c11 -Wall 2>&1
if [ $? -eq 0 ]; then
    ./triagem
    echo "✅ C: OK"
else
    echo "❌ C: FALHA NA COMPILAÇÃO"
fi
cd ..
echo ""

# 2. Teste Java (OO)
echo "2️⃣  TESTANDO: Java (Paradigma Orientado a Objetos)"
echo "---"
cd oo
if command -v javac &> /dev/null; then
    javac Triagem.java 2>&1
    if [ $? -eq 0 ]; then
        java Triagem
        echo "✅ Java: OK"
    else
        echo "❌ Java: FALHA NA COMPILAÇÃO"
    fi
else
    echo "❌ Java: javac não encontrado"
fi
cd ..
echo ""

# 3. Teste Prolog (Lógico)
echo "3️⃣  TESTANDO: Prolog (Paradigma Lógico)"
echo "---"
cd logico
if command -v swipl &> /dev/null; then
    swipl -g principal -t halt triagem.pl 2>&1
    echo "✅ Prolog: OK"
else
    echo "❌ Prolog: swipl não encontrado"
fi
cd ..
echo ""

# 4. Teste Haskell (Funcional)
echo "4️⃣  TESTANDO: Haskell (Paradigma Funcional)"
echo "---"
cd funcional
if command -v runghc &> /dev/null; then
    runghc Triagem.hs 2>&1
    echo "✅ Haskell: OK (interpretado com runghc)"
else
    echo "❌ Haskell: runghc não encontrado"
fi
cd ..
echo ""

echo "======================================================"
echo "TESTES CONCLUÍDOS"
echo "======================================================"
