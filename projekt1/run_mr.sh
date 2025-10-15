#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Użycie: $0 input_dir1 output_dir3"
    exit 1
fi

INPUT_DIR=$1
OUTPUT_DIR=$2

# Usuń katalog wynikowy, jeśli istnieje
hadoop fs -rm -r -f $OUTPUT_DIR

# Uruchom Hadoop Streaming
hadoop jar /usr/lib/hadoop-mapreduce/hadoop-streaming.jar \
    -input $INPUT_DIR \
    -output $OUTPUT_DIR \
    -mapper mapper.py \
    -reducer reducer.py \
    -file mapper.py \
    -file reducer.py
