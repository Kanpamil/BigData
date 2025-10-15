#!/usr/bin/env python3
import sys
import csv

# Flaga do pominięcia nagłówka
header_skipped = False

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue

    # Parsowanie CSV
    reader = csv.reader([line])
    row = next(reader)
    
    # Pomijamy nagłówek
    if not header_skipped:
        header_skipped = True
        continue

    if len(row) != 6:
        continue  # ignoruj niepoprawne wiersze

    transaction_id, product_id, quantity, unit_price, payment_type, transaction_time = row

    try:
        quantity = int(quantity)
        unit_price = float(unit_price)
    except ValueError:
        continue  # ignoruj wiersze z błędnymi danymi liczbowymi

    # Wypisanie klucza i wartości
    print(f"{product_id}\t{payment_type}\t{quantity}\t{unit_price}")
