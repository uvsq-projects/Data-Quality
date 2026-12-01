-- Measures whether the selected key uniquely identifies each record for s1 consumption id adr in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_uniqueness_s1_consumption_id_adr AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.consommation_paris AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'id_adr'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'id_adr') END AS key_value
    FROM source_rows
)
SELECT
    'clean.consommation_paris'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
