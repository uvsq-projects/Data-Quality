-- Measures the proportion of populated attributes in each record for S1 Paris population in the raw layer.
CREATE OR REPLACE VIEW quality.v_density_s1_population AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.population_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Nom', 'Nom'), ('Prénom', 'Prénom'), ('Adresse', 'Adresse'), ('CSP', 'CSP')
)
SELECT
    (source_rows.row_data ->> 'ID_Personne')::text AS row_identifier,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::integer AS non_null_attributes,
    COUNT(*)::integer AS total_attributes,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS record_density
FROM source_rows
CROSS JOIN fields
GROUP BY (source_rows.row_data ->> 'ID_Personne')::text;
