-- Checks whether energy consumption values are non-negative for s1 consumption in the raw layer.
CREATE OR REPLACE VIEW quality.v_integrity_s1_consumption_positive_value AS
WITH values_to_check AS (
    SELECT NULLIF(btrim(to_jsonb(source_row) ->> 'NB_KW_Jour'), '') AS raw_value
    FROM raw.consommation_paris AS source_row
),
classified AS (
    SELECT raw_value, quality.parse_numeric(raw_value) AS numeric_value
    FROM values_to_check
)
SELECT
    'raw.consommation_paris.NB_KW_Jour'::text AS object_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE raw_value IS NULL)::numeric AS missing_values,
    COUNT(*) FILTER (WHERE raw_value IS NOT NULL AND numeric_value IS NULL)::numeric AS unparseable_values,
    COUNT(*) FILTER (WHERE numeric_value <= 0)::numeric AS invalid_values,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric AS valid_values,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS integrity_rate
FROM classified;
