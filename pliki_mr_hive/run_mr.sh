#!/bin/bash

# run.sh input_dir1 output_dir3
# Skrypt przeznaczony do uruchomienia BEZPOŚREDNIO na klastrze Master.

# Sprawdzenie liczby argumentów
if [ "$#" -ne 2 ]; then
    echo "Użycie: $0 <input_dir1> <output_dir3>"
    echo "Przykład: $0 gs://{bucket}/{projectdir}/input/datasource1/ gs://{bucket}/{projectdir}/output/mr_result/"
    exit 1
fi

INPUT_DIR1=$1
OUTPUT_DIR3=$2

# Definicja nazw skryptów Pythona (lokalnie w bieżącym katalogu)
MAPPER_SCRIPT="mapper.py"
COMBINER_SCRIPT="combiner.py"
REDUCER_SCRIPT="reducer.py"

echo "Usuwanie katalogu wynikowego $OUTPUT_DIR3 (jeśli istnieje)..."
hadoop fs -rm -r -skipTrash "$OUTPUT_DIR3" 2>/dev/null
if [ $? -eq 0 ]; then
    echo "Poprzedni katalog wynikowy usunięty."
else
    echo "Katalog wynikowy nie istniał lub wystąpił błąd usuwania (ignorowany)."
fi

echo "Uruchamianie zadania MapReduce z Combinerem za pomocą mapred streaming..."

mapred streaming \
    -files "$MAPPER_SCRIPT,$COMBINER_SCRIPT,$REDUCER_SCRIPT" \
    \
    -input "$INPUT_DIR1" \
    -output "$OUTPUT_DIR3" \
    \
    -mapper "$MAPPER_SCRIPT" \
    -combiner "$COMBINER_SCRIPT" \
    -reducer "$REDUCER_SCRIPT"

if [ $? -eq 0 ]; then
    echo "Zadanie MapReduce zakończone pomyślnie. Wynik w: $OUTPUT_DIR3"
else
    echo "Błąd podczas wykonywania zadania MapReduce!"
    exit 1
fi

exit 0