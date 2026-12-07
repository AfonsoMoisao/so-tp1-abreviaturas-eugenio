#!/bin/bash

TESTE="dados/teste.txt"
SAIDA="resultados/metricas_simulacao.txt"

if [ ! -f "$TESTE" ]; then
    echo "Erro: ficheiro $TESTE não encontrado. Execute primeiro scripts/01_dividir_dados.sh."
    exit 1
fi

mkdir -p resultados

simular() {
    local nome="$1"
    local dic="$2"

    if [ ! -f "$dic" ]; then
        echo "Erro: dicionário $dic não encontrado."
        exit 1
    fi

    gawk -F'\t' -v nome="$nome" '
    function minusculas(s) {
        s = tolower(s)
        gsub(/Á/, "á", s); gsub(/À/, "à", s); gsub(/Â/, "â", s); gsub(/Ã/, "ã", s)
        gsub(/É/, "é", s); gsub(/Ê/, "ê", s); gsub(/Í/, "í", s)
        gsub(/Ó/, "ó", s); gsub(/Ô/, "ô", s); gsub(/Õ/, "õ", s)
        gsub(/Ú/, "ú", s); gsub(/Ç/, "ç", s)
        return s
    }
    # Primeiro ficheiro: carregar dicionário (palavra -> abreviatura)
    NR == FNR {
        if (NF >= 2) {
            dict[$2] = $1
            tam_dic++
        }
        next
    }
    # Segundo ficheiro: simular escrita em dados/teste.txt
    {
        chars_orig += length($0) + 1
        resto = $0
        nova = ""

        while (match(resto, /[A-Za-zÁÀÂÃÉÊÍÓÔÕÚÇáàâãéêíóôõúç]+/)) {
            antes = substr(resto, 1, RSTART - 1)
            pal = substr(resto, RSTART, RLENGTH)
            resto = substr(resto, RSTART + RLENGTH)

            total_pal++
            p_min = minusculas(pal)
            if (p_min in dict) {
                nova = nova antes dict[p_min]
                subst++
            } else {
                nova = nova antes pal
            }
        }
        nova = nova resto
        chars_abrev += length(nova) + 1
    }
    END {
        poupanca = ((chars_orig - chars_abrev) / chars_orig) * 100
        cob_pal = (subst / total_pal) * 100

        printf "=== %s ===\n", nome
        printf "Abreviaturas no dicionário: %d\n", tam_dic
        printf "Total de palavras no teste: %d\n", total_pal
        printf "Palavras substituídas:      %d (%.2f%%)\n", subst, cob_pal
        printf "Caracteres (original):      %d\n", chars_orig
        printf "Caracteres (abreviado):     %d\n", chars_abrev
        printf "Caracteres poupados:        %d\n", chars_orig - chars_abrev
        printf "Poupança de caracteres:     %.2f%%\n\n", poupanca
    }
    ' "$dic" "$TESTE"
}

{
    echo "============================================================"
    echo "  RESULTADOS DA SIMULAÇÃO DE ESCRITA (dados/teste.txt)"
    echo "============================================================"
    echo ""
    simular "Abordagem 1: Contração" "resultados/abreviaturas_contracao.txt"
    simular "Abordagem 2: Truncagem" "resultados/abreviaturas_truncagem.txt"
    simular "Abordagem 3: Híbrida Saliente" "resultados/abreviaturas_metodo3.txt"
} | tee "$SAIDA"

echo "Resumo guardado em: $SAIDA"
