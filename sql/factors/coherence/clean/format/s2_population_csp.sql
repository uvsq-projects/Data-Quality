-- Checks whether values follow the required format for s2 population csp in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_conformity_s2_population_csp AS
WITH values_to_check AS (
    SELECT NULLIF(btrim(to_jsonb(source_row) ->> 'id_csp'), '') AS raw_value
    FROM clean.population_evry AS source_row
),
classified AS (
    SELECT raw_value,
        CASE
            WHEN raw_value IS NULL THEN 'missing'
            
            WHEN raw_value !~ '^[0-9]+$' THEN 'unparseable'
            
            WHEN raw_value !~ '^[1-6]$' THEN 'invalid'
            ELSE 'valid'
        END AS value_status
    FROM values_to_check
)
SELECT
    'clean.population_evry.id_csp'::text AS object_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE value_status = 'missing')::numeric AS missing_values,
    COUNT(*) FILTER (WHERE value_status = 'unparseable')::numeric AS unparseable_values,
    COUNT(*) FILTER (WHERE value_status = 'invalid')::numeric AS invalid_values,
    COUNT(*) FILTER (WHERE value_status = 'valid')::numeric AS valid_values,
    COUNT(*) FILTER (WHERE value_status = 'valid')::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS format_conformity
FROM classified;
