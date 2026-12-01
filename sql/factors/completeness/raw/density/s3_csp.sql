-- Measures the proportion of populated attributes in each record for S3 socio-professional categories in the raw layer.
CREATE OR REPLACE VIEW quality.v_density_s3_csp AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.csp AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Desc', 'Desc'), ('Salair_Moyen', 'Salair_Moyen'), ('Salaire_Min', 'Salaire_Min'), ('Salaire_Max', 'Salaire_Max')
)
SELECT
    (source_rows.row_data ->> 'ID_CSP')::text AS row_identifier,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::integer AS non_null_attributes,
    COUNT(*)::integer AS total_attributes,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS record_density
FROM source_rows
CROSS JOIN fields
GROUP BY (source_rows.row_data ->> 'ID_CSP')::text;
