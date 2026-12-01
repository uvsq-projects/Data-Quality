-- Checks postal codes against the expected city prefix for S1 Paris consumption postal codes in the clean layer.
CREATE OR REPLACE VIEW quality.v_accuracy_s1_postal_city_clean AS
WITH postal_values AS (
    SELECT to_jsonb(source_row) ->> 'code_postal' AS postal_code
    FROM clean.consommation_paris AS source_row
)
SELECT
    'clean.consommation_paris'::text AS object_name,
    's1 postal codes start with 75 and contain five digits'::text AS benchmark,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE postal_code IS NULL)::numeric AS missing_values,
    COUNT(*) FILTER (
        WHERE postal_code IS NOT NULL AND postal_code !~ '^[0-9]{5}$'
    )::numeric AS unparseable_values,
    COUNT(*) FILTER (
        WHERE postal_code ~ '^75[0-9]{3}$'
    )::numeric AS accurate_values,
    COUNT(*) FILTER (
        WHERE postal_code ~ '^75[0-9]{3}$'
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS accuracy_rate
FROM postal_values;
