#!/bin/bash

# run_hive.sh input_dir3 input_dir4 output_dir6
# Skrypt przeznaczony do uruchomienia BEZPOŚREDNIO na klastrze Master (Dataproc).

# 1. Sprawdzenie liczby argumentów
if [ "$#" -ne 3 ]; then
    echo "Użycie: $0 <input_dir3> <input_dir4> <output_dir6>"
    echo "input_dir3: Katalog wynikowy MapReduce (3)"
    echo "input_dir4: Katalog danych o produktach (4)"
    echo "output_dir6: Katalog wynikowy Hive (6)"
    exit 1
fi

INPUT_DIR3=$1  # Wynik MapReduce (3)
INPUT_DIR4=$2  # Dane Produktowe (4)
OUTPUT_DIR6=$3 # Ostateczny wynik Hive (6)

HQL_SCRIPT="hive.hql"

# SerDe JAR jest zazwyczaj dostępny w Dataproc, ale dla pewności go definiujemy
# UWAGA: W Hive/Beeline SerDe powinno być już automatycznie dostępne (jeśli jest w CLASSPATH),
# ale polecenie ADD JAR musi być wciąż użyte, jeśli SerDe nie jest standardowe.
# W środowisku Dataproc ta ścieżka jest poprawna.
HIVE_SERDE_JAR="/usr/lib/hive/lib/hive-serde-3.1.3.jar" 

# --- KROK 1: Usuwanie katalogu wynikowego (6) ---
echo "Usuwanie katalogu wynikowego $OUTPUT_DIR6 (jeśli istnieje)..."
hadoop fs -rm -r -skipTrash "$OUTPUT_DIR6" 2>/dev/null
if [ $? -eq 0 ]; then
    echo "Poprzedni katalog wynikowy usunięty."
else
    echo "Katalog wynikowy nie istniał lub wystąpił błąd usuwania (ignorowany)."
fi

# --- KROK 2: Uruchomienie skryptu Hive HQL za pomocą BEELINE ---
echo "Uruchamianie programu Apache Hive za pomocą klienta Beeline..."

# Konfiguracja połączenia z HiveServer2 (domyślnie localhost:10000 na klastrze Master)
BEELINE_CONNECTION="jdbc:hive2://localhost:10000/default;transportMode=binary"

# Tworzymy tymczasowy plik z komendami inicjalizacyjnymi
INIT_COMMANDS=$(mktemp)

# Dodajemy komendy do pliku inicjalizacyjnego
echo "ADD JAR ${HIVE_SERDE_JAR};" >> "$INIT_COMMANDS"
echo "SET hive.exec.dynamic.partition.mode=nonstrict;" >> "$INIT_COMMANDS"

beeline -u "$BEELINE_CONNECTION" \
    -i "$INIT_COMMANDS" \
    -f "$HQL_SCRIPT" \
    --hiveconf input_dir3="$INPUT_DIR3" \
    --hiveconf input_dir4="$INPUT_DIR4" \
    --hiveconf output_dir6="$OUTPUT_DIR6" \
RETURN_CODE=$?

rm "$INIT_COMMANDS"

# Sprawdzamy kod wyjścia beeline przechowywany w zmiennej $?
if [ $? -eq 0 ]; then
    echo "Zadanie Hive zakończone pomyślnie. Wynik w $OUTPUT_DIR6"
else
    echo "Błąd podczas wykonywania zadania Hive! Kod błędu: $?"
    exit 1
fi

exit 0