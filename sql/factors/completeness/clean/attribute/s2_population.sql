-- Measures the completeness of selected attributes for S2 Evry population in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_completeness_s2_population AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.population_evry AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Nom', 'nom'), ('Prénom', 'prenom'), ('Adresse', 'adresse'), ('CSP', 'id_csp')
)
SELECT
    'clean.population_evry'::text AS table_name,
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
