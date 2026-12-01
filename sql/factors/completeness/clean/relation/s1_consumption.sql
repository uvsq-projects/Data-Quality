-- Measures the completeness of required fields for the source relation for S1 Paris consumption in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_relation_completeness_s1_consumption AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.consommation_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('ID_Adr', 'id_adr'), ('N', 'numero'), ('Nom_Rue', 'nom_rue'), ('Code_Postal', 'code_postal'), ('NB_KW_Jour', 'nb_kw_jour')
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
    'clean.consommation_paris'::text AS table_name,
    total_rows,
    (SELECT COUNT(*) FROM fields)::numeric AS total_attributes,
    non_null_values,
    possible_values,
    non_null_values / NULLIF(possible_values, 0) AS relation_completeness
FROM counts;
