CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_conformity_s1_consumption_id_adr AS
SELECT
    'raw.consommation_paris.ID_Adr' AS object_name,
    COUNT(*) FILTER (
        WHERE TRIM("ID_Adr") ~ '^[0-9]+[A-Za-z]+$'
    )::numeric AS conform_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (
        WHERE TRIM("ID_Adr") ~ '^[0-9]+[A-Za-z]+$'
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS format_conformity
FROM raw.consommation_paris;