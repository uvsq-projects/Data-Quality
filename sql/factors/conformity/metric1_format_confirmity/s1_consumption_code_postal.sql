CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_conformity_s1_consumption_code_postal AS
SELECT
    'raw.consommation_paris.Code_Postal' AS object_name,
    COUNT(*) FILTER (
        WHERE TRIM("Code_Postal") ~ '^[0-9]{5}$'
    )::numeric AS conform_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (
        WHERE TRIM("Code_Postal") ~ '^[0-9]{5}$'
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS format_conformity
FROM raw.consommation_paris;