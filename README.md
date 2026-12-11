# Desenvolvimento e Avaliação de Abreviaturas para o Sistema Eugénio

Trabalho Prático 1 da unidade curricular de **Sistemas Operativos** — geração automática e avaliação de dicionários de abreviaturas para o sistema de comunicação aumentativa e alternativa [Eugénio](https://labsi2.ipbeja.pt/eugenio/), implementados exclusivamente com ferramentas de linha de comandos Linux.

## Estrutura do Repositório

    so-tp1-abreviaturas-eugenio/
    ├── README.md
    ├── .gitignore
    ├── dados/
    │   ├── frases.txt                     # Fichero original fornecido (1 320 parágrafos)
    │   ├── treino.txt                     # Conjunto de treino — 80% (1 056 parágrafos)
    │   └── teste.txt                      # Conjunto de teste  — 20% (264 parágrafos)
    ├── scripts/
    │   ├── 01_dividir_dados.sh            # Limpeza de CRLF e divisão reproduzível 80/20
    │   ├── 02_contracao.sh                # Abordagem 1: Contração (remoção de vogais)
    │   ├── 03_truncagem.sh                # Abordagem 2: Truncagem (prefixo mínimo livre)
    │   ├── 04_metodo3.sh                  # Abordagem 3: Método Híbrido (Contração + Truncagem)
    │   └── 05_simular_escrita.sh          # Simulação da escrita e cálculo de métricas
    ├── resultados/
    │   ├── abreviaturas_contracao.txt     # Dicionário da Abordagem 1
    │   ├── abreviaturas_truncagem.txt     # Dicionário da Abordagem 2
    │   ├── abreviaturas_metodo3.txt       # Dicionário da Abordagem 3
    │   └── metricas_simulacao.txt         # Resumo comparativo das métricas
    └── docs/
        ├── relatorio.pdf                  # Relatório técnico final
        └── apresentacao.pdf               # Slides de apoio à defesa oral

## Requisitos

Ambiente Linux (testado em Ubuntu 22.04.5 LTS) com os seguintes utilitários:

    sudo apt update && sudo apt install -y git gawk dos2unix

## Como Executar

A partir da raiz do repositório, execute os scripts pela ordem numerada:

    ./scripts/01_dividir_dados.sh
    ./scripts/02_contracao.sh
    ./scripts/03_truncagem.sh
    ./scripts/04_metodo3.sh
    ./scripts/05_simular_escrita.sh

Cada script de geração de abreviaturas produz um ficheiro em `resultados/` com duas colunas separadas por tabulação (`abreviatura<TAB>palavra_original`).

## Abordagens Implementadas

1. **Abordagem 1 — Contração (`02_contracao.sh`):** Remove todas as vogais (simples e acentuadas) de palavras com 4 ou mais caracteres, mantendo abreviaturas com pelo menos 2 consoantes. As colisões são resolvidas dando prioridade à palavra mais frequente no conjunto de treino.
2. **Abordagem 2 — Truncagem (`03_truncagem.sh`):** Atribui a cada palavra (por ordem decrescente de frequência) o prefixo mais curto disponível com pelo menos 2 letras, alargando o prefixo automaticamente sempre que existe colisão.
3. **Abordagem 3 — Método Híbrido (Contração + Truncagem) (`04_metodo3.sh`):** Inspirada na codificação por letras salientes (*Salient-Letter Encoding*), preserva sempre a primeira letra da palavra seguida das suas consoantes, recorrendo à letra final para desempate mnemónico e impedindo que qualquer abreviatura coincida com uma palavra real do vocabulário de treino.

## Resultados Experimentais

Avaliação efetuada sobre o conjunto de teste `dados/teste.txt` (**18 607** palavras alfabéticas; **116 882** caracteres totais):

| Métrica | Abordagem 1: Contração | Abordagem 2: Truncagem | Abordagem 3: Método Híbrido (Contração + Truncagem) |
| :--- | :---: | :---: | :---: |
| **Abreviaturas no dicionário** | 8 294 | 10 857 | **11 852** |
| **Palavras substituídas** | 6 963 (37,42%) | 8 641 (46,44%) | **9 117 (49,00%)** |
| **Caracteres (original)** | 116 882 | 116 882 | 116 882 |
| **Caracteres (abreviado)** | 94 367 | 88 890 | **85 434** |
| **Caracteres poupados** | 22 515 | 27 992 | **31 448** |
| **Poupança de caracteres (%)** | 19,26% | 23,95% | **26,91%** |

A **Abordagem 3 Método Híbrido (Contração + Truncagem)** obteve o melhor desempenho global, atingindo **26,91%** de poupança de caracteres e evitando **4 835** conflitos potenciais com palavras válidas do português.

## Autor

**Afonso Moisão** — Sistemas Operativos (2026)
