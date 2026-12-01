-- Measures whether the selected key uniquely identifies each record for s4 iris composite in the raw layer.
CREATE OR REPLACE VIEW quality.v_uniqueness_s4_iris_composite AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM raw.iris AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'ID_Rue'), '') IS NOT NULL AND NULLIF(btrim(source_rows.row_data ->> 'ID_Ville'), '') IS NOT NULL AND NULLIF(btrim(source_rows.row_data ->> 'ID_IRIS'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'ID_Rue', source_rows.row_data ->> 'ID_Ville', source_rows.row_data ->> 'ID_IRIS') END AS key_value
    FROM source_rows
)
SELECT
    'raw.iris'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
