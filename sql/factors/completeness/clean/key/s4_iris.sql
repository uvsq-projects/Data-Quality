-- Measures the completeness of the source key fields for S4 IRIS mapping in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_key_completeness_s4_iris_composite AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.iris AS source_row
),
key_fields (column_name, json_key) AS (
    VALUES ('ID_Rue', 'id_rue'), ('ID_Ville', 'id_ville'), ('ID_IRIS', 'id_iris')
)
SELECT
    'clean.iris'::text AS object_name,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1
            FROM key_fields
            WHERE NULLIF(btrim(source_rows.row_data ->> key_fields.json_key), '') IS NULL
        )
    )::numeric AS complete_key_rows,
    COUNT(*) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM key_fields
            WHERE NULLIF(btrim(source_rows.row_data ->> key_fields.json_key), '') IS NULL
        )
    )::numeric AS incomplete_key_rows,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1
            FROM key_fields
            WHERE NULLIF(btrim(source_rows.row_data ->> key_fields.json_key), '') IS NULL
        )
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS key_completeness
FROM source_rows;
