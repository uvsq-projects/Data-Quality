CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_duplicate_rate_s1_consumption AS
WITH counts AS (
    SELECT
        COUNT(*)::numeric AS total_rows,
        COUNT(DISTINCT (
            NULLIF(TRIM("ID_Adr"), ''),
            NULLIF(TRIM("N"), ''),
            NULLIF(TRIM("Nom_Rue"), ''),
            NULLIF(TRIM("Code_Postal"), ''),
            NULLIF(TRIM("NB_KW_Jour"), '')
        ))::numeric AS deduplicated_rows
    FROM raw.consommation_paris
)
SELECT
    'raw.consommation_paris' AS object_name,
    total_rows,
    deduplicated_rows,
    (total_rows - deduplicated_rows) / NULLIF(total_rows, 0)
        AS duplicate_rate
FROM counts;
