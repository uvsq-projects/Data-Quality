-- Measures the completeness of the source key fields for S2 Evry consumption in the raw layer.
CREATE OR REPLACE VIEW quality.v_key_completeness_s2_consumption_id_adr AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.consommation_evry AS source_row
),
key_fields (column_name, json_key) AS (
    VALUES ('ID_Adr', 'ID_Adr')
)
SELECT
    'raw.consommation_evry'::text AS object_name,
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
