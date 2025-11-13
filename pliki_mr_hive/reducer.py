#!/usr/bin/env python3
import sys

def reduce():
    current_key_parts = None
    final_total_quantity = 0
    final_total_value = 0.0 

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
            
        except (ValueError, IndexError) as e:
            sys.stderr.write(f"Skipping malformed line in reducer: {line} - Error: {e}\n")
            continue

        if current_key_parts and current_key_parts != key_parts:
            # Zmieniliśmy klucz. Emitujemy wynik dla POPRZEDNIEGO klucza.
            current_product_id, current_payment_type = current_key_parts
            
            # Obliczanie Wśredniej ważonej
            avg_unit_price = final_total_value / final_total_quantity if final_total_quantity > 0 else 0.0
            
            # Używamy \t zamiast spacji dla czytelności wyniku końcowego
            print(f"{current_product_id}\t{current_payment_type}\t{final_total_quantity}\t{avg_unit_price:.4f}")
            
            # Resetowanie agregatorów
            final_total_quantity = 0
            final_total_value = 0.0

        # Agregacja
        final_total_quantity += quantity
        final_total_value += value
        
        # Aktualizacja buforowanego klucza
        current_key_parts = key_parts

    # Emisja ostatniego klucza po zakończeniu pętli
    if current_key_parts:
        product_id, payment_type = current_key_parts
        avg_unit_price = final_total_value / final_total_quantity if final_total_quantity > 0 else 0.0
        print(f"{product_id}\t{payment_type}\t{final_total_quantity}\t{avg_unit_price:.4f}")

if __name__ == "__main__":
    sys.stdin.reconfigure(encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    reduce()