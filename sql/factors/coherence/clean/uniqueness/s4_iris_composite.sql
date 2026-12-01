-- Measures whether the selected key uniquely identifies each record for s4 iris composite in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_uniqueness_s4_iris_composite AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.iris AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'id_rue'), '') IS NOT NULL AND NULLIF(btrim(source_rows.row_data ->> 'id_ville'), '') IS NOT NULL AND NULLIF(btrim(source_rows.row_data ->> 'id_iris'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'id_rue', source_rows.row_data ->> 'id_ville', source_rows.row_data ->> 'id_iris') END AS key_value
    FROM source_rows
)
SELECT
    'clean.iris'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
