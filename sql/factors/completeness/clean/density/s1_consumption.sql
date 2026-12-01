-- Measures the proportion of populated attributes in each record for S1 Paris consumption in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_density_s1_consumption AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.consommation_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('N', 'numero'), ('Nom_Rue', 'nom_rue'), ('Code_Postal', 'code_postal'), ('NB_KW_Jour', 'nb_kw_jour')
)
SELECT
    (source_rows.row_data ->> 'id_adr')::text AS row_identifier,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::integer AS non_null_attributes,
    COUNT(*)::numeric AS total_attributes,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS record_density
FROM source_rows
CROSS JOIN fields
GROUP BY (source_rows.row_data ->> 'id_adr')::text;
