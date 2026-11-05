CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_integrity_s1_consumption_positive_value AS
SELECT
    'raw.consommation_paris.NB_KW_Jour' AS object_name,
    COUNT(*) FILTER (
        WHERE REPLACE(TRIM("NB_KW_Jour"), ',', '.') ~ '^[0-9]+([.][0-9]+)?$'
          AND REPLACE(TRIM("NB_KW_Jour"), ',', '.')::numeric > 0
    )::numeric AS conform_rows,
    COUNT(*)::numeric AS tested_rows,
    COUNT(*) FILTER (
        WHERE REPLACE(TRIM("NB_KW_Jour"), ',', '.') ~ '^[0-9]+([.][0-9]+)?$'
          AND REPLACE(TRIM("NB_KW_Jour"), ',', '.')::numeric > 0
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS integrity_rate
FROM raw.consommation_paris;
