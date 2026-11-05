CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_uniqueness_s1_consumption_id_adr AS
SELECT
    'raw.consommation_paris.ID_Adr' AS object_name,
    COUNT(DISTINCT NULLIF(TRIM("ID_Adr"), ''))::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT NULLIF(TRIM("ID_Adr"), ''))::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM raw.consommation_paris;
