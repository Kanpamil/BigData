-- ***************************************************************
-- Program Hive (5): Łączenie transakcji z produktami i ranking marek
-- Wykorzystuje parametry: ${hiveconf:input_dir3}, ${hiveconf:input_dir4}, ${hiveconf:output_dir6}
-- ***************************************************************

-- Ustawienia dla powtarzalności i trybu dynamicznych partycji
SET hive.cli.print.header=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

-- 1. CZYSZCZENIE DEFINICJI (dla powtarzalności skryptu)
DROP TABLE IF EXISTS mapreduce_result_raw;
DROP TABLE IF EXISTS product_data_raw;
DROP VIEW IF EXISTS joined_transactions_v;
DROP VIEW IF EXISTS brand_stats_and_rank_v;
DROP VIEW IF EXISTS category_stats_v;
DROP VIEW IF EXISTS collected_brands_v;
DROP TABLE IF EXISTS final_result_output_json;

-- 2. DEFINICJA TABEL ZEWNĘTRZNYCH DLA DANYCH ŹRÓDŁOWYCH

-- Tabela dla wyniku zadania MapReduce (3): Transakcje z zagregowanymi cenami
-- Przyjmujemy, że dane są w formacie tekstowym, kolumny rozdzielone tabulatorem

CREATE EXTERNAL TABLE mapreduce_result_raw (
    product_id STRING,
    payment_type STRING, -- Nowa kolumna
    total_quantity INT, -- Zgodnie z nazwą z treści projektu, zmieniam z 'quantity' na 'total_quantity'
    avg_unit_price DOUBLE -- Zgodnie z nazwą z treści projektu, zmieniam z 'unit_price' na 'avg_unit_price'
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
LOCATION '${hiveconf:input_dir3}';

-- Tabela dla drugiego zbioru danych (4): Dane Produktowe
-- Przyjmujemy, że format pliku to CSV rozdzielony przecinkiem.

CREATE EXTERNAL TABLE product_data_raw (
    product_id STRING,
    name STRING,
    category STRING,
    brand STRING,
    supplier STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
LOCATION '${hiveconf:input_dir4}';

-- 3. PRZETWARZANIE DANYCH

-- 3.1. Połączenie danych transakcyjnych z informacjami o produktach

CREATE VIEW joined_transactions_v AS
SELECT
    p.category,
    p.brand,
    r.total_quantity AS quantity, -- Używamy total_quantity z MR
    r.avg_unit_price AS unit_price, -- Używamy avg_unit_price z MR
    r.total_quantity * r.avg_unit_price AS total_revenue -- Całkowity przychód transakcji (dla średniej ważonej)
FROM mapreduce_result_raw r
INNER JOIN product_data_raw p ON r.product_id = p.product_id;

-- 3.2. Obliczenie globalnych statystyk dla każdej kategorii

CREATE VIEW category_stats_v AS
SELECT
    category,
    SUM(quantity) AS total_quantity,
    -- Obliczenie średniej ceny jednostkowej dla kategorii: (Suma (ilość * cena)) / Suma (ilość)
    SUM(total_revenue) / SUM(quantity) AS avg_unit_price
FROM joined_transactions_v
GROUP BY category;

-- 3.3. Statystyki dla marki i Obliczenie Rankingu

CREATE VIEW brand_stats_and_rank_v AS
SELECT
    category,
    brand,
    -- Łączna liczba sprzedanych sztuk dla danej marki w kategorii
    SUM(quantity) AS brand_total_quantity,
    -- Ranking marki w ramach kategorii, bazujący na brand_total_quantity
    RANK() OVER (PARTITION BY category ORDER BY SUM(quantity) DESC) AS rank_in_category
FROM joined_transactions_v
GROUP BY category, brand;

-- 3.4. Agregacja rankingu marek jako tablica rekordów (STRUCT)

CREATE VIEW collected_brands_v AS
SELECT
    category,
    -- Tworzymy tablicę rekordów (STRUCT) z marką i jej pozycją w rankingu
    COLLECT_LIST(NAMED_STRUCT('brand', brand, 'rank_in_category', rank_in_category)) AS brands_ranking
FROM brand_stats_and_rank_v
GROUP BY category;

-- 4. UTWORZENIE TABELI WYJŚCIOWEJ W FORMACIE JSON (6)
-- Wykorzystujemy standardowy SerDe dla JSON, aby uzyskać wynik w wymaganym formacie.

CREATE EXTERNAL TABLE final_result_output_json (
    category STRING,
    total_quantity BIGINT,
    avg_unit_price DOUBLE,
    brands_ranking ARRAY<STRUCT<brand:STRING, rank_in_category:INT>>
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.JsonSerDe'
STORED AS TEXTFILE
LOCATION '${hiveconf:output_dir6}';

-- 5. WSTAWIANIE OSTATECZNEGO WYNIKU

INSERT OVERWRITE TABLE final_result_output_json
SELECT
    cs.category,
    cs.total_quantity,
    ROUND(cs.avg_unit_price, 2) AS avg_unit_price, -- Zaokrąglenie do 2 miejsc po przecinku
    cb.brands_ranking
FROM category_stats_v cs
INNER JOIN collected_brands_v cb ON cs.category = cb.category;