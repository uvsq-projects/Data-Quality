-- Measures whether the selected key uniquely identifies each record for s3 csp id csp in the raw layer.
CREATE OR REPLACE VIEW quality.v_uniqueness_s3_csp_id_csp AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.csp AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'ID_CSP'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'ID_CSP') END AS key_value
    FROM source_rows
)
SELECT
    'raw.csp'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
