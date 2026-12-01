-- Measures the completeness of required fields for the source relation for S1 Paris consumption in the raw layer.
CREATE OR REPLACE VIEW quality.v_relation_completeness_s1_consumption AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.consommation_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('ID_Adr', 'ID_Adr'), ('N', 'N'), ('Nom_Rue', 'Nom_Rue'), ('Code_Postal', 'Code_Postal'), ('NB_KW_Jour', 'NB_KW_Jour')
),
counts AS (
    SELECT
        (SELECT COUNT(*) FROM source_rows)::bigint AS total_rows,
        (COUNT(*) FILTER (
            WHERE NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') IS NOT NULL
        ))::bigint AS non_null_values,
        (SELECT COUNT(*) FROM source_rows)::numeric
            * (SELECT COUNT(*) FROM fields)::numeric AS possible_values
    FROM source_rows
    CROSS JOIN fields
)
SELECT
    'raw.consommation_paris'::text AS table_name,
    total_rows,
    (SELECT COUNT(*) FROM fields)::integer AS total_attributes,
    non_null_values,
    possible_values,
    non_null_values / NULLIF(possible_values, 0) AS relation_completeness
FROM counts;
