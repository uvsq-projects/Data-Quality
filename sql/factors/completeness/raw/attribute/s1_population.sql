-- Measures the completeness of selected attributes for S1 Paris population in the raw layer.
CREATE OR REPLACE VIEW quality.v_completeness_s1_population AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.population_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Nom', 'Nom'), ('Prénom', 'Prénom'), ('Adresse', 'Adresse'), ('CSP', 'CSP')
)
SELECT
    'raw.population_paris'::text AS table_name,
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
