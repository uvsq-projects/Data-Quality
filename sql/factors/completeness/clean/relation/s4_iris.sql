-- Measures the completeness of required fields for the source relation for S4 IRIS mapping in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_relation_completeness_s4_iris AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.iris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('ID_Rue', 'id_rue'), ('ID_Ville', 'id_ville'), ('ID_IRIS', 'id_iris')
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
    'clean.iris'::text AS table_name,
    total_rows,
    (SELECT COUNT(*) FROM fields)::numeric AS total_attributes,
    non_null_values,
    possible_values,
    non_null_values / NULLIF(possible_values, 0) AS relation_completeness
FROM counts;
