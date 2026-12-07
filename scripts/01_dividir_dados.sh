#!/bin/bash

ENTRADA="dados/frases.txt"
TREINO="dados/treino.txt"
TESTE="dados/teste.txt"

# Verifica se o ficheiro original existe
if [ ! -f "$ENTRADA" ]; then
    echo "Erro: ficheiro $ENTRADA não encontrado."
    exit 1
fi

# Remove '\r' (formato Windows) e divide por parágrafos (4 treino / 1 teste)
tr -d '\r' < "$ENTRADA" | gawk -v treino="$TREINO" -v teste="$TESTE" '
BEGIN {
    RS = ""
    ORS = "\n\n"
    n_treino = 0
    n_teste = 0
}
{
    if (NR % 5 == 0) {
        print $0 > teste
        n_teste++
    } else {
        print $0 > treino
        n_treino++
    }
}
END {
    total = n_treino + n_teste
    printf "Total de parágrafos: %d\n", total
    printf "Treino (80%%): %d parágrafos (%.2f%%)\n", n_treino, (n_treino / total) * 100
    printf "Teste  (20%%): %d parágrafos (%.2f%%)\n", n_teste, (n_teste / total) * 100
}'
