-- Measures the proportion of populated attributes in each record for S3 socio-professional categories in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_density_s3_csp AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.csp AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Desc', 'description'), ('Salair_Moyen', 'salaire_moyen'), ('Salaire_Min', 'salaire_min'), ('Salaire_Max', 'salaire_max')
)
SELECT
    (source_rows.row_data ->> 'id_csp')::integer AS row_identifier,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::integer AS non_null_attributes,
    COUNT(*)::numeric AS total_attributes,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS record_density
FROM source_rows
CROSS JOIN fields
GROUP BY (source_rows.row_data ->> 'id_csp')::integer;
