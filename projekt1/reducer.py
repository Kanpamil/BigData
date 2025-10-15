#!/usr/bin/env python3
import sys

current_key = None
total_quantity = 0
total_unit_price = 0.0
count = 0

for line in sys.stdin:
    line = line.strip()
    parts = line.split("\t")
    if len(parts) != 4:
        continue

    product_id, payment_type, quantity, unit_price = parts
    try:
        quantity = int(quantity)
        unit_price = float(unit_price)
    except ValueError:
        continue

    key = (product_id, payment_type)

    if current_key != key:
        if current_key is not None:
            avg_price = total_unit_price / count if count != 0 else 0
            print(f"{current_key[0]}\t{current_key[1]}\t{total_quantity}\t{avg_price:.2f}")
        current_key = key
        total_quantity = 0
        total_unit_price = 0.0
        count = 0

    total_quantity += quantity
    total_unit_price += unit_price
    count += 1

# Wypisz ostatnią grupę
if current_key is not None:
    avg_price = total_unit_price / count if count != 0 else 0
    print(f"{current_key[0]}\t{current_key[1]}\t{total_quantity}\t{avg_price:.2f}")
