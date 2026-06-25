#!/bin/bash

# Script para compilar APENAS (sem testar) com caminhos relativos
# garante que o script rode a partir do diretório onde está localizado
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR" || exit 1

echo "Compilando todos os códigos..."
echo ""

# C
echo "📝 Compilando C..."
cd imperativo && gcc -o triagem triagem.c -std=c11 -Wall && echo "✅ C compilado" || echo "❌ Erro ao compilar C"
cd ..

# Java
echo "📝 Compilando Java..."
cd oo && javac Triagem.java 2>/dev/null && echo "✅ Java compilado" || echo "⚠️  Java ainda não disponível"
cd ..

# Haskell
echo "📝 Compilando Haskell..."
cd funcional && ghc -o triagem Triagem.hs 2>/dev/null && echo "✅ Haskell compilado" || echo "⚠️  Haskell ainda não disponível"
cd ..

echo ""
echo "✅ Compilação concluída!"
