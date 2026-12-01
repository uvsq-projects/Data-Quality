-- Measures whether the selected key uniquely identifies each record for s1 population id personne in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_uniqueness_s1_population_id_personne AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.population_paris AS source_row
),
classified AS (
    SELECT
        CASE WHEN NULLIF(btrim(source_rows.row_data ->> 'id_personne'), '') IS NOT NULL
            THEN ROW(source_rows.row_data ->> 'id_personne') END AS key_value
    FROM source_rows
)
SELECT
    'clean.population_paris'::text AS object_name,
    COUNT(DISTINCT key_value)::numeric AS distinct_values,
    COUNT(*)::numeric AS total_rows,
    COUNT(DISTINCT key_value)::numeric / NULLIF(COUNT(*)::numeric, 0) AS uniqueness
FROM classified;
