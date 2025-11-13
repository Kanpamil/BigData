#!/usr/bin/env python3
import sys
import csv

def map():
    is_header = True
    DELIMITER = ',' 
    
    for line in sys.stdin:
        cleaned_line = line.strip()
        if not cleaned_line:
            continue

        if is_header:
            is_header = False
            continue
        
        try:
            row = next(csv.reader([cleaned_line], delimiter=DELIMITER))
        except StopIteration:
            continue
        except csv.Error as e:
            sys.stderr.write(f"Skipping malformed line: {cleaned_line} - Error: {e}\n")
            continue

        if len(row) < 5:
            sys.stderr.write(f"Skipping line with too few fields: {cleaned_line}\n")
            continue

        try:
            product_id = row[1].strip()
            payment_type = row[4].strip()

            if not product_id or not payment_type:
                 sys.stderr.write(f"Skipping line due to empty key component: {cleaned_line}\n")
                 continue
                 
            quantity = int(row[2].strip())
            unit_price = float(row[3].strip())
            
        except (ValueError, IndexError):
            sys.stderr.write(f"Skipping line with invalid number format: {cleaned_line}\n")
            continue

        total_value = unit_price * quantity 
        
        COMPLEX_KEY = f"{product_id} {payment_type}"
        VALUE_PART = f"{quantity}\t{total_value}"
        
        print(f"{COMPLEX_KEY}\t{VALUE_PART}")

if __name__ == "__main__":
    sys.stdin.reconfigure(encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    map()