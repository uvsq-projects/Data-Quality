-- Checks whether values follow the required format for s1 consumption id adr in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_conformity_s1_consumption_id_adr AS
WITH values_to_check AS (
    SELECT NULLIF(btrim(to_jsonb(source_row) ->> 'id_adr'), '') AS raw_value
    FROM clean.consommation_paris AS source_row
),
classified AS (
    SELECT raw_value,
        CASE
            WHEN raw_value IS NULL THEN 'missing'
            
            WHEN raw_value !~ '^[A-Za-z0-9]+$' THEN 'unparseable'
            
            WHEN raw_value !~ '^[0-9]+[A-Za-z]+$' THEN 'invalid'
            ELSE 'valid'
        END AS value_status
    FROM values_to_check
)
SELECT
    'clean.consommation_paris.id_adr'::text AS object_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE value_status = 'missing')::numeric AS missing_values,
    COUNT(*) FILTER (WHERE value_status = 'unparseable')::numeric AS unparseable_values,
    COUNT(*) FILTER (WHERE value_status = 'invalid')::numeric AS invalid_values,
    COUNT(*) FILTER (WHERE value_status = 'valid')::numeric AS valid_values,
    COUNT(*) FILTER (WHERE value_status = 'valid')::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS format_conformity
FROM classified;
