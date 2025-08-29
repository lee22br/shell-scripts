#!/bin/bash

# Verifica se o número de parâmetros é o correto
if [ "$#" -ne 2 ]; then
    echo "Uso: $0 <arquivo_de_entrada> <arquivo_de_saida>"
    echo "Exemplo: $0 resource/arquivo.txt resource/script_update.sql"
    exit 1
fi

# Atribui os parâmetros às variáveis
INPUT_FILE="$1"
OUTPUT_FILE="$2"

# Garante que o diretório de saída exista
mkdir -p "$(dirname "$OUTPUT_FILE")"

# Limpa o arquivo de saída antes de começar, se ele existir
> "$OUTPUT_FILE"

# Verifica se o arquivo de entrada existe
if [ ! -f "$INPUT_FILE" ]; then
    echo "Erro: O arquivo de entrada não foi encontrado em $INPUT_FILE"
    exit 1
fi

echo "Iniciando a geração do script SQL..."
echo "Entrada: $INPUT_FILE"
echo "Saída: $OUTPUT_FILE"

# Lê o arquivo de entrada linha por linha
while IFS= read -r line; do
    # Usa 'tr' para substituir vírgulas por espaços, facilitando a iteração
    # Usa 'xargs' para remover espaços em branco e lidar com cada valor
    echo "$line" | tr ',' ' ' | xargs -n 1 | while read -r value; do
        if [ -n "$value" ]; then
            # Constrói a sentença SQL
            SQL_STATEMENT="\t\tUPDATE UW_PROCESS 
            SET STATUS_CD = 'WITHDRAWN' 
            WHERE SUBJECT_REF_ID = '$value';"

            # Escreve a sentença no arquivo de saída
            echo -e "$SQL_STATEMENT" >> "$OUTPUT_FILE"

            echo "Gerado SQL para: $value"
        fi
    done
done < "$INPUT_FILE"

echo -e "\nScript SQL gerado com sucesso em: $OUTPUT_FILE"
