-- Measures whether the selected key uniquely identifies each record for s3 csp id csp in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_uniqueness_s3_csp_id_csp AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.csp AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'id_csp'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'id_csp') END AS key_value
    FROM source_rows
)
SELECT
    'clean.csp'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
