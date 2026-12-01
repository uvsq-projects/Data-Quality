-- Checks whether minimum, mean, and maximum salaries are in ascending order for S3 CSP salary values in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_integrity_s3_csp_salary_order AS
WITH salary_rows AS (
    SELECT
        quality.parse_numeric(to_jsonb(source_row) ->> 'salaire_moyen') AS mean_value,
        quality.parse_numeric(to_jsonb(source_row) ->> 'salaire_min') AS min_value,
        quality.parse_numeric(to_jsonb(source_row) ->> 'salaire_max') AS max_value
    FROM clean.csp AS source_row
),
classified AS (
    SELECT CASE
        WHEN mean_value IS NULL OR min_value IS NULL OR max_value IS NULL THEN 'missing'
        WHEN min_value > mean_value OR mean_value > max_value THEN 'invalid'
        ELSE 'valid'
    END AS row_status
    FROM salary_rows
)
SELECT
    'clean.csp'::text AS object_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE row_status = 'missing')::numeric AS rows_with_missing_salary,
    0::numeric AS rows_with_unparseable_salary,
    COUNT(*) FILTER (WHERE row_status IN ('valid', 'invalid'))::numeric AS tested_rows,
    COUNT(*) FILTER (WHERE row_status = 'valid')::numeric AS valid_rows,
    COUNT(*) FILTER (WHERE row_status = 'invalid')::numeric AS invalid_rows,
    COUNT(*) FILTER (WHERE row_status = 'valid')::numeric
        / NULLIF(COUNT(*) FILTER (WHERE row_status IN ('valid', 'invalid'))::numeric, 0)
        AS integrity_rate_tested,
    COUNT(*) FILTER (WHERE row_status = 'valid')::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS integrity_rate_all_rows
FROM classified;
