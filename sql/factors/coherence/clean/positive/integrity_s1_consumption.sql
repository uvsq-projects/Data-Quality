-- Checks whether energy consumption values are non-negative for s1 consumption in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_integrity_s1_consumption_positive_value AS
WITH values_to_check AS (
    SELECT NULLIF(btrim(to_jsonb(source_row) ->> 'nb_kw_jour'), '') AS raw_value
    FROM clean.consommation_paris AS source_row
),
classified AS (
    SELECT raw_value, quality.parse_numeric(raw_value) AS numeric_value
    FROM values_to_check
)
SELECT
    'clean.consommation_paris.nb_kw_jour'::text AS object_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE raw_value IS NULL)::numeric AS missing_values,
    COUNT(*) FILTER (WHERE raw_value IS NOT NULL AND numeric_value IS NULL)::numeric AS unparseable_values,
    COUNT(*) FILTER (WHERE numeric_value <= 0)::numeric AS invalid_values,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric AS valid_values,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS integrity_rate
FROM classified;
