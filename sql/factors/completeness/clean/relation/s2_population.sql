-- Measures the completeness of required fields for the source relation for S2 Evry population in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_relation_completeness_s2_population AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.population_evry AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('ID_Personne', 'id_personne'), ('Nom', 'nom'), ('Prénom', 'prenom'), ('Adresse', 'adresse'), ('CSP', 'id_csp')
),
counts AS (
    SELECT
        (SELECT COUNT(*) FROM source_rows)::numeric AS total_rows,
        (COUNT(*) FILTER (
            WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
        ))::numeric AS non_null_values,
        (SELECT COUNT(*) FROM source_rows)::numeric
            * (SELECT COUNT(*) FROM fields)::numeric AS possible_values
    FROM source_rows
    CROSS JOIN fields
)
SELECT
    'clean.population_evry'::text AS table_name,
    total_rows,
    (SELECT COUNT(*) FROM fields)::numeric AS total_attributes,
    non_null_values,
    possible_values,
    non_null_values / NULLIF(possible_values, 0) AS relation_completeness
FROM counts;
