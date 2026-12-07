#!/bin/bash

TREINO="dados/treino.txt"
SAIDA="resultados/abreviaturas_metodo3.txt"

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
function sem_acento(s) {
    gsub(/[áàâã]/, "a", s)
    gsub(/[éê]/, "e", s)
    gsub(/[í]/, "i", s)
    gsub(/[óôõ]/, "o", s)
    gsub(/[ú]/, "u", s)
    return s
}
{
    total_unicas++
    p = $2
    ordem[total_unicas] = p
    vocab[p] = 1
}
END {
    for (i = 1; i <= total_unicas; i++) {
        p = ordem[i]
        tam = length(p)

        # Ignorar palavras com menos de 4 caracteres
        if (tam < 4) continue
        candidatas++

        # Construir esqueleto saliente: 1.ª letra (sem acento) + consoantes restantes
        inicial = sem_acento(substr(p, 1, 1))
        resto = substr(p, 2)
        gsub(/[aeiouáàâãéêíóôõú]/, "", resto)
        esq = inicial resto
        tam_esq = length(esq)
        ultima = sem_acento(substr(p, tam, 1))

        encontrou = 0

        # Nível 1: prefixo mínimo do esqueleto saliente (>= 2 letras)
        for (k = 2; k <= tam_esq && k < tam; k++) {
            cand = substr(esq, 1, k)
            if (cand in vocab) {
                bloqueadas_vocab++
                continue
            }
            if (!(cand in usadas)) {
                usadas[cand] = p
                geradas++
                via_esqueleto++
                soma_abrev += length(cand)
                soma_orig += tam
                encontrou = 1
                break
            }
        }

        # Nível 2: esqueleto saliente + última letra da palavra (desempate mnemónico)
        if (!encontrou) {
            for (k = 2; k <= tam_esq && (k + 1) < tam; k++) {
                cand = substr(esq, 1, k) ultima
                if (cand in vocab) {
                    bloqueadas_vocab++
                    continue
                }
                if (!(cand in usadas)) {
                    usadas[cand] = p
                    geradas++
                    via_ultima++
                    soma_abrev += length(cand)
                    soma_orig += tam
                    encontrou = 1
                    break
                }
            }
        }

        # Nível 3: recurso a prefixo normal (sem acentos) com proteção lexical
        if (!encontrou) {
            p_norm = sem_acento(p)
            for (k = 2; k < tam; k++) {
                cand = substr(p_norm, 1, k)
                if (cand in vocab) {
                    bloqueadas_vocab++
                    continue
                }
                if (!(cand in usadas)) {
                    usadas[cand] = p
                    geradas++
                    via_prefixo++
                    soma_abrev += length(cand)
                    soma_orig += tam
                    encontrou = 1
                    break
                }
            }
        }

        if (!encontrou) {
            sem_abrev++
        }
    }

    PROCINFO["sorted_in"] = "@ind_str_asc"
    for (a in usadas) {
        printf "%s\t%s\n", a, usadas[a] > saida
    }
    close(saida)

    printf "=== Abordagem 3: Híbrida Saliente com Proteção Lexical ===\n"
    printf "Palavras únicas no treino:       %d\n", total_unicas
    printf "Candidatas (>= 4 letras):        %d\n", candidatas
    printf "Abreviaturas geradas:            %d\n", geradas
    printf "  - via esqueleto saliente:      %d\n", via_esqueleto
    printf "  - via esqueleto + letra final: %d\n", via_ultima
    printf "  - via prefixo de recurso:      %d\n", via_prefixo
    printf "Sem abreviatura válida:          %d\n", sem_abrev
    printf "Conflitos evitados com palavras: %d\n", bloqueadas_vocab
    if (geradas > 0) {
        printf "Tamanho médio (original):        %.2f caracteres\n", soma_orig / geradas
        printf "Tamanho médio (abreviatura):     %.2f caracteres\n", soma_abrev / geradas
    }
    printf "Ficheiro guardado em:            %s\n", saida
}
'
