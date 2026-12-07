#!/bin/bash

TREINO="dados/treino.txt"
SAIDA="resultados/abreviaturas_truncagem.txt"

if [ ! -f "$TREINO" ]; then
    echo "Erro: ficheiro $TREINO não encontrado. Execute primeiro scripts/01_dividir_dados.sh."
    exit 1
fi

mkdir -p resultados

# 1. Extrair palavras em minúsculas e contar frequências no treino
gawk '
function minusculas(s) {
    s = tolower(s)
    gsub(/Á/, "á", s); gsub(/À/, "à", s); gsub(/Â/, "â", s); gsub(/Ã/, "ã", s)
    gsub(/É/, "é", s); gsub(/Ê/, "ê", s); gsub(/Í/, "í", s)
    gsub(/Ó/, "ó", s); gsub(/Ô/, "ô", s); gsub(/Õ/, "õ", s)
    gsub(/Ú/, "ú", s); gsub(/Ç/, "ç", s)
    return s
}
{
    linha = minusculas($0)
    gsub(/[^a-záàâãéêíóôõúç]+/, " ", linha)
    n = split(linha, palavras, " ")
    for (i = 1; i <= n; i++) {
        if (palavras[i] != "") freq[palavras[i]]++
    }
}
END {
    for (p in freq) printf "%d\t%s\n", freq[p], p
}
' "$TREINO" \
| LC_ALL=C sort -t$'\t' -k1,1nr -k2,2 \
| gawk -F'\t' -v saida="$SAIDA" '
{
    total_unicas++
    p = $2
    tam = length(p)

    # Ignorar palavras com menos de 4 caracteres
    if (tam < 4) next
    candidatas++

    # Truncagem: procurar o prefixo mais curto possível (>= 2 letras) ainda livre
    encontrou = 0
    for (k = 2; k < tam; k++) {
        pref = substr(p, 1, k)
        if (!(pref in usadas)) {
            usadas[pref] = p
            geradas++
            soma_abrev += k
            soma_orig += tam
            encontrou = 1
            break
        }
    }

    if (!encontrou) {
        sem_prefixo++
    }
}
END {
    PROCINFO["sorted_in"] = "@ind_str_asc"
    for (a in usadas) {
        printf "%s\t%s\n", a, usadas[a] > saida
    }
    close(saida)

    printf "=== Abordagem 2: Truncagem ===\n"
    printf "Palavras únicas no treino:   %d\n", total_unicas
    printf "Candidatas (>= 4 letras):    %d\n", candidatas
    printf "Sem prefixo livre (< tam):   %d\n", sem_prefixo
    printf "Abreviaturas geradas:        %d\n", geradas
    if (geradas > 0) {
        printf "Tamanho médio (original):    %.2f caracteres\n", soma_orig / geradas
        printf "Tamanho médio (abreviatura): %.2f caracteres\n", soma_abrev / geradas
    }
    printf "Ficheiro guardado em:        %s\n", saida
}
'
