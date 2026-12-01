-- Measures the proportion of populated attributes in each record for S1 Paris population in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_density_s1_population AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.population_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('Nom', 'nom'), ('Prénom', 'prenom'), ('Adresse', 'adresse'), ('CSP', 'csp')
)
SELECT
    (source_rows.row_data ->> 'id_personne')::text AS row_identifier,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::integer AS non_null_attributes,
    COUNT(*)::numeric AS total_attributes,
    COUNT(*) FILTER (
        WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS record_density
FROM source_rows
CROSS JOIN fields
GROUP BY (source_rows.row_data ->> 'id_personne')::text;
