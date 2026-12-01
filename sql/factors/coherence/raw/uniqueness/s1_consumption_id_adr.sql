-- Measures whether the selected key uniquely identifies each record for s1 consumption id adr in the raw layer.
CREATE OR REPLACE VIEW quality.v_uniqueness_s1_consumption_id_adr AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.consommation_paris AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'ID_Adr'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'ID_Adr') END AS key_value
    FROM source_rows
)
SELECT
    'raw.consommation_paris'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
