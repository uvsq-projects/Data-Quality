CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_conformity_s1_population_csp AS
SELECT
    'raw.population_paris.CSP' AS object_name,
    COUNT(*) FILTER (
        WHERE TRIM("CSP") ~ '^[0-9]+$'
    )::numeric AS conform_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (
        WHERE TRIM("CSP") ~ '^[0-9]+$'
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS format_conformity
FROM raw.population_paris;