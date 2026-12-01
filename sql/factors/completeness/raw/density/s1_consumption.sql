-- Measures the proportion of populated attributes in each record for S1 Paris consumption in the raw layer.
CREATE OR REPLACE VIEW quality.v_density_s1_consumption AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.consommation_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('N', 'N'), ('Nom_Rue', 'Nom_Rue'), ('Code_Postal', 'Code_Postal'), ('NB_KW_Jour', 'NB_KW_Jour')
)
SELECT
    (source_rows.row_data ->> 'ID_Adr')::text AS row_identifier,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::integer AS non_null_attributes,
    COUNT(*)::integer AS total_attributes,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS record_density
FROM source_rows
CROSS JOIN fields
GROUP BY (source_rows.row_data ->> 'ID_Adr')::text;
