-- Checks whether selected values can be interpreted as numbers for s1 consumption in the clean layer.
CREATE OR REPLACE VIEW quality.v_clean_validity_s1_consumption_nb_kw_jour AS
WITH source_rows AS (
    SELECT to_jsonb(source_row) AS row_data
    FROM clean.consommation_paris AS source_row
),
fields (column_name, json_key) AS (
    VALUES ('nb_kw_jour', 'nb_kw_jour')
),
values_to_check AS (
    SELECT fields.column_name,
        NULLIF(btrim(source_rows.row_data ->> fields.json_key), '') AS raw_value
    FROM source_rows
    CROSS JOIN fields
),
classified AS (
    SELECT column_name, raw_value, quality.parse_numeric(raw_value) AS numeric_value
    FROM values_to_check
)
SELECT
    'clean.consommation_paris.' || column_name AS object_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE raw_value IS NULL)::numeric AS missing_values,
    COUNT(*) FILTER (WHERE raw_value IS NOT NULL AND numeric_value IS NULL)::numeric AS unparseable_values,
    COUNT(*) FILTER (WHERE numeric_value IS NOT NULL)::numeric AS parseable_values,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric AS positive_values,
    COUNT(*) FILTER (WHERE numeric_value <= 0)::numeric AS nonpositive_values,
    COUNT(*) FILTER (WHERE numeric_value IS NOT NULL)::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS parseability_rate,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric
        / NULLIF(COUNT(*) FILTER (WHERE numeric_value IS NOT NULL)::numeric, 0)
        AS positive_rate_among_parseable,
    COUNT(*) FILTER (WHERE numeric_value > 0)::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS positive_rate_all_rows
FROM classified
GROUP BY column_name
ORDER BY column_name;
