-- Measures the completeness of selected attributes for S3 socio-professional categories in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_completeness_s3_csp AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.csp AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Salair_Moyen', 'salaire_moyen'), ('Salaire_Min', 'salaire_min'), ('Salaire_Max', 'salaire_max')
)
SELECT
    'clean.csp'::text AS table_name,
    fields.column_name,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric AS non_null_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS completeness
FROM source_rows
CROSS JOIN fields
GROUP BY fields.column_name;
