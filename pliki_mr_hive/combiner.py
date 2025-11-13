#!/usr/bin/env python3
import sys

def combine():
    current_key_parts = None
    total_quantity = 0      # Łączna ilość sztuk
    total_value = 0.0       # Łączna wartość sprzedaży (Weighted Price)

    # Wejście: (product_id payment_type) \t (quantity \t total_value)
    for line in sys.stdin:
        line = line.strip() 
        if not line:
            continue
            
        try:
            # 1. Podział na KLUCZ i WARTOŚĆ za pomocą PIERWSZEGO tabulatora
            key_part, value_part = line.split('\t', 1)
            
            # 2. Parsowanie KLUCZA (rozdzielonego spacją)
            key_components = key_part.split(' ')
            product_id = key_components[0].strip()
            payment_type = key_components[1].strip()
            key_parts = (product_id, payment_type)
            
            # 3. Parsowanie WARTOŚCI (rozdzielonej tabulatorem)
            value_components = value_part.split('\t')
            quantity = int(value_components[0].strip())
            value = float(value_components[1].strip()) 
            
        except (ValueError, IndexError):
            sys.stderr.write(f"Skipping malformed line in combiner: {line}\n")
            continue

        if current_key_parts == key_parts:
            # Agregacja
            total_quantity += quantity
            total_value += value
        else:
            if current_key_parts:
                current_product_id, current_payment_type = current_key_parts
                
                COMPLEX_KEY = f"{current_product_id} {current_payment_type}"
                VALUE_PART = f"{total_quantity}\t{total_value}"
                
                # WYJŚCIE COMBINERA: COMPLEX_KEY\tVALUE_PART
                print(f"{COMPLEX_KEY}\t{VALUE_PART}")
            
            current_key_parts = key_parts
            total_quantity = quantity
            total_value = value

    if current_key_parts:
        product_id, payment_type = current_key_parts
        COMPLEX_KEY = f"{product_id} {payment_type}"
        VALUE_PART = f"{total_quantity}\t{total_value}"
        print(f"{COMPLEX_KEY}\t{VALUE_PART}")

if __name__ == "__main__":
    sys.stdin.reconfigure(encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    combine()