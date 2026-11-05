CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_integrity_s2_consumption_postal_code AS
SELECT
    'raw.consommation_evry.Code_Postal' AS object_name,
    COUNT(*) FILTER (
        WHERE TRIM("Code_Postal") ~ '^91[0-9]{3}$'
    )::numeric AS conform_rows,
    COUNT(*)::numeric AS tested_rows,
    COUNT(*) FILTER (
        WHERE TRIM("Code_Postal") ~ '^91[0-9]{3}$'
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS integrity_rate
FROM raw.consommation_evry;
