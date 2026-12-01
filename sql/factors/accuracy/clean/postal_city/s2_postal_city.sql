-- Checks postal codes against the expected city prefix for S2 Evry consumption postal codes in the clean layer.
CREATE OR REPLACE VIEW quality.v_accuracy_s2_postal_city_clean AS
WITH postal_values AS (
    SELECT to_jsonb(source_row) ->> 'code_postal' AS postal_code
    FROM clean.consommation_evry AS source_row
)
SELECT
    'clean.consommation_evry'::text AS object_name,
    's2 postal codes start with 91 and contain five digits'::text AS benchmark,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE postal_code IS NULL)::numeric AS missing_values,
    COUNT(*) FILTER (
        WHERE postal_code IS NOT NULL AND postal_code !~ '^[0-9]{5}$'
    )::numeric AS unparseable_values,
    COUNT(*) FILTER (
        WHERE postal_code ~ '^91[0-9]{3}$'
    )::numeric AS accurate_values,
    COUNT(*) FILTER (
        WHERE postal_code ~ '^91[0-9]{3}$'
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS accuracy_rate
FROM postal_values;
