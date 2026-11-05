CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_uniqueness_s3_csp_id_csp AS
SELECT
    'raw.csp.ID_CSP' AS object_name,
    COUNT(DISTINCT NULLIF(TRIM("ID_CSP"), ''))::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT NULLIF(TRIM("ID_CSP"), ''))::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM raw.csp;
