CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_uniqueness_s1_population_id_personne AS
SELECT
    'raw.population_paris.ID_Personne' AS object_name,
    COUNT(DISTINCT NULLIF(TRIM("ID_Personne"), ''))::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT NULLIF(TRIM("ID_Personne"), ''))::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM raw.population_paris;
