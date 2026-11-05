CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_duplicate_rate_s1_population AS
WITH counts AS (
    SELECT
        COUNT(*)::numeric AS total_rows,
        COUNT(DISTINCT (
            NULLIF(TRIM("ID_Personne"), ''),
            NULLIF(TRIM("Nom"), ''),
            NULLIF(TRIM("Prénom"), ''),
            NULLIF(TRIM("Adresse"), ''),
            NULLIF(TRIM("CSP"), '')
        ))::numeric AS deduplicated_rows
    FROM raw.population_paris
)
SELECT
    'raw.population_paris' AS object_name,
    total_rows,
    deduplicated_rows,
    (total_rows - deduplicated_rows) / NULLIF(total_rows, 0)
        AS duplicate_rate
FROM counts;
