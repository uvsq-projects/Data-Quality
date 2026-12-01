-- Measures the completeness of selected attributes for S1 Paris consumption in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_completeness_s1_consumption AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.consommation_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Nom_Rue', 'nom_rue'), ('Code_Postal', 'code_postal'), ('NB_KW_Jour', 'nb_kw_jour')
)
SELECT
    'clean.consommation_paris'::text AS table_name,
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
